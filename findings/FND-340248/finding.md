---
id: FND-340248
type: finding
title: Signet miner tests never set a custom block time or exercise interval scheduling
summary: The only functional test of contrib/signet/miner starts four signet nodes with default 600-second spacing and always passes --set-block-time, bypassing interval scheduling; no test asserts the miner's interval constants or options.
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
task: TASK-1000288
lease: LSE-390268
finding_type: vector-gap
claim: At shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a, the only functional test that invokes contrib/signet/miner (test/functional/tool_signet_miner.py) starts all four signet nodes with only -signetchallenge (default 600-second spacing, L51-56), passes --set-block-time on its sole generate call (L74-85), and asserts only block count and signet commitment. No test invokes the miner on a non-default spacing or without --set-block-time, so Generate.next_block_time's ordinary scheduling branch (contrib/signet/miner L309-325), genesis backdating (L303-308), --poisson (L282-284), --max-interval (L413-414, L289), --backup-delay/--standby-delay (L316-320), --multiminer scheduling and --ongoing/--max-blocks loops are unexercised; changing the interval constant or ignoring these options passes the suite.
targets:
- COD-net-node-signet-blocktime-option
claimed_severity: informational
assumptions:
- The same-commit tree at shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a is the pinned baseline; contrib/signet/miner, contrib/signet/README.md, test/functional/tool_signet_miner.py and test/functional/feature_signet.py are outside this task's sources.txt path list but were read at the pinned commit and their blob hashes matched.
- The written requirement for the untested behaviour is the custom-signet recipe in doc/p2mr-pqc.md L231-238 plus the tool's own documentation in contrib/signet/README.md L42 and L59 and the option help in contrib/signet/miner L556-564.
- Static inspection plus a standard-library Python text/branch check; no bitcoind was built or the functional test executed. Branch reachability is derived from the source, and the test's skip condition is noted in prior records.
evidence: 'All non-pinned files were read at shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a and matched with git hash-object/Python git-blob SHA-1: contrib/signet/miner 5827e4b37a5dc7e658e9de62ee72fe32ac5bb672 (L250-251 INTERVAL=600.0*2016/2015; L268-291 next_block_delta and poisson branch; L297-331 next_block_time; L369-370 set_block_time implies max_blocks=1; L413-414 max-interval>=960; L427-492 generate loop; L484 next_block_delta called only for a log line after mining); test/functional/tool_signet_miner.py cb22dd927e33b94328a951dd986c8fa9d02ac862 (L41 chain signet; L51-56 four challenges only; L74-85 single generate call with --set-block-time at L82; L88-117 genpsbt/solvepsbt; L119-151 assertions only blockcount and signet commitment); test/functional/feature_signet.py df9f5794eccb0e912ae3c594a490cb021e3d741a (L111-113 three signetblocktime lines, one log and two rejected startup checks); contrib/signet/README.md 499479857197f1df00911d9417b0bf288901fa84 (L34-42
  calibrate and --ongoing interval description; L53-65 options including --set-block-time, --poisson, --multiminer, --backup-delay, --standby-delay). Pinned files: doc/p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea L222-239; src/chainparams.cpp bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7 L123-133; src/kernel/chainparams.cpp 485b51301810b5da4cb362e265fe582821df3d91 L521-522; src/consensus/params.h 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a L134-140. Script check_signet_miner_coverage.py (run with python3, output ''ALL CHECKS PASSED'') verified 7/7 blob hashes, found contrib/signet/miner referenced only by test/functional/tool_signet_miner.py in test/ and src/test/, found signetblocktime only at feature_signet.py L111-113 (both assertions assert_start_raises_init_error), confirmed tool_signet_miner.py has no signetblocktime and no --poisson/--ongoing/--max-interval/--multiminer/--backup-delay/--standby-delay/--max-blocks, confirmed its sole generate call passes --set-block-time, and computed
  INTERVAL=600.297766749379662, TIMESPAN=1209600 with 216 divisors and 1209600/150=8064. No network, node build or test execution was needed or used.'
finder_confidence: 0.92
prior_art: FND-335016 (accepted, informational) shows no test checks that an accepted -signetblocktime sets the node's spacing by deleting the store at src/chainparams.cpp L132; it notes tool_signet_miner.py names no such option but does not examine the miner's own interval code or tests. FND-336884 (accepted, informational) covers P2MR tests and the documented signetblocktime=150 plus activation configuration, again not the miner interval behaviours. FND-291755 covers the documentation omission of the divisor rule. GRV-177756/GRV-061123/GRV-108866/GRV-209627 record that no test starts a custom spacing, and GRV-177757/GRV-182597/GRV-205921/FND-005950/FND-004245 record that the miner hardcodes 600 seconds and cannot be told spacing; none identifies that the only miner test always passes --set-block-time and therefore never exercises or asserts the interval scheduler, --poisson, --max-interval, multiminer, delay options or non-default spacing. This check extends them by mapping the untested
  branches and naming wrong implementations that pass tool_signet_miner.py and feature_signet.py.
pins:
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 222-239
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L222-L239
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 123-133
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L123-L133
- pin: PIN-R4-net-node
  path: src/kernel/chainparams.cpp
  blob: 485b51301810b5da4cb362e265fe582821df3d91
  lines: 521-522
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L521-L522
- pin: PIN-R4-net-node
  path: src/consensus/params.h
  blob: 2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a
  lines: 134-140
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/consensus/params.h#L134-L140
links:
- type: about
  target: COD-net-node-signet-blocktime-option
- type: cites
  target: FND-335016
- type: cites
  target: FND-336884
- type: cites
  target: FND-291755
- type: cites
  target: FND-005950
- type: cites
  target: GRV-177757
- type: cites
  target: GRV-182597
- type: cites
  target: GRV-209627
- type: cites
  target: GRV-177756
- type: cites
  target: GRV-061123
- type: cites
  target: GRV-108866
- type: cites
  target: GRV-205921
- type: cites
  target: FND-004245
---

# Signet miner tests never set a custom block time or exercise interval scheduling

## What the text says

doc/p2mr-pqc.md, lines 231-238, shows a custom signet with signetblocktime=150, a block every 150 seconds instead of every ten minutes, and instructs operators to mine with contrib/signet/miner. contrib/signet/README.md, lines 42 and 59, says generate with --ongoing picks the time between blocks so difficulty matches the provided --nbits value, and --poisson gives randomised block times. The miner's help describes --max-interval, --backup-delay, --standby-delay and --multiminer.

## The issue

This concerns the signet miner tool and its test, not the signature scheme. test/functional/tool_signet_miner.py, lines 51-56, starts all four nodes with a challenge only, keeping the default 600-second interval. Its only generate call, lines 74-85, passes --set-block-time, which sets the block time directly and bypasses interval scheduling. The manual genpsbt and solvepsbt calls do not use the interval code. feature_signet.py, lines 111-113, only checks rejected block times, and no other functional test invokes the miner. Consequently no test runs the miner on a non-default spacing or exercises its documented interval behaviour.

## Does it matter

A miner that kept a fixed 600-second interval, used any other constant, ignored --poisson, --max-interval, --backup-delay, --standby-delay or --multiminer, or computed any interval at all would pass these tests. The documented 150-second signet cannot reveal a wrong interval, and later edits to the interval code can pass the test suite unnoticed.

## What would fix it

Add a generate run without --set-block-time on a custom signet started with an accepted signetblocktime, such as 150, and assert that block times follow the configured interval. Cover --poisson, --max-interval, the first-block backdating, and the multiminer and delay options.

## Words I introduce

None.

# LSE-390268 working notes

## Task and outcome

- Baseline: R4 (`PIN-R4-net-node`, `shrincsnet/bitcoin-dev` commit
  `d8b78453361927175ce9c3c4465bd9294659f26a`).
- Target: `COD-net-node-signet-blocktime-option`.
- Question (ASK-035334, treated as data): does any functional test of the signet miner
  tool run it on a chain whose spacing is not the default, and if not, which of the
  tool's interval behaviours are never executed?
- Outcome: **finding**, `vector-gap`, informational.

## Answer

1. **No.** `test/functional/tool_signet_miner.py` is the only functional test that
   invokes `contrib/signet/miner` (searched all of `test/` and `src/test/`). It sets
   `self.chain = "signet"` (L41) and four node argument lists (`extra_args`, L51-56)
   containing only `-signetchallenge=...`. No node gets `-signetblocktime`; all four
   use the default 600-second spacing from `src/kernel/chainparams.cpp` L521-522.
   `test/functional/feature_signet.py` L111-113 is the only test-tree occurrence of
   `signetblocktime`, and both uses are `assert_start_raises_init_error` rejections.

2. **Which interval behaviours are never executed.** The only `generate` call in
   `tool_signet_miner.py` (L74-85) always passes `--set-block-time` (L82). In
   `contrib/signet/miner` L369-370, `--set-block-time` forces `max_blocks = 1`, and in
   `Generate.next_block_time` the `set_block_time is not None` branch (L298-302) sets
   `mine_time`, `action_time` and `is_mine` directly. Therefore the test never reaches:
   - the height-0 genesis-backdating branch (`num_interval` * 100, L303-308);
   - the ordinary scheduling branch (`next_block_delta` for `mine_time`, `next_block_is_mine`
     for the mine/backup choice, `backup_delay`, `standby_delay`, first-block immediate
     action, L309-325).

   `next_block_delta` itself is called once **after** mining at L484 only to build a log
   line; its return value is not asserted and cannot affect the already-submitted block.
   The following are never selected or asserted:
   - `--poisson` variance branch, L282-284;
   - `--max-interval` parsing/validation (L413-414, default L564) and clamp (L289);
   - `--multiminer` parsing and scheduling (L394-411, L293-295), `--backup-delay`
     (L317), `--standby-delay` (L319-320);
   - `--max-blocks > 1` / `--ongoing` loop iterations and the new-block recomputation at
     L438;
   - any chain spacing other than the 600-second default.

   The test's only assertions are `node.getblockcount() == n_blocks + 1` (L85, L117)
   and signet-commitment presence/absence (L126, L130, L137, L142, L147, L151).
   `mine_block_manual` (L88-117) only calls `genpsbt`/`solvepsbt`, which never construct
   `Generate`.

## Why this is a finding (two-question check)

- **What requires the behaviour?** `doc/p2mr-pqc.md` L231-238 shows the documented
  custom signet with `signetblocktime=150` ("a block every 150 seconds instead of every
  ten minutes") and instructs operators to mine with `contrib/signet/miner`.
  `contrib/signet/README.md` L42 says `generate --ongoing` "will pick the time between
  blocks so that difficulty is adjusted to match the provided --nbits value"; L59 says
  `--poisson` gives randomised block times; L53-65 documents `--set-block-time`,
  `--max-interval`, `--multiminer`, `--backup-delay`, `--standby-delay`. The option help
  in `contrib/signet/miner` L556-564 states the same.
- **Which existing test misses it?** `tool_signet_miner.py` as above; no other test
  invokes the miner. `feature_signet.py` only rejects two startup values.
- **Plausible wrong versions that pass:** change `Generate.INTERVAL` (L251) from
  `600.0*2016/2015` to any other constant or zero; make `next_block_delta` return a
  constant; ignore `--poisson`, `--max-interval`, `--backup-delay`, `--standby-delay`,
  `--multiminer`; remove the `--max-interval >= 960` guard; or leave the current
  hardcoded 600-second interval in place. Every one leaves block count and signet
  commitment unchanged under `--set-block-time`, so the existing tests pass.
- **What follows:** the documented 150-second configuration cannot reveal a wrong
  interval, and later edits to the interval code can pass the whole test suite. The
  pinned code's current hardcoded 600-second mismatch is already reported in
  FND-005950/FND-004245; this record reports the separate coverage gap that leaves the
  interval behaviours unguarded. Severity informational.

## Files and blob hashes verified

Pinned (in `sources.txt`):

| Path | Blob | Lines used |
|---|---|---|
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` | 222-239 |
| `src/chainparams.cpp` | `bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7` | 123-133 |
| `src/kernel/chainparams.cpp` | `485b51301810b5da4cb362e265fe582821df3d91` | 521-522 |
| `src/consensus/params.h` | `2ef4a7cfca90de08e21ca1e8d2de9c5583b8f07a` | 134-140 |

Same commit, outside this task's `sources.txt` path list (named in evidence, not pins):

| Path | Blob | Lines used |
|---|---|---|
| `contrib/signet/miner` | `5827e4b37a5dc7e658e9de62ee72fe32ac5bb672` | 250-331, 369-370, 394-492, 556-564 |
| `contrib/signet/README.md` | `499479857197f1df00911d9417b0bf288901fa84` | 34-65 |
| `test/functional/tool_signet_miner.py` | `cb22dd927e33b94328a951dd986c8fa9d02ac862` | 41, 51-56, 74-85, 88-117, 119-151 |
| `test/functional/feature_signet.py` | `df9f5794eccb0e912ae3c594a490cb021e3d741a` | 111-113 |

## Script check

`check_signet_miner_coverage.py` was run with `python3`. Output:

- `blobs: 7/7 match`
- `test files that reference contrib/signet/miner: ['test/functional/tool_signet_miner.py']`
- `test-tree -signetblocktime mentions: 3` — all in `feature_signet.py` L111-113
  (one log line, two `assert_start_raises_init_error` calls)
- `tool_signet_miner.py generate call line(s): [78]`
- `tool_signet_miner.py --set-block-time line(s): [82]`
- no test passes `--poisson`, `--ongoing`, `--max-interval`, `--multiminer`,
  `--backup-delay`, `--standby-delay`, or `--max-blocks`
- `INTERVAL = 600.297766749379662`
- `TIMESPAN = 1209600, divisors = 216, TIMESPAN//150 = 8064`
- `ALL CHECKS PASSED`

No node was built or run; the branch reachability follows from the source lines and
the script's structural checks.

## Prior records checked

- FND-335016 (accepted, informational): no test checks an accepted `-signetblocktime`
  sets node spacing; mutant removing `src/chainparams.cpp` L132 passes the unit suite
  and signet/tool tests; notes `tool_signet_miner.py` names no such option. Leaves the
  miner's own interval code and its untested branches open.
- FND-336884 (accepted, informational): P2MR tests never custom signet with spacing
  and activation.
- FND-291755, FND-276037, FND-275573, FND-292040: docs/examples/parser and other
  side effects of the spacing, not miner interval test coverage.
- GRV-177756, GRV-061123, GRV-108866, GRV-177895, GRV-182606, GRV-193495,
  GRV-209627: null results recording that tests do not start an accepted spacing.
- GRV-177757, GRV-177759, GRV-182597, GRV-205921, FND-005950, FND-004245: miner
  hardcodes 600-second interval and cannot be told spacing; no test-coverage analysis
  of the miner's interval branches.
- GRV-112540: reads `contrib/signet/miner` and `tool_signet_miner.py` for challenge
  handling, not interval coverage.
- GRV-186447, GRV-188218, GRV-188376, GRV-192766, GRV-192853: adjacent option parsing
  null results.

## Lead nuance

The question says "which interval behaviours are therefore never executed" and ties
them to default spacing. Strictly, most interval branches are skipped because the test
passes `--set-block-time`, not only because the node spacing is default; the miner has
no spacing-dependent branch, it hardcodes 600 seconds. Both facts are reported: no test
uses non-default spacing, and no test reaches the non-`--set-block-time` interval
scheduler at all.


## Script check_signet_miner_coverage.py

```python
#!/usr/bin/env python3
"""Check which test cases invoke contrib/signet/miner and whether any use a
non-default -signetblocktime or exercise the interval scheduler.

Read-only over the pinned tree at shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a.
"""
import hashlib
import os
import re
import sys

PIN = os.environ.get(
    "PIN_TREE",
    "pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a",
)

def blob_sha1(path):
    data = open(os.path.join(PIN, path), "rb").read()
    h = hashlib.sha1()
    h.update(b"blob %d\0" % len(data))
    h.update(data)
    return h.hexdigest()

def lines(path):
    return open(os.path.join(PIN, path), encoding="utf-8").read().splitlines()

EXPECTED_BLOBS = {
    "contrib/signet/miner": "5827e4b37a5dc7e658e9de62ee72fe32ac5bb672",
    "contrib/signet/README.md": "499479857197f1df00911d9417b0bf288901fa84",
    "test/functional/tool_signet_miner.py": "cb22dd927e33b94328a951dd986c8fa9d02ac862",
    "test/functional/feature_signet.py": "df9f5794eccb0e912ae3c594a490cb021e3d741a",
    "doc/p2mr-pqc.md": "3b020bd70810c933a4b8315e2915e1bd0ffa10ea",
    "src/chainparams.cpp": "bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7",
    "src/kernel/chainparams.cpp": "485b51301810b5da4cb362e265fe582821df3d91",
}
for p, want in EXPECTED_BLOBS.items():
    got = blob_sha1(p)
    assert got == want, (p, got, want)
print("blobs: 7/7 match")

# 1. Every test-tree reference to the miner tool.
roots = ["test", "src/test"]
hits = []
for root in roots:
    for dirpath, _, files in os.walk(os.path.join(PIN, root)):
        for fn in files:
            p = os.path.join(dirpath, fn)
            try:
                txt = open(p, encoding="utf-8", errors="ignore").read()
            except OSError:
                continue
            if "contrib/signet/miner" in txt or "signet_miner_path" in txt:
                rel = os.path.relpath(p, PIN)
                hits.append(rel)
print("test files that reference contrib/signet/miner:", sorted(hits))
assert sorted(hits) == ["test/functional/tool_signet_miner.py"]

# 2. Every test-tree mention of -signetblocktime.
sb = []
for root in roots:
    for dirpath, _, files in os.walk(os.path.join(PIN, root)):
        for fn in files:
            p = os.path.join(dirpath, fn)
            try:
                txt = open(p, encoding="utf-8", errors="ignore").read()
            except OSError:
                continue
            if "signetblocktime" in txt:
                rel = os.path.relpath(p, PIN)
                for i, line in enumerate(txt.splitlines(), 1):
                    if "signetblocktime" in line:
                        sb.append((rel, i, line.strip()))
print("test-tree -signetblocktime mentions:", len(sb))
for row in sb:
    print(" ", row[0], "L%d" % row[1], row[2])
assert {r[0] for r in sb} == {"test/functional/feature_signet.py"}
assert all("assert_start_raises_init_error" in r[2] or "Test that -signetblocktime" in r[2] for r in sb)

# 3. tool_signet_miner.py structure.
tsm = lines("test/functional/tool_signet_miner.py")
tsm_txt = "\n".join(tsm)
assert "signetblocktime" not in tsm_txt
# The four node argument lists in set_test_params carry challenges only.
for i in range(50, 56):
    print("tool_signet_miner.py L%d: %s" % (i + 1, tsm[i].strip()))
# Every `generate` argv list passes --set-block-time.
gen_calls = [i for i, l in enumerate(tsm, 1) if "'generate'" in l or '"generate"' in l]
print("tool_signet_miner.py generate call line(s):", gen_calls)
assert gen_calls == [78]
block_time_line = [i for i, l in enumerate(tsm, 1) if "--set-block-time" in l]
print("tool_signet_miner.py --set-block-time line(s):", block_time_line)
assert block_time_line == [82]
for opt in ["--poisson", "--ongoing", "--max-interval", "--multiminer", "--backup-delay", "--standby-delay", "--max-blocks"]:
    assert opt not in tsm_txt, opt
print("no test passes --poisson/--ongoing/--max-interval/--multiminer/--backup-delay/--standby-delay/--max-blocks")
assert "genpsbt" in tsm_txt and "solvepsbt" in tsm_txt
assert "next_block" not in tsm_txt and "mine_time" not in tsm_txt

# 4. Miner interval branches and options.
miner = lines("contrib/signet/miner")
miner_txt = "\n".join(miner)
for n in [251, 280, 282, 288, 289, 298, 303, 309, 310, 331, 369, 370, 413, 414, 427, 438, 484, 556, 560, 564, 565]:
    print("contrib/signet/miner L%d: %s" % (n, miner[n - 1].strip()))
# With --set-block-time, do_generate sets max_blocks=1 and next_block_time takes the
# first branch, never reaching the height==0 or general scheduling branches.
assert "if args.set_block_time is not None:" in miner[368]
assert "max_blocks = 1" in miner[369]
assert "if self.set_block_time is not None:" in miner[297]
assert "elif bestheader[\"height\"] == 0:" in miner[302]
assert "time_delta = self.next_block_delta" in miner[309]
# next_block_delta is still called once after mining for a log line.
assert "next_delta = gen.next_block_delta(block.nBits, block.hash_hex)" in miner[483]
assert 'logging.info("Mined %s' in miner[488]

# 5. Arithmetic.
INTERVAL = 600.0 * 2016 / 2015
TIMESPAN = 14 * 24 * 60 * 60
divisors = [v for v in range(1, TIMESPAN + 1) if TIMESPAN % v == 0]
print("INTERVAL = %.15f" % INTERVAL)
print("TIMESPAN = %d, divisors = %d, TIMESPAN//150 = %d" % (TIMESPAN, len(divisors), TIMESPAN // 150))
assert len(divisors) == 216 and TIMESPAN // 150 == 8064

print("ALL CHECKS PASSED")
```
