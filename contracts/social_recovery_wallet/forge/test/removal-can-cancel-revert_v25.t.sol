// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SocialRecoveryWallet} from "../src/SocialRecoveryWallet_v25.sol";

contract SRWTest is Test {
    function test_removal_can_cancel_revert() public {
        bytes32 guardian = bytes32(uint256(1));
        bytes32 newGuardian = bytes32(uint256(2));
        bytes32[] memory guardians = new bytes32[](1);
        guardians[0] = guardian;

        // deploy contract
        vm.assumeNoRevert();
            SocialRecoveryWallet w = new SocialRecoveryWallet(guardians, 1);

        
        w.initiateGuardianRemoval(guardian);
        w.cancelGuardianRemoval(guardian);
        w.executeGuardianRemoval(guardian, newGuardian);
    }
}