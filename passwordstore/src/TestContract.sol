//SPDX-LICENSE-IDENTIFIER: MIT

pragma solidity ^0.8.0;

contract TestContract {
    address private owner;
    address private immutable alsoOwner;

    constructor() {
        owner = msg.sender;
        alsoOwner = msg.sender;
    }

    function getOwner() external view returns (address) {
        return owner;
    }

    function getAlsoOwner() external view returns (address) {
        return alsoOwner;
    }
}
