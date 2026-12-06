// If `supportRecovery()` was called successfully
// at least the number of times specified by the `threshold` parameter of the constructor
// and `cancelRecovery()` wasn't called,
// then the address that behaves as the owner
// must be different before and after the call to `executeRecovery()`.

// Iterations capped at 64 to avoid stack overflow
/// @custom:run certoraRun versions/SocialRecoveryWallet_v1.sol:Wallet --verify Wallet:certora/recov-succeeds.spec --loop_iter 64 --optimistic_loop

rule recov_can_happen {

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
    method f;
    calldataarg args;
    require f.selector == sig:supportRecovery(address).selector;
    f@withrevert(e,args);
    require !lastReverted;
    // Whether the sender is a guardian can't be checked directly by reading isGuardian[]
    // because keccak256(abi.encodePacked()) can't be replicated in Certora.


    executeRecovery@withrevert(e, newOwner, guardianList) at initial;

    assert !lastReverted;
    
    // test new owner
    env eNew;
    require eNew.msg.sender == newOwner;
    address rr;
    bytes dd;
    executeExternalTx@withrevert(e, rr, dd);
    assert !lastReverted;

}

// If supportRecovery always reverted, the other rule would be satisfied vacuously
rule exists_sender_not_revert {
    env e;
    method f;
    calldataarg args;
    require f.selector == sig:supportRecovery(address).selector;
    f@withrevert(e,args);
    satisfy !lastReverted;
}
// might need to add it for owner methods