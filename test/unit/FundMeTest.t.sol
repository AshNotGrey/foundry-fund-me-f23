// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Test, console} from "forge-std/Test.sol";
import {FundMe, FundMe__NotOwner} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
contract FundMeTest is Test {
    FundMe public fundMe;
    uint256 public constant GAS_PRICE = 1 gwei; // Set a constant gas price for testing
    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
    }
    function testMinimumUsd() public view {
        // This test checks if the minimum USD requirement is set correctly
        uint256 minimumUsd = fundMe.MINIMUM_USD();
        // We expect the minimum USD to be 5 ETH, which is 5 * 10^18 wei
        assertEq(minimumUsd, 5 * 10 ** 18, "Minimum USD should be 5 ETH");
    }
    function testOwner() public view {
        // This test checks if the owner is set correctly
        address owner = fundMe.getOwner();
        /* We expect the owner to be the address that deployed the contract
        Explain why we use msg.sender here as against address(this)
        In this context, msg.sender refers to the address that deployed the contract
        while address(this) refers to the address of the current contract instance.
        Since the contract is deployed by the test, msg.sender will be the address of the test contract, which is the expected owner.
        assertEq(owner, address(this), "Owner should be the deployer of the contract");
        The owner should be the address that deployed the contract, which is msg.sender
        */
        assertEq(
            owner,
            msg.sender,
            "Owner should be the deployer of the contract"
        );
        console.log("Owner address:", owner);
        // assertEq(
        //     owner,
        //     address(this),
        //     "Owner should be the tester of the contract"
        // );
        // console.log("Owner address:", owner);
    }
    function testPriceFeedVersion() public view {
        // This test checks if the price feed version is correct
        uint256 version = fundMe.getVersion();
        // We expect the version to be greater than 0
        assertEq(version, 4, "Price feed version should be 4");
        console.log("Price feed version:", version);
    }
    function testFundFails() public {
        // This test checks if funding fails when the amount is less than the minimum USD
        vm.expectRevert("You need to spend more ETH!");
        fundMe.fund(); // This should revert because no ETH is sent
    }
    function testFundUpdatesDataStrcture() public {
        // This test checks if funding updates the data structure correctly
        uint256 fundAmount = 10 * 10 ** 18; // 10 ETH in wei
        vm.deal(address(this), fundAmount); // Give the test contract some ETH
        fundMe.fund{value: fundAmount}(); // Fund the contract

        // Check if the amount funded by the sender is updated correctly
        uint256 amountFunded = fundMe.getAddressToAmountFunded(address(this));
        assertEq(amountFunded, fundAmount, "Amount funded should be updated");

        // Check if the funder is added to the list of funders
        uint256 fundersCount = fundMe.getFundersCount();
        assertEq(fundersCount, 1, "There should be one funder");
        address funder = fundMe.getFunder(0);
        assertEq(funder, address(this), "Funder should be the test contract");
    }
    modifier funded() {
        uint256 fundAmount = 10 * 10 ** 18;
        address nonOwner = address(1);
        vm.deal(nonOwner, fundAmount);
        vm.prank(nonOwner);
        fundMe.fund{value: fundAmount}();
        _;
    }

    function testOnlyOwnerCanWithdrawAfterFunded() public funded {
        // Try to withdraw as non-owner
        address nonOwner = address(1);
        uint256 gasStart = gasleft(); // Start measuring gas
        vm.txGasPrice(GAS_PRICE); // Set a constant gas price for testing
        // Use vm.prank to simulate a transaction from a non-owner address
        vm.prank(nonOwner);
        vm.expectRevert(FundMe__NotOwner.selector);
        fundMe.withdraw();
        uint256 gasUsed = (gasStart - gasleft()) * tx.gasprice;
        console.log("Gas used for non-owner withdraw attempt:", gasUsed);
    }
}
