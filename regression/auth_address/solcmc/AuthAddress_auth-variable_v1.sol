// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

contract AuthAddress {

	bytes32 private aHash;
	bool private aSet;

	function auth(address a_) public returns (bool) {
		require(aSet);
		return aHash == keccak256(abi.encodePacked(a_));
	}

	function set(address a_) public {
		require(!aSet);
		aHash = keccak256(abi.encodePacked(a_));
		aSet = true;
	}

    function invariant(address a_) public {
        assert((aHash == keccak256(abi.encodePacked(a_))) == auth(a_));
    }
}