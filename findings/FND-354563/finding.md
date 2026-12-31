---
id: "FND-354563"
type: "finding"
title: "clang-18 18.1.3 --target=sparc lowers 9x58 p521_fe_impl_normalize to a secret branch at L64"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc (SPARC V8) lowers the (int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M) comparison at line 64 of the 9x58 p521_fe_impl_normalize (field_9x58_impl.h:43-82) to one conditional be at -O1..-Os for default/leon3/v8/v9; x86-64 branchless."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-109286"
lease: "LSE-405677"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 9x58 uint128
  field and constant-time scalar arithmetic among the constant-time secret
  paths and the pin carries constant_time_claim: true. In the 9x58 backend
  p521_fe_impl_normalize (field_9x58_impl.h:43-82) computes
  x = (t8 >> 57) | (uint64_t)((int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M))
  at line 64 and is documented as constant-time final reduction. On 32-bit
  SPARC V8 and V9 with clang 18.1.3 the comparison is a cmp/be whose taken path
  sets the equality term to 1 and whose fall-through sets it to 0, so an
  observer of timing, instruction count, branch state or power learns whether
  the field element is all-ones (p) before reduction. Returned values are
  unchanged; kept low following the accepted 21x25 SPARC V8 record FND-147807
  and the accepted 9x58 normalize records FND-297623, FND-298264 and FND-353323.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true), the 9x58
  p521_fe_impl_normalize (p521/src/field_9x58_impl.h:43-82) folds the top limb,
  carries once, and computes
  x = (t8 >> 57) | (uint64_t)((int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M))
  at line 64; the C source has no conditional branch on x. Compiled
  compile-only (-S, -g1, VERIFY off, EXHAUSTIVE_TEST_ORDER off) with Ubuntu
  clang 18.1.3 (1ubuntu1) --target=sparc, which selects the 32-bit SPARC V8
  instruction set, and -DUSE_FORCE_WIDEMUL_INT128_STRUCT to select the 9x58
  backend (field_impl.h includes field_9x58_impl.h), a noinline wrapper void
  wf_normalize(p521_fe *a) { p521_fe_impl_normalize(a); } keeps the line 64
  comparison as a conditional branch at every setting tested: at -O1, -O2, -O3
  and -Os the wrapper body has exactly one conditional branch, at line 64
  column 59, cmp %o4, 0 followed by be .LBB0_2, where %o4 is the OR of the
  branchlessly computed (t8 == P521_FE_TOPM) and (m == P521_FE_M) terms
  (xor/orn sequences at line 64 columns 42 and 69); the taken path sets the
  equality term to 1 and the fall-through sets it to 0, so its direction is the
  secret field value. The same holds for the default CPU, -mcpu=leon3 and
  -mcpu=v8, and unlike the scalar helpers -mcpu=v9 keeps the cmp/be branch at
  line 64 at -O1..-Os (1 conditional branch at every level). Controls with the
  same probe: clang-18 and gcc-13 on x86-64 at -O2 with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT have 0 conditional branches in the wrapper
  body. The default 21x25 backend compiled with the same probe has 6/4/2/6
  branches at -O1/-O2/-O3/-Os; that is the other backend and a separate cell
  (FND-147807 covers Debian Clang 19.1.7 there).
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 32-bit SPARC V8/V9 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3, -mcpu=v8 or -mcpu=v9) at -O1, -O2, -O3 or -Os, VERIFY off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 field backend."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_impl_normalize learns whether the field element is p before reduction; the returned value and the result are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest baseline/external/PIN-EXT-ext-libsecp521r1.md:
  p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
  p521/src/field_9x58.h f674335c7fd63473cfa05f61854f4f1e20b59d88,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/src/field.h efe0d041af7df28dacd3845e060377612aa9033d,
  p521/src/field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
  p521/src/group_impl.h e4879a33d4acb762f2fd5531d3a1b34d925a21b7,
  p521/src/modules/silentpayments/main_impl.h 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42;
  p521/src/ecdsa_impl.h f61260705520175d241c32ecf8130f8cc4021869 is not
  listed in the pin and is cited by path and line. clang-18 18.1.3
  --target=sparc -S, 9x58 backend: the wf_normalize wrapper body has 1
  conditional branch at line 64 col 59 at -O1, -O2, -O3 and -Os for default
  CPU, -mcpu=leon3, -mcpu=v8 and -mcpu=v9. Evidence file
  findings/FND-354563/evidence/clang-18-sparc-9x58-p521_fe_impl_normalize.txt
  records the compiler version, commands, the branch table, the verbatim -O2
  body and v9 excerpt, and the x86-64 clang-18/gcc-13 controls.
evidence_receipts:
  - claim: "The 9x58 p521_fe_impl_normalize (field_9x58_impl.h:43-82) computes x = (t8 >> 57) | (uint64_t)((int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M)) at line 64 and reduces T - (2^521 - 1) in constant time."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned 9x58 header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits a conditional cmp/be at line 64 col 59 of the wf_normalize wrapper at -O1, -O2, -O3 and -Os for default CPU, -mcpu=leon3, -mcpu=v8 and -mcpu=v9; it is the only conditional branch in the body."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made, and -Oz was not tested."
    evidence_path: "findings/FND-354563/evidence/clang-18-sparc-9x58-p521_fe_impl_normalize.txt"
  - claim: "p521_fe_normalize is called on secret points in ECDSA signing (ecdsa_impl.h:193-194), the silent payments shared secret (modules/silentpayments/main_impl.h:81-82) and the ge_to_storage helper (group_impl.h:838-839)."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; ecdsa_impl.h is not listed in the pin."
  - claim: "p521/README.md:65-71 lists the 9x58 field among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on 9x58 p521_fe_impl_normalize SPARC, 9x58 field normalize clang-18 sparc secret branch and 9x58 p521_fe_impl_normalizes_to_zero; gh pr list --state all for '9x58' and open PRs for 'sparc'; a grep of drafts/FND-*.md for sparc; and duplicate_check on the finding title and both follow-up titles (all duplicate: false; the nearest hit is FND-353323, clang-18 18.1.3 --target=msp430 9x58 normalize carries). FND-147807 (accepted) is Debian Clang 19.1.7 for the 21x25 p521_fe_impl_normalize on SPARC V8; FND-157628 and FND-157629 are Debian clang 14.0.6 SPARC V8 for the 21x25 normalizes_to_zero and set_bytes_limit; FND-343869 is SPARC V8 clang 18 and 22 for the 9x58 int128_struct carries in p521_modinv64 and 9x58 mul/sqr, not the line 64 equality terms. FND-297623 and FND-298264 (clang-18 18.1.3 AVR), FND-275867 (msp430-elf-gcc 9.3.1) and FND-353323 (clang-18 msp430) cover the same 9x58 normalize terms on other targets. GRV-211639 (accepted null, blocked-tool) reports the SPARC V8 Clang 18/22 9x58 field lowering as unmeasured and verified only the source predicates, callers and witnesses with an x86-64 control; this record measures that cell. GRV-158336 notes 9x58 was left open. None reports Ubuntu clang 18.1.3 --target=sparc lowering of the 9x58 p521_fe_impl_normalize."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "43-82"
    symbol: "p521_fe_impl_normalize"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L43-L82"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "139-157"
    symbol: "p521_fe_impl_normalizes_to_zero at L156"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L139-L157"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "87-95"
    symbol: "p521_fe_normalize wrapper at L87"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L87-L95"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "78-84"
    symbol: "p521_fe_normalize on the shared secret at L81-82"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L78-L84"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "836-842"
    symbol: "p521_ge_impl_to_storage normalize at L838-839"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L836-L842"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "866-872"
    symbol: "p521_ge_impl_from_storage normalize at L869-870"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L866-L872"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-147807"
    note: "Accepted Debian Clang 19.1.7 SPARC V8 record for the 21x25 p521_fe_impl_normalize line 56 terms; this record is Ubuntu clang 18.1.3 on the 9x58 backend at line 64, a different backend and compiler version."
  - type: "cites"
    target: "FND-343869"
    note: "Accepted SPARC V8 clang 18 and 22 record for the 9x58 int128_struct carries in p521_modinv64 and 9x58 mul/sqr; this record is the line 64 equality comparison inside 9x58 normalize."
  - type: "cites"
    target: "FND-297623"
    note: "Accepted clang-18 18.1.3 AVR record for the 9x58 normalize equality terms; different target."
  - type: "cites"
    target: "FND-353323"
    note: "Accepted clang-18 18.1.3 --target=msp430 9x58 normalize carries record; different target and instruction sequence."
  - type: "cites"
    target: "GRV-211639"
    note: "Accepted blocked-tool null stating the SPARC V8 Clang 18/22 9x58 field lowering was unmeasured there; this record supplies that measurement."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparc lower the 9x58 p521_fe_impl_set_bytes_limit overflow terms to secret branches?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, does the 9x58 p521_fe_impl_set_bytes_limit (p521/src/field_9x58_impl.h:262-272) lower overflow = (int)((w[8] >> 9) != 0) | ((int)(all == P521_FE_M) & (int)(r->n[8] == P521_FE_TOPM)) at line 269 to secret-dependent conditional branches (a -O2 wrapper probe has 3 branches), and how many at each level?"
    why: "FND-157629 is Debian clang 14.0.6 SPARC V8 for the 21x25 set_bytes_limit; LEAD-auto-FND-298329-1 and LEAD-auto-FND-298636-1 cover clang AVR 9x58 and 21x25 set_bytes_limit; no record measures clang 18.1.3 --target=sparc on the 9x58 set_bytes_limit overflow terms."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc lower the 21x25 p521_fe_impl_normalize to secret branches?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and the default 21x25 backend, does p521_fe_impl_normalize (p521/src/field_21x25_impl.h:42-82) lower the (t20 == P521_FE_TOPM) & (m == P521_FE_M) terms at line 56 to secret-dependent conditional branches, how many at each level, and how do they compare with the Debian Clang 19.1.7 record FND-147807?"
    why: "FND-147807 is Debian Clang 19.1.7 on 21x25 normalize; FND-343869 is clang 18 SPARC V8 but only the 9x58 int128_struct carries; no record measures Ubuntu clang 18.1.3 --target=sparc on the 21x25 normalize terms."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc lowers 9x58 p521_fe_impl_normalize to a secret branch at L64

## What the text says

The 9x58 p521_fe_impl_normalize (p521/src/field_9x58_impl.h:43-82) folds the top
limb and carries once, then computes x = (t8 >> 57) | (uint64_t)((int)(t8 ==
P521_FE_TOPM) & (int)(m == P521_FE_M)) at line 64 before the constant-time final
reduction. For the all-ones state of the task (n[0..7] = P521_FE_M, n[8] =
P521_FE_TOPM) the comparison is true and x = 1, so T + 1 - 2^521 = 0: the state
reduces to zero and no distinct canonical form remains.

## The issue

On clang 18.1.3 --target=sparc with the 9x58 backend the line 64 comparison is
one conditional branch (cmp %o4, 0; be) at -O1, -O2, -O3 and -Os. The branch is
taken when both equality terms hold, so its direction is the secret field value.
-mcpu=v9 keeps the branch.

## Does it matter

p521_fe_normalize runs on secret points in ECDSA signing (ecdsa_impl.h:193-194),
the silent payments shared secret (modules/silentpayments/main_impl.h:81-82) and
ge_to_storage (group_impl.h:838).
An observer of timing or instruction path learns whether the element is p
before reduction. Returned values are unchanged.

## What would fix it

Compute the equality term without a branch (for example with a mask derived
from the XOR/OR of the compared words) or use a mode where the compare becomes
move %icc.

## Words I introduce

- t8, m: the top limb and the AND of the eight masked lower limbs in
  p521_fe_impl_normalize lines 51-57.
- cmp/be: SPARC compare and branch-if-equal on a register value.
- 9x58: the uint128 Mersenne field backend selected by
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT.

## Prior art and differences

FND-147807 (accepted) is Debian Clang 19.1.7 for the 21x25 p521_fe_impl_normalize
on SPARC V8; FND-157628 and FND-157629 are Debian clang 14.0.6 SPARC V8 for the
21x25 normalizes_to_zero and set_bytes_limit. FND-343869 is SPARC V8 clang 18
and 22 for the 9x58 int128_struct carries, not the line 64 equality terms.
FND-297623, FND-298264, FND-275867 and FND-353323 cover the 9x58 normalize terms
on AVR and msp430. GRV-211639 (accepted null) records the SPARC V8 Clang 18/22
9x58 field lowering as unmeasured.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Wrapper
void wf_normalize(p521_fe *a) calls p521_fe_impl_normalize(a) over the unmodified
pinned header with VERIFY off, -g1, -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58),
compile-only (-S):

| clang-18 18.1.3 --target=sparc, 9x58 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default CPU, wrapper branches | 1 | 1 | 1 | 1 |
| default CPU, branches at line 64:59 | 1 | 1 | 1 | 1 |
| -mcpu=leon3, wrapper branches | 1 | 1 | 1 | 1 |
| -mcpu=v8, wrapper branches | 1 | 1 | 1 | 1 |
| -mcpu=v9, wrapper branches | 1 | 1 | 1 | 1 |

At -O2 the line 64 compare is cmp %o4, 0; be .LBB0_2, with %o4 the OR of the
branchlessly computed equality terms; the taken path sets the term to 1, the
fall-through to 0. The default 21x25 backend has 6/4/2/6 branches at
-O1/-O2/-O3/-Os with the same probe (separate backend, FND-147807).
p521_fe_impl_normalizes_to_zero (9x58, line 156) has 2 branches at every level.
Controls with the same probe: clang-18 x86-64 -O2 and gcc-13 x86-64 -O2 have 0
conditional branches in the wrapper body. Only -O1, -O2, -O3 and -Os were
compiled; -Oz was not tested and no dynamic branch count or timing was measured.
