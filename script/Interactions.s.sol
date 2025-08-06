// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";
contract FundFundMe is Script {
    uint256 constant FUND_AMOUNT = 0.01 ether; // 0.01 ETH
    function fundFundMe(address recentlyDeployed) public {
        // Fund the FundMe contract
        FundMe(payable(recentlyDeployed)).fund{value: FUND_AMOUNT}(); // Fund with 0.0 ETH
        // Log the funding
        console.log("Funded FundMe with amount:", FUND_AMOUNT, "at address:", recentlyDeployed);
    }
    function run() external {
        // Deploy the FundMe contract
        // This assumes the contract is already deployed and we are funding it
        address recentlyDeployed = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        vm.startBroadcast()
        fundFundMe(recentlyDeployed);
        vm.stopBroadcast()
        console.log("Funded FundMe with amount:", FUND_AMOUNT, "at address:", recentlyDeployed);
    }
}

// do similar for withdraw

