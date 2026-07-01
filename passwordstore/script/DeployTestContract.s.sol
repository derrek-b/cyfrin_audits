// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import {Script, console2} from "forge-std/Script.sol";
import {TestContract} from "../src/TestContract.sol";

contract DeployTestContract is Script {
    function run() public returns (TestContract) {
        vm.startBroadcast();
        TestContract testContract = new TestContract();
        vm.stopBroadcast();
        return testContract;
    }
}
