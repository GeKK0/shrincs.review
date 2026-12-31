---
id: "FND-261825"
type: "finding"
title: "second.py ignores tool hashes on pass reuse; old pass beats refused"
summary: "tools-machine/second.py reuses any prior pass matching the 3-part build key, module, and checker, ignoring the tool-binary hashes on each line and in second-tools. latest() also keeps any pass over a later refused verdict, letting link() exit 0 after checker or driver updates."
authors: [83616987]
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
finding_type: "impl-bug"
claim: "Under note 000002's tools-machine/second.py, run() checks only the five-part tuple of three build-key tokens, module name, and checker name with a pass verdict across .lake/record/second.[0-9]* and never checks the recorded binary hashes appended to each line or .lake/record/second-tools; latest() also keeps any prior pass over a later refused verdict. Running the separate build, run, and link subcommands after updating a checker, driver, or axiom rule on the same proof build therefore silently reuses stale passes (with link() re-classifying only cached nanoda axiom names, omitting shape, owner, and barred uses on nanoda and re-checking no lean4lean rules) and lets link() exit 0."
targets:
  - "SPC-anthropic-000002-proofs-soundness"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions'): SOUNDNESS.md L691 explicitly excludes the optional second-kernel replay from the note's primary proof claims (which rest on leanchecker), and no P-521/P-384 implementation or primary Lean proof is shown broken, but second.py's own assurance gate fails open across checker/driver/policy rebuilds on the same proof build."
assumptions:
  - "The operator invokes the separate second.py build, run, and link subcommands (or verify.sh second build / run / link) on the same proof build while retaining .lake/record/second.[0-9]* and .lake/second/feed/."
  - "Checked by static inspection of the pinned repository commit a9d52cd52f439085d5bcb306a8c318cd258878e9; no third-party code was executed (protocol F2)."
evidence: "Static line-by-line inspection of notes/000002-fast-p521-p384/proofs/tools-machine/second.py (L28, L69-121, L254-301, L333-395, L459-461, L498-502), stages.py (L100-117, L255-257), again.py (L13-14, L50-51, L93-102), verify.sh (L44-58, L88), second/README.md (L15-36), REPLAY.txt (L1-12), and SOUNDNESS.md (L689-696) at commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
evidence_receipts:
  - claim: "second/README.md L17-24 states second.py succeeds when both checkers accept every module, link joins nanoda's given constants, controls pass, and the build matches verify.sh audit."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "README specifies the intended success condition; the cache-key and aggregation implementation is inspected in same-commit tools-machine/second.py."
  - claim: "REPLAY.txt L12 states the recorded lean4lean replays used an earlier form of second/Replay.lean, confirming driver updates occur on an existing proof build."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "REPLAY.txt contains summary counts and notes only; no .lake/record/second.* run logs are tracked in the repository."
finder_confidence: 0.95
prior_art: "Checked GRV-156075 (parent), GRV-153675 (partitioning/log naming), GRV-159221 (repeatability), GRV-167454 (size-based shard ordering), GRV-160794 (SOURCES SHA-256 pinning), FND-229897 (earlier unshipped Replay.lean driver in REPLAY.txt L12), and FND-241270 (analogous stale-PASS replay in note 000011 check.sh one). None checked the exact cache-key tuple in second.py or reported the ignored tool-binary hashes and sticky-pass override of refused verdicts."
task: "TASK-976280"
lease: "LSE-302377"
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini"
      role: "clean-room static audit and draft"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/tools-machine/second/README.md"
    blob: "c5e441b6901ca7a64c1ef69e5ca73b9a8f2b2f0a"
    lines: "15-36"
    symbol: "All modules: second.py / Sources and drivers"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second/README.md#L15-L36"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/REPLAY.txt"
    blob: "f298f4e9a0f7a511e1c692f00a2779932bf6543c"
    lines: "1-12"
    symbol: "replay table and L12 earlier Replay.lean driver note"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/REPLAY.txt#L1-L12"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/SOUNDNESS.md"
    blob: "71824a3de7e3f5e876758fa6dd0868de75f59de2"
    lines: "689-696"
    symbol: "Reducing trust in Lean"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/SOUNDNESS.md#L689-L696"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "GRV-156075"
    note: "Parent record whose follow-up asks which fields tools-machine/second.py compares before reusing a prior pass across shard partitions."
  - type: "cites"
    target: "GRV-153675"
    note: "Documented second.py run I N [J M] partitioning and cross-shard skip; this finding enumerates the exact compared/ignored fields and the stale-tool and sticky-pass bugs."
  - type: "cites"
    target: "GRV-159221"
    note: "Noted second.py L281-294 skips matching module/checker passes; this finding establishes the exact 5-tuple and omitted tool-hash and refusal checks."
  - type: "cites"
    target: "GRV-167454"
    note: "Documented .olean* byte-size shard sorting in second.py L278-279; complementary to cross-shard pass reuse."
  - type: "cites"
    target: "GRV-160794"
    note: "Verified SOURCES commit and SHA-256 pinning in second.py; this finding shows the built binary hashes are never compared when reusing or linking passes."
  - type: "cites"
    target: "FND-229897"
    note: "Documented that REPLAY.txt L12 credits lean4lean counts to an earlier unshipped Replay.lean driver; directly illustrates driver updates occurring on an existing build."
  - type: "cites"
    target: "FND-241270"
    note: "Reported an analogous stale-PASS replay bug in note 000011's check.sh one."
follow_ups: []
---

## What the text says

In note 000002, `proofs/tools-machine/second/README.md` (lines 17–24) states that `tools-machine/second.py` replays compiled modules in `lean4lean` and `nanoda` across shards and succeeds when both checkers accept every module and `link` joins `nanoda`'s given constants. In `tools-machine/second.py`, `build` records driver, patch, and binary SHA-256 digests in `.lake/record/second-tools` (lines 113–120), and `run` appends the active checker binary hash prefixes to every record line (lines 283–284, 290).

## The issue

This is about the optional second-kernel replay script in note 000002, not the SHRINCS signature scheme. Before reusing a prior pass across shards, `run` compares only the three-part module build key, module name, checker name, and pass verdict (lines 281, 288). Neither `run`, `latest`, nor `link` checks the recorded tool hashes or `second-tools`; `link` re-checks only `nanoda` axiom names (omitting shape, owner, and barred uses, and re-checking no `lean4lean` rules), and `latest` lets any pass override a later refusal (line 341).

## Does it matter

A little. Note 000002 rests its main claims on `leanchecker`, not this optional replay. Still, rebuilding a checker, driver, or axiom rule via the separate `build`, `run`, and `link` subcommands silently reuses stale passes and lets `link` exit zero.

## What would fix it

Include the checker binary, driver, and policy digest in the reuse and aggregation checks (like sibling `tools-machine/again.py`), and stop letting an old pass override a refusal.

## Words I introduce

None.

## Detailed Technical Analysis

All code references below are to commit `a9d52cd52f439085d5bcb306a8c318cd258878e9` of `anthropics/crypto-notes` (read-only static inspection; no third-party code was executed).

### 1. Exact fields written and compared across shard partitions

In [tools-machine/second.py](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L254-L301) (blob `8475609f1334fb8aec0a912c2cde524bf12eab0d`), each executed module-and-checker pair writes one whitespace-separated line to `.lake/record/second.I.N` (or `.lake/record/second.I.N.J.M` when `M > 1`, L280, L290). Splitting on at most nine spaces (as `latest` does at [L339](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L339)) gives ten fields:

| Field index | Content for `stages.py`-tracked modules (`NistP`, `Fastp`, `Isa`, `000014`/`000015`) | Content for external library modules (`Init`, `Std`, `Mathlib`, `Aeneas`, etc.) | Compared by `run` before reuse? | Compared by `latest` / `link`? |
|---|---|---|---|---|
| `0` (key token 0) | Transitive build/imports SHA-256 over toolchain, manifest, Aeneas scripts, own `.olean` digest, and direct import keys ([stages.py L111–117](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/stages.py#L111-L117), blob `b97b2b449ab0fdb775934f7968b59b113ba79c26`) | Literal `library` ([second.py L264](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L264)) | Yes ([L281](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L281), [L288](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L288)) | Yes ([L340](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L340)) |
| `1` (key token 1) | SHA-256 of the module's `.olean` file ([stages.py L110, L117](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/stages.py#L110-L117)) | SHA-256 of concatenated hex SHA-256 digests of the module's non-`.hash` `.olean*` files on `LEAN_PATH` ([second.py L254–256, L264](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L254-L264)) | Yes (L281, L288) | Yes (L340) |
| `2` (key token 2) | Source digest over the `.lean` file and external files returned by `fresh.reads` ([stages.py L100, L117](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/stages.py#L100-L117)) | Literal `-` (second.py L264) | Yes (L281, L288) | Yes (L340) |
| `3` | Module name | Module name | Yes (L281, L288) | Yes (L340–341) |
| `4` | Checker name (`lean4lean` or `nanoda`) | Checker name (`lean4lean` or `nanoda`) | Yes (L281, L288) | Yes (L341) |
| `5` | Verdict (`pass`, `refused`, or `none`) | Verdict (`pass`, `refused`, or `none`) | Filtered to `pass` (L281) | Sticky on first `pass` (L341) |
| `6` | `nanoda` export tier (`0`, `1`, or `2`) or `-` | `nanoda` export tier (`0`, `1`, or `2`) or `-` | No | Reported only (L360) |
| `7` | Elapsed milliseconds | Elapsed milliseconds | No | No |
| `8` | Peak RSS (MiB) | Peak RSS (MiB) | No | No |
| `9` (detail plus tool hashes) | Declaration counts, 16-hex `feed` digest (for `nanoda`), and bracketed 12-hex binary SHA-256 prefixes for `lean4lean` or for `xport` and `nanoda_bin` ([L223–224](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L223-L224), [L283–284, L290](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L283-L290)) | Same | **No** (neither tool hashes nor `feed` file existence checked) | `link` checks the `feed` hash and counts for `nanoda` ([L364–366](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L364-L366)) and constant count for `lean4lean` ([L384–386](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L384-L386)); **never checks tool hashes or `.lake/record/second-tools`** |

### 2. How repeated invocations map between run logs and the aggregate report

Answering the parent lead (`GRV-156075`) directly:
- At startup, `run` scans every file matching `.lake/record/second.[0-9]*` (pooling all shard partitions `second.I.N` and `second.I.N.J.M` regardless of which partition wrote them) and builds the `passed` set of five-element tuples (fields 0 through 4: the three key tokens, module name, and checker name) for every line whose field 5 is `pass` ([second.py L281](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L281)).
- Inside the worker `one`, any module-and-checker pair whose five-element tuple of current key tokens, module name, and checker name is already in `passed` is skipped immediately ([L288](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L288)): no checker runs, no line is appended to the output file, and `counts` is not incremented. The end-of-run stdout summary ([L300](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L300)) therefore prints the full shard size (including skipped modules) alongside per-checker counts that sum only newly executed invocations.
- Prior `refused` or `none` verdicts do not enter `passed`, so repeated invocations re-run them and append additional lines.
- In `link`, `latest` ([L333–342](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L333-L342)) iterates over every shard record file matching `.lake/record/second.[0-9]*` in sorted filename order, keeps only lines whose first three whitespace-separated fields equal the module's current three-part key, and collapses all matching lines per module and checker to one entry, so the aggregate counts of passed, refused, no-verdict, and not-run modules sum to the total module count ([L352–355](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L352-L355)).

### 3. The two fail-open defects in reuse and aggregation

1. **Recorded tool-binary, driver, and policy hashes are never checked on reuse or link.**
   - `build` ([L69–121](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L69-L121)) removes only `.lake/second/build` (L73), leaving `.lake/record/second.[0-9]*` and `.lake/second/feed/` intact, and writes SHA-256 digests of `second/{lean4lean.edits,nanoda.edits,Replay.lean,Xport.lean,feed.py}` and `bin/{lean4lean,xport,nanoda_bin}` into `.lake/record/second-tools` (L113–120).
   - `run` computes the per-checker bracketed 12-hex binary hash prefixes in `tools` (L283–284) and appends them to every record line (L290).
   - `stages.py record second-keys` ([stages.py L107–117](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/stages.py#L107-L117)) hashes only `lean-toolchain`, `lake-manifest.json`, `tools-aeneas/l[ei]*`, `.olean` files, and `.lean` plus `fresh.reads` sources—never `tools-machine/second.py`, `tools-machine/second/*`, or `.lake/second/bin/*`.
   - When an operator updates `second/Replay.lean`, `second/Xport.lean`, `second/feed.py`, `second/lean4lean.edits`, `second/nanoda.edits`, or `second.py`'s axiom rules (`BARRED`, `USE_BARRED`, `AENEAS`, `policy`), and invokes the separate subcommands `second.py build`, `second.py run [I N]`, and `second.py link` ([L499–502](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L499-L502); likewise via `sh tools-machine/verify.sh second build`, `run`, and `link` at [verify.sh L88](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/verify.sh#L88), blob `242c7fd41c24d94d8b28fa49d36268d161e29ebf`) on the same proof build, each subcommand process keeps `FEED` at `.lake/second/feed` ([L28](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L28)):
     - `run` skips every previously passing module-and-checker pair and returns exit code `0`.
     - `link` never reads `.lake/record/second-tools` and never parses the bracketed binary hashes from the detail field of the selected record. For `nanoda`, the untouched old `.lake/second/feed/<MODULE>.json.gz` still matches the old 16-hex `feed` digest (L364–366), and `link`'s axiom loop (L377–382, L391) re-classifies only cached `nanoda` axiom names against `STANDARD`, `BARRED`, `NATIVE`, and `AENEAS`—leaving `shape`, `owner`, and cached `barred` entries (`USE_BARRED`) unchecked relative to `policy` at L155–164. For `lean4lean`, `link` has no feed file and re-checks no axiom or barred-constant rules at all.
     - `link` checks that the line set of `.lake/record/audit` equals that of `.lake/record/second-keys` (still true because the proof build did not change) and exits `0` reporting all modules passed and joined.
     - (Note: single-process `second.py` with no arguments, which runs `build`, `controls`, `run`, and `link` in sequence at [L498](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L498), fails closed only accidentally because `controls` reassigns module-level `FEED` to `.lake/second/controls/feed` at [L459–461](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L459-L461) without restoring it, so `link` raises `FileNotFoundError` when reading skipped `nanoda` feeds.)
   - Direct contrast with sibling [tools-machine/again.py](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/again.py#L13-L14) (blob `67fd647c5a035103991aaf90d1afa593abd87412`): `again.py` hashes its driver sources together with `again.py` and `stages.py` into `version` (L14) and requires that each record's program tag matches the current script-and-driver version digest in both `done` ([L51](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/again.py#L51)) and `verdict` ([L96–98](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/again.py#L96-L98)).
   - That driver edits occur against an existing proof build is attested in the repository itself: `REPLAY.txt` L12 states the recorded `lean4lean` counts came from an earlier form of `second/Replay.lean` (analyzed in `FND-229897`).

2. **Sticky-`pass` aggregation in `latest` lets an older `pass` override a newer `refused` verdict.**
   - As `latest`'s docstring at [second.py L334–335](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L334-L335) indicates, keeping a passing line over non-passing lines appears aimed at letting retries recover from transient `none` outcomes (such as timeouts or memory caps).
   - However, at [second.py L341](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/second.py#L341), `latest` updates the selected entry only when the stored verdict is not already `pass`—making no distinction between `none` and `refused` and checking no tool hash. Consequently, even if an operator forces a re-run under a fixed binary or stricter policy (producing a `refused` line in the same or another `.lake/record/second.[0-9]*` file), any `pass` line for the same build key, module, and checker anywhere across `.lake/record/second.[0-9]*` permanently wins over `refused`, causing `link` to report `0 refused` and exit `0`.

### 4. Additional bounded observations on the cache key

- **Missing `nanoda` feed on cross-machine shard copy (fail-closed):** `run` L288 does not verify that `.lake/second/feed/<MODULE>.json.gz` exists before skipping `nanoda`. If `.lake/record/second.I.N` is copied without `.lake/second/feed/`, `run` skips `nanoda` and `link` fails loudly with `FileNotFoundError` at L362–363 (fail-closed, unlike the fail-open tool-hash bug above).
- **Library module key scope (`second.py` L264):** External library modules use literal `library`, the SHA-256 of concatenated own `.olean*` digests, and literal `-`, omitting `lean-toolchain`, `lake-manifest.json`, and transitive library imports; within a single proof build these do not change, so this does not break same-build sharding on its own.

## Subagent verification

The `antigravity`/`gemini` clean-room static audit subagent fetched and inspected `second.py`, `stages.py`, `again.py`, `verify.sh`, `STAGES.md`, `NistP/Small/check.sh`, `NistP/GoSmall/check.sh`, `second/README.md`, `second/feed.py`, `second/Replay.lean`, `second/Xport.lean`, `fresh.py`, `NistP/GoSmall/gate/replay.py`, `REPLAY.txt`, `proofs/README.md`, and `SOUNDNESS.md` at pinned commit `a9d52cd52f439085d5bcb306a8c318cd258878e9` via read-only GitHub API calls without executing any third-party code, verified zero reads of `second-tools` or `tools` across `second.py`'s AST, and cross-checked every line reference, `PIN-R4-anthropic-000002` blob hash, MCP prior-work hit, and `validate_draft` result independently with red-team feedback incorporated for the `controls` global-`FEED` caveat, `link` `nanoda` axiom-name re-check scope, and F6 clean-room paraphrasing.
