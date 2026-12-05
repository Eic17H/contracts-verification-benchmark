/// @custom:preghost function bet
bool pre = (
	winner != Winner.NONE ||
	msg.sender != player0 && msg.sender != player1 ||
	block.timestamp - lastPlayed[player(msg.sender)] > timeoutLength ||
	msg.value == 0 ||
	hand > 5 ||
	voice == 0
)

/// @custom:postghost function bet
assert(!pre);