// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";
import {PuppyRaffle} from "../src/PuppyRaffle.sol";
import {ReentrantAttacker} from "../src/ReentrantAttacker.sol";

contract TestZeroAddressIssue is Test {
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

    function test_zero_address_winner_fails() public {
        // Setup raffle with 4 players
        address[] memory players = new address[](5);
        players[0] = address(1);
        players[1] = address(2);
        players[2] = address(3);
        players[3] = address(4);
        players[4] = address(5);
        puppyRaffle.enterRaffle{ value: entranceFee * 5 }(players);

        // Refund first player
        vm.prank(players[0]);
        puppyRaffle.refund(0);
        assertEq(puppyRaffle.players(0), address(0));

        // Forward time past raffle duration
        vm.warp(block.timestamp + duration + 1);
        vm.roll(block.number + 1);

        // Manipulate winner to be the refunded player
        uint256 winnerIndex = 1;
        uint256 addressNum;
        for(uint256 i = 0; winnerIndex != 0; i++) {
            winnerIndex = uint256(keccak256(abi.encodePacked(address(i), block.timestamp, block.difficulty))) % players.length;
            addressNum = i;
        }

        console2.log('winning index: ', winnerIndex);
        vm.prank(address(addressNum));
        vm.expectRevert("ERC721: mint to the zero address");
        puppyRaffle.selectWinner();
    }
}
