// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {FundMe} from "../src/FundMe.sol";
import {Script} from "forge-std/Script.sol";
import {HelperConfig as AltHelperConfig} from "./AltHelper.config.s.sol";
// import {HelperConfig} from "./Helper.config.s.sol";
contract DeployFundMe is Script {
    // This contract is used to deploy the FundMe contract
    // It can be used to deploy the contract with different parameters if needed
    // This function is used to run the script
    function run() external returns (FundMe) {
        // Set up the helper configuration
        AltHelperConfig helperConfig = new AltHelperConfig();
        // HelperConfig helperConfig = new HelperConfig();
        address priceFeedAddress = helperConfig.activeNetworkConfig();
        // Start the script
        vm.startBroadcast();
        // Deploy the FundMe contract
        FundMe fundMe = new FundMe(priceFeedAddress);
        // Stop the script
        vm.stopBroadcast();
        // Return the deployed contract
        return fundMe;
    }
}
