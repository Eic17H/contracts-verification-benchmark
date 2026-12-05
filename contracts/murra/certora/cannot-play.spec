rule cannot_play () {
	env e;
	mathint hand;
	mathint voice;
	require (
	!(CurrentContract.winner == Murra.Winner.NONE) ||
	!(e.msg.sender == CurrentContract.player0 || e.msg.sender == CurrentContract.player1) ||
	!(e.block.timestamp - CurrentContract.lastPlayed[player(msg.sender)] <= CurrentContract.timeoutLength) ||
	!(hand => 0) ||
	!(hand <= 5) ||
	!(e.msg.value > 0) ||
	!(voice > 0)
	)
	bet@withrevert(e, hand, voice);
	assert lastReverted;
}