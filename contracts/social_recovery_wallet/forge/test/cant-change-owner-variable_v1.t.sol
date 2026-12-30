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

    function isOwner(address a) public view returns (bool) {
        address currentOwner = address(uint160(uint256(vm.load(address(w), bytes32(uint256(1))))));
        return a == currentOwner;
    }

    function test_cant_change_owner_variable() public {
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