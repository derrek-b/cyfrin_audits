// SPDX-License-Identifier: MIT
pragma solidity 0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {TestContract} from "../src/TestContract.sol";
import {DeployTestContract} from "../script/DeployTestContract.s.sol";

contract TestContractTest is Test {
    TestContract public testContract;
    DeployTestContract public deployer;
    address public owner;

    function setUp() public {
        deployer = new DeployTestContract();
        testContract = deployer.run();
        owner = msg.sender;
    }

    function test_gas_costs_private_vs_immutable() public {
        vm.startPrank(owner);
        address _owner = testContract.getOwner();
        address _alsoOwner = testContract.getAlsoOwner();
        assertEq(_owner, _alsoOwner);
    }
}
