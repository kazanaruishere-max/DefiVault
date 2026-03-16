// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IStrategy
 * @notice Interface that all DeFiVault yield strategies must implement
 * @dev Each strategy represents a specific yield source (e.g., Aave, Compound, Curve)
 */
interface IStrategy {
    /// @notice Deposit idle funds into the yield source
    function deposit() external;

    /// @notice Withdraw a specific amount from the yield source back to the vault
    /// @param _amount The amount of underlying tokens to withdraw
    function withdraw(uint256 _amount) external;

    /// @notice Emergency withdraw all funds from the yield source
    function withdrawAll() external;

    /// @notice Harvest rewards, swap to underlying, and send profit back to vault
    function harvest() external;

    /// @notice Returns the total balance of underlying tokens held in the strategy
    /// @return The balance of underlying tokens deployed in the yield source
    function balanceOf() external view returns (uint256);

    /// @notice Returns the address of the underlying token (e.g., USDC)
    function want() external view returns (address);

    /// @notice Returns the address of the parent vault
    function vault() external view returns (address);
}
