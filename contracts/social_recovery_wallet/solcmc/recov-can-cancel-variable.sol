/// @custom:ghost
address oldOwner;
address newOwner;
bool lastCallWasCancelRecovery;
bool canAssert;

// Actual assertion =================================================================

/// @custom:preghost function executeRecovery
if(lastCallWasCancelRecovery) oldOwner = owner;

/// @custom:postghost function executeRecovery
if(lastCallWasCancelRecovery) {
    newOwner = owner;
    canAssert = true;
}
lastCallWasCancelRecovery = false;

/// @custom:invariant
function invariant() public view {
    assert(!canAssert || oldOwner == newOwner);
}

// Check last call ==================================================================

/// @custom:postghost function executeExternalTx
lastCallWasCancelRecovery = false;

/// @custom:postghost function initiateRecovery
lastCallWasCancelRecovery = false;

/// @custom:postghost function supportRecovery
lastCallWasCancelRecovery = false;

/// @custom:postghost function cancelRecovery
lastCallWasCancelRecovery = true;

/// @custom:postghost function initiateGuardianRemoval
lastCallWasCancelRecovery = false;

/// @custom:postghost function executeGuardianRemoval
lastCallWasCancelRecovery = false;

/// @custom:postghost function cancelGuardianRemoval
lastCallWasCancelRecovery = false;
