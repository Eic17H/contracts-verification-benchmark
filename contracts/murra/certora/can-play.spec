rule can_play () {
	env e;
	require(CurrentContract.winner == Murra.Winner.NONE);
	require(e.msg.sender == CurrentContract.player0 || e.msg.sender == CurrentContract.player1);
	require(e.block.timestamp - CurrentContract.lastPlayed[player(msg.sender)] <= CurrentContract.timeoutLength);
	mathint hand;
	require(hand => 0);
	require(hand <= 5);
	require(e.msg.value > 0);
	mathint voice;
	require(voice > 0);
	bet@withrevert(e, hand, voice);
	assert !lastReverted;
}