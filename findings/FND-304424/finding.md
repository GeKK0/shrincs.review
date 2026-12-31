---
id: "FND-304424"
type: "finding"
title: "or1k-elf-gcc 13.2.0 9x58 p521_fe_impl_set_bytes_limit emits three secret l.bf branches"
summary: "In libsecp521r1 at 5576d1da, or1k-elf-gcc 13.2.0 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58) lowers the three p521_fe_impl_set_bytes_limit L269 compares to l.sfne/l.sfeq + l.bf secret branches at -O1..-Os; -mcmov gives 0 branches and 3 l.cmov; x86-64 branchless."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-105161"
lease: "LSE-350179"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation with no path to a
  wrong result. The library states a constant-time contract for field parsing: p521/src/ctime_tests.c
  L73-90 taints the 66-byte buf and over_buf with SECP256K1_CHECKMEM_UNDEFINE before
  p521_fe_set_bytes_limit and declassifies ok only after return at L76 and L86; p521/README.md
  L65-71 lists the 9x58 and 21x25 Mersenne fields among the constant-time secret paths; and
  PIN-EXT-ext-libsecp521r1 carries constant_time_claim: true (L106). On 32-bit OpenRISC with
  or1k-elf-gcc 13.2.0 and the 9x58 backend selected by -DUSE_FORCE_WIDEMUL_INT128_STRUCT, the three
  input-derived equality/inequality terms of field_9x58_impl.h L269 lower to l.sfne/l.sfeq plus
  l.bf branches at -O1, -O2, -O3 and -Os, splitting (w[8] >> 9) != 0, all == P521_FE_M and
  r->n[8] == P521_FE_TOPM into three observable branches; -mcmov lowers the same compares to
  l.cmov and removes them. Results are unchanged. Kept low because the in-scope callers pass public
  or host-supplied encodings (GRV-130816), so the immediate impact is the broken constant-time
  contract on this target and backend rather than a present secret leak; the accepted sibling
  FND-293379 (or1k-elf-gcc 13.2.0, 21x25) and FND-273292 (SH/MSP430 9x58) were rated the same.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true), the 9x58 66-byte field
  parser p521_fe_impl_set_bytes_limit (p521/src/field_9x58_impl.h:262-272; release alias
  p521_fe_set_bytes_limit at p521/src/field.h:60) evaluates line 269
  `overflow = (int)((w[8] >> 9) != 0) | ((int)(all == P521_FE_M) & (int)(r->n[8] == P521_FE_TOPM));`
  and line 271 `return !overflow;` on limbs produced by p521_bytes_to_words (L245-251) and
  p521_fe_unpack_words (L231-243), whose loops test only public indices. The 9x58 backend is
  selected by -DUSE_FORCE_WIDEMUL_INT128_STRUCT (src/util.h:315-318 defines
  SECP256K1_WIDEMUL_INT128 and SECP256K1_INT128_STRUCT; p521/src/field.h:28-32 then includes
  field_9x58.h). Compiled with or1k-elf-gcc (GCC) 13.2.0, default flags (no -mhard-mul, no
  -mcmov), at -O1, -O2, -O3 and -Os (compile-only -S, VERIFY off), a one-wrapper probe calling
  p521_fe_impl_set_bytes_limit has exactly 3 conditional branches in its body at every level and
  all 3 are secret compares on the three line-269 tests: l.sfeq on all == P521_FE_M,
  l.sfeq on r->n[8] == P521_FE_TOPM, and l.sfne on (w[8] >> 9) != 0. At -O2 the sequence is
  l.sfeq r17, r29 at instruction 52 feeding l.bf .L10 at 62 (after folding all = n[0]&..&n[7] with
  0x03ffffffffffffff), l.sfeq r17, r29 at 65 feeding l.bf .L8 at 67 (r->n[8] xor 0x01ffffffffffffff),
  and l.sfne r19, r29 at 70 feeding l.bf .L9 at 72 ((w[8] >> 9) | high-bits folded). With -mcmov
  the same probe has 0 conditional branches and 3 l.cmov at -O1, -O2, -O3 and -Os, pinning the
  mechanism to the 0/1 compare select. Controls on the same pinned tree: gcc-13 13.3.0 and
  clang-18 18.1.3 x86-64 9x58 at -O2/-O3 are branchless apart from a stack-canary or loop branch;
  clang-18 18.1.3 thumbv6m 9x58 has the fixed-count loop branch only (GRV-170244); the default
  or1k 21x25 backend is FND-293379. This contradicts the constant-time expectation recorded for
  this function in p521/src/ctime_tests.c:73-90.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 32-bit OpenRISC 1000 processor compiled with or1k-elf-gcc 13.2.0 default flags (no -mhard-mul, no -mcmov) at -O1, -O2, -O3 or -Os, VERIFY off, with the 9x58 backend forced by -DUSE_FORCE_WIDEMUL_INT128_STRUCT (src/util.h:315-318); the default 32-bit build selects 21x25 through the util.h:341-344 fallback and is covered by FND-293379."
  - "All source reading and compilation is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; only -S output was inspected with a declarative-only freestanding header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure execution path, instruction count, branch predictor state or power during a call of p521_fe_impl_set_bytes_limit sees which of the three compare branches is taken and learns the individual sub-predicates of the range check; parsed values and the returned ok are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pin manifest:
  p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_21x25_impl.h
  0ba766e7357c1d18aebd5e841677ca7de5f9924e, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/field_9x58.h
  f674335c7fd63473cfa05f61854f4f1e20b59d88, p521/src/field_21x25.h
  7df9ca939b4d3f6d0ea38cefe04d568396827117, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3, p521/src/ctime_tests.c
  ae2df246c225fc0d39776ca1858ed25c598b32b4, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. wrap.c includes field_impl.h and exposes
  p521_fe_impl_set_bytes_limit as w1755_sbl; it was compiled with or1k-elf-gcc 13.2.0 with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1 -O2 -O3 -Os (four -S outputs in evidence/). The 9x58
  table: body 88/88/234/87 instructions and 3/3/3/3 conditional branches at -O1/-O2/-O3/-Os, all
  three on the L269 compares (compare->branch pairs listed in evidence output.txt); with -mcmov
  0 branches and 3 l.cmov at every level. The 21x25 default build of the same probe has the three
  L196 compare branches plus public loop compares at -O1/O2/Os (4 body branches) and 18 branches
  at -O3, matching FND-293379. Controls on the same pinned tree: gcc-13 13.3.0 x86-64 9x58 -O2 45
  instructions 1 branch (jne stack canary), -O3 68 instructions 1 branch; clang-18 18.1.3 x86-64
  9x58 -O2 83 instructions 1 loop branch, -O3 78 instructions 0 branches.
  findings/FND-304424/evidence/or1k-9x58-set_bytes_limit.txt records commands, compiler version,
  the per-level table, the compare->branch pairs and the verbatim -O2 body.
evidence_receipts:
  - claim: "field_9x58_impl.h L262-272: all = n[0]&..&n[7] at L268, overflow from the three L269 compares without a volatile barrier, clear w at L270, return !overflow at L271; ctime_tests.c L73-90 taints buf and over_buf around the call."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at the pinned blobs; ctime_tests.c lines also read at the same commit."
  - claim: "or1k-elf-gcc 13.2.0 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os: exactly 3 conditional branches in the p521_fe_impl_set_bytes_limit body, all l.sfne/l.sfeq compare branches on the three L269 terms (at -O2: sfeq 52 -> bf .L10 62, sfeq 65 -> bf .L8 67, sfne 70 -> bf .L9 72)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection with a freestanding declaration shim; the term mapping is by def-use reading of the assembly against L268-269, not by execution."
    evidence_path: "findings/FND-304424/evidence/or1k-9x58-set_bytes_limit.txt"
  - claim: "or1k-elf-gcc 13.2.0 with -mcmov: 0 conditional branches and 3 l.cmov at -O1..-Os; gcc-13 13.3.0 and clang-18 18.1.3 x86-64 9x58 -O2/-O3 are branchless apart from a stack-canary or loop branch."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection; no hardware timing measurements."
    evidence_path: "findings/FND-304424/evidence/or1k-9x58-set_bytes_limit.txt"
  - claim: "PIN-EXT-ext-libsecp521r1 sets constant_time_claim: true (L106); p521/README.md L65-71 lists the 9x58 and 21x25 Mersenne fields among constant-time secret paths."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Read of the pin manifest and README at the pinned commit."
finder_confidence: 0.88
prior_art: "Checked merged records on upstream/main with MCP search on or1k 9x58 p521_fe_impl_set_bytes_limit, OpenRISC 9x58 set_bytes_limit l.sfeq, p521_fe_impl_set_bytes_limit and set_bytes_mod branch; gh pr list --state all for 'or1k set_bytes_limit' and 'set_bytes_limit or1k'; the lane drafts and w1745/w1755 progress notes; and duplicate_check on the finding and both follow-up titles (duplicate: false; nearest FND-293379 0.625). FND-293379 (merged, accepted low) reports or1k-elf-gcc 13.2.0 default 21x25 on the same function at 5576d1da; it does not cover the 9x58 backend. FND-273292 (merged, accepted low) reports sh-elf-gcc 13.2.0 9x58 and msp430-elf-gcc 9.3.1.11 9x58 plus avr-gcc 7.3.0 21x25, no OpenRISC. FND-148242 (accepted low) is clang 21.1.8 Cortex-M0/PPC32 21x25; FND-298636 is clang-18 AVR 21x25; GRV-170244 is a clang-18 null (Cortex-M0 blo mapped to FND-148242) that lists no or1k result. FND-290713 (accepted low) is or1k-elf-gcc 13.2.0 9x58 p521_fe_impl_is_zero, a different function; its proposed follow-up LEAD-auto-FND-290713-1 asks exactly about the 9x58 set_bytes_limit overflow test, which this record answers. FND-121381 (accepted low) is the set_bytes_mod residue on x86-64, a different mechanism. GRV-082967 and GRV-074708 cover x86-64/i686/armv7 branchless builds; OpenRISC is not in their matrices. No record found reports or1k-elf-gcc 13.2.0 9x58 p521_fe_impl_set_bytes_limit branches."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "262-272"
    symbol: "p521_fe_impl_set_bytes_limit 9x58: w[9] L263, all L268, overflow L269, return L271"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L262-L272"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "191-198"
    symbol: "p521_fe_impl_set_bytes_limit 21x25 sibling (FND-293379)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L191-L198"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58.h"
    blob: "f674335c7fd63473cfa05f61854f4f1e20b59d88"
    lines: "12-14"
    symbol: "P521_FE_M 0x03ffffffffffffff, P521_FE_TOPM 0x01ffffffffffffff"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h#L12-L14"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field.h"
    blob: "efe0d041af7df28dacd3845e060377612aa9033d"
    lines: "56-61"
    symbol: "release alias p521_fe_set_bytes_limit to p521_fe_impl_set_bytes_limit at L60"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h#L56-L61"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "175-187"
    symbol: "p521_fe_set_bytes_limit wrapper tests the return value at L177"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L175-L187"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "73-90"
    symbol: "constant-time field parsing: CHECKMEM_UNDEFINE buf and over_buf around set_bytes_limit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L73-L90"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths: 9x58 and 21x25 Mersenne fields"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "262-266"
    symbol: "secp521r1_pubkey_load calls p521_fe_set_bytes_limit at L264-265"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L262-L266"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "879-884"
    symbol: "p521_ge_from_bytes calls p521_fe_set_bytes_limit at L880-881"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L879-L884"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "315-318"
    symbol: "USE_FORCE_WIDEMUL_INT128_STRUCT selects SECP256K1_WIDEMUL_INT128 with SECP256K1_INT128_STRUCT"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L315-L318"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/eckey_impl.h"
    blob: "ffa2d7c46d333bc5c2ac4d9864092369fae28f3c"
    lines: "33-37"
    symbol: "p521_eckey_pubkey_parse_packed calls p521_fe_set_bytes_limit at L35"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L33-L37"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-293379"
    note: "Reports the same three secret or1k-elf-gcc 13.2.0 branches on the 21x25 set_bytes_limit (field_21x25_impl.h L196) at the same commit; this record extends it to the 9x58 backend (field_9x58_impl.h L269), a separate width and constant."
  - type: "cites"
    target: "FND-273292"
    note: "Reports sh-elf-gcc 13.2.0 9x58, msp430-elf-gcc 9.3.1.11 9x58 and avr-gcc 7.3.0 21x25 on the same function at the same commit; this record adds or1k-elf-gcc 13.2.0 9x58 with the l.sfne/l.sfeq + l.bf lowering and the -mcmov control."
  - type: "cites"
    target: "FND-148242"
    note: "Reports clang 21.1.8 Cortex-M0 and PPC32 21x25 set_bytes_limit branches; different compiler and target; this record is GCC on OpenRISC with 9x58."
  - type: "cites"
    target: "FND-290713"
    note: "Accepted or1k-elf-gcc 13.2.0 9x58 p521_fe_impl_is_zero finding; its proposed follow-up LEAD-auto-FND-290713-1 asks about the 9x58 set_bytes_limit overflow test, which this record answers on the same compiler, target and backend."
  - type: "cites"
    target: "GRV-170244"
    note: "Null result where clang 18 keeps 9x58 set_bytes_limit branchless on aarch64, armv7a, thumbv4t and Cortex-M0; this record adds the or1k-elf-gcc 13.2.0 9x58 positive case."
follow_ups:
  - title: "Does gcc 13.2.1 for Cortex-M0 with the 9x58 backend lower p521_fe_impl_set_bytes_limit line 269 to secret branches?"
    question: "In p521/src/field_9x58_impl.h L262-272 (5576d1da), or1k-elf-gcc 13.2.0 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits three secret l.bf branches on the L269 terms (FND-304424). Compile the same wrapper with arm-none-eabi-gcc 13.2.1 -mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os: how many conditional branches does the 9x58 set_bytes_limit body have, and how many test the L269 terms (all == P521_FE_M, r->n[8] == P521_FE_TOPM, (w[8] >> 9) != 0)?"
    why: "GRV-170244 records that GCC ARM was absent from the clang-18 matrix, and FND-148242 controls cover gcc Cortex-M0 only on the 21x25 backend. Whether GCC Thumb-1 keeps the 9x58 L269 terms branchless is not recorded."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Does or1k-elf-gcc 13.2.0 lower the 9x58 p521_fe_impl_set_bytes_mod body to input-dependent branches?"
    question: "In p521/src/field_9x58_impl.h L252-260 (5576d1da), the wrapper probe for the 9x58 backend with or1k-elf-gcc 13.2.0 -O2 shows 3 conditional branches in p521_fe_impl_set_bytes_limit (FND-304424) and one branch in p521_fe_impl_set_bytes_mod. Is that set_bytes_mod branch a secret-dependent carry branch on r->n[0] += hi, or only a public loop/compare branch, and how many secret branches does the 9x58 and 21x25 set_bytes_mod body have at -O1, -O2, -O3 and -Os?"
    why: "FND-121381 reports unwiped hi/register residue in set_bytes_mod on x86-64, not branch lowering; FND-293379 and FND-304424 cover only set_bytes_limit. The 9x58 set_bytes_mod add/carry lowering on or1k is not recorded."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

# or1k-elf-gcc 13.2.0 9x58 p521_fe_impl_set_bytes_limit emits three secret l.bf branches

## What the text says

`p521/src/ctime_tests.c` L73-90 marks the 66-byte inputs secret with
`SECP256K1_CHECKMEM_UNDEFINE` before `p521_fe_set_bytes_limit` and declassifies the return only
after the call (L76, L86). `p521/README.md` L65-71 lists the 9x58 and 21x25 Mersenne fields
among the constant-time secret paths. In `p521/src/field_9x58_impl.h` L262-272,
`p521_fe_impl_set_bytes_limit` computes `all` at L268, the overflow flag from three comparisons
at L269, clears `w` at L270 and returns `!overflow` at L271.

## The issue

Line 269 has no volatile or assembly barrier. With or1k-elf-gcc 13.2.0 and the 9x58 backend
selected by `-DUSE_FORCE_WIDEMUL_INT128_STRUCT`, the compiled body at -O1, -O2, -O3 and -Os has
exactly three conditional branches, all testing those comparisons: two `l.sfeq` on
`all == P521_FE_M` and `r->n[8] == P521_FE_TOPM`, and one `l.sfne` on `(w[8] >> 9) != 0` (at
-O2 the compare and branch pairs are 52/62, 65/67 and 70/72). Adding `-mcmov` replaces the
compares with three `l.cmov` and leaves no conditional branch.

## Does it matter

Defence in depth: the callers in `p521_impl.h` L264-265, `group_impl.h` L880-881 and
`eckey_impl.h` L35 parse public or host-supplied encodings, so no present secret leak is shown
and returned values are unchanged. An observer reading branch state or timing learns the
individual sub-predicates of the range check.

## What would fix it

Apply the volatile-reload mask barrier used elsewhere in this tree to the three terms of line
269 (or compile with `-mcmov`), or record the 9x58 OpenRISC lowering as outside the
constant-time contract.

## Words I introduce

- 9x58 backend: the `SECP256K1_WIDEMUL_INT128` field layout of nine 58-bit limbs selected when
  `USE_FORCE_WIDEMUL_INT128_STRUCT` is defined (`src/util.h` L315-318).
- `l.sfeq` / `l.sfne` + `l.bf`: OpenRISC flag-setting compare and conditional branch pair.
- `-mcmov`: or1k-elf-gcc option that lowers compare-select to the `l.cmov` instruction.

## Prior art and differences

FND-293379 (accepted low) reports or1k-elf-gcc 13.2.0 default 21x25 on the same function and
commit (3 secret `l.sfne`/`l.sfeq` + `l.bf`); this record is the 9x58 width, with 64-bit
58-bit-limb constants (`field_9x58.h` L12-14) and a different branch site set. FND-273292
(accepted low) covers sh-elf-gcc 13.2.0 9x58, msp430-elf-gcc 9.3.1.11 9x58 and avr-gcc 7.3.0
21x25, not OpenRISC. FND-148242 is clang 21.1.8 Cortex-M0/PPC32 21x25; FND-298636 is clang-18
AVR 21x25. GRV-170244 is a clang-18 null that lists no OpenRISC result. FND-290713 is the
or1k-elf-gcc 13.2.0 9x58 `p521_fe_impl_is_zero` finding; its proposed follow-up
LEAD-auto-FND-290713-1 asks about this overflow test. GRV-082967 and GRV-074708 cover
x86-64/i686/armv7 branchless builds only.

## Scope and method

Read-only static audit and compile-only (-S) builds at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Evidence file
`or1k-9x58-set_bytes_limit.txt` records commands, compiler version, the per-level table, the
compare-to-branch pairs and the verbatim -O2 body.
