// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SocialRecoveryWallet} from "../src/SocialRecoveryWallet_v25.sol";

contract SRWTest is Test {
    function test_recov_can_cancel_revert() public {
        address nonGuardian = address(1);
        address newOwner = address(2);
        address guardian = address(3);
        bytes32[] memory guardians = new bytes32[](1);
        guardians[0] = keccak256(abi.encodePacked(guardian));

        // deploy contract
        vm.assumeNoRevert();
            SocialRecoveryWallet w = new SocialRecoveryWallet(guardians, 1);

        // read recovery round
        uint rrBefore = uint(vm.load(address(w), bytes32(uint256(7))));

        // initiate recovery as a non guardian
        vm.prank(nonGuardian);
            w.initiateRecovery(newOwner);

        // read recovery round
        uint rrAfter = uint(vm.load(address(w), bytes32(uint256(7))));

        assertNotEq(rrBefore, rrAfter);
    }
}