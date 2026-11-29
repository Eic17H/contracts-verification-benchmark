// It's possible for the sender allowed by owner-only methods to change

/// @custom:negate

/// @custom:ghost
address oldOwner;
bool assertion;

/// @custom:postghost function initiateGuardianRemoval
assertion = (oldOwner == address(0) || msg.sender == oldOwner);
oldOwner = msg.sender;

/// @custom:postghost function executeGuardianRemoval
assertion = (oldOwner == address(0) || msg.sender == oldOwner);
oldOwner = msg.sender;

/// @custom:postghost function cancelGuardianRemoval
assertion = (oldOwner == address(0) || msg.sender == oldOwner);
oldOwner = msg.sender;

/// @custom:invariant
function invariant() public view {
    assert(assertion);
}