// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.2;
 
import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow_v1.sol";

contract Receiver {
	constructor() external {}
	receive() external payable {}
}

contract Redirector {
	address receiver;
	constructor() external {
		Receiver r = new Receiver();
		receiver = address(r);
	}
	receive() external payable {
		receiver.call{value: msg.value}("");
	}
}

contract EscrowTest is Test {
	function setUp() public {}
	
	function test_redeem_send(bool isSeller) {
		address buyer = address(new Redirector());
		address seller = address(new Redirector());
		address arbiter = address(new Redirector());
		
		// Opening the dispute as the buyer
		vm.prank(buyer);
		vm.deal(buyer, 2);
		Escrow escrow = new Escrow{value: 2}(seller, arbiter, 1);
		escrow.open_dispute();
		
		if(isSeller) {
			// Refunding as the seller
			vm.prank(seller);
			escrow.refund();
		} else {
			// Approving as the buyer
			vm.prank(buyer);
			escrow.approve_payment();
		}
		
		uint oldbal = isSeller ? buyer.balance : seller.balance;
		escrow.redeem();
		uint newbal = isSeller ? buyer.balance : seller.balance;
		
		assertEq(2, newbal-oldbal);
	}
}