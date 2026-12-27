// also yields negative if the owner changes without calling `executeRecovery`

/// @custom:ghost
address owner_address;
bool owner_address_set;
bool violated;

/// @custom:postghost function executeExternalTx
if(!owner_address_set) {
    owner_address = msg.sender;
    owner_address_set = true;
} else {
    violated = msg.sender != owner_address;
}

/// @custom:postghost function initiateGuardianRemoval
if(!owner_address_set) {
    owner_address = msg.sender;
    owner_address_set = true;
} else {
    violated = msg.sender != owner_address;
}

/// @custom:postghost function executeGuardianRemoval
if(!owner_address_set) {
    owner_address = msg.sender;
    owner_address_set = true;
} else {
    violated = msg.sender != owner_address;
}

/// @custom:postghost function executeRecovery
owner_address_set = false;

/// @custom:invariant
function invariant() public {
    assert(!violated);
}