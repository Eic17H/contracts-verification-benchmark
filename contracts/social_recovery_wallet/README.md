# Social Recovery Wallet
This is a simplified version of
[this](https://github.com/verumlotus/social-recovery-wallet/blob/main/src/Wallet.sol)
contract by [@verumlotus](https://github.com/verumlotus).

The concept was popularized by
[this](https://vitalik.ca/general/2021/01/11/recovery.html) article by Vitalik Buterin.

## Specification
This wallet can be used by the owner to make transactions by calling the
`executeExternalTx()` function, by providing the desired recipient
contract/externally owned account (EOA), an ether value, and arbitrary data.

In case of lost private key, a recovery process can be initiated by a guardian.
The guardian first calls `initiateRecovery()` with the address of the new
owner, followed by a threshold number of guardians calling `supportRecovery()`
with the new owner's address. Finally, any guardian can call
`executeRecovery()` to change the wallet's owner.

Additionally, owners have the ability to manage guardians by removing
compromised or malicious guardians. The owner initiates the removal process by
calling `initiateGuardianRemoval()` with the hash of the guardian's address,
which queues the guardian for removal after a 3-day delay. The owner then calls
`executeGuardianRemoval()` after the delay, providing the hash of a new
guardian's address to finalize the removal and add the new guardian.
Alternatively, the owner can call `cancelGuardianRemoval()` to restore the
guardian state.


## Properties
- **can-change-guardian**: It's possible for an address that has behaved as a guardian to stop behaving as a guardian. It's possible for an address that hasn't behaved as a guardian to start behaving as a guardian.
- **can-change-guardian-variable**: `guardianHashList` can change.
- **can-change-owner**: It's possible for an address that has behaved as the owner to stop behaving as the owner. It's possible for an address that hasn't behaved as the owner to start behaving as the owner.
- **can-change-owner-variable**: `owner` can change.
- **only-one-owner**: Only one address can behave as the owner at one time.
- **recov-can-cancel**: Starting from a state where calling `executeRecovery` would result in the address that behaves as the owner changing, calling `cancelRecovery` would prevent a call to `executeRecovery` performed with no in-between calls from changing the address that behaves as the owner.
- **recov-can-cancel-revert**: If a call to `cancelRecovery()` is followed by `executeRecovery()` with no in-between calls, the latter reverts.
- **recov-can-cancel-variable**: If a call to `cancelRecovery()` is followed by `executeRecovery()` with no in-between calls, the content of the variable `owner` before `executeRecovery()` must be the same as its content immediately afterwards.
- **recov-can-happen**: If enough addresses that behave as guardians (as specified by the threshold) agree on the same new owner, they have a way to make that address behave as the owner by calling `executeRecovery`.
- **recov-can-happen-variable**: If enough guardians saved in `guardianHashList` (as specified by the threshold) agree on the same new owner, they have a way to change `owner` to their address by calling `executeRecovery`.
- **recov-requires-guardian**: If the recovery state (value of `inRecovery` or TODO) changes, the caller is a guardian. TODO
- **recov-requires-guardian-variable**: ???
- **recov-succeeds**: Same as **recov-can-happen**?
- **recov-succeeds-variable**: Same as **recov-can-happen-variable**?
- **recov-threshold**: TODO.
- **recov-threshold-variable**: Reverse **recov-can-happen-variable**?
- **removal-can-cancel**: Starting from a state where calling `executeGuardianRemoval` would result in the list of addresses that behave as guardians changing, calling `cancelGuardianRemoval` would prevent a call to `executeGuardianRemoval` performed with no in-between calls from changing the list of addresses that behave as guardians.
- **removal-can-cancel-revert**: A call to `executeGuardianRemoval(a,b)` immediately following a successful call to `cancelGuardianRemoval(a)` with no in-between calls always reverts.
- **removal-can-cancel-variable**: Variation of **recov-can-cancel-variable**.
- **removal-can-happen**: The owner has a way to change the list of addresses that behave as guardians by calling `executeGuardianRemoval`.
- **removal-can-happen-variable**: Variation of **recov-can-happen-variable**.
- **removal-requires-owner**: If the list of addresses that behave as guardians changes after a transaction, the caller is `owner`.
- **removal-requires-owner-variable**: Guardian list changes if sender is owner variable.

## Versions
- **v1**: conformant to specification.
- **v2**: all external methods always revert.
- **v3**: all external methods have no code.
- **v4**: all external methods revert when they should and have no other code.
- **v5**: all external always revert and have no other code.
- **v6**: guardian status isn't checked (all addresses behave as guardians).
- **v7**: owner status isn't checked (all addresses behave as owners).
- **v8**: recovery state isn't checked.
- **v9**: guardian threshold isn't checked.
- **v10**: guardian threshold is always `0`.
- **v11**: external calls are to the owner.
- **v12**: external calls are to `address(0)`.
- **v13**: external calls are to an address stored in a constant, which is `address(0)`.
- **v14**: the owner is always treated as a guardian.
- **v15**: all guardians are always treated as owners.
- **v16**: only guardians can call `executeExternalTx`.
- **v17**: the initial owner is a guardian at construction.

## Verification data

- [Ground truth](ground-truth.csv)
- [Solcmc/z3](solcmc-z3.csv)
- [Solcmc/Eldarica](solcmc-eld.csv)
- [Certora](certora.csv)

## Experiments
### SolCMC
#### Z3
#### Eldarica
### Certora
