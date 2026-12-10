/// @custom:ghost
bool wasGuardian;
bool stillGuardian;
bool lastCallWasCancelRemoval;
bool canAssert;
address addr;
bool addrAssigned;

// Actual assertion =================================================================

/// @custom:preghost function executeGuardianRemoval
bool wasAssigned;
if(lastCallWasCancelRemoval && addrAssigned){
    wasGuardian = guardianHashList[keccak256(abi.encodePacked(addr))];
    wasAssigned = true;
}

/// @custom:postghost function executeGuardianRemoval
if(lastCallWasCancelRemoval && wasAssigned) {
    stillGuardian = guardianHashList[keccak256(abi.encodePacked(addr))];
    canAssert = true;
}
lastCallWasCancelRemoval = false;

/// @custom:invariant
function invariant(address a) public {
    addr = a;
    addrAssigned = true;
    assert(!canAssert || (!wasGuardian || stillGuardian));
    canAssert = false;
}

// Check last call ==================================================================

/// @custom:postghost function executeExternalTx
lastCallWasCancelRemoval = false;

/// @custom:postghost function initiateRecovery
lastCallWasCancelRemoval = false;

/// @custom:postghost function supportRecovery
lastCallWasCancelRemoval = false;

/// @custom:postghost function cancelRecovery
lastCallWasCancelRemoval = false;

/// @custom:postghost function initiateGuardianRemoval
lastCallWasCancelRemoval = false;

/// @custom:postghost function executeRecovery
lastCallWasCancelRemoval = false;

/// @custom:postghost function cancelGuardianRemoval
lastCallWasCancelRemoval = true;
