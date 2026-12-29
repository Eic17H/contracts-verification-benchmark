/// @custom:ghost
bool wasGuardian;
bool wasAssigned;

/// @custom:invariant
function invariant(address a) public {
    if(!wasAssigned) {
        wasGuardian = guardianHashList[keccak256(abi.encodePacked(a))];
        wasAssigned = true;
    }
    assert(wasGuardian == guardianHashList[keccak256(abi.encodePacked(a))]);
}