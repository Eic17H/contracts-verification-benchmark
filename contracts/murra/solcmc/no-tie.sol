function invariant() public view {
	assert (betAmount[0] < targetScore || betAmount[1] < targetScore);
}