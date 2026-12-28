// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SocialRecoveryWallet} from "../src/SocialRecoveryWallet_v19.sol";

contract SRWTest is Test {
    function test_recov_can_cancel_revert() public {
        address guardian = address(1);
        address newOwner = address(2);
        bytes32[] memory guardians = new bytes32[](1);
        guardians[0] = keccak256(abi.encodePacked(guardian));

        // deploy contract
        vm.assumeNoRevert();
            SocialRecoveryWallet w = new SocialRecoveryWallet(guardians, 1);

        vm.startPrank(guardian);
            w.initiateRecovery(newOwner);
            w.cancelRecovery();
            w.executeRecovery();
        vm.stopPrank();
    }
}