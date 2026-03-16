// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console2} from "forge-std/Test.sol";
import {DeFiVault} from "../src/DeFiVault.sol";
import {AaveV3Strategy} from "../src/strategies/AaveV3Strategy.sol";
import {MockERC20, MockAavePool} from "./mocks/Mocks.sol";

/**
 * @title DeFiVaultTest
 * @notice Comprehensive unit & fuzz tests for the DeFiVault contract
 */
contract DeFiVaultTest is Test {
    DeFiVault public vault;
    AaveV3Strategy public strategy;
    MockERC20 public usdc;
    MockERC20 public aUsdc;
    MockAavePool public aavePool;

    address public owner = address(this);
    address public treasury = makeAddr("treasury");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    uint256 public constant INITIAL_BALANCE = 100_000e6; // 100k USDC

    event Deposited(address indexed user, uint256 amount, uint256 shares);
    event Withdrawn(address indexed user, uint256 shares, uint256 amount);
    event Harvested(address indexed strategy, uint256 profit, uint256 fee);

    function setUp() public {
        // Deploy mock tokens
        usdc = new MockERC20("USD Coin", "USDC", 6);
        aUsdc = new MockERC20("Aave USDC", "aUSDC", 6);

        // Deploy mock Aave pool
        aavePool = new MockAavePool(address(usdc), address(aUsdc));

        // Fund Aave pool with USDC for withdrawals
        usdc.mint(address(aavePool), 1_000_000e6);

        // Deploy vault
        vault = new DeFiVault(address(usdc), "DeFi Vault USDC", "dvUSDC", treasury);

        // Deploy strategy
        strategy = new AaveV3Strategy(address(vault), address(usdc), address(aavePool), address(aUsdc));

        // Set strategy on vault
        vault.setStrategy(address(strategy));

        // Mint USDC to test users
        usdc.mint(alice, INITIAL_BALANCE);
        usdc.mint(bob, INITIAL_BALANCE);

        // Approve vault to spend user USDC
        vm.prank(alice);
        usdc.approve(address(vault), type(uint256).max);

        vm.prank(bob);
        usdc.approve(address(vault), type(uint256).max);
    }

    // ============ Constructor Tests ============

    function test_constructor_setsCorrectState() public view {
        assertEq(address(vault.want()), address(usdc));
        assertEq(vault.treasury(), treasury);
        assertEq(vault.performanceFee(), 1000);
        assertEq(vault.withdrawalFee(), 10);
        assertEq(vault.harvestCooldown(), 6 hours);
        assertEq(vault.name(), "DeFi Vault USDC");
        assertEq(vault.symbol(), "dvUSDC");
    }

    function test_constructor_revertsOnZeroWant() public {
        vm.expectRevert(DeFiVault.ZeroAddress.selector);
        new DeFiVault(address(0), "Test", "TST", treasury);
    }

    function test_constructor_revertsOnZeroTreasury() public {
        vm.expectRevert(DeFiVault.ZeroAddress.selector);
        new DeFiVault(address(usdc), "Test", "TST", address(0));
    }

    // ============ Deposit Tests ============

    function test_deposit_firstDepositorGets1to1() public {
        vm.prank(alice);
        vault.deposit(1000e6);

        assertEq(vault.balanceOf(alice), 1000e6);
        assertEq(vault.totalAssets(), 1000e6);
        assertEq(vault.pricePerShare(), 1e18);
    }

    function test_deposit_secondDepositorGetsProportional() public {
        vm.prank(alice);
        vault.deposit(1000e6);

        vm.prank(bob);
        vault.deposit(2000e6);

        assertEq(vault.balanceOf(bob), 2000e6);
        assertEq(vault.totalAssets(), 3000e6);
    }

    function test_deposit_revertsOnZeroAmount() public {
        vm.prank(alice);
        vm.expectRevert(DeFiVault.ZeroAmount.selector);
        vault.deposit(0);
    }

    function test_deposit_revertsWhenPaused() public {
        vault.pause();
        vm.prank(alice);
        vm.expectRevert();
        vault.deposit(1000e6);
    }

    function test_deposit_emitsEvent() public {
        vm.prank(alice);
        vm.expectEmit(true, false, false, true);
        emit Deposited(alice, 1000e6, 1000e6);
        vault.deposit(1000e6);
    }

    // ============ Withdraw Tests ============

    function test_withdraw_returnsUnderlyingMinusFee() public {
        vm.prank(alice);
        vault.deposit(10_000e6);

        uint256 aliceBalBefore = usdc.balanceOf(alice);

        vm.prank(alice);
        vault.withdraw(10_000e6);

        uint256 aliceBalAfter = usdc.balanceOf(alice);
        uint256 received = aliceBalAfter - aliceBalBefore;

        // 0.1% fee = 10 bps on 10,000 USDC = 10 USDC fee
        assertEq(received, 9_990e6);
        assertEq(vault.balanceOf(alice), 0);
    }

    function test_withdraw_revertsOnZeroShares() public {
        vm.prank(alice);
        vm.expectRevert(DeFiVault.ZeroAmount.selector);
        vault.withdraw(0);
    }

    function test_withdraw_revertsOnInsufficientBalance() public {
        vm.prank(alice);
        vm.expectRevert(DeFiVault.InsufficientBalance.selector);
        vault.withdraw(1000e6);
    }

    function test_withdraw_pullsFromStrategyIfNeeded() public {
        vm.prank(alice);
        vault.deposit(10_000e6);

        // Deploy funds to strategy
        vault.earn();

        // Vault should have 0 idle, strategy has the funds
        assertEq(vault.available(), 0);

        vm.prank(alice);
        vault.withdraw(5_000e6);

        // Alice should have received her funds (minus fee)
        assertTrue(usdc.balanceOf(alice) > INITIAL_BALANCE - 10_000e6);
    }

    // ============ Earn Tests ============

    function test_earn_deploysIdleFundsToStrategy() public {
        vm.prank(alice);
        vault.deposit(5_000e6);

        uint256 idleBefore = vault.available();
        assertEq(idleBefore, 5_000e6);

        vault.earn();

        assertEq(vault.available(), 0);
        assertEq(strategy.balanceOf(), 5_000e6);
    }

    // ============ Strategy Management Tests ============

    function test_setStrategy_revertsOnZeroAddress() public {
        vm.expectRevert(DeFiVault.ZeroAddress.selector);
        vault.setStrategy(address(0));
    }

    function test_setStrategy_onlyOwner() public {
        AaveV3Strategy newStrat =
            new AaveV3Strategy(address(vault), address(usdc), address(aavePool), address(aUsdc));

        vm.prank(alice);
        vm.expectRevert();
        vault.setStrategy(address(newStrat));
    }

    // ============ Fee Management Tests ============

    function test_setFees_updatesValues() public {
        vault.setFees(500, 20);
        assertEq(vault.performanceFee(), 500);
        assertEq(vault.withdrawalFee(), 20);
    }

    function test_setFees_revertsAboveMax() public {
        vm.expectRevert(DeFiVault.FeeTooHigh.selector);
        vault.setFees(2001, 0);
    }

    function test_setFees_onlyOwner() public {
        vm.prank(alice);
        vm.expectRevert();
        vault.setFees(500, 20);
    }

    // ============ Treasury Tests ============

    function test_setTreasury_updatesAddress() public {
        address newTreasury = makeAddr("newTreasury");
        vault.setTreasury(newTreasury);
        assertEq(vault.treasury(), newTreasury);
    }

    function test_setTreasury_revertsOnZero() public {
        vm.expectRevert(DeFiVault.ZeroAddress.selector);
        vault.setTreasury(address(0));
    }

    // ============ Pause Tests ============

    function test_pause_blocksDeposits() public {
        vault.pause();
        vm.prank(alice);
        vm.expectRevert();
        vault.deposit(1000e6);
    }

    function test_unpause_allowsDeposits() public {
        vault.pause();
        vault.unpause();
        vm.prank(alice);
        vault.deposit(1000e6);
        assertEq(vault.balanceOf(alice), 1000e6);
    }

    // ============ Rescue Tests ============

    function test_rescueTokens_canRescueNonWantTokens() public {
        MockERC20 random = new MockERC20("Random", "RND", 18);
        random.mint(address(vault), 100e18);

        vault.rescueTokens(address(random), 100e18);
        assertEq(random.balanceOf(owner), 100e18);
    }

    function test_rescueTokens_cannotRescueWant() public {
        vm.expectRevert(DeFiVault.NotAuthorized.selector);
        vault.rescueTokens(address(usdc), 100e6);
    }

    // ============ View Function Tests ============

    function test_pricePerShare_startsAt1e18() public view {
        assertEq(vault.pricePerShare(), 1e18);
    }

    function test_totalAssets_includesVaultAndStrategy() public {
        vm.prank(alice);
        vault.deposit(10_000e6);
        vault.earn();

        // Total assets should reflect strategy balance
        assertEq(vault.totalAssets(), 10_000e6);
        assertEq(vault.available(), 0);
    }

    // ============ Fuzz Tests ============

    function testFuzz_deposit_anyValidAmount(uint256 amount) public {
        amount = bound(amount, 1, INITIAL_BALANCE);

        vm.prank(alice);
        vault.deposit(amount);

        assertEq(vault.balanceOf(alice), amount);
        assertEq(vault.totalAssets(), amount);
    }

    function testFuzz_depositWithdraw_preservesInvariant(uint256 depositAmount) public {
        depositAmount = bound(depositAmount, 1e6, INITIAL_BALANCE);

        vm.prank(alice);
        vault.deposit(depositAmount);

        uint256 shares = vault.balanceOf(alice);

        vm.prank(alice);
        vault.withdraw(shares);

        // After full withdraw, vault should have ~0 shares and ~0 assets
        assertEq(vault.totalSupply(), 0);
        // Alice got back deposit minus withdrawal fee
        uint256 fee = (depositAmount * vault.withdrawalFee()) / vault.BASIS_POINTS();
        assertEq(usdc.balanceOf(alice), INITIAL_BALANCE - fee);
    }
}
