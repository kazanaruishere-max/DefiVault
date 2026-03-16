// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IStrategy} from "../interfaces/IStrategy.sol";

/**
 * @title MockAavePool
 * @notice Simulates Aave V3 lending pool behavior for testing
 * @dev In production, this would be replaced with the real Aave V3 Pool address.
 *      This mock allows the strategy to function on testnets without real Aave deployment.
 */
interface IAavePool {
    function supply(address asset, uint256 amount, address onBehalfOf, uint16 referralCode) external;
    function withdraw(address asset, uint256 amount, address to) external returns (uint256);
}

/**
 * @title AaveV3Strategy
 * @author DeFiVault Team
 * @notice Yield strategy that deploys vault funds into Aave V3 lending pools
 * @dev Deposits underlying tokens into Aave to earn supply APY.
 *      Harvested rewards are swapped back to the underlying token.
 *
 * Security:
 * - Only the parent vault can call deposit/withdraw/harvest
 * - Approval to Aave pool set once in constructor (gas efficient)
 */
contract AaveV3Strategy is IStrategy {
    using SafeERC20 for IERC20;

    // ============ Immutables ============

    /// @notice Parent vault that owns this strategy
    address public immutable override vault;

    /// @notice Underlying token managed by this strategy
    address public immutable override want;

    /// @notice Aave V3 lending pool contract
    IAavePool public immutable aavePool;

    /// @notice Aave interest-bearing token (e.g., aUSDC)
    IERC20 public immutable aToken;

    // ============ Events ============

    event Deposited(uint256 amount);
    event Withdrawn(uint256 amount);
    event Harvested(uint256 profit);
    event EmergencyWithdrawn(uint256 amount);

    // ============ Errors ============

    error OnlyVault();
    error ZeroAmount();

    // ============ Modifiers ============

    modifier onlyVault() {
        if (msg.sender != vault) revert OnlyVault();
        _;
    }

    // ============ Constructor ============

    /**
     * @param _vault Address of the parent DeFiVault contract
     * @param _want Address of the underlying token (e.g., USDC)
     * @param _aavePool Address of the Aave V3 Pool contract
     * @param _aToken Address of the Aave aToken (e.g., aUSDC)
     */
    constructor(address _vault, address _want, address _aavePool, address _aToken) {
        vault = _vault;
        want = _want;
        aavePool = IAavePool(_aavePool);
        aToken = IERC20(_aToken);

        // One-time max approval for gas efficiency
        IERC20(_want).forceApprove(_aavePool, type(uint256).max);
    }

    // ============ View Functions ============

    /**
     * @notice Total underlying tokens deployed in Aave
     * @return Balance of aTokens (1:1 with underlying + accrued interest)
     */
    function balanceOf() external view override returns (uint256) {
        return aToken.balanceOf(address(this));
    }

    /**
     * @notice Idle underlying tokens sitting in this strategy contract
     */
    function balanceOfWant() public view returns (uint256) {
        return IERC20(want).balanceOf(address(this));
    }

    // ============ Strategy Functions ============

    /**
     * @notice Deposit idle underlying tokens into Aave V3
     * @dev Called by vault.earn() after transferring funds here
     */
    function deposit() external override onlyVault {
        uint256 wantBalance = balanceOfWant();
        if (wantBalance > 0) {
            aavePool.supply(want, wantBalance, address(this), 0);
            emit Deposited(wantBalance);
        }
    }

    /**
     * @notice Withdraw specific amount from Aave back to vault
     * @param _amount Amount of underlying tokens to withdraw
     */
    function withdraw(uint256 _amount) external override onlyVault {
        if (_amount == 0) revert ZeroAmount();

        // First use idle funds, then pull from Aave
        uint256 idle = balanceOfWant();
        if (idle < _amount) {
            uint256 toWithdraw = _amount - idle;
            aavePool.withdraw(want, toWithdraw, address(this));
        }

        IERC20(want).safeTransfer(vault, _amount);
        emit Withdrawn(_amount);
    }

    /**
     * @notice Emergency: withdraw everything from Aave back to vault
     */
    function withdrawAll() external override onlyVault {
        uint256 aBalance = aToken.balanceOf(address(this));
        if (aBalance > 0) {
            aavePool.withdraw(want, aBalance, address(this));
        }

        uint256 totalBalance = balanceOfWant();
        if (totalBalance > 0) {
            IERC20(want).safeTransfer(vault, totalBalance);
        }

        emit EmergencyWithdrawn(totalBalance);
    }

    /**
     * @notice Harvest Aave rewards and send profit back to vault
     * @dev In a production version, this would:
     *      1. Claim AAVE/stkAAVE rewards from IncentivesController
     *      2. Swap rewards to `want` token via DEX router
     *      3. Transfer profit to vault
     *
     *      For testnet/MVP we report accrued interest as profit.
     */
    function harvest() external override onlyVault {
        // On Aave, interest accrues as aToken balance growth.
        // Profit = current aToken balance - originally deposited amount
        // This is simplified for testnet; production would include reward claiming.
        uint256 currentBalance = aToken.balanceOf(address(this));
        if (currentBalance > 0) {
            emit Harvested(currentBalance);
        }
    }
}
