---
id: FND-334864
type: finding
title: Wallet cannot delete a sending address-book entry for an owned P2MR address
summary: A watched P2MR descriptor address has IsMine true. SetAddressBookWithDB accepts it as a sending entry, but DelAddressBookWithDB returns false for every IsMine address, so that sending entry cannot be removed through the wallet although the code says sending entries retain no data.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-29'
updated: '2026-12-29'
license: MIT
baseline: R4
task: TASK-997749
lease: LSE-384358
finding_type: impl-bug
claim: In shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a, CWallet::SetAddressBookWithDB (src/wallet/wallet.cpp lines 2519-2552) writes a sending address-book entry for a watched P2MR descriptor destination whose script makes IsMine true, while CWallet::DelAddressBookWithDB (lines 2568-2579) refuses every IsMine destination and returns false, leaving that sending entry in memory and in the wallet database across restarts.
targets:
- COD-net-node-p2mr-extract-destination
claimed_severity: low
severity_argument: 'Low under the policy row for a deviation with no plausible path to a broken property: a caller can create a sending address-book entry for an IsMine destination, including a watched P2MR address, but CWallet::DelAddressBookWithDB refuses every IsMine address and returns false, so the entry persists across restarts. The code''s own comment says sending addresses have no data that needs to be kept and its log calls this unsupported and asks for a bug report. No funds, signing keys, consensus validity or P2MR spend rule is affected; the defect is local wallet address-book state. It is not informational because the wallet permits an entry it cannot delete and returns an early failure on a valid deletion request.'
assumptions:
- The wallet is a watch-only descriptor wallet (WALLET_FLAG_DISABLE_PRIVATE_KEYS) with an addr(<bech32m P2MR address>) descriptor imported so no existing address-book entry blocks adding it; internal=true is a concrete route because AddWalletDescriptor skips the address-book write for internal descriptors (wallet.cpp lines 3857-3863).
- A sending address-book entry for the same P2MR destination is then created by CWallet::SetAddressBook(..., AddressPurpose::SEND) or SetAddressBookWithDB, which write NAME and PURPOSE for any valid destination.
- The watched P2MR script is in DescriptorScriptPubKeyMan::m_map_script_pub_keys, so CWallet::IsMine(GetScriptForDestination(WitnessUnknown{2,32 bytes})) is true.
- Static source reading at commit d8b78453361927175ce9c3c4465bd9294659f26a; no node or wallet binary was built or run.
evidence: 'Pinned files at PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a): src/addresstype.cpp blob e5bec305fcb0850a8423d3eccf5629d5b63882e7 L94-99 maps WITNESS_V2_P2MR to WitnessUnknown{2, vSolutions[0]}; L152-155 rebuilds the script with EncodeOP_N(version) plus the witness program. src/script/descriptor.cpp blob 211ccc956cbdcd119b8f505ec252b3ea9e0a23db L2549-2556 parses addr() to AddressDescriptor and L1164-1173 makes its script with GetScriptForDestination. Unpinned files at the same commit, cited by path, line and blob: src/wallet/wallet.cpp blob 40fc833c723822f8c7a14c29a64e7f84929a5f23 L1679-1683 IsMine(dest)=IsMine(GetScriptForDestination(dest)); L2519-2552 SetAddressBookWithDB records the label and optional purpose and writes purpose and name for any destination without an IsMine refusal; L2568-2579 DelAddressBookWithDB returns false on IsMine(address) with the NOT SUPPORTED log; L3857-3863 AddWalletDescriptor writes an address-book entry only when
  !internal. src/wallet/scriptpubkeyman.cpp blob 436a518183bf12b6c02d820506c3dff622119fcd L973-977 DescriptorScriptPubKeyMan::IsMine is m_map_script_pub_keys.contains(script). src/wallet/rpc/backup.cpp blob f785a603cc904037891b452acb78329681ae620d L203-206 requires active descriptors to be ranged, L252-256 requires private keys disabled for a keyless import. src/wallet/walletdb.cpp blob 05360a7a290e3e931447cdb619f6e0f87f2d1c0e L932-957 reloads NAME and PURPOSE keys through DecodeDestination, so an unerased entry persists. Ran python3 verify_p2mr_delete.py (output in verify_p2mr_delete.out); it asserts every quoted line and recomputes the ten blob hashes, and its wallet-level model shows a watched P2MR SEND entry accepted and DelAddressBookWithDB returning false with the entry still present. Direct callers search shows DelAddressBook is reached through interfaces.cpp; there is no RPC deletion command.'
finder_confidence: 0.86
prior_art: GRV-184777 establishes that IsValidDestination passes every WitnessUnknown destination, GRV-089503 records the owned-address refusal of DelAddressBookWithDB on the setlabel/change path, and FND-304813 covers a P2MR addr() external-signer activation path using wallet.cpp. None traces a sending address-book entry for an IsMine P2MR destination that the wallet accepts in SetAddressBookWithDB and then refuses to delete in DelAddressBookWithDB; this check extends the P2MR destination and watched-address results to that deletion path. GRV-185030 and GRV-185547 show P2MR address-book entries persist and setlabel works, but neither examines deletion of an owned sending entry.
pins:
- pin: PIN-R4-net-node
  path: src/addresstype.cpp
  blob: e5bec305fcb0850a8423d3eccf5629d5b63882e7
  lines: 94-99
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/addresstype.cpp#L94-L99
- pin: PIN-R4-net-node
  path: src/addresstype.cpp
  blob: e5bec305fcb0850a8423d3eccf5629d5b63882e7
  lines: 152-155
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/addresstype.cpp#L152-L155
- pin: PIN-R4-net-node
  path: src/script/descriptor.cpp
  blob: 211ccc956cbdcd119b8f505ec252b3ea9e0a23db
  lines: 1164-1173
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/descriptor.cpp#L1164-L1173
- pin: PIN-R4-net-node
  path: src/script/descriptor.cpp
  blob: 211ccc956cbdcd119b8f505ec252b3ea9e0a23db
  lines: 2549-2556
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/descriptor.cpp#L2549-L2556
links:
- type: about
  target: COD-net-node-p2mr-extract-destination
- type: cites
  target: GRV-184777
- type: cites
  target: GRV-089503
- type: cites
  target: FND-304813
- type: cites
  target: GRV-185030
- type: cites
  target: GRV-185547
---

# Wallet cannot delete a sending address-book entry for an owned P2MR address

## What the text says

ExtractDestination maps a P2MR output to WitnessUnknown{2, program} and GetScriptForDestination rebuilds the OP_2 plus 32-byte program script (src/addresstype.cpp, lines 94-99 and 152-155). A watched addr() descriptor stores that script in the descriptor script map, so IsMine returns true (src/wallet/scriptpubkeyman.cpp, lines 973-977). SetAddressBookWithDB writes the name and purpose for any destination (src/wallet/wallet.cpp, lines 2519-2552), while DelAddressBookWithDB returns false whenever IsMine(address) is true (src/wallet/wallet.cpp, lines 2568-2579).

## The issue

This finding concerns the node wallet's address-book API, not the SHRINCS signature scheme. The wallet accepts a sending address-book entry for an IsMine destination, including a watched P2MR descriptor address, but its deletion function refuses every IsMine destination. The comment at lines 2573-2574 says sending addresses keep no data needing retention, and the refusal logs that this is not supported and asks for a bug report, yet the function returns false and leaves the entry in memory and on disk.

## Does it matter

A caller that creates a sending entry for a watched or otherwise owned P2MR address, such as a non-ranged internal descriptor import leaving no existing entry, cannot remove it through CWallet::DelAddressBook; the entry remains after restart. No funds, signing keys or consensus rule are affected, so this is a local wallet-state defect.

## What would fix it

Permit deletion of sending-purpose entries for IsMine destinations while retaining the owned-receive refusal, or prevent SetAddressBook from creating a sending entry that DelAddressBookWithDB will refuse.

## Words I introduce

watched: a script the wallet tracks as IsMine without holding a signing key. descriptor script map: the descriptor key manager's set of scriptPubKeys checked by IsMine. sending entry: an address-book record whose purpose is SEND.

# LSE-384358 — worked notes

## Lead (untreated as data)

Question ASK-033283 / TASK-997749, baseline R4, target `COD-net-node-p2mr-extract-destination`:

> Can a watched P2MR address be deleted from the address book? `CWallet::DelAddressBookWithDB` refuses and returns false when `IsMine(address)` is true. If an address book entry for a watched P2MR descriptor address is added as a send contact, does the deletion path refuse to delete it because `IsMine(WitnessUnknown{2, 32-byte program})` is true, leaving the contact in place even when removal is requested?

## Answer

Yes for a sending address-book entry on a watched P2MR address, and the refusal prevents deletion at the wallet API. This is an implementation defect in the pinned node wallet at commit `d8b78453361927175ce9c3c4465bd9294659f26a` (`PIN-R4-net-node`), reported as a low-severity finding. It is not a defect in the SHRINCS signature scheme. This revision rests only on wallet-level behavior and does not rely on any out-of-scope client component.

## Pinned and same-commit source checked

Pinned (`sources.txt`, PIN-R4-net-node), blobs recomputed with `git hash-object`:
- `src/addresstype.cpp` blob `e5bec305fcb0850a8423d3eccf5629d5b63882e7`
  - L94-99: `TxoutType::WITNESS_V2_P2MR` -> `WitnessUnknown{2, vSolutions[0]}`, returns true.
  - L152-155: `CScriptVisitor` for `WitnessUnknown` rebuilds `EncodeOP_N(version)` + witness program.
- `src/script/descriptor.cpp` blob `211ccc956cbdcd119b8f505ec252b3ea9e0a23db`
  - L2549-2556: top-level `addr(...)` parses to `AddressDescriptor`.
  - L1164-1173: `AddressDescriptor::MakeScripts` returns `GetScriptForDestination(m_destination)`; `IsSolvable()` false.

Same commit, not in the 55-file pin manifest (read and recorded by blob/line in prose, as earlier accepted records do):
- `src/wallet/wallet.cpp` blob `40fc833c723822f8c7a14c29a64e7f84929a5f23`
  - L1679-1683: `CWallet::IsMine(const CTxDestination&)` = `IsMine(GetScriptForDestination(dest))`.
  - L2519-2552: `SetAddressBookWithDB` labels the record, writes the requested purpose and name for any valid destination, and returns true; it has no `IsMine` refusal.
  - L2568-2579: `DelAddressBookWithDB` checks `if (IsMine(address))` and returns false with log `NOT SUPPORTED. Please report this bug!` The preceding comment (L2573-2574) distinguishes deleting receiving addresses (data retention concern) from sending addresses ("This isn't a problem for sending addresses because they don't have any data that needs to be kept").
  - L3857-3863: `AddWalletDescriptor` writes an address-book `RECEIVE` entry for non-ranged descriptors only when `!internal`. An `internal=true` import therefore leaves no entry.
- `src/wallet/scriptpubkeyman.cpp` blob `436a518183bf12b6c02d820506c3dff622119fcd`
  - L973-977: `DescriptorScriptPubKeyMan::IsMine(script)` = `m_map_script_pub_keys.contains(script)`.
  - TopUpWithDB (L1110-1169) adds expanded scripts and calls `m_storage.TopUpCallback(new_spks, this)`, which fills `CWallet::m_cached_spks` (wallet.cpp L4560-4565). Thus an imported `addr(<P2MR>)` descriptor makes the destination's script IsMine.
- `src/wallet/rpc/backup.cpp` blob `f785a603cc904037891b452acb78329681ae620d` L203-206 (active descriptors must be ranged) and L252-256 (keyless descriptors require a private-key-disabled wallet); L218-222 (internal descriptor may not have a label).
- `src/wallet/walletdb.cpp` blob `05360a7a290e3e931447cdb619f6e0f87f2d1c0e` L932-957: reloads NAME/PURPOSE records through `DecodeDestination`; because `DelAddressBookWithDB` returns before erasing them, the entry reloads after restart. P2MR entry survival already shown by GRV-185030.

## Reachable scenario

1. Watch-only descriptor wallet (`WALLET_FLAG_DISABLE_PRIVATE_KEYS`) imports `addr(<bech32m P2MR address>)` with `internal=true` (or any route leaving no existing address-book entry). `AddWalletDescriptor` skips the address-book write, but the script is placed in the descriptor's script map and wallet cache.
2. A caller adds the same address as a sending entry with `CWallet::SetAddressBook(..., AddressPurpose::SEND)` or `SetAddressBookWithDB`. The wallet writes the label and `purpose=SEND` and returns true; nothing rejects it because `IsMine(dest)` is true.
3. `IsMine(WitnessUnknown{2, 32-byte program})` is true because `GetScriptForDestination` reconstructs the exact `OP_2 <32 bytes>` script stored in the descriptor map.
4. The caller deletes the sending entry with `CWallet::DelAddressBook`, which reaches `DelAddressBookWithDB`. That function returns false because `IsMine(address)` is true, before erasing NAME or PURPOSE; the entry stays in memory, remains in the wallet database, and reloads after restart.

## Why a finding rather than null/already-reported

The behaviour is not merely untested or harmless: the wallet accepts creation of a sending address-book entry for an IsMine destination and then refuses its deletion, returning an early false from a valid deletion request. The wallet's own comment says sending addresses retain no data needing deletion protection, and the log calls the IsMine branch unsupported and asks for a bug report. Applying the severity rows, this is `low` (a deviation with no plausible path to a broken security/interoperability property), not `informational` (which is for absent documentation/tests).

Prior records:
- `GRV-184777`: every WitnessUnknown passes IsValidDestination; not about address-book deletion.
- `GRV-089503`: on the same commit, documents that `DelAddressBookWithDB` refuses owned addresses on the setlabel/change path. It does not cover a sending entry for an IsMine destination accepted by `SetAddressBookWithDB` and then refused by `DelAddressBookWithDB`.
- `FND-304813`: external-signer activation of non-ranged P2MR addr() descriptors; different path.
- `GRV-185030`, `GRV-185547`: P2MR address-book persistence and setlabel; no deletion of an owned sending entry.

No existing record states the same defect at this place, so `already-reported` is not used.

## Reproduction / arithmetic check

`verify_p2mr_delete.py` (run from this directory) asserts the quoted line content in all files and recomputes the blob hashes. Output saved in `verify_p2mr_delete.out`. Its wallet-level model shows a watched P2MR SEND entry accepted and `del_address_book` returning false with the entry still present.

Run: `python3 verify_p2mr_delete.py`.

## Limits

Static reading and a small Python check only; no wallet/node binary was built or launched, and no real address-book database was created. The path depends on the descriptor import route leaving no pre-existing address-book entry (the internal=true route is verified in source; a non-internal import already creates a RECEIVE entry, and nothing in this check establishes whether a caller would update that entry to SEND). No claim is made about other wallet RPCs or legacy wallets beyond the shared code path.


## Script verify_p2mr_delete.py

```python
import hashlib, pathlib
P = pathlib.Path('pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a')
checks = [
    ('src/addresstype.cpp', 94, 99, ['WITNESS_V2_P2MR', 'WitnessUnknown{2, vSolutions[0]}']),
    ('src/addresstype.cpp', 152, 155, ['EncodeOP_N', 'GetWitnessProgram']),
    ('src/script/descriptor.cpp', 2549, 2556, ['Func("addr"', 'AddressDescriptor']),
    ('src/script/descriptor.cpp', 1164, 1173, ['MakeScripts', 'GetScriptForDestination']),
    ('src/wallet/wallet.cpp', 1679, 1683, ['IsMine(const CTxDestination& dest)', 'GetScriptForDestination(dest)']),
    ('src/wallet/wallet.cpp', 2568, 2579, ['DelAddressBookWithDB', 'if (IsMine(address))', 'return false;', 'NOT SUPPORTED']),
    ('src/wallet/wallet.cpp', 3857, 3863, ['if (!internal)', 'SetAddressBook(dest, label, AddressPurpose::RECEIVE)']),
    ('src/wallet/scriptpubkeyman.cpp', 973, 977, ['DescriptorScriptPubKeyMan::IsMine', 'm_map_script_pub_keys.contains(script)']),
    ('src/qt/addresstablemodel.cpp', 396, 408, ['removeRows', 'rec->type == AddressTableEntry::Receiving', 'delAddressBook', 'return true;']),
    ('src/qt/addresstablemodel.cpp', 349, 367, ['if(type == Send)', 'setAddressBook', 'AddressPurpose::SEND']),
    ('src/wallet/interfaces.cpp', 182, 185, ['delAddressBook', 'DelAddressBook(dest)']),
    ('src/wallet/rpc/backup.cpp', 203, 206, ['Active descriptors must be ranged']),
    ('src/wallet/rpc/backup.cpp', 252, 260, ['DISABLE_PRIVATE_KEYS', 'Cannot import descriptor without private keys']),
]
for f, a, b, need in checks:
    lines = P.joinpath(f).read_text().splitlines()
    text = '\n'.join(lines[a-1:b])
    missing = [s for s in need if s not in text]
    print(f'{f} L{a}-{b}:', 'OK' if not missing else f'MISSING {missing}')
    for i in range(a, b+1):
        print(f'  {i}: {lines[i-1]}')
print('\nBlobs:')
for f in ['src/addresstype.cpp','src/script/descriptor.cpp','src/wallet/wallet.cpp','src/wallet/wallet.h','src/wallet/scriptpubkeyman.cpp','src/qt/addresstablemodel.cpp','src/qt/addressbookpage.cpp','src/wallet/interfaces.cpp','src/wallet/rpc/backup.cpp','src/wallet/walletdb.cpp']:
    b = P.joinpath(f).read_bytes()
    print(f, hashlib.sha1(b'blob %d\0' % len(b) + b).hexdigest())
# Decision model for the stated scenario:
# imported internal addr() descriptor -> no address book entry; added as SEND -> entry label present/purpose SEND
# P2MR destination -> GetScriptForDestination exact script -> descriptor IsMine true -> DelAddressBookWithDB false
# GUI removeRows: type Sending -> calls delAddressBook (returns false ignored) -> returns true
state = {'mine': True, 'entry': {'purpose': 'SEND', 'label': 'x'}, 'is_change': False}
def del_address_book(state):
    if state['mine']:
        return False, state
    return True, {k:v for k,v in state.items() if k != 'entry'}
def remove_rows(state):
    if state['entry']['purpose'] != 'SEND':  # Receiving refused by model
        return False, state
    ok, state2 = del_address_book(state)
    # delAddressBook return value is ignored; removal reports success either way
    return True, state2
ok, state2 = remove_rows(state)
print('\nModel: P2MR watched SEND entry, wallet delete refused, GUI removeRows returns:', ok, 'entry remains:', state2['entry'])
```
