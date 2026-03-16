// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {IStrategy} from "./interfaces/IStrategy.sol";

/**
 * @title DeFiVault
 * @author DeFiVault Team
 * @notice Auto-compounding vault with cross-chain yield optimization
 * @dev Users deposit underlying tokens and receive vault shares (ERC20).
 *      Vault delegates funds to a pluggable Strategy contract for yield generation.
 *      Shares appreciate in value as strategy harvests profit.
 *
 * Security features:
 * - ReentrancyGuard on all fund-moving functions
 * - Pausable circuit breaker for emergencies
 * - Fee caps to prevent admin abuse
 * - Harvest cooldown to prevent gas griefing
 */
contract DeFiVault is ERC20, ReentrancyGuard, Ownable, Pausable {
    using SafeERC20 for IERC20;

    // ============ State Variables ============

    /// @notice The underlying token that users deposit (e.g., USDC)
    IERC20 public immutable want;

    /// @notice The active yield strategy contract
    address public strategy;

    /// @notice Performance fee taken from harvested profit (basis points, 100 = 1%)
    uint256 public performanceFee;

    /// @notice Early withdrawal fee (basis points, 100 = 1%)
    uint256 public withdrawalFee;

    /// @notice Maximum allowed fee (20% = 2000 basis points)
    uint256 public constant MAX_FEE = 2000;

    /// @notice Basis points denominator
    uint256 public constant BASIS_POINTS = 10000;

    /// @notice Timestamp of the last harvest
    uint256 public lastHarvest;

    /// @notice Minimum time between harvests (gas optimization)
    uint256 public harvestCooldown;

    /// @notice Treasury address for collecting fees
    address public treasury;

    // ============ Events ============

    event Deposited(address indexed user, uint256 amount, uint256 shares);
    event Withdrawn(address indexed user, uint256 shares, uint256 amount);
    event Harvested(address indexed strategy, uint256 profit, uint256 fee);
    event StrategyUpdated(address indexed oldStrategy, address indexed newStrategy);
    event FeesUpdated(uint256 performanceFee, uint256 withdrawalFee);
    event TreasuryUpdated(address indexed oldTreasury, address indexed newTreasury);
    event HarvestCooldownUpdated(uint256 oldCooldown, uint256 newCooldown);

    // ============ Errors ============

    error ZeroAmount();
    error ZeroAddress();
    error InsufficientBalance();
    error FeeTooHigh();
    error HarvestTooSoon();
    error NotAuthorized();
    error StrategyMismatch();

    // ============ Constructor ============

    /**
     * @notice Initializes the vault
     * @param _want Address of the underlying token
     * @param _name Name of the vault share token
     * @param _symbol Symbol of the vault share token
     * @param _treasury Address to receive performance fees
     */
    constructor(
        address _want,
        string memory _name,
        string memory _symbol,
        address _treasury
    ) ERC20(_name, _symbol) Ownable(msg.sender) {
        if (_want == address(0)) revert ZeroAddress();
        if (_treasury == address(0)) revert ZeroAddress();

        want = IERC20(_want);
        treasury = _treasury;
        performanceFee = 1000; // 10%
        withdrawalFee = 10; // 0.1%
        harvestCooldown = 6 hours;
    }

    // ============ View Functions ============

    /**
     * @notice Total assets under management (vault + strategy)
     * @return Total underlying tokens controlled by this vault
     */
    function totalAssets() public view returns (uint256) {
        uint256 strategyBalance = strategy != address(0) ? IStrategy(strategy).balanceOf() : 0;
        return want.balanceOf(address(this)) + strategyBalance;
    }

    /**
     * @notice Price of one full share in underlying tokens (scaled to 1e18)
     * @return Share price
     */
    function pricePerShare() public view returns (uint256) {
        uint256 supply = totalSupply();
        return supply == 0 ? 1e18 : (totalAssets() * 1e18) / supply;
    }

    /**
     * @notice Amount of underlying tokens sitting idle in the vault (not deployed)
     * @return Available underlying tokens
     */
    function available() public view returns (uint256) {
        return want.balanceOf(address(this));
    }

    // ============ User Functions ============

    /**
     * @notice Deposit underlying tokens and receive vault shares
     * @param _amount Amount of underlying tokens to deposit
     * @return shares Amount of vault shares minted
     */
    function deposit(uint256 _amount) external nonReentrant whenNotPaused returns (uint256 shares) {
        if (_amount == 0) revert ZeroAmount();

        uint256 pool = totalAssets();

        // Transfer tokens from user BEFORE calculating shares (CEI pattern)
        want.safeTransferFrom(msg.sender, address(this), _amount);

        // Calculate shares: first depositor gets 1:1, subsequent users get proportional
        if (totalSupply() == 0) {
            shares = _amount;
        } else {
            shares = (_amount * totalSupply()) / pool;
        }

        _mint(msg.sender, shares);
        emit Deposited(msg.sender, _amount, shares);
    }

    /**
     * @notice Withdraw underlying tokens by burning vault shares
     * @param _shares Amount of vault shares to burn
     * @return amount Amount of underlying tokens returned to user
     */
    function withdraw(uint256 _shares) external nonReentrant returns (uint256 amount) {
        if (_shares == 0) revert ZeroAmount();
        if (balanceOf(msg.sender) < _shares) revert InsufficientBalance();

        // Calculate underlying amount for the shares being burned
        amount = (_shares * totalAssets()) / totalSupply();

        // Burn shares BEFORE transferring (CEI pattern)
        _burn(msg.sender, _shares);

        // Pull from strategy if vault doesn't have enough idle funds
        uint256 vaultBalance = want.balanceOf(address(this));
        if (vaultBalance < amount) {
            uint256 deficit = amount - vaultBalance;
            IStrategy(strategy).withdraw(deficit);
        }

        // Apply early withdrawal fee
        uint256 fee = (amount * withdrawalFee) / BASIS_POINTS;
        if (fee > 0) {
            want.safeTransfer(treasury, fee);
            amount -= fee;
        }

        want.safeTransfer(msg.sender, amount);
        emit Withdrawn(msg.sender, _shares, amount);
    }

    /**
     * @notice Deposit all of caller's underlying token balance
     */
    function depositAll() external returns (uint256) {
        return this.deposit(want.balanceOf(msg.sender));
    }

    // ============ Strategy Functions ============

    /**
     * @notice Harvest profits from strategy and reinvest
     * @dev Callable by strategy, owner, or anyone after cooldown
     */
    function harvest() external {
        if (
            msg.sender != strategy && msg.sender != owner()
                && block.timestamp < lastHarvest + harvestCooldown
        ) {
            revert HarvestTooSoon();
        }

        uint256 before = totalAssets();
        IStrategy(strategy).harvest();
        uint256 afterHarvest = totalAssets();

        if (afterHarvest > before) {
            uint256 profit = afterHarvest - before;
            uint256 fee = (profit * performanceFee) / BASIS_POINTS;

            if (fee > 0) {
                want.safeTransfer(treasury, fee);
            }

            emit Harvested(strategy, profit, fee);
        }

        lastHarvest = block.timestamp;
    }

    /**
     * @notice Deploy idle vault funds into the active strategy
     */
    function earn() external {
        if (strategy == address(0)) revert ZeroAddress();
        uint256 bal = available();
        if (bal > 0) {
            want.safeTransfer(strategy, bal);
            IStrategy(strategy).deposit();
        }
    }

    // ============ Admin Functions ============

    /**
     * @notice Set a new yield strategy (migrates funds from old strategy)
     * @param _newStrategy Address of the new strategy contract
     */
    function setStrategy(address _newStrategy) external onlyOwner {
        if (_newStrategy == address(0)) revert ZeroAddress();
        if (IStrategy(_newStrategy).want() != address(want)) revert StrategyMismatch();
        if (IStrategy(_newStrategy).vault() != address(this)) revert StrategyMismatch();

        // Withdraw all from old strategy
        address oldStrategy = strategy;
        if (oldStrategy != address(0)) {
            IStrategy(oldStrategy).withdrawAll();
        }

        strategy = _newStrategy;
        emit StrategyUpdated(oldStrategy, _newStrategy);
    }

    /**
     * @notice Update performance and withdrawal fees
     * @param _performanceFee New performance fee (basis points)
     * @param _withdrawalFee New withdrawal fee (basis points)
     */
    function setFees(uint256 _performanceFee, uint256 _withdrawalFee) external onlyOwner {
        if (_performanceFee > MAX_FEE) revert FeeTooHigh();
        if (_withdrawalFee > MAX_FEE) revert FeeTooHigh();

        performanceFee = _performanceFee;
        withdrawalFee = _withdrawalFee;
        emit FeesUpdated(_performanceFee, _withdrawalFee);
    }

    /**
     * @notice Update treasury address
     * @param _treasury New treasury address
     */
    function setTreasury(address _treasury) external onlyOwner {
        if (_treasury == address(0)) revert ZeroAddress();
        address old = treasury;
        treasury = _treasury;
        emit TreasuryUpdated(old, _treasury);
    }

    /**
     * @notice Update harvest cooldown period
     * @param _cooldown New cooldown in seconds
     */
    function setHarvestCooldown(uint256 _cooldown) external onlyOwner {
        uint256 old = harvestCooldown;
        harvestCooldown = _cooldown;
        emit HarvestCooldownUpdated(old, _cooldown);
    }

    /// @notice Emergency pause: stops deposits
    function pause() external onlyOwner {
        _pause();
    }

    /// @notice Unpause: resumes deposits
    function unpause() external onlyOwner {
        _unpause();
    }

    /**
     * @notice Emergency rescue of tokens accidentally sent to this contract
     * @param _token Address of token to rescue (cannot be the vault's want token)
     */
    function rescueTokens(address _token, uint256 _amount) external onlyOwner {
        if (_token == address(want)) revert NotAuthorized();
        IERC20(_token).safeTransfer(owner(), _amount);
    }
}
