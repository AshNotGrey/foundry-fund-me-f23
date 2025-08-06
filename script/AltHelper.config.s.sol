// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";
// This is an alt contract to the Helper.config.s.sol from the lessons
// Copilot helped me create this alternative version
// It is used to demonstrate how to set up a configuration for different networks
contract HelperConfig is Script {
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_ANSWER = 2000e8; // 2000 USD with 8 decimals
    struct NetworkConfig {
        address priceFeed;
    }

    /// @notice Stores the configuration for the currently active network based on chain ID
    NetworkConfig public activeNetworkConfig;

    // Stores configuration data for each supported network by chain ID
    mapping(uint256 => NetworkConfig) public networkConfigs;

    constructor() {
        // If already set, use existing config and skip redeployment
        if (networkConfigs[block.chainid].priceFeed != address(0)) {
            activeNetworkConfig = networkConfigs[block.chainid];
            return;
        }

        networkConfigs[1] = NetworkConfig({
            priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419 // Mainnet ETH/USD Price Feed
        });
        networkConfigs[11155111] = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306 // Sepolia ETH/USD Price Feed
        });

        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS,
            INITIAL_ANSWER
        );
        vm.stopBroadcast();
        networkConfigs[31337] = NetworkConfig({
            priceFeed: address(mockPriceFeed) // Use the address of the mock price feed for Anvil
        });

        if (block.chainid == 1) {
            activeNetworkConfig = networkConfigs[1];
        } else if (block.chainid == 11155111) {
            activeNetworkConfig = networkConfigs[11155111];
        } else if (block.chainid == 31337) {
            activeNetworkConfig = networkConfigs[31337];
        } else {
            revert("Unsupported network");
        }
    }
}
