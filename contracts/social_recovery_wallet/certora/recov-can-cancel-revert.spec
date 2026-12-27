rule recov_can_cancel_revert {
    env e;
    cancelRecovery(e);
    executeRecovery@withrevert(e);
    assert lastReverted;
}