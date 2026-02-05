//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {FundMe} from "../src/Fundme.sol";
import {Script} from "forge-std/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is
    Script //is script is inheritance (สืบทอดมรดก) to use a special function from "Script"
{
    function run() external returns (FundMe) {
        //(FundMe) คือการ cast type ไม่ใช่ อะไรก็ได้

        //Before startbroadcast -> Not a "real" transaction
        HelperConfig helperConfig = new HelperConfig();
        address ethUsdPriceFeed = helperConfig.activeNetworkConFig();

        //After startbroadcast -> A "real" transaction
        vm.startBroadcast();
        //Mock
        FundMe fundMe = new FundMe(ethUsdPriceFeed);
        vm.stopBroadcast();
        return fundMe;
    }
}
