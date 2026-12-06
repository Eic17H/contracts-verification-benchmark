// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.2;

import {Test} from "forge-std/Test.sol";
import {Crowdfund} from "../src/Crowdfund_v1.sol";

contract B {
	address public c;

	constructor(address c_) external payable {
		c = c_;
		Crowdfund(c).donate{value: address(this).balance}();
	}
	
	receive() external payable {
	}
	
	function reclaim() {
		Crowdfund(c).reclaim();
	}
}

contract A {
	B public b;
	address public c;
	
	constructor(address c_) external payable {
		c = c_;
		b = new B{value: address(this).balance/2}(c);
		Crowdfund(c).donate{value: address(this).balance}();
	}
	
	receive() external payable {
		b.reclaim();
		require(succ);
	}
	
	function reclaim() {
		Crowdfund(c).reclaim();
	}
}

contract ReclaimReentrancy is Test {
	function setUp(){
	}
	
	function test_reclaimReentrancy() {
		vm.deal(payable(address(this)), 100);
		Crowdfund cc = new Crowdfund(address(this), block.number+1, 101);
		address c = address(cc);
		A ac = new A{value: 100}(c);;
		address a = address(ac);
		address b = address(ac.b());
		uint bDonBefore = cc.donation[b];
		skip(2);
		ac.reclaim();
		uint bDonAfter = cc.donation[b];
		assertEq(bDonBefore, bDonAfter);
	}
}