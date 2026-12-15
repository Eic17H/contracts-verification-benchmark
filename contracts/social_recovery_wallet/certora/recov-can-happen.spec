// If `supportRecovery()` was called successfully
// at least the number of times specified by the `threshold` parameter of the constructor
// and `cancelRecovery()` wasn't called,
// then the address that behaves as the owner
// must be different before and after the call to `executeRecovery()`.

// Iterations capped at 64 to avoid stack overflow
/// @custom:run certoraRun versions/SocialRecoveryWallet_v1.sol:SocialRecoveryWallet --verify SocialRecoveryWallet:certora/recov-can-happen.spec --loop_iter 64 --optimistic_loop

rule recov_can_happen {

    // attributes have been momentarily made public in v1 to allow the current implementation of this spec to run
    // if it doesn't excessively increase execution time, their value can probably be inferred in another way
    // for example, replacing the list of guardians with a list of environments whose senders would be guardians
    // that would allow for `initiateRecovery` and `supportRecovery` to be called in the spec

    // this implementation is adapted from one made for the old implementation of SRW and needs to be adapted
    
    address newOwner;
    address[] guardianList;
    env e;

    // Find old owner
    address oldOwner;
    env eOld;
    require eOld.msg.sender == oldOwner;
    address r;
    bytes d;
    executeExternalTx@withrevert(e, r, d);
    require !lastReverted;

    require e.msg.value == 0;

    // modifier onlyInRecovery
    require currentContract.inRecovery;

    // line 112 in v1
    require guardianList.length >= currentContract.guardianThreshold;
    require guardianList.length == currentContract.supportingGuardianCount[currentContract.round];

    // Certora iteration cap
    require guardianList.length < 64;
    
    // lines 115-121 in v1
    require forall uint256 i .
        i < guardianList.length =>
            currentContract.supportingGuardians[guardianList[i]] == currentContract.round
        && currentContract.proposedOwner[currentContract.round] == newOwner
        && to_mathint(guardianList[i]) < 2^160 // cap address value to avoid addresses being rejected
        ;
    
    
    // avoid duplicate guardians
    require forall uint256 i .
        forall uint256 j .
            i < guardianList.length && j < guardianList.length
            && i != j
            => guardianList[i] != guardianList[j]
        ;

    storage initial = lastStorage;
    
    // Find a sender that doesn't make the method revert
    supportRecovery@withrevert(e, newOwner);
    require !lastReverted;
    // Whether the sender is a guardian can't be checked directly by reading isGuardian[]
    // because keccak256(abi.encodePacked()) can't be replicated in Certora.

    executeRecovery@withrevert(e);

    assert !lastReverted;
    
    // test new owner
    //env eNew;
    //require eNew.msg.sender == newOwner;
    // external call may revert, might be able to link a contract to make this work.
    //executeExternalTx@withrevert(e, to_address(0), to_bytes32(0));
    //assert !lastReverted;
    assert newOwner == currentContract.owner; // placeholder

}

// If supportRecovery always reverted, the other rule would be satisfied vacuously
rule exists_sender_not_revert {
    env e;
    address a;
    supportRecovery@withrevert(e, a);
    satisfy !lastReverted;
}
// might need to add it for owner methods