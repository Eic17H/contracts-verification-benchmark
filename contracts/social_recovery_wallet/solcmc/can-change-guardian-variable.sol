// Given an address `a`, it's possible for the value of `isGuardian(a)` to change.

/// @custom:ghost
bool wasGuardian;
bool wasAssigned;

/// @custom:negate
/// @custom:invariant
function invariant(address a) public {
    if(!wasAssigned) {
        wasGuardian = guardianHashList[keccak256(abi.encodePacked(a))];
        wasAssigned = true;
    }
    assert(wasGuardian == guardianHashList[keccak256(abi.encodePacked(a))]);
}