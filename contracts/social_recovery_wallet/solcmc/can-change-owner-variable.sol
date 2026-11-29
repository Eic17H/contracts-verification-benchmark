// It's possible for the content of the `owner` variable to change

/// @custom:ghost
address oldOwner;

/// @custom:negate
/// @custom:invariant
function invariant() public {
    if(oldOwner != address(0)) assert(oldOwner == owner);
    oldOwner = owner;
}