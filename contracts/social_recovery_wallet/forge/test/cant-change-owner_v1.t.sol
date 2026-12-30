// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SocialRecoveryWallet} from "../src/SocialRecoveryWallet_v1.sol";

contract SRWTest is Test {

    SocialRecoveryWallet w;
    address guardian = address(1);
    address nonOwner = address(2);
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

    function isOwner(address a) public returns (bool) {
        bool succ;
        vm.startPrank(a);
            try w.initiateGuardianRemoval(keccak256(abi.encodePacked(guardian))) {
                succ = true;
                w.cancelGuardianRemoval(keccak256(abi.encodePacked(guardian)));
            } catch {
                succ = false;
            }
        vm.stopPrank();
        return succ;
    }

    function test_cant_change_owner() public {
        // calling the same method with the same parameter from different callers
        // results in a revert only for one address, so one behaves as an owner and one doesn't
        vm.assume(isOwner(owner));
        vm.assume(!isOwner(nonOwner));

        vm.startPrank(guardian);
            w.initiateRecovery(nonOwner);
            w.executeRecovery();
        vm.stopPrank();

        vm.assertFalse(isOwner(owner));
        vm.assertTrue(isOwner(nonOwner));
    }
}