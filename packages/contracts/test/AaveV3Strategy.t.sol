// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {DeFiVault} from "../src/DeFiVault.sol";
import {AaveV3Strategy} from "../src/strategies/AaveV3Strategy.sol";
import {MockERC20, MockAavePool} from "./mocks/Mocks.sol";

/**
 * @title AaveV3StrategyTest
 * @notice Unit tests for the Aave V3 yield strategy
 */
contract AaveV3StrategyTest is Test {
    DeFiVault public vault;
    AaveV3Strategy public strategy;
    MockERC20 public usdc;
    MockERC20 public aUsdc;
    MockAavePool public aavePool;

    address public treasury = makeAddr("treasury");
    address public alice = makeAddr("alice");

    function setUp() public {
        usdc = new MockERC20("USD Coin", "USDC", 6);
        aUsdc = new MockERC20("Aave USDC", "aUSDC", 6);
        aavePool = new MockAavePool(address(usdc), address(aUsdc));

        // Fund Aave pool
        usdc.mint(address(aavePool), 1_000_000e6);

        vault = new DeFiVault(address(usdc), "DeFi Vault USDC", "dvUSDC", treasury);
        strategy = new AaveV3Strategy(address(vault), address(usdc), address(aavePool), address(aUsdc));
        vault.setStrategy(address(strategy));

        usdc.mint(alice, 100_000e6);
        vm.prank(alice);
        usdc.approve(address(vault), type(uint256).max);
    }

    // ============ Constructor Tests ============

    function test_constructor_setsImmutables() public view {
        assertEq(strategy.vault(), address(vault));
        assertEq(strategy.want(), address(usdc));
    }

    // ============ Deposit Tests ============

    function test_deposit_sendsToAave() public {
        vm.prank(alice);
        vault.deposit(5_000e6);
        vault.earn();

        // Strategy should hold aTokens
        assertEq(strategy.balanceOf(), 5_000e6);
        assertEq(strategy.balanceOfWant(), 0);
    }

    function test_deposit_onlyVault() public {
        vm.prank(alice);
        vm.expectRevert(AaveV3Strategy.OnlyVault.selector);
        strategy.deposit();
    }

    // ============ Withdraw Tests ============

    function test_withdraw_returnsToVault() public {
        vm.prank(alice);
        vault.deposit(5_000e6);
        vault.earn();

        // Withdraw 2000 through vault
        vm.prank(alice);
        vault.withdraw(2_000e6);

        // Strategy should have less aTokens
        assertTrue(strategy.balanceOf() < 5_000e6);
    }

    function test_withdraw_onlyVault() public {
        vm.prank(alice);
        vm.expectRevert(AaveV3Strategy.OnlyVault.selector);
        strategy.withdraw(1000e6);
    }

    function test_withdraw_revertsOnZero() public {
        vm.prank(address(vault));
        vm.expectRevert(AaveV3Strategy.ZeroAmount.selector);
        strategy.withdraw(0);
    }

    // ============ WithdrawAll Tests ============

    function test_withdrawAll_movesEverythingToVault() public {
        vm.prank(alice);
        vault.deposit(5_000e6);
        vault.earn();

        uint256 vaultBalBefore = usdc.balanceOf(address(vault));

        vm.prank(address(vault));
        strategy.withdrawAll();

        assertEq(strategy.balanceOf(), 0);
        assertTrue(usdc.balanceOf(address(vault)) > vaultBalBefore);
    }

    function test_withdrawAll_onlyVault() public {
        vm.prank(alice);
        vm.expectRevert(AaveV3Strategy.OnlyVault.selector);
        strategy.withdrawAll();
    }

    // ============ Harvest Tests ============

    function test_harvest_onlyVault() public {
        vm.prank(alice);
        vm.expectRevert(AaveV3Strategy.OnlyVault.selector);
        strategy.harvest();
    }

    // ============ View Tests ============

    function test_balanceOf_reflectsATokens() public {
        vm.prank(alice);
        vault.deposit(5_000e6);
        vault.earn();

        assertEq(strategy.balanceOf(), 5_000e6);
    }
}
