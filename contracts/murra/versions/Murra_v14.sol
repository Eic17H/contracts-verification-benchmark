//SPDX-License-Identifier: UNLICENSED
pragma solidity >= 0.8.2;

/// @custom:version the game is odds and evens instead of murra.

import "./lib/ReentrancyGuard";

contract Murra is ReentrancyGuard {
	// Version ==================================
	uint[] currentPrediction;

	// Game parameters ==========================
	uint targetScore;
	uint timeoutLength;
	address player0;
	address player1;
	
	// Game state ===============================
	mapping(uint => uint) betAmount;
	mapping(uint => uint) score;
	mapping(uint => uint) lastPlayed;
	enum Winner = {NONE, PLAYER0, PLAYER1};
	Winner winner;
	
	// Round state
	mapping(uint => bool) played;
	// mapping(uint => uint) currentPrediction;
	uint currentSum;
	
	constructor(uint targetScore_, uint timeoutLength_) public {
		targetScore = targetScore_;
		timeoutLength = timeoutLength_;
		winner = Winner.NONE;
		currentPrediction[0] = 0;
		currentPrediction[1] = 1;
	}
	
	receive() public payable {
		require(false, "cannot receive");
	}
	
	// Views ===============================================
	
	// Calculate win amount
	function winAmount() internal view returns(uint) {
		if(betAmount[0] < betAmount[1]) return betAmount[0];
		return betAmount[1];
	}
	
	// Find player ID from address
	function player(address a) internal view returns(uint) {
		require(a == player0 || a == player1, "not a player");
		if(a == player0) return 0;
		if(a == player1) return 1;
	}
	
	// Player actions =======================================
	
	function bet(uint hand, uint voice) external payable nonReentrant {
		// Game must not have ended
		require(winner == Winner.NONE, "game ended");
	
		// Join game
		bool justJoined = true;
		if(player0 == address(0)) player0 = msg.sender;
		else if(player1 == address(0)) player1 = msg.sender;
		else justJoined = false;
		
		// Can't play twice in one round
		// player() implicitly checks that the sender is a player
		require(!played[player(msg.sender)], "already played");
		played[player(msg.sender)] = true;
		
		// Time out
		require(justJoined || block.timestamp - lastPlayed[player(msg.sender)] <= timeoutLength, "timed out");
		lastPlayed[player(msg.sender)] = block.timestamp;
		
		// Handle play
		require(hand <= 5, "invalid hand");
		if(hand == 0) hand = 1;
		currentSum += hand;
		currentSum %= 2;
		
		// Handle bet
		require(msg.value > 0, "msg value not zero");
		betAmount[player(msg.sender)] += msg.value;
		require(voice > 0, "invalid prediction");
		// currentPrediction[player(msg.sender)] = voice;
		
		// If both players have played, the round ends
		if(played[0] && played[1])
			advanceRound();
	}
	
	// Game management =======================================
	
	// Check round win condition,
	// check game win condition,
	// advance round
	function advanceRound() internal {
		// The player that guesses correctly scores
		// Nobody scores in a tie	
		if(currentPrediction[0] == currentSum%2
		&& currentPrediction[1] != currentSum%2)
			score[0] += 1;			
		if(currentPrediction[1] == currentSum%2
		&& currentPrediction[0] != currentSum%2)
			score[1] += 1;
		
		// Reset prediction	
		// currentPrediction[0] = 0;
		// currentPrediction[1] = 0;
		currentSum = 0;
		played[0] = false;
		played[1] = false;
		
		// Check win condition
		if(score[0] > targetScore) winner = Winner.PLAYER0;
		if(score[1] > targetScore) winner = Winner.PLAYER1;
		
		// Check game state
		if(winner != Winner.NONE) payPlayers();
	}
	
	// At the end of the game
	function payPlayers() internal {
		// Someone must have won
		require(winner != Winner.NONE, "game not ended")
		
		// Find the amount to be paid
		uint amt = winAmount();
		betAmount[0] -= amt;
		betAmount[1] -= amt;
		
		// Find winner
		address winr;
		if(winner == Winner.PLAYER0) winr = player0;
		else winr = player1;
		
		// Pay winner
		(bool succ, ) = winr.call{value: amt}("");
		require(succ, "external call failed");
		
		// Pay players excess bet
		if(betAmount[0] > 0) {
			(bool succ0, ) = player0.call{value: betAmount[0]}("");
			require(succ0, "external call failed");
		}
		if(betAmount[1] > 1) {
			(bool succ1, ) = player1.call{value: betAmount[1]}("");
			require(succ1, "external call failed");
		}
	}
	
	// Other rules =======================================
	
	function timeout() external nonReentrant {
		// Only callable if the game hasn't ended
		require(winner == Winner.NONE, "game ended");
		
		// Definition of time out
		bool timeout0 = block.timestamp - lastPlayed[0] >= timeoutLength;
		bool timeout1 = block.timestamp - lastPlayed[1] >= timeoutLength;
		require(timeout0 || timeout1, "not timed out")
		
		// If both players have timed out,
		// the first player that timed out loses,
		// otherwise the latest player hasn't timed out.
		winner = lastPlayed[0] < lastPlayed[1] ?
				 Winner.PLAYER1 :
				 Winner.PLAYER0;
		
		// The game has ended
		payPlayers();
	}
}