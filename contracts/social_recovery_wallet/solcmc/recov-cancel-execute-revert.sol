/// @custom:ghost
enum State_ {START, EXECUTED, CANCELED}
State_ state_ = State_.START;

/// @custom:invariant
function invariant() public view {
    assert(state_ != State_.EXECUTED);
}

/// @custom:postghost function cancelRecovery
state_ = State_.CANCELED;

/// @custom:postghost function executeRecovery
if(state_ == State_.CANCELED)
    state_ = State_.EXECUTED;
else
    state_ = State_.START;

/// @custom:postghost function executeExternalTx
state_ = State_.START;

/// @custom:postghost function initiateRecovery
state_ = State_.START;

/// @custom:postghost function supportRecovery
state_ = State_.START;

/// @custom:postghost function executeGuardianRemoval
state_ = State_.START;

/// @custom:postghost function initiateGuardianRemoval
state_ = State_.START;

/// @custom:postghost function cancelGuardianRemoval
state_ = State_.START;
