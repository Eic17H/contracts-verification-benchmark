/// @custom:negate

function envsEqualExceptSender(env e1, env e2) returns bool {
    return e1.msg.sender        != e2.msg.sender        &&
           e1.msg.value         == e2.msg.value         &&
           e1.block.number      == e2.block.number      &&
           e1.block.timestamp   == e2.block.timestamp   &&
           e1.block.basefee     == e2.block.basefee     &&
           e1.block.coinbase    == e2.block.coinbase    &&
           e1.block.difficulty  == e2.block.difficulty  &&
           e1.block.gaslimit    == e2.block.gaslimit    ;
}

rule can_change_owner {
    storage initial = lastStorage;

    // ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ finding an owner address
        // make two environments whose only difference is the sender
            env e_probe1;
            env e_probe2;
            require envsEqualExceptSender(e_probe1, e_probe2);
        // call the same method with the same arguments with both senders
            bytes32 h;
            initiateGuardianRemoval@withrevert(e_probe1, h) at initial; bool rev1 = lastReverted; require !rev1;
            initiateGuardianRemoval@withrevert(e_probe2, h) at initial; bool rev2 = lastReverted; require rev2;
        // the only difference is the sender, and one call reverted while the other one didn't, so one is an owner and the other one isn't
            address owner1 = e_probe1.msg.sender;
            address nonOwner2 = e_probe2.msg.sender;
    // vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv

    // ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ method that will change the owner status
        env e_change;
        executeRecovery(e_change) at initial;
        storage recoverd = lastStorage;
    // vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv

    // ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ check owner status
        // whether it should check that the owner status started or stopped
            bool stop;
            bool start = !stop;
        // do the same thing as before, but with the old addresses instead of any address
            // make two environments whose only difference is the sender
                env e_probe3;
                env e_probe4;
                require envsEqualExceptSender(e_probe3, e_probe4);
            // call the same method with the same arguments with both senders
                initiateGuardianRemoval@withrevert(e_probe1, h) at recoverd; bool rev3 = lastReverted;
                initiateGuardianRemoval@withrevert(e_probe2, h) at recoverd; bool rev4 = lastReverted;
                
                // satisfy that nonOwner2 became an owner
                require start => e_probe4.msg.sender == nonOwner2;
                require start => !rev3; // require that a non-reverting call exists
                assert  start => rev4; // negated because of @custom:negate
                
                // satisfy that owner1 became a non-owner
                require stop => e_probe3.msg.sender == owner1;
                require stop => rev4; // require that a reverting call exists
                assert  stop => !rev3; // negated because of @custom:negate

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