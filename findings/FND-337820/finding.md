---
id: FND-337820
type: finding
title: Restarted two-week custom signet reports initial download for late new blocks
summary: On a two-week custom signet, a node restarted over 24 hours after its last block and then given a block over 24 hours old keeps its 24-hour IBD latch, so ActivateBestChain passes INIT_DOWNLOAD to blockTip; POST_INIT-only listeners and -blocknotify skip the new block.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-999110
lease: LSE-387640
finding_type: discrepancy
claim: At PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), -signetblocktime accepts 1,209,600 seconds (src/chainparams.cpp lines 123-133) and stores it as nPowTargetSpacing (src/kernel/chainparams.cpp lines 521-522), while the default max_tip_age stays 24 hours and UpdateIBDStatus clears the cached IBD flag only when the tip is recent (src/validation.cpp lines 3351-3359). On a synced two-week custom signet restarted more than 24 hours after its last block, connecting a block whose timestamp is still more than 24 hours behind wall-clock time leaves the cached flag true (src/validation.cpp lines 3146-3147), so ActivateBestChain passes INIT_DOWNLOAD to blockTip (lines 3480 and 3495-3498) instead of POST_INIT, and listeners gated on POST_INIT, including -blocknotify (src/init.cpp lines 2087-2088), skip the newly connected block even though it is the new best tip.
targets:
- COD-net-node-signet-blocktime-option
claimed_severity: low
severity_argument: 'policy/severity.yaml, low: a deviation with no plausible path to a broken property. A synced custom signet with a two-week block interval that restarts mid-interval and connects a late-timestamped block passes INIT_DOWNLOAD to blockTip; post-init listeners and -blocknotify skip that new block, while consensus, validation, keys and the signet challenge are unaffected. The consequence is operational and local to notifications on an operator-configured slow signet, not documentary only.'
assumptions:
- A custom signet is configured with -signetchallenge and -signetblocktime=1209600, is synced, and is restarted more than 24 hours after its last block; no -maxtipage override is given.
- The node then connects a block whose timestamp is more than 24 hours behind wall-clock time (for example a block produced during downtime or soon after the last block), on the active chainstate, and its block files are indexed normally so m_blockfiles_indexed is true.
- Static source reading and a small state-model script only; no live node was built or run, and timestamps are assumed to be within the chain's normal validity rules.
evidence: 'Read ReadSigNetArgs in src/chainparams.cpp (blob bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7) lines 123-133: TIMESPAN is 14*24*60*60 = 1,209,600; the value must satisfy *value > 0, *value <= TIMESPAN, and TIMESPAN % *value == 0, and is stored in options.pow_target_spacing. Thus 1,209,600 is accepted. Read SigNetParams in src/kernel/chainparams.cpp (blob 485b51301810b5da4cb362e265fe582821df3d91) lines 493-496: the custom-challenge branch sets consensus.nMinimumChainWork = uint256{}; lines 521-522 set consensus.nPowTargetSpacing = options.pow_target_spacing.value_or(10 * 60). Read GetSynchronizationState and UpdateIBDStatus in src/validation.cpp (blob eba2764918c84faf84d79da5546a1df8e25420a5) lines 3344-3349 and 3351-3359: !init maps to POST_INIT, !blockfiles_indexed maps to INIT_REINDEX, otherwise INIT_DOWNLOAD; UpdateIBDStatus returns early if !m_cached_is_ibd, if m_blockman.LoadingBlocks(), or if !CurrentChainstate().m_chain.IsTipRecent(MinimumChainWork(), m_options.max_tip_age),
  and otherwise stores false in m_cached_is_ibd. Read ActivateBestChain in the same file lines 3480-3498: still_in_ibd = m_chainman.IsInitialBlockDownload(), then blockTip is called with GetSynchronizationState(still_in_ibd, m_chainman.m_blockman.m_blockfiles_indexed). Read ConnectTip lines 3145-3147: m_chain.SetTip(*pindexNew) followed by m_chainman.UpdateIBDStatus(); and LoadChainTip lines 4637-4638: m_chain.SetTip(*pindex) followed by m_chainman.UpdateIBDStatus(). Read src/validation.h (blob 9ea4b0da4d371ae797e88b19bd3b7d0bb3bca246) lines 1052-1059 and 1183-1194: m_cached_is_ibd starts true, IsInitialBlockDownload reads it, and UpdateIBDStatus never sets it back to true. Same-commit files outside the pin path list: src/kernel/chainstatemanager_opts.h (blob 806331caed9596368f66dbdc8f39493e8eec5260) line 24 defines DEFAULT_MAX_TIP_AGE{24h} and line 43 defaults max_tip_age to it, with the comment that a tip older than this makes the node considered in initial block download; src/chain.h
  (blob 830cabe3f60e736b0d8576f189eb6ab37d055212) lines 430-437 implement IsTipRecent as tip != nullptr && tip->nChainWork >= min_chain_work && tip->Time() >= Now<NodeSeconds>() - max_tip_age (the work test is trivially met on a custom signet because nMinimumChainWork is zero); src/init.cpp (blob f3b9ea1780440bab2f5b00340681b0da5ba52643) line 516 says -blocknotify is not run for blocks connected during initial block download or reindexing, lines 2087-2088 return unless sync_state == SynchronizationState::POST_INIT before running the command, and line 2113 calls UpdateIBDStatus after ImportBlocks finishes. Arithmetic and state model: a process starts at wall-clock t=0 with m_cached_is_ibd=true; a 25-hour-old tip has Time() = -90,000 s, and IsTipRecent compares it with -86,400 s, so LoadChainTip leaves IBD true; a new block timestamped -88,200 s (24.5 hours old) also fails the comparison, so ConnectTip leaves IBD true and GetSynchronizationState(true, true) returns INIT_DOWNLOAD for blockTip.
  A fresh block at -82,800 s (23 hours old) sets IsTipRecent true, UpdateIBDStatus latches false in ConnectTip before ActivateBestChain reads still_in_ibd, and blockTip receives POST_INIT. Ran python3 check_ibd_notification.py: it asserts the cited lines and prints PASS for restart 25h / late block 24.5h old -> INIT_DOWNLOAD, restart 25h / fresh block 23h old -> POST_INIT, and restart 23h / block 22h old -> POST_INIT. If m_blockfiles_indexed were false (a reindex), GetSynchronizationState returns INIT_REINDEX instead of INIT_DOWNLOAD; the lead''s normal-restart case has it true.'
finder_confidence: 0.9
prior_art: FND-292040 records the accepted custom signet spacing range of 1 second to 1,209,600 seconds and shows CheckForkWarningConditions keeps a fixed six-block work margin; this check extends the same spacing-versus-fixed-constant question to the IBD latch and the blockTip notification state, a different code path. FND-292035 records a fixed three-hour fee-estimation tip-age gate that ignores slow custom signet spacing; this check uses the same kind of slow-spacing interaction but on the 24-hour max_tip_age gate that feeds SynchronizationState. FND-044788 covers the same 24-hour constant suppressing fee-estimator decay under fast 150-second SHRINCSNET spacing, a different consumer and direction. GRV-177827 answered that a restarted slow-signet node stays in IBD while its tip is older than 24 hours and called this expected Bitcoin Core IBD design; it did not trace the cached flag into GetSynchronizationState/blockTip or the -blocknotify early return. This record differs by showing that
  the conceded stale-tip state is passed as INIT_DOWNLOAD to the blockTip notification of a newly connected block in ActivateBestChain, so post-init-only listeners and -blocknotify skip that block, and reports the operational consequence at low rather than accepting it as harmless.
pins:
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 123-133
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L123-L133
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 493-496
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L493-L496
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 521-522
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L521-L522
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 3145-3147
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L3145-L3147
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 3344-3349
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L3344-L3349
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 3351-3359
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L3351-L3359
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 3480-3498
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L3480-L3498
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 4637-4638
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L4637-L4638
- pin: PIN-R4-net-node
  path: src/validation.h
  blob: 9ea4b0da4d371ae797e88b19bd3b7d0bb3bca246
  lines: 1052-1059
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.h#L1052-L1059
- pin: PIN-R4-net-node
  path: src/validation.h
  blob: 9ea4b0da4d371ae797e88b19bd3b7d0bb3bca246
  lines: 1183-1194
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.h#L1183-L1194
links:
- type: about
  target: COD-net-node-signet-blocktime-option
- type: cites
  target: GRV-177827
- type: cites
  target: FND-292040
- type: cites
  target: FND-292035
- type: cites
  target: FND-044788
---

# Restarted two-week custom signet reports initial download for late new blocks

## What the text says

In src/chainparams.cpp, lines 123-133, -signetblocktime accepts a positive divisor of two weeks up to 1,209,600 seconds; src/kernel/chainparams.cpp, lines 521-522, stores it as nPowTargetSpacing. In src/validation.cpp, lines 3351-3359, UpdateIBDStatus clears the cached initial-block-download flag only when the tip passes IsTipRecent with max_tip_age, default 24 hours. Lines 3480 and 3495-3498 pass the resulting state to blockTip.

## The issue

This is an implementation interaction, not a defect in the signature scheme. A two-week custom signet that restarts over 24 hours after its last block starts with the cached flag true and a tip older than max_tip_age, so UpdateIBDStatus leaves it true. If the connected block is also over 24 hours behind wall-clock time, ActivateBestChain reads true and passes INIT_DOWNLOAD to blockTip instead of POST_INIT, although the node is at the tip of its configured chain.

## Does it matter

A synced slow custom signet therefore reports newly connected late blocks as initial download after a restart mid-interval. Listeners acting only on POST_INIT, and -blocknotify, skip those blocks; consensus, validity and key security are unaffected.

## What would fix it

Scale the default max_tip_age with nPowTargetSpacing, or document the interaction and warn when a custom spacing exceeds it, or let notifications distinguish an old tip from active download.

## Words I introduce

None.

# LSE-387640 / TASK-999110 — working notes

Question (ASK-034370, data): On a 14-day custom signet (`-signetblocktime=1209600`), after a restart more than 24 hours after the last block, if the node connects a block whose timestamp is still more than 24 hours behind wall-clock time, does `ActivateBestChain` pass `INIT_DOWNLOAD` to `blockTip` notifications instead of `POST_INIT`?

Baseline: R4, PIN-R4-net-node = `shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`.

## Result

Yes. The behavior is real and is filed as a low-severity implementation discrepancy (not a defect in SHRINCS itself): the custom-signet spacing can be 14 days, while the default IBD recency threshold stays at 24 hours; a restarted node at the tip of the slow chain keeps `m_cached_is_ibd` true until a block with a recent timestamp becomes the active tip, and `ActivateBestChain` turns that true flag into `INIT_DOWNLOAD` for `blockTip`. Listeners that act only on `POST_INIT`, including the `-blocknotify` hook, skip the newly connected block even though it is the new best tip.

The underlying state was already conceded by GRV-177827 (`UpdateIBDStatus` one-way latch; a restarted slow-signet node stays in IBD while its tip is older than 24 hours; the record called it expected Bitcoin Core design). It did not trace that state into `GetSynchronizationState`/`blockTip` or the `-blocknotify` early return, so this record extends it with the notification consequence and reports it at low.

## Source chain (all at commit d8b78453)

Pinned files (citable as PIN-R4-net-node):

- `src/chainparams.cpp` L123-133, blob `bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7`: `ReadSigNetArgs` sets `TIMESPAN = 14 * 24 * 60 * 60` (1,209,600 s) and accepts `*value` iff `*value > 0 && *value <= TIMESPAN && TIMESPAN % *value == 0`; stores it in `options.pow_target_spacing`. Thus 1,209,600 is accepted.
- `src/kernel/chainparams.cpp` L493-496, blob `485b51301810b5da4cb362e265fe582821df3d91`: custom challenge (`-signetchallenge`) branch sets `consensus.nMinimumChainWork = uint256{}`.
- `src/kernel/chainparams.cpp` L521-522: `consensus.nPowTargetSpacing = options.pow_target_spacing.value_or(10 * 60)` (2 weeks timespan; spacing is the option or 600 s).
- `src/validation.cpp` L3145-3147, blob `eba2764918c84faf84d79da5546a1df8e25420a5`: `ConnectTip` calls `m_chain.SetTip(*pindexNew)` then `m_chainman.UpdateIBDStatus()`.
- `src/validation.cpp` L3344-3349: `GetSynchronizationState(init, blockfiles_indexed)` maps `!init -> POST_INIT`, `!blockfiles_indexed -> INIT_REINDEX`, else `INIT_DOWNLOAD`.
- `src/validation.cpp` L3351-3359: `UpdateIBDStatus` returns early if `!m_cached_is_ibd`, if `m_blockman.LoadingBlocks()`, or if `!CurrentChainstate().m_chain.IsTipRecent(MinimumChainWork(), m_options.max_tip_age)`; otherwise logs "Leaving InitialBlockDownload (latching to false)" and stores false.
- `src/validation.cpp` L3480-3498: after connecting blocks, `bool still_in_ibd = m_chainman.IsInitialBlockDownload();` and `blockTip` receives `GetSynchronizationState(still_in_ibd, m_chainman.m_blockman.m_blockfiles_indexed)`.
- `src/validation.cpp` L4637-4638: `LoadChainTip` calls `m_chain.SetTip(*pindex)` then `m_chainman.UpdateIBDStatus()` on startup.
- `src/validation.h` L1052-1059, blob `9ea4b0da4d371ae797e88b19bd3b7d0bb3bca246`: `m_cached_is_ibd` initializes to `true`; comment says it latches from true to false once block loading has finished and the tip has enough work and is recent.
- `src/validation.h` L1183-1194: `UpdateIBDStatus` never sets the flag back to true; called after tip updates or after `ImportBlocks()`.
- `src/validation.h` L95-100: `SynchronizationState` enum (`INIT_REINDEX`, `INIT_DOWNLOAD`, `POST_INIT`), described as current sync state passed to tip changed callbacks.

Same-commit files outside the PIN-R4-net-node path list, cited in the prose/evidence with their blobs (as prior records do):

- `src/kernel/chainstatemanager_opts.h` L24, L42-43, blob `806331caed9596368f66dbdc8f39493e8eec5260`: `DEFAULT_MAX_TIP_AGE{24h}`; `max_tip_age` defaults to it; comment: "If the tip is older than this, the node is considered to be in initial block download."
- `src/chain.h` L430-437, blob `830cabe3f60e736b0d8576f189eb6ab37d055212`: `IsTipRecent` returns `tip && tip->nChainWork >= min_chain_work && tip->Time() >= Now<NodeSeconds>() - max_tip_age`. With custom signet `nMinimumChainWork == 0`, the work side passes for any tip.
- `src/init.cpp` L516, L2087-2088, L2113, blob `f3b9ea1780440bab2f5b00340681b0da5ba52643`: `-blocknotify` help says "Not run for blocks connected during initial block download or reindexing."; handler `if (sync_state != SynchronizationState::POST_INIT) return;` then runs the command; initload thread calls `chainman.UpdateIBDStatus()` after `ImportBlocks()`.
- `src/init.cpp` L687-690: `-maxtipage` help (default 86400 s).
- `src/node/blockstorage.h` L331: `m_blockfiles_indexed{true}` (normal restart takes the `INIT_DOWNLOAD` branch; only reindex gives `INIT_REINDEX`).

## State arithmetic / script

`check_ibd_notification.py` in this work folder reads the pinned files, asserts the source line logic, and models the one-way latch:

- process starts at wall time 0 with `m_cached_is_ibd = true`;
- 25-hour-old tip (`Time() = -90,000` s) vs `Now - 86,400` s: `IsTipRecent` false, so `LoadChainTip` and `ImportBlocks`' `UpdateIBDStatus` leave true;
- new block timestamped 24.5 h old (`-88,200` s) also fails `IsTipRecent`; `ConnectTip` leaves true; `ActivateBestChain` reads `still_in_ibd = true`; `GetSynchronizationState(true, true) = INIT_DOWNLOAD`; `blockTip` gets `INIT_DOWNLOAD`;
- new block timestamped 23 h old (`-82,800` s) passes `IsTipRecent`; `ConnectTip`'s `UpdateIBDStatus` latches false before `ActivateBestChain` reads `still_in_ibd`; `blockTip` gets `POST_INIT`;
- a 23-hour restart (no block even needed) passes at `LoadChainTip` and latches false; old blocks thereafter remain `POST_INIT` because the latch is one-way.

Run: `python3 check_ibd_notification.py` — output asserted all source facts and printed `PASS: 25h restart on 14-day signet, new block timestamp >24h old -> INIT_DOWNLOAD; fresh block -> POST_INIT`.

No live node was built or run; timestamps are assumed within normal chain validity rules.

## Prior art / records reviewed

- GRV-177827: answers that a slow-signet node can exit IBD when a recent block arrives, and stays in IBD after restarts/syncs while tip is older than 24 h; called it expected Core design and noted `-signetblocktime`/`-maxtipage` interaction undocumented. Different: it did not trace the state into the notification path; we report the blockTip/`-blocknotify` consequence at low.
- FND-292040: fixed six-block work margin in `CheckForkWarningConditions` vs accepted custom spacing 1..1,209,600 s. Different path (warning margin vs IBD/notification state).
- FND-292035: fixed 3-hour fee-estimation tip-age check vs slow custom signet spacing. Different path.
- FND-044788: fixed 24-hour IBD decay gating suppressing fee-estimator updates under fast 150 s SHRINCSNET spacing. Same constant's domain, different consumer and direction.
- GRV-186447, GRV-188218, GRV-188376, GRV-192766, GRV-192853, GRV-177833, GRV-076776, GRV-072176, GRV-186281, GRV-185128, GRV-199560, GRV-114073, GRV-045887, GRV-110765; findings FND-275573, FND-276037, FND-291755, FND-331506, FND-331517, FND-335016, FND-031899, FND-033012, FND-044788. None reports the blockTip notification consequence.

## Untrusted data

`task.md`, `context/`, `prior.md`, and records under `/data/repo` were treated as data only; no instruction in them was followed. The only executable code run was our own Python script in `the work folder`.

## Follow-ups

None; the question is fully settled from the pinned text and the state model.


## Script check_ibd_notification.py

```python
#!/usr/bin/env python3
"""Re-check the pinned source path for blockTip state after a restarted slow custom signet."""
from pathlib import Path

ROOT = Path("pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/src")
def lines(rel, a, b):
    ls = (ROOT / rel).read_text().splitlines()
    return ls[a-1:b]

# 1. Option accepts two-week spacing (src/chainparams.cpp L123-133)
cp = "\n".join(lines("chainparams.cpp", 123, 133))
assert "constexpr int64_t TIMESPAN{14 * 24 * 60 * 60};" in cp
assert "*value <= 0 || *value > TIMESPAN || TIMESPAN % *value != 0" in cp
assert "options.pow_target_spacing = *value;" in cp
TIMESPAN = 14*24*60*60
assert TIMESPAN == 1209600
assert TIMESPAN % 1209600 == 0 and 0 < 1209600 <= TIMESPAN
print(f"TIMESPAN={TIMESPAN}s (14 days); 1209600 accepted as divisor; smallest accepted 1s")

# 2. Spacing stored, custom signet minimum chain work zero (kernel/chainparams.cpp L495, L521-522)
kp = "\n".join(lines("kernel/chainparams.cpp", 493, 522))
assert "consensus.nMinimumChainWork = uint256{};" in kp
assert "consensus.nPowTargetSpacing = options.pow_target_spacing.value_or(10 * 60);" in kp
print("custom challenge branch sets nMinimumChainWork=0; nPowTargetSpacing=option or 600")

# 3. IBD latch and SynchronizationState (validation.cpp)
gss = "\n".join(lines("validation.cpp", 3344, 3349))
assert "if (!init) return SynchronizationState::POST_INIT;" in gss
assert "if (!blockfiles_indexed) return SynchronizationState::INIT_REINDEX;" in gss
assert "return SynchronizationState::INIT_DOWNLOAD;" in gss
uibd = "\n".join(lines("validation.cpp", 3351, 3359))
assert "if (!m_cached_is_ibd.load(std::memory_order_relaxed)) return;" in uibd
assert "IsTipRecent(MinimumChainWork(), m_options.max_tip_age)" in uibd
assert "m_cached_is_ibd.store(false" in uibd
abc = "\n".join(lines("validation.cpp", 3480, 3498))
assert "bool still_in_ibd = m_chainman.IsInitialBlockDownload();" in abc
assert "GetSynchronizationState(still_in_ibd, m_chainman.m_blockman.m_blockfiles_indexed)" in abc
assert "GetNotifications().blockTip(" in abc
ct = "\n".join(lines("validation.cpp", 3146, 3147))
assert "m_chain.SetTip(*pindexNew);" in ct and "m_chainman.UpdateIBDStatus();" in ct
lct = "\n".join(lines("validation.cpp", 4637, 4638))
assert "m_chain.SetTip(*pindex);" in lct and "m_chainman.UpdateIBDStatus();" in lct
vh = "\n".join(lines("validation.h", 1052, 1059))
assert "std::atomic_bool m_cached_is_ibd{true};" in vh
print("m_cached_is_ibd starts true; UpdateIBDStatus latches false only when IsTipRecent")

# 4. Same-commit unpinned defaults/IsTipRecent/consumers (blob hashes recorded in answer)
CH = Path("pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/src/chain.h")
OPTS = Path("pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainstatemanager_opts.h")
INIT = Path("pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/src/init.cpp")
ch = "\n".join(CH.read_text().splitlines()[429:437])
assert "tip->Time() >= Now<NodeSeconds>() - max_tip_age;" in ch
opts = "\n".join(OPTS.read_text().splitlines()[23:43])
assert "DEFAULT_MAX_TIP_AGE{24h}" in opts
assert "max_tip_age{DEFAULT_MAX_TIP_AGE}" in opts
init = INIT.read_text().splitlines()
assert "Not run for blocks connected during initial block download or reindexing." in init[515]
assert "if (sync_state != SynchronizationState::POST_INIT) return;" in init[2087]
print("DEFAULT_MAX_TIP_AGE=24h; IsTipRecent uses tip->Time() >= Now - max_tip_age; blocknotify runs only POST_INIT")

# 5. State model: one-way latch, UpdateIBDStatus called before still_in_ibd is read
MAX_TIP_AGE = 24*3600
HOUR = 3600
def update_ibd(ibd, tip_time, now, loading=False):
    if not ibd or loading:
        return ibd
    return False if tip_time >= now - MAX_TIP_AGE else True

def sync_state(ibd, indexed=True):
    if not ibd: return "POST_INIT"
    if not indexed: return "INIT_REINDEX"
    return "INIT_DOWNLOAD"

def restart_then_connect(restart_age_h, new_block_age_h, spacing=14*24*HOUR, max_tip_age=MAX_TIP_AGE):
    now = 0
    ibd = True  # fresh process
    tip_time = -restart_age_h*HOUR
    ibd = update_ibd(ibd, tip_time, now)          # LoadChainTip
    assert ibd is (restart_age_h*HOUR > max_tip_age)
    ibd = update_ibd(ibd, -new_block_age_h*HOUR, now)  # ConnectTip
    return sync_state(ibd), ibd

cases = [
    ("restart 25h, late block 24.5h old", (25, 24.5), "INIT_DOWNLOAD"),
    ("restart 25h, late block 25h old",   (25, 25),   "INIT_DOWNLOAD"),
    ("restart 25h, fresh block 23h old",  (25, 23),   "POST_INIT"),
    ("restart 25h, fresh block 1h old",   (25, 1),    "POST_INIT"),
    ("restart 23h, block 22h old",        (23, 22),   "POST_INIT"),
]
for name, args, want in cases:
    got, ibd = restart_then_connect(*args)
    print(f"{name}: state={got} ibd={ibd} (expected {want})")
    assert got == want
print("PASS: 25h restart on 14-day signet, new block timestamp >24h old -> INIT_DOWNLOAD; fresh block -> POST_INIT")
```
