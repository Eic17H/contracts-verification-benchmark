/// @custom:ghost
bool winReached;

/// @custom:preghost function endGame
if(state == State.WIN) winReached = true;

/// @custom:postghost function endGame
assert(!winReached || state != State.END || address(this).balance == 0);
