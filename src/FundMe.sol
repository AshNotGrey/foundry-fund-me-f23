// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";

error FundMe__NotOwner();

/**
 * @title FundMe
 * @notice This contract allows users to fund ETH and only the owner can withdraw. Uses Chainlink price feeds for USD conversion.
 * @dev Implements gas optimizations and access control.
 */
contract FundMe {
    using PriceConverter for uint256;

    // Mapping from funder address to amount funded
    mapping(address => uint256) private s_addressToAmountFunded;
    // Array of funder addresses
    address[] private s_funders;

    // Owner of the contract (immutable)
    address private immutable i_owner;
    // Minimum USD required to fund (constant)
    uint256 public constant MINIMUM_USD = 5 * 10 ** 18;
    // Chainlink price feed interface
    AggregatorV3Interface private s_priceFeed;

    /**
     * @notice Sets the price feed and owner on deployment
     * @param priceFeed The address of the Chainlink price feed
     */
    constructor(address priceFeed) {
        i_owner = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }

    /**
     * @notice Allows users to fund the contract if they meet the minimum USD requirement
     * @dev Adds funder only if it's their first time funding (gas optimization)
     */
    function fund() public payable {
        require(
            msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD,
            "You need to spend more ETH!"
        );
        // Only add funder if it's their first time funding
        if (s_addressToAmountFunded[msg.sender] == 0) {
            s_funders.push(msg.sender);
        }
        s_addressToAmountFunded[msg.sender] += msg.value;
    }

    /**
     * @notice Returns the version of the price feed
     * @return The version number
     */
    function getVersion() external view returns (uint256) {
        return s_priceFeed.version();
    }

    /**
     * @notice Modifier to restrict access to only the owner
     */
    modifier onlyOwner() {
        if (msg.sender != i_owner) revert FundMe__NotOwner();
        _;
    }

    /**
     * @notice Allows only the owner to withdraw all funds
     * @dev Uses memory for funders array and deletes storage array for gas optimization
     */
    function withdraw() external onlyOwner {
        // Copy funders to memory for cheaper reads
        address[] memory funders = s_funders;
        uint256 fundersLength = funders.length;
        for (
            uint256 funderIndex = 0;
            funderIndex < fundersLength;
            funderIndex++
        ) {
            address funder = funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;
        }
        // Reset funders array in storage
        delete s_funders;

        // Transfer contract balance to owner
        (bool callSuccess, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        require(callSuccess, "Call failed");
    }

    /**
     * @notice Fallback function to handle direct ETH transfers
     */
    fallback() external payable {
        fund();
    }

    /**
     * @notice Receive function to handle direct ETH transfers
     */
    receive() external payable {
        fund();
    }

    /**
     * @notice Returns the funder address at a specific index
     * @param index The index in the funders array
     * @return The address of the funder
     */
    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    /**
     * @notice Returns the amount funded by a specific address
     * @param funder The address of the funder
     * @return The amount funded by the address
     */
    function getAddressToAmountFunded(
        address funder
    ) external view returns (uint256) {
        return s_addressToAmountFunded[funder];
    }

    /**
     * @notice Returns the owner of the contract
     * @return The owner's address
     */
    function getOwner() external view returns (address) {
        return i_owner;
    }

    /**
     * @notice Returns the number of funders
     * @return The length of the funders array
     */
    function getFundersCount() external view returns (uint256) {
        return s_funders.length;
    }
}

// --- Gas Optimizations ---
// 1. Only add a funder to s_funders if it's their first time funding (prevents duplicates).
// 2. In withdraw(), copy s_funders to memory before looping (cheaper reads).
// 3. Use delete s_funders instead of assigning a new array (cheaper gas).
