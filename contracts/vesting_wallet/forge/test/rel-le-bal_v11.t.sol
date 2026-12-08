// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.2;
 
import {Test} from "forge-std/Test.sol";
import {VestingWallet} from "../src/VestingWallet_v11.sol";

contract EOA { receive() external payable { } }

contract VestingWalletTest is Test {
	
	function setUp() {}

	function test_rel_le_bal() {
		vm.deal(address(this), 100);
		VestingWallet w = new VestingWallet{value: 100}(address(this), block.timestamp, 200);
		skip(199);
		assert(address(w).balance > w.releasable());
	}
}