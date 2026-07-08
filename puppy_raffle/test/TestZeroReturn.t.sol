// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";

contract TestZeroReturn is Test {
    PuppyRaffle puppyRaffle;
    uint256 entranceFee = 1e18;
    address player1 = address(1);
    address feeAddress = address(99);
    uint256 duration = 1 days;

    function setUp() public {
        puppyRaffle = new PuppyRaffle(
            entranceFee,
            feeAddress,
            duration
        );
    }

    function test_zero_return() public {
        // Call for index with inactive player
        uint256 inactiveIndex = puppyRaffle.getActivePlayerIndex(player1);

        // Enter player in raffle as first player and call for index again
        address[] memory players = new address[](1);
        players[0] = player1;
        puppyRaffle.enterRaffle{value: entranceFee}(players);
        uint256 activeIndex = puppyRaffle.getActivePlayerIndex(player1);

        // Verify both indexes are 0
        assertEq(inactiveIndex, activeIndex);
    }
}
