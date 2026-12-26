rule removal_can_cancel_revert {
    env e;
    bytes32 hash;
    bytes32 hash2;
    cancelGuardianRemoval(e, hash);
    executeGuardianRemoval@withrevert(e, hash, hash2);
    assert lastReverted;
}