/// @custom:negate
/// @custom:invariant
function invariant() public view {
	assert(winner != Winner.PLAYER0);
}