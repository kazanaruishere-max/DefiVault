// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {DeFiVault} from "../src/DeFiVault.sol";
import {AaveV3Strategy} from "../src/strategies/AaveV3Strategy.sol";

/**
 * @title DeployScript
 * @notice Deploys DeFiVault and AaveV3Strategy to a target network
 * @dev Usage:
 *      forge script script/Deploy.s.sol:DeployScript \
 *        --rpc-url $SEPOLIA_RPC_URL \
 *        --broadcast \
 *        --verify
 */
contract DeployScript is Script {
    function run() external {
        // Load deployer private key from environment
        uint256 deployerKey = vm.envUint("DEPLOYER_PRIVATE_KEY");

        // Configuration (change per network)
        address want = vm.envAddress("WANT_TOKEN"); // e.g. USDC on Sepolia
        address aavePool = vm.envAddress("AAVE_POOL"); // Aave V3 Pool
        address aToken = vm.envAddress("A_TOKEN"); // aUSDC
        address treasury = vm.envAddress("TREASURY_ADDRESS");

        vm.startBroadcast(deployerKey);

        // 1. Deploy Vault
        DeFiVault vault = new DeFiVault(want, "DeFi Vault USDC", "dvUSDC", treasury);
        console2.log("DeFiVault deployed at:", address(vault));

        // 2. Deploy Strategy
        AaveV3Strategy strategy = new AaveV3Strategy(address(vault), want, aavePool, aToken);
        console2.log("AaveV3Strategy deployed at:", address(strategy));

        // 3. Wire strategy to vault
        vault.setStrategy(address(strategy));
        console2.log("Strategy set on vault");

        vm.stopBroadcast();

        // Summary
        console2.log("========== DEPLOYMENT COMPLETE ==========");
        console2.log("Vault:", address(vault));
        console2.log("Strategy:", address(strategy));
        console2.log("Want Token:", want);
        console2.log("Treasury:", treasury);
    }
}
