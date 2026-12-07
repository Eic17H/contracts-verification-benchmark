// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.2;
 
import {Test} from "forge-std/Test.sol";
import {VestingWallet} from "../src/VestingWallet_v1.sol";

contract VestingWalletTest is Test {

	function setUp() public {
	}
	
	function rel_grows_linear() public {
		vm.deal(address(this), 100);
		VestingWallet w = new VestingWallet{value: 100}(address(this), block.timestamp, 200);
		uint r1 = w.releasable();
		skip(1);
		uint r2 = w.releasable();
		skip(1);
		uint r3 = w.releasable();
		assertEq(r2-r1, r3-r2);
	}
}