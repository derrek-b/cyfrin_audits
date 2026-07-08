// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";

contract Reverter {
}

contract TestSmartContractRevert is Test {
    Reverter reverter1 = new Reverter();
    Reverter reverter2 = new Reverter();
    Reverter reverter3 = new Reverter();
    Reverter reverter4 = new Reverter();

    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_smart_contract_revert() public {
        address[] memory players = new address[](4);
        players[0] = address(reverter1);
        players[1] = address(reverter2);
        players[2] = address(reverter3);
        players[3] = address(reverter4);
        puppyRaffle.enterRaffle{value: entranceFee * 4}(players);

        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);
        vm.expectRevert("PuppyRaffle: Failed to send prize pool to winner");
        puppyRaffle.selectWinner();
    }
}
