// SPDX-License-Identifier: MIT

pragma solidity ^0.7.6;
pragma experimental ABIEncoderV2;

import {Test, console2} from "forge-std/Test.sol";

contract GasTester {
    uint256 public s_raffleDuration = 1 days;
    uint256 public immutable i_raffleDuration = 1 days;

    function publicFunction() public {}
    function externalFunction() external {}
}

contract TestGasCosts is Test {
    GasTester gasTester = new GasTester();

    function test_gas_costs() public {
        // Get gas costs of storage variable
        uint256 gasBefore = gasleft();
        uint256 newStorageDuration = gasTester.s_raffleDuration();
        uint256 gasAfter = gasleft();
        uint256 gasUsedStorage = gasBefore - gasAfter;
        console2.log('Gas used for storage', gasUsedStorage);

        // Get gas costs of immutable variable
        gasBefore = gasleft();
        uint256 newImmutableDuration = gasTester.i_raffleDuration();
        gasAfter = gasleft();
        uint256 gasUsedImmutable = gasBefore - gasAfter;
        console2.log('Gas used for immutable', gasUsedImmutable);

        // Test gas cost of cached variable
        gasBefore = gasleft();
        uint256 durationFromCache = newStorageDuration;
        gasAfter = gasleft();
        uint256 gasUsedCache = gasBefore - gasAfter;
        console2.log('Gas used for cache', gasUsedCache);

        assertGt(gasUsedStorage, gasUsedImmutable);
        assertGt(gasUsedStorage, gasUsedCache);
        assertGt(gasUsedImmutable, gasUsedCache);
    }

    function test_function_gas_costs() public {
        uint256 gasBefore = gasleft();
        gasTester.publicFunction();
        uint256 gasAfter = gasleft();
        uint256 gasUsedPublic = gasBefore - gasAfter;
        console2.log('Gas used for public function call', gasUsedPublic);

        // Get gas costs of immutable variable
        gasBefore = gasleft();
        gasTester.externalFunction();
        gasAfter = gasleft();
        uint256 gasUsedExternal = gasBefore - gasAfter;
        console2.log('Gas used for external function', gasUsedExternal);

        assertLt(gasUsedExternal, gasUsedPublic);
    }
}
