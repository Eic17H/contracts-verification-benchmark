/// @custom:ghost
address oldOwner;

/// @custom:invariant
function invariant() public {
    if(oldOwner != address(0)) assert(oldOwner == owner);
    oldOwner = owner;
}