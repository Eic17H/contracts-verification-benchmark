// SPDX-License-Identifier: MIT
pragma solidity ^0.8.11;

import "./lib/ReentrancyGuard.sol";

/// @custom:version the initial owner is a guardian at construction.

contract SocialRecoveryWallet is ReentrancyGuard {

    address owner; // current owner of the wallet
    mapping(bytes32 => bool) guardianHashList; // current guardians

    // Contract parameters
    uint immutable guardianThreshold;

    // Owner recovery state
    mapping (uint    => uint)    supportingGuardianCount; // the key is the round
    mapping (uint    => address) proposedOwner;           // the key is the round
    mapping (address => uint)    supportingGuardians;     // the key is the guardian, the value is the latest round
    bool                         inRecovery;
    uint                         round; // current recovery round

    // Guardian removal state
    mapping (bytes32 => uint256) guardianRemovalTimestamp;
    mapping (bytes32 => bool)    guardianProposedRemoval;

    // Address management
    function hashing        (address addr) internal pure returns (bytes32) { return keccak256(abi.encodePacked(addr)); }
    function isGuardian     (address addr) internal view returns (bool)    { return isGuardian(hashing(addr)); }
    function isGuardian     (bytes32 addr) internal view returns (bool)    { return guardianHashList[addr]; }
    function addGuardian    (bytes32 addr) internal                        { guardianHashList[addr] = true; }
    function removeGuardian (bytes32 addr) internal                        { guardianHashList[addr] = false; }

    // Modifiers
    modifier requireRecovery     (bool state)               { require(inRecovery       == state); _; }
    modifier requireOwner        (bool state, address addr) { require((addr == owner)  == state); _; }
    modifier requireGuardian     (bool state, address addr) { require(isGuardian(addr) == state); _; }
    modifier requireGuardianHash (bool state, bytes32 addr) { require(isGuardian(addr) == state); _; }

    // Basic functions ===========================================================================

    constructor(bytes32[] memory guardians, uint256 threshold) {
        uint256 guardianCount = 0;
        for(uint i = 0; i < guardians.length; i++) {
            if(!guardianHashList[guardians[i]]) {
                guardianHashList[guardians[i]] = true;
                guardianCount += 1;
            }
        }
        if(!guardianHashList[hashing(msg.sender)]) {
            guardianHashList[hashing(msg.sender)] = true;
            guardianCount += 1;
        }
        require(threshold <= guardianCount);
        guardianThreshold = threshold;
        owner = msg.sender;
    }

    function executeExternalTx(address recipient, bytes memory data) external payable nonReentrant requireOwner(true, msg.sender) {
        (bool success,) = recipient.call{value: msg.value}(data);
        require(success);
    }

    // Recovery =============================================================================================================================================================================

    function initiateRecovery(address newOwner) external nonReentrant requireGuardian(true, msg.sender) requireRecovery(false) requireGuardian(false, newOwner) requireOwner(false, newOwner) {
        // Reset supporting guardians
        round += 1;
        // Automatically support the recovery
        supportingGuardianCount[round] = 1;
        supportingGuardians[msg.sender] = round;
        // Initiate recovery
        proposedOwner[round] = newOwner;
        inRecovery = true;
    }

    function supportRecovery(address newOwner) external nonReentrant requireGuardian(true, msg.sender) requireRecovery(true) {
        // Support must match proposal
        require(newOwner == proposedOwner[round]);
        // Cannot support twice
        require(supportingGuardians[msg.sender] != round);
        // Support recovery
        supportingGuardianCount[round] += 1;
        supportingGuardians[msg.sender] = round;
    }

    function executeRecovery() external nonReentrant requireGuardian(true, msg.sender) requireRecovery(true) {
        // Recovery must be supported
        require(supportingGuardianCount[round] >= guardianThreshold);
        // Execute recovery
        owner = proposedOwner[round];
        // Reset recovery
        inRecovery = false;
    }

    function cancelRecovery() external nonReentrant requireGuardian(true, msg.sender) requireRecovery(true) {
        // Reset recovery
        inRecovery = false;
    }

    // Guardian removal =============================================================================================================================

    function initiateGuardianRemoval(bytes32 hash) external nonReentrant requireOwner(true, msg.sender) requireGuardianHash(true, hash) {
        require(!guardianProposedRemoval[hash]);
        guardianRemovalTimestamp[hash] = block.timestamp + 3 days;
        guardianProposedRemoval[hash] = true;
    }

    function executeGuardianRemoval(bytes32 hash, bytes32 hash2) external nonReentrant requireOwner(true, msg.sender) requireGuardianHash(true, hash) {
        require(guardianProposedRemoval[hash]);
        require(guardianRemovalTimestamp[hash] <= block.timestamp);
        removeGuardian(hash);
        addGuardian(hash2);
        guardianProposedRemoval[hash] = false;
    }

    function cancelGuardianRemoval(bytes32 hash) external nonReentrant requireOwner(true, msg.sender) requireGuardianHash(true, hash) {
        require(guardianProposedRemoval[hash]);
        guardianProposedRemoval[hash] = false;
    }
}