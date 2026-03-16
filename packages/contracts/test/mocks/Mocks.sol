// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title MockERC20
 * @notice Simple ERC20 token for testing purposes
 */
contract MockERC20 is ERC20 {
    uint8 private _decimals;

    constructor(string memory name_, string memory symbol_, uint8 decimals_) ERC20(name_, symbol_) {
        _decimals = decimals_;
    }

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external {
        _burn(from, amount);
    }

    function decimals() public view override returns (uint8) {
        return _decimals;
    }
}

/**
 * @title MockAavePool
 * @notice Simulates Aave V3 Pool for testing strategies
 * @dev Accepts supply/withdraw calls without real lending logic.
 *      Issues mock aTokens 1:1 for supplied assets.
 */
contract MockAavePool {
    MockERC20 public aToken;
    IERC20 public underlying;

    constructor(address _underlying, address _aToken) {
        underlying = IERC20(_underlying);
        aToken = MockERC20(_aToken);
    }

    function supply(address asset, uint256 amount, address onBehalfOf, uint16 /* referralCode */ ) external {
        IERC20(asset).transferFrom(msg.sender, address(this), amount);
        aToken.mint(onBehalfOf, amount);
    }

    function withdraw(address asset, uint256 amount, address to) external returns (uint256) {
        aToken.burn(msg.sender, amount);
        IERC20(asset).transfer(to, amount);
        return amount;
    }

    /// @notice Simulate interest accrual by minting extra aTokens
    function simulateYield(address holder, uint256 yieldAmount) external {
        aToken.mint(holder, yieldAmount);
    }
}

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
