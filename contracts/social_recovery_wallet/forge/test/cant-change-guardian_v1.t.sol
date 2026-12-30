// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SocialRecoveryWallet} from "../src/SocialRecoveryWallet_v1.sol";

contract SRWTest is Test {

    SocialRecoveryWallet w;
    address guardian = address(1);
    address nonGuardian = address(2);
    address owner = address(3);
    address other = address(4);

    function setUp() public {
        bytes32[] memory guardians = new bytes32[](1);
        guardians[0] = keccak256(abi.encodePacked(guardian));

        vm.startPrank(owner);
            vm.assumeNoRevert();
            w = new SocialRecoveryWallet(guardians, 1);
        vm.stopPrank();
    }

    function isGuardian(address a) public returns (bool) {
        bool succ;
        vm.startPrank(a);
            try w.initiateRecovery(other) {
                succ = true;
                w.cancelRecovery();
            } catch {
                succ = false;
            }
        vm.stopPrank();
        return succ;
    }

    function test_cant_change_guardian() public {
        // calling the same method with the same parameter from different callers
        // results in a revert only for one address, so one behaves as a guardian and one doesn't
        vm.assume(isGuardian(guardian));
        vm.assume(!isGuardian(nonGuardian));

        vm.startPrank(owner);
            w.initiateGuardianRemoval(keccak256(abi.encodePacked(guardian)));
            vm.warp(block.timestamp + 3 days);
            w.executeGuardianRemoval(keccak256(abi.encodePacked(guardian)), keccak256(abi.encodePacked(nonGuardian)));
        vm.stopPrank();

        vm.assertFalse(isGuardian(guardian));
        vm.assertTrue(isGuardian(nonGuardian));
    }
}