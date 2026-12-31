---
id: FND-338479
type: finding
title: Random-flag failure message prints the loop entry name, not the flags value
summary: At b469e9c9 transaction_tests.cpp line 326 prints the map entry name in the random-combination failure path, while line 324 draws flags independently; TAPSCRIPT_C2 bit 22 cannot be reconstructed from the message, unlike tx_valid line 235 which prints flags.as_int().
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
task: TASK-999389
lease: LSE-388337
finding_type: impl-bug
claim: At bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0, the tx_invalid random-combination failure message at src/test/transaction_tests.cpp line 326 prints the map entry name instead of the flags value passed to CheckTxScripts at line 325. Because line 324 combines the row's parsed flags with an independent randbits draw and FillFlags never sets SCRIPT_VERIFY_TAPSCRIPT_C2, the message alone does not identify whether bit 22 (SCRIPT_VERIFY_TAPSCRIPT_C2) was in the actual flag combination; tx_valid line 235 prints ToString(flags.as_int()).
targets:
- COD-hashstone-pr7-tapscript-c2
claimed_severity: low
severity_argument: 'Matches the low row of policy/severity.yaml: a deviation in test code with no plausible path to a broken consensus or security property. The concrete consequence is a wrong diagnostic value on the failure path: when a random combination causes a row expected invalid to pass CheckTxScripts, the message names the loop''s map entry instead of the 23-bit flags value actually passed, so a maintainer cannot reconstruct the TAPSCRIPT_C2 bit or reproduce the failing draw and may misread which flag was tested. The valid-transaction loop at line 235 shows the intended diagnostic. The trigger is a test failure path, so the effect is confined to test reporting.'
assumptions:
- PIN-EXT-ext-hashstone-rest is bitcoin-hashstone/bitcoin at commit b469e9c9409301429f46a1fbeda005df702e7ca0; the three cited files' git blob hashes were recomputed and match sources.txt.
- The question concerns the message emitted when CheckTxScripts at line 325 returns false, i.e. when a row expected to remain invalid passes under the random flag combination.
- The message includes strTest, which is the JSON row and hence the parsed verify_flags, but not the random draw; even with strTest, random bit 22 remains unknown whenever verify_flags lacks SCRIPT_VERIFY_TAPSCRIPT_C2.
- name is the map entry from mapFlagNames; line 324's expression contains neither name nor the loop's flag, and the bit model in check_diagnostic.py shows both bit-22 outcomes are possible for the same base flags.
- Static source reading plus the text/bit script only; no node or unit test was built or run because the defect is visible in the diagnostic string and mask construction.
evidence: 'Read PIN-EXT-ext-hashstone-rest (bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0), recomputed git blobs with git hash-object and in check_diagnostic.py: src/test/transaction_tests.cpp dd08046e9a5e0212a4dc76c27bac6e1548936b60 (L316-328 loop; L324 random combination; L325 CheckTxScripts call; L326 BOOST_ERROR prints name; L225-236 tx_valid counterpart with ToString(flags.as_int()) at L235; L131-140 FillFlags only adds WITNESS and P2SH), src/script/interpreter.h f4d6ea0391e301f09bc3eb04680e8da3b3a525ab (L149-168: 23 flags bits 0-22, P2MR bit 21, TAPSCRIPT_C2 bit 22, max mask 0x7fffff), src/script/interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330 (L2431-2461 mapFlagNames includes P2MR and TAPSCRIPT_C2). Ran python3 check_diagnostic.py (output in check_diagnostic.out): confirmed the predicates above, the FillFlags model, and that with base verify_flags clear of bit 22, draws with and without bit 22 give opposite TAPSCRIPT_C2 bits for the same printed loop
  name. Also compared PIN-EXT-ext-hashstone-rest-r2 transaction_tests.cpp L324-326 in prose: the same name diagnostic remains at 50004e9dcfe7, but no r2 line is used as a pin.'
finder_confidence: 0.95
prior_art: 'Required prior records FND-187440, FND-189161, FND-190003, FND-193907, FND-195845, FND-328675, GRV-195825, GRV-196776, GRV-199568, GRV-199798 and GRV-204176 cover 0xc2 vector gaps, activation tests, mempool/block journeys, SignatureHashSchnorr layout and interpreter checks; none examines the tx_invalid random-flag diagnostic. GRV-188597 and GRV-207821 note that transaction_tests.cpp lines 233 and 324 draw random flags over 23 bits that include P2MR and TAPSCRIPT_C2, but neither checks what the failure message prints. None reports the line-326 wrong field: this check identifies that the message prints the loop map entry name instead of the flags value and shows the TAPSCRIPT_C2 bit of the actual combination is not recoverable from it.'
pins:
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/transaction_tests.cpp
  blob: dd08046e9a5e0212a4dc76c27bac6e1548936b60
  lines: 316-328
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/transaction_tests.cpp#L316-L328
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/transaction_tests.cpp
  blob: dd08046e9a5e0212a4dc76c27bac6e1548936b60
  lines: 225-236
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/transaction_tests.cpp#L225-L236
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/transaction_tests.cpp
  blob: dd08046e9a5e0212a4dc76c27bac6e1548936b60
  lines: 131-140
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/transaction_tests.cpp#L131-L140
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 149-168
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L149-L168
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2431-2461
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2431-L2461
links:
- type: about
  target: COD-hashstone-pr7-tapscript-c2
- type: cites
  target: FND-187440
- type: cites
  target: FND-189161
- type: cites
  target: FND-190003
- type: cites
  target: FND-193907
- type: cites
  target: FND-195845
- type: cites
  target: FND-328675
- type: cites
  target: GRV-195825
- type: cites
  target: GRV-196776
- type: cites
  target: GRV-199568
- type: cites
  target: GRV-199798
- type: cites
  target: GRV-204176
- type: cites
  target: GRV-207821
- type: cites
  target: GRV-188597
---

# Random-flag failure message prints the loop entry name, not the flags value

## What the text says

The invalid-transaction loop at src/test/transaction_tests.cpp lines 316-328 tries each row with one added flag, then with a random combination built at line 324 from the row's parsed flags and a fresh random draw. If CheckTxScripts reports an expected-invalid row as valid, line 326 prints the current map entry name.

## The issue

The printed name is the loop's iteration key, not an input to the random combination at line 324; FillFlags only adds WITNESS and P2SH. The valid-transaction loop at lines 225-236 prints the integer flags value instead. The TAPSCRIPT_C2 bit passed to CheckTxScripts is the row's parsed bit OR the unlogged random bit 22, so the message alone cannot reconstruct it; naming TAPSCRIPT_C2 does not imply that bit was set.

## Does it matter

On a random-flag failure, the report conflates the loop entry with the tested configuration, so a maintainer cannot tell whether TAPSCRIPT_C2 was included or reproduce the draw. Transaction verdicts and consensus are unaffected.

## What would fix it

Print the integer flags value passed to CheckTxScripts, as line 235 does, instead of the map entry name.

## Words I introduce

None beyond the source's own terms (flags, mapFlagNames, random combination).

# LSE-388337 / TASK-999389 working notes

Baseline R4; target `COD-hashstone-pr7-tapscript-c2`; primary pin
`PIN-EXT-ext-hashstone-rest` (bitcoin-hashstone/bitcoin
`b469e9c9409301429f46a1fbeda005df702e7ca0`).

## Question answered

Does the random-flag diagnostic in the `tx_invalid` loop identify whether
`TAPSCRIPT_C2` was in the tested combination? **No.** The message at
`src/test/transaction_tests.cpp` L326 prints `name`, the enclosing loop's
map-entry key, not the `flags` value passed to `CheckTxScripts` at L325.

## Source facts

- `src/test/transaction_tests.cpp` blob
  `dd08046e9a5e0212a4dc76c27bac6e1548936b60`.
  - L316-328: `for (const auto& [name, flag] : mapFlagNames)`.
  - L318: individual check `flags = FillFlags(verify_flags | flag)` and
    L321 message prints `name`.
  - L324: random check
    `flags = FillFlags(verify_flags | script_verify_flags::from_int(m_rng.randbits(MAX_SCRIPT_VERIFY_FLAGS_BITS)));`
    — line 324 contains neither `name` nor standalone `flag`.
  - L325: passes `flags` to `CheckTxScripts`.
  - L326: failure message prints `name`, not `flags`.
- `src/test/transaction_tests.cpp` L225-236 is the `tx_valid` analogue and
  L235 prints `ToString(flags.as_int())`. This shows the intended pattern
  and that the `tx_invalid` line is inconsistent with its sibling.
- `src/test/transaction_tests.cpp` L131-140 `FillFlags` only sets
  `SCRIPT_VERIFY_WITNESS` from `CLEANSTACK` and `SCRIPT_VERIFY_P2SH` from
  `WITNESS`; it never touches `SCRIPT_VERIFY_TAPSCRIPT_C2`.
- `src/script/interpreter.h` blob
  `f4d6ea0391e301f09bc3eb04680e8da3b3a525ab` L50-168: enum has 23 flags
  at bits 0-22; `P2MR` is bit 21, `TAPSCRIPT_C2` is bit 22;
  `MAX_SCRIPT_VERIFY_FLAGS_BITS = 23`, mask `0x7fffff`.
- `src/script/interpreter.cpp` blob
  `49112ff94aa1f95e4c4afdda35a0b3d1d7162330` L2431-2461:
  `ScriptFlagNamesToEnum()` includes both `P2MR` and `TAPSCRIPT_C2`.

## Consequence

When a random combination causes an expected-invalid row to pass
`CheckTxScripts`, the failure report names the loop entry (for example
`TAPSCRIPT_C2`) instead of the 23-bit `flags` value actually passed. The
random draw is unlogged. The `TAPSCRIPT_C2` bit of the passed flags is
`verify_flags` bit 22 OR random draw bit 22 (FillFlags does not affect it).
If the row's parsed flags lack bit 22, both outcomes are possible for the
same printed `name`; even `name == "TAPSCRIPT_C2"` does not imply bit 22
was set. A maintainer cannot reconstruct the bit or reproduce the failing
configuration from the message alone. Verdicts and consensus are
unaffected: test-only diagnostic wrong value (low severity).

## Checks run

`python3 check_diagnostic.py` (output `check_diagnostic.out`) parsed the
pinned files, recomputed blobs, printed the loops, verified the predicates
above, parsed the enum, confirmed the name map, and modeled `FillFlags`
and the two random bit-22 outcomes. No node or test binary was built or
run; the defect is in literal source text and the mask construction.

Also compared at the r2 pin `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2`:
`transaction_tests.cpp` L324-326 still prints `name`, so the same
diagnostic is present there. Only R4 `PIN-EXT-ext-hashstone-rest` is cited
in `pins`.

## Prior art read

Read required prior records `FND-187440`, `FND-189161`, `FND-190003`,
`FND-193907`, `FND-195845`, `FND-328675`, `GRV-195825`, `GRV-196776`,
`GRV-199568`, `GRV-199798`, `GRV-204176`, plus `GRV-207821`, `GRV-188597`,
and context records `FND-302702`, `FND-324169`, `FND-335140`. None reports
the line-326 diagnostic defect. `GRV-188597` and `GRV-207821` mention that
L233/L324 draw random flags including the new bits, but not the failure
message.

## Detail moved out of the short answer sections

The failure at block `src/test/transaction_tests.cpp` L325 emits
`Tx unexpectedly passed with random flags <name>: <strTest>`. The
`strTest` field identifies the JSON test row and therefore its parsed
`verify_flags`, but the fresh `m_rng.randbits(MAX_SCRIPT_VERIFY_FLAGS_BITS)`
draw at L324 is not logged. `FillFlags` at L131-140 adds only WITNESS and
P2SH and never sets `SCRIPT_VERIFY_TAPSCRIPT_C2`, so the TAPSCRIPT_C2 bit
actually passed to `CheckTxScripts` is the row's parsed bit OR random
draw bit 22. When the parsed bit is clear, both random outcomes are
possible for the same printed loop name; even a message naming
`TAPSCRIPT_C2` does not force that bit to have been set. The analogous
`tx_valid` loop at L225-236 prints `ToString(flags.as_int())` at L235,
the intended diagnostic pattern. The consequence is confined to the
test failure report: verdicts and consensus behaviour are unchanged.


## Script check_diagnostic.py

```python
#!/usr/bin/env python3
"""Re-check whether transaction_tests.cpp tx_invalid's random-flag message
can reveal the TAPSCRIPT_C2 bit of the mask passed to CheckTxScripts.

Static text/bit check at the pinned hashstone-rest commit; no node build.
"""
import hashlib, pathlib, re

ROOT = pathlib.Path("pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0")
TT = ROOT / "src/test/transaction_tests.cpp"
IH = ROOT / "src/script/interpreter.h"
IC = ROOT / "src/script/interpreter.cpp"

for p in (TT, IH, IC):
    data = p.read_bytes()
    blob = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
    print(f"BLOB {p.relative_to(ROOT)} {blob}")

tt = TT.read_text().splitlines()
# 1-based line extraction helper
def L(lines, lo, hi):
    return "\n".join(f"{i+1}: {lines[i]}" for i in range(lo-1, hi))

print("\n=== tx_invalid random-flag block (lines 316-328) ===")
print(L(tt, 316, 328))
print("\n=== tx_valid random-flag block (lines 225-237) ===")
print(L(tt, 225, 237))

# Parse flag enum names order in interpreter.h
ih = IH.read_text()
m = re.search(r"enum class script_verify_flag_name : uint8_t \{(.*?)\n\};", ih, re.S)
body = m.group(1)
names = []
for line in body.splitlines():
    s = line.strip()
    if s.startswith("//") or not s or s.startswith("SCRIPT_VERIFY_END_MARKER"):
        continue
    mm = re.match(r"(SCRIPT_VERIFY_[A-Z0-9_]+),?", s)
    if mm:
        names.append(mm.group(1))
bit = {n: i for i, n in enumerate(names)}
print(f"\nENUM count={len(names)} P2MR bit={bit['SCRIPT_VERIFY_P2MR']} "
      f"TAPSCRIPT_C2 bit={bit['SCRIPT_VERIFY_TAPSCRIPT_C2']} "
      f"mask=0x{(1<<len(names))-1:06x}")

# Check the map has the name, and FillFlags source touches only three flags
ic = IC.read_text()
print("NAME_MAP has TAPSCRIPT_C2:", 'FLAG_NAME(TAPSCRIPT_C2)' in ic)
print("\n=== FillFlags (lines 131-140) ===")
print(L(tt, 131, 140))

# Textual predicates
blk_invalid = "\n".join(tt[315:328])  # lines 316-328
blk_valid = "\n".join(tt[224:237])
print("\nPREDICATE tx_invalid random random-mask uses randbits:",
      "m_rng.randbits(MAX_SCRIPT_VERIFY_FLAGS_BITS)" in blk_invalid)
print("PREDICATE tx_invalid random message prints map name:",
      '"Tx unexpectedly passed with random flags " << name' in blk_invalid)
print("PREDICATE tx_invalid random message prints flags mask:",
      "ToString(flags.as_int())" in blk_invalid)
print("PREDICATE tx_valid random message prints flags mask:",
      "ToString(flags.as_int())" in blk_valid)
rand_line = tt[323]  # line 324
print("PREDICATE random flags line (324) contains name:", "name" in rand_line)
print("PREDICATE random flags line (324) contains standalone loop flag:",
      bool(re.search(r"\bflag\b", rand_line)))
print("PREDICATE random flags message (326) prints flags variable:",
      "flags" in tt[325].split("<<", 1)[1] if "<<" in tt[325] else False)

# Model: FillFlags only adds CLEANSTACK->WITNESS->P2SH; it never touches C2.
c2mask = 1 << bit['SCRIPT_VERIFY_TAPSCRIPT_C2']
P2SH, WITNESS, CLEANSTACK = (1 << bit[x] for x in
    ("SCRIPT_VERIFY_P2SH", "SCRIPT_VERIFY_WITNESS", "SCRIPT_VERIFY_CLEANSTACK"))
def fill_flags(f):
    if f & CLEANSTACK: f |= WITNESS
    if f & WITNESS: f |= P2SH
    return f

# For base verify_flags with C2 clear, a random draw can set or clear bit 22.
# Show both outcomes occur for the same message text (same replayed name).
for base_c2 in (0, c2mask):
    outcomes = {}
    for r in (0, c2mask):
        f = fill_flags(base_c2 | r)
        outcomes[r != 0] = bool(f & c2mask)
    print(f"MODEL base_C2={base_c2!=0}: draw_without_C2 -> mask_C2={outcomes[False]}, "
          f"draw_with_C2 -> mask_C2={outcomes[True]}")
print("CONCLUSION: the message prints the loop label name; the C2 bit of flags is "
      "verify_flags_C2 OR random_draw_bit22 OR FillFlags (which does not touch it), "
      "so from (name, strTest) alone the random-draw bit22 is unknown whenever "
      "verify_flags lacks C2. Even name=='TAPSCRIPT_C2' forces nothing in flags.")
```
