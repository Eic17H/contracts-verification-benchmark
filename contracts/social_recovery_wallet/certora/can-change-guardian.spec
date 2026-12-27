/// @custom:negate

// TODO: I have to use @custom:negate for now because the parser doesn't work well with satisfy, multiple method variables and multiple rules in the same file
// but that means the two auxiliary rules don't work as intended

rule can_change_guardian {
    storage initial = lastStorage;

    // ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ finding a guardian address
        // make two environments whose only difference is the sender
        env e_probe1;
        env e_probe2;
        require e_probe1.msg.sender        != e_probe2.msg.sender        &&
                e_probe1.msg.value         == e_probe2.msg.value         &&
                e_probe1.block.number      == e_probe2.block.number      &&
                e_probe1.block.timestamp   == e_probe2.block.timestamp   &&
                e_probe1.block.basefee     == e_probe2.block.basefee     &&
                e_probe1.block.coinbase    == e_probe2.block.coinbase    &&
                e_probe1.block.difficulty  == e_probe2.block.difficulty  &&
                e_probe1.block.gaslimit    == e_probe2.block.gaslimit    ;
        // call the same method with the same arguments with both senders
        method f_probe12;
        require f_probe12.selector == sig:initiateRecovery(address).selector ||
                f_probe12.selector == sig:supportRecovery(address).selector  ||
                f_probe12.selector == sig:executeRecovery().selector         ;
        calldataarg args_probe12;
        f_probe12@withrevert(e_probe1, args_probe12);
        bool rev1 = lastReverted;
        f_probe12@withrevert(e_probe2, args_probe12);
        bool rev2 = lastReverted;
        require !rev1;
        require rev2;
        // the only difference is the sender, and one call reverted while the other one didn't, so one is a guardian and the other one isn't
        address guardian = e_probe1.msg.sender;
        address nonGuardian = e_probe2.msg.sender;
    // vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv

    // ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ method that will change the guardian status
        method f_change;
        require f_probe12.selector == sig:initiateRecovery(address).selector => f_change.selector != sig:initiateRecovery(address).selector;
        env e_change;
        calldataarg args_change;
        f_change(e_change, args_change);
    // vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv

    // ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ check guardian status
        // whether it should check that the guardian status started or stopped
            bool stop;
            bool start = !stop;
        // do the same thing as before, but with the old addresses instead of any address
            // make two environments whose only difference is the sender
            env e_probe3;
            env e_probe4;
            require stop => e_probe3.msg.sender == guardian;
            require start => e_probe4.msg.sender == nonGuardian;
            require e_probe3.msg.sender        != e_probe4.msg.sender        &&
                    e_probe3.msg.value         == e_probe4.msg.value         &&
                    e_probe3.block.number      == e_probe4.block.number      &&
                    e_probe3.block.timestamp   == e_probe4.block.timestamp   &&
                    e_probe3.block.basefee     == e_probe4.block.basefee     &&
                    e_probe3.block.coinbase    == e_probe4.block.coinbase    &&
                    e_probe3.block.difficulty  == e_probe4.block.difficulty  &&
                    e_probe3.block.gaslimit    == e_probe4.block.gaslimit    ;
            // call the same method with the same arguments with both senders
            method f_probe34;
            require f_change.selector == sig:initiateRecovery(address).selector => f_probe34.selector != sig:initiateRecovery(address).selector;
            require f_probe34.selector == sig:initiateRecovery(address).selector ||
                    f_probe34.selector == sig:supportRecovery(address).selector  ||
                    f_probe34.selector == sig:executeRecovery().selector         ;
            calldataarg args_probe34;
            f_probe34@withrevert(e_probe3, args_probe34);
            bool rev3 = lastReverted;
            f_probe34@withrevert(e_probe4, args_probe34);
            bool rev4 = lastReverted;
            require start => rev3;
            require stop => !rev4;
            assert !(stop => rev3);
            assert !(start => !rev4);
            // the only difference is the sender, and one call reverted while the other one didn't, so one is a guardian and the other one isn't
    // vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv
}

/*
rule exists_initiate {
    env e;
    address a;
    initiateRecovery@withrevert(e, a);
    satisfy !lastReverted:
}
rule exists_not_initiate {
    env e;
    address a;
    initiateRecovery@withrevert(e, a);
    satisfy lastReverted:
}
rule exists_support {
    env e;
    address a;
    supportRecovery@withrevert(e, a);
    satisfy !lastReverted:
}
rule exists_not_support {
    env e;
    address a;
    supportRecovery@withrevert(e, a);
    satisfy lastReverted:
}
rule exists_execute {
    env e;
    executeRecovery@withrevert(e);
    satisfy !lastReverted:
}
rule exists_not_execute {
    env e;
    executeRecovery@withrevert(e);
    satisfy lastReverted:
}
*/