// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

// Why is this a library and not a contract?
// Ans: Libraries are meant to be stateless and are used to add functionality to existing data
// Why not an interface?
// Ans: Interfaces are used to define a contract's external functions without implementation
library PriceConverter {
    // We could make this public, but then we'd have to deploy it
    function getPrice(
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        //Sepolia ETH/USD Address
        //https://docs.chain.link/data-feeds/price-feeds/addresses?network=sepolia
        //address  0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419
        //ABI
        //ข้างล่างคือ tuple Destructuring(การเเยกขส่วนข้อมูล)
        (, int256 price, , , ) = priceFeed.latestRoundData(); //Destructure into existing variables
        //Price of ETH in terms of USD
        //2000.00000000
        // forge-lint: disable-next-line(unsafe-typecast)
        return uint256(price * 1e10); //Convert to uint256 (ensure price isn't negative)
    }

    //1E10
    function getConversionRate(
        uint256 _ethAmount,
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        //msg.value.getConversionRate()
        uint256 ethPrice = getPrice(priceFeed);
        uint256 ethAmountInUsd = (ethPrice * _ethAmount) / 1e18;
        return ethAmountInUsd; // Dont forget this
    }
}
