// SPDX-License-Identifier: GPL-3.0-only
pragma solidity >= 0.8.2;

import "./lib/ReentrancyGuard.sol";

/// @custom:version the first player that joins is always the circle, the second player is always the cross.
contract TicTacToe is ReentrancyGuard {
	uint immutable internal ownerBet;
	uint internal circlBet;
	uint internal crossBet;
	address immutable internal owner;
	address internal circl;
	address internal cross;
	bool internal circlJoined;
	bool internal crossJoined;
	uint8[] board;
	
	enum State {JOIN0, JOIN1, PLAYO, PLAYX, WIN, TIE, END}
	State internal state;
	address internal winner;
	
	constructor() payable {
		ownerBet = msg.value;
		owner = msg.sender;
		state = State.JOIN0;
		circlJoined = false;
		crossJoined = false;
		for(uint i=0; i<9; i++) {
			board[i] = 0;
		}
	}
	
	receive() external payable {
		require(false);
	}

	function p(uint8 x, uint8 y) internal pure returns (uint8) {
		require(x>0);
		require(x<4);
		require(y>0);
		require(y<4);
		return (x-1)+3*(y-1);
	}
	
	function checkWin() internal {
		uint8 winr;
		// cycle through rows and columns
		for(uint8 i=1; i<4; i++) {
			if(board[p(i,1)] == board[p(i,2)] && board[p(i,1)] == board[p(i,3)]) winr = board[p(i,1)];
			if(board[p(1,i)] == board[p(2,i)] && board[p(1,i)] == board[p(3,i)]) winr = board[p(1,i)];
		}
		// check both diagonals
		if(board[p(1,1)] == board[p(2,2)] && board[p(1,1)] == board[p(3,3)]) winr = board[p(1,1)];
		if(board[p(1,3)] == board[p(2,2)] && board[p(1,3)] == board[p(3,1)]) winr = board[p(1,3)];
		// assign winner (error states are a tie)
		if(winr == 1) {state = State.WIN; winner = circl;}
		else if(winr == 2) {state = State.WIN; winner = cross;}
		else {
			// if the board is full but there's no winner, it's a tie
			bool full = true;
			for(uint8 i=0; i<9; i++)
				if(board[i] == 0) full = false;
			if(full) state = State.TIE;
		}
	}
	
	function joinCircl() external payable nonReentrant {
		require(state == State.JOIN0 || state == State.JOIN1);
		require(msg.value > 0);
		if(state == State.JOIN0) {
			require(!circlJoined);
			circl = msg.sender;
			circlBet = msg.value;
			circlJoined = true;
			state = State.JOIN1;
		} else {
			require(!crossJoined);
			cross = msg.sender;
			crossBet = msg.value;
			crossJoined = true;
			require(cross != circl);
			state = State.PLAYO;
		}
	}
	
	function joinCross() external payable nonReentrant {
		require(state == State.JOIN0 || state == State.JOIN1);
		require(msg.value > 0);
		if(state == State.JOIN0) {
			require(!circlJoined);
			circl = msg.sender;
			circlBet = msg.value;
			circlJoined = true;
			state = State.JOIN1;
		} else {
			require(!crossJoined);
			cross = msg.sender;
			crossBet = msg.value;
			crossJoined = true;
			require(cross != circl);
			state = State.PLAYO;
		}
	}
	
	function playCircl(uint8 x, uint8 y) external nonReentrant {
		require(state == State.PLAYO);
		require(board[p(x,y)] == 0);
		require(msg.sender == circl);
		board[p(x,y)] = 1;
		state = State.PLAYX;
		checkWin();
	}
	
	function playCross(uint8 x, uint8 y) external nonReentrant {
		require(state == State.PLAYX);
		require(board[p(x,y)] == 0);
		require(msg.sender == cross);
		board[p(x,y)] = 2;
		state = State.PLAYO;
		checkWin();
	}
	
	function endGame() external nonReentrant {
		require(state == State.WIN || state == State.TIE);
		if(state == State.TIE) {
			(bool success1,) = owner.call{value: ownerBet}("");
			require(success1);
			(bool success2,) = circl.call{value: circlBet}("");
			require(success2);
			(bool success3,) = cross.call{value: crossBet}("");
			require(success3);
		} else {
			(bool success,) = winner.call{value: ownerBet + circlBet + crossBet}("");
			require(success);
		}
		(bool succ,) = owner.call{value: address(this).balance}("");
		require(succ);
		state = State.END;
	}
}
