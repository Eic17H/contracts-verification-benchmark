/// @custom:ghost
enum State_ {START, EXECUTED, CANCELED}
State_ state_ = State_.START;
bytes32 addr_;

/// @custom:invariant
function invariant() public {
    assert(state_ != State_.EXECUTED);
}

/// @custom:postghost function cancelGuardianRemoval
addr_ = hash;
state_ = State_.CANCELED;

/// @custom:postghost function executeGuardianRemoval
if(state_ == State_.CANCELED && hash == addr_) {
    state_ = State_.EXECUTED;
} else {
    state_ = State_.START;
}
addr_ = keccak256(abi.encodePacked(address(0)));

/// @custom:postghost function executeExternalTx
state_ = State_.START;

/// @custom:postghost function initiateRecovery
state_ = State_.START;

/// @custom:postghost function supportRecovery
state_ = State_.START;

/// @custom:postghost function executeRecovery
state_ = State_.START;

/// @custom:postghost function initiateGuardianRemoval
state_ = State_.START;

/// @custom:postghost function cancelRecovery
state_ = State_.START;
