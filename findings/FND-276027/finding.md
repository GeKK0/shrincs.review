---
id: FND-276027
type: finding
title: Functional test does not pin -signetchallenge error precedence over -signetblocktime
summary: ReadSigNetArgs checks -signetchallenge (L112-122) before -signetblocktime (L123-133), so -signetchallenge=abc with -signetblocktime=11 throws the challenge hex error; feature_signet.py L108-113 tests each error separately and has no combined invalid case, so a reordering passes.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-981650
lease: LSE-318490
finding_type: vector-gap
claim: 'In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a, ReadSigNetArgs (src/chainparams.cpp L112-122) checks -signetchallenge before -signetblocktime (L123-133), so a non-hex single -signetchallenge with an invalid -signetblocktime throws ''-signetchallenge must be hex'', and a repeated challenge throws ''-signetchallenge cannot be multiple values''. The functional test test/functional/feature_signet.py L108-113 never supplies an invalid challenge together with an invalid block time, so it does not pin this order: moving the block-time block above the challenge block still passes all four existing assertions but reverses which error is reported for combined invalid options.'
targets:
- COD-net-node-signet-blocktime-option
- COD-net-node-signet-challenge
claimed_severity: informational
assumptions:
- The functional test is test/functional/feature_signet.py at the same commit d8b78453361927175ce9c3c4465bd9294659f26a (blob df9f5794eccb0e912ae3c594a490cb021e3d741a); it is present in the pinned checkout and is the only test file that exercises -signetblocktime.
- Reading and a Python model of the checks in ReadSigNetArgs; no node binary was built and the functional test suite was not executed.
- The existing assertions at feature_signet.py L108-109 and L112-113 are the complete test coverage of these two error paths in the test tree at this commit.
evidence: 'Pinned files: src/chainparams.cpp (PIN-R4-net-node, blob bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7), lines 107-135. ReadSigNetArgs checks -signetchallenge first: L112 enters when GetArgs is non-empty; L114-116 throw ''-signetchallenge cannot be multiple values.''; L117-120 try TryParseHex and throw ''-signetchallenge must be hex, not ...''; then L123-133 read and check -signetblocktime, throwing the challenge-required error at L124-126 and the divisor error at L129-131. So for -signetchallenge=abc with -signetblocktime=11, the hex error is thrown before the block-time check; for two -signetchallenge values with an invalid block time, the multiple-values error is thrown. Arithmetic check: 1209600 % 11 = 7, so 11 is invalid. The functional test test/functional/feature_signet.py (blob df9f5794eccb0e912ae3c594a490cb021e3d741a) at L108-109 passes -signetchallenge=abc alone and repeated twice; L112 passes -signetblocktime=150 with no challenge; L113 passes -signetchallenge=51 with -signetblocktime=11.
  None passes an invalid challenge together with an invalid block time. A search of test/ and src/test/ for signetblocktime returns only feature_signet.py L111-113 (plus doc/p2mr-pqc.md L232); src/test/validation_tests.cpp L72 sets -signetchallenge=51 with no block time. Wrong implementation checked: moving the entire -signetblocktime block (L123-133) above the -signetchallenge block (L112-122). In my Python model verify_order.py, both the current and reordered versions produce the identical messages asserted by all four existing test cases (challenge=abc -> hex error; challenge=abc twice -> multiple-values error; no challenge + 150 -> challenge-required error; challenge=51 + 11 -> divisor error), while on the untested combined inputs challenge=abc + 11 and challenge=abc twice + 11 the reordered version reports the block-time divisor error instead of the challenge error. The script also verified 1209600 = 14*24*60*60 and 1209600 % 11 = 7. Nothing was compiled or run beyond this stdlib Python
  model.'
finder_confidence: 0.9
prior_art: 'GRV-172803 already answered the check-order half: it traced the same ReadSigNetArgs order and observed via a harness that a malformed challenge with -signetblocktime=0 throws the challenge hex error and a repeated challenge throws the multiple-values error before the block-time check. It did not examine the functional test, so it left open whether that order is pinned by tests; my check adds the test-tree audit and the reorder mutant, using -signetblocktime=11 (a non-divisor: 1209600 % 11 = 7) as the lead''s example. GRV-108866 inventoried -signetblocktime test coverage and noted only the two negative checks at feature_signet.py L111-113, but did not consider challenge-vs-block-time error precedence; GRV-061123 likewise states there are only two negative block-time tests and treats the coverage gap as a null result without testing a reorder; GRV-109400 covers malformed block-time values (''abc'' -> 0) and not combined option precedence. No record read reports the missing combined-invalid
  test that would pin the order.'
pins:
- pin: PIN-R4-net-node
  path: src/chainparams.cpp
  blob: bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7
  lines: 107-135
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/chainparams.cpp#L107-L135
links:
- type: about
  target: COD-net-node-signet-blocktime-option
- type: cites
  target: GRV-172803
- type: cites
  target: GRV-108866
- type: cites
  target: GRV-109400
- type: cites
  target: GRV-061123
---

# Functional test does not pin -signetchallenge error precedence over -signetblocktime

## What the text says

In src/chainparams.cpp, lines 107-135, ReadSigNetArgs handles -signetchallenge before -signetblocktime: lines 112-122 throw when the option has more than one value or is not valid hex, and lines 123-133 then validate the block time. In test/functional/feature_signet.py, lines 108-109 check the challenge hex and multiplicity errors with no block time, and lines 112-113 check block-time errors with no challenge and with a valid challenge of 51.

## The issue

This is about one implementation's functional test, not the scheme itself. The test never supplies an invalid -signetchallenge together with an invalid -signetblocktime, so it does not fix which check runs first. With -signetchallenge=abc and -signetblocktime=11 the node reports the challenge hex error; a version that validates -signetblocktime first would report the divisor error instead and still pass every existing assertion.

## Does it matter

No source text requires a particular error order; the source fixes it only by the order of its checks. Tools that parse startup errors see a stable message today, but moving the -signetblocktime block before the -signetchallenge block in ReadSigNetArgs would change that message without any test failing. No consensus or validation result changes.

## What would fix it

Add functional cases to test/functional/feature_signet.py that pass an invalid -signetchallenge together with an invalid -signetblocktime, for example a non-hex single challenge and a repeated challenge, and assert that the challenge error is reported.

## Words I introduce

None.

# LSE-318490 — TASK-981650 / ASK-023385 working notes

## Lead

Question: is `-signetblocktime` checked before or after the `-signetchallenge` hex and multiplicity errors in `ReadSigNetArgs`; when both are wrong, e.g. `-signetchallenge=abc -signetblocktime=11`, which error is shown; and does the functional test pin that order?

## Sources checked

Pinned checkout: `PIN-R4-net-node ` at commit `d8b78453361927175ce9c3c4465bd9294659f26a`.

- `src/chainparams.cpp`, blob `bd45bd37a4cd259f6d081c286c6cfaf9fe4b66a7`, lines 107–135 (in `sources.txt` as `PIN-R4-net-node`).
- `test/functional/feature_signet.py`, blob `df9f5794eccb0e912ae3c594a490cb021e3d741a`, lines 108–113 (present at the same pinned checkout; not in `sources.txt`, so not placed in `pins`; prior R4 records such as GRV-108866 likewise read it outside the manifest).
- Grepped `test/`, `src/test/`, `doc/` for `signetblocktime`: only `feature_signet.py` L111–113 and `doc/p2mr-pqc.md` L232. `src/test/validation_tests.cpp` L72 sets `-signetchallenge=51` only.

## Result

`ReadSigNetArgs` (chainparams.cpp L107–135):

1. `-signetchallenge` block L112–122:
   - `GetArgs` non-empty; if `size() != 1` throw `-signetchallenge cannot be multiple values.` (L114–116).
   - `TryParseHex`; if nullopt throw `-signetchallenge must be hex, not '%s'.` (L117–120).
   - store `options.challenge` (L121).
2. `-signetblocktime` block L123–133:
   - if `-signetchallenge` not set, throw `-signetblocktime needs a custom signet: set -signetchallenge.` (L124–126).
   - `TIMESPAN = 14*24*60*60 = 1,209,600` (L128).
   - if `*value <= 0 || *value > TIMESPAN || TIMESPAN % *value != 0` throw `-signetblocktime must be a number of seconds that divides two weeks, not '%d'.` (L129–131).
3. `HandleDeploymentArgs` L134.

Therefore:

- `-signetchallenge=abc -signetblocktime=11` throws `-signetchallenge must be hex, not 'abc'.` (11 is not a divisor: 1,209,600 mod 11 = 7).
- Two `-signetchallenge` values + invalid block time throws `-signetchallenge cannot be multiple values.`
- The challenge block comes first in the code, so the challenge error always wins when both options are invalid.

## Functional test coverage

`feature_signet.py` assertions:

- L108: `-signetchallenge=abc` (alone) -> hex error.
- L109: `-signetchallenge=abc` repeated (alone) -> multiple-values error.
- L112: `-signetblocktime=150` with no challenge -> challenge-required error.
- L113: `-signetchallenge=51 -signetblocktime=11` (valid challenge) -> divisor error.

None has an invalid challenge and an invalid block time together. So the functional test does **not** pin the order.

## Mutant / model check

`verify_order.py` (stdlib Python) models the current order and a reordered version with the whole block-time block before the challenge block. It checks the arithmetic and the four existing assertions:

- Existing cases: both versions produce the asserted message (all 4 match).
- Untested combined cases (`abc`+11, `abc` twice+11, `zz`+0): versions differ, current gives the challenge error, reordered gives the block-time divisor error.

No node was built and no functional test was run; the model is a direct transcription of the five guard branches and the four existing assertions. The source code is simple sequential statements, so the model is sufficient to determine the error order; it is not a substitute for running the full functional test, which would require building bitcoind.

## Prior records

- `GRV-172803` (LSE-310272): answered the check-order half via a compiled harness; observed malformed challenge + `-signetblocktime=0` -> challenge hex error, repeated challenge -> multiple-values error. It did not inspect the functional test or ask whether any test pins the order. Its lead used `7` (valid divisor, 1,209,600 / 7 = 172,800); this lead uses `11` (invalid divisor, remainder 7).
- `GRV-108866`: inventoried `-signetblocktime` test coverage (only the two negative checks at feature_signet.py L111–113) and boundary values, not error precedence with a malformed/repeated challenge.
- `GRV-061123`: same two negative block-time tests; explicitly filed the coverage gap as a null result without checking combined-error ordering.
- `GRV-109400`: malformed block-time value 'abc' becomes 0 and triggers the divisor error; not multi-option error precedence.

## Outcome

Finding, `finding_type: vector-gap`, `claimed_severity: informational`.

Claim: `ReadSigNetArgs` checks `-signetchallenge` before `-signetblocktime`, so the challenge error is shown for combined invalid options, but `feature_signet.py` has no combined-invalid case; reordering the two blocks passes all four existing assertions. No pinned text requires a specific error order, so the consequence is only that the startup-message order is unpinned by tests.

## Files written

- `answer.json`
- `report.md`
- `verify_order.py` (re-runnable arithmetic and order model)


## Script verify_order.py

```python
#!/usr/bin/env python3
"""Re-check ReadSigNetArgs error order and whether feature_signet.py pins it.
Pins: shrincsnet/bitcoin-dev d8b78453, src/chainparams.cpp (blob bd45bd37...),
test/functional/feature_signet.py (blob df9f5794..., outside the sources.txt manifest).
"""
TIMESPAN = 14 * 24 * 60 * 60

def check_split(challenge_vals, blocktime):
    """Original order: -signetchallenge block before -signetblocktime block."""
    if challenge_vals:  # GetArgs non-empty
        if len(challenge_vals) != 1:
            return "-signetchallenge cannot be multiple values."
        if not is_hex(challenge_vals[0]):
            return "-signetchallenge must be hex, not '%s'." % challenge_vals[0]
    if blocktime is not None:
        if not challenge_vals:
            return "-signetblocktime needs a custom signet: set -signetchallenge."
        if blocktime <= 0 or blocktime > TIMESPAN or TIMESPAN % blocktime != 0:
            return "-signetblocktime must be a number of seconds that divides two weeks, not '%d'." % blocktime
    return "accepted"

def check_swapped(challenge_vals, blocktime):
    """Mutant: blocktime block moved before challenge block."""
    if blocktime is not None:
        if not challenge_vals:
            return "-signetblocktime needs a custom signet: set -signetchallenge."
        if blocktime <= 0 or blocktime > TIMESPAN or TIMESPAN % blocktime != 0:
            return "-signetblocktime must be a number of seconds that divides two weeks, not '%d'." % blocktime
    if challenge_vals:
        if len(challenge_vals) != 1:
            return "-signetchallenge cannot be multiple values."
        if not is_hex(challenge_vals[0]):
            return "-signetchallenge must be hex, not '%s'." % challenge_vals[0]
    return "accepted"

def is_hex(s):
    try:
        bytes.fromhex(s)
        return len(s) % 2 == 0 and all(c not in s for c in " \t")
    except ValueError:
        return False

print("TIMESPAN =", TIMESPAN, "1209600 % 11 =", TIMESPAN % 11, "1209600 % 150 =", TIMESPAN % 150)

# Existing feature_signet.py cases (L108-109, L112-113), as (args, expected message)
existing = [
    (["abc"], "-signetchallenge must be hex, not 'abc'."),
    (["abc", "abc"], "-signetchallenge cannot be multiple values."),
    ([], "-signetblocktime needs a custom signet: set -signetchallenge."),
]
# lines map: case 3 is blocktime 150, no challenge; case 4 is challenge 51 + blocktime 11
tests = [
    (["abc"], None),
    (["abc", "abc"], None),
    ([], 150),
    (["51"], 11),
]
expected = [
    "-signetchallenge must be hex, not 'abc'.",
    "-signetchallenge cannot be multiple values.",
    "-signetblocktime needs a custom signet: set -signetchallenge.",
    "-signetblocktime must be a number of seconds that divides two weeks, not '11'.",
]
print("\nExisting feature_signet.py assertions:")
for (ch, bt), exp in zip(tests, expected):
    a = check_split(ch, bt)
    b = check_swapped(ch, bt)
    print(f"  challenge={ch!r} blocktime={bt!r}: original={a!r} mutant={b!r} both_match={a==b==exp}")

print("\nCombined invalid cases absent from feature_signet.py:")
for ch, bt in [(["abc"], 11), (["abc", "abc"], 11), (["zz"], 0)]:
    print(f"  challenge={ch!r} blocktime={bt!r}: original={check_split(ch,bt)!r} | mutant={check_swapped(ch,bt)!r} | differ={check_split(ch,bt)!=check_swapped(ch,bt)}")
```
