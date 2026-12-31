---
id: "FND-302450"
type: "finding"
title: "clang-18 18.1.3 for Cortex-M0 branches on the hashstone p521_u64_subb borrow at scalar_impl.h:66"
summary: "At PIN-EXT-ext-hashstone-crypto 99618baa, clang-18 18.1.3 --target=armv6m (Cortex-M0) at -O1/-O2/-O3 lowers the inlined 32-bit p521_u64_subb borrow (scalar_impl.h:66) in p521_scalar_add/set_b66_wide to 1/23/26 secret branches; gcc 13.2.1 and clang Thumb-2 are branchless."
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
task: "TASK-161009"
lease: "LSE-347883"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml: a measurable loss of security margin that keeps
  the property intact. The helper's own comment (scalar_impl.h:28-30 and 58) says the 32-bit
  halves are used so 32-bit compilers never lower 64-bit carry tests into secret-dependent
  branches, and the question asks if that holds on 32-bit Cortex-M. On clang 18.1.3 for
  armv6m (Cortex-M0/M0+/M1, Thumb-1) at -O1/-O2/-O3 the borrow extraction at scalar_impl.h:66
  is compiled to conditional branches (blo/bne) inside the inlined p521_sc_gte_n and
  p521_sc_csub_n steps, so p521_scalar_add, p521_scalar_set_b66_wide, p521_scalar_set_b66 and
  p521_scalar_mul take secret-dependent paths on the secret scalar/nonce sum words; at -O2 the
  same helper yields 25 conditional branches in p521_scalar_add, 23 of them attributed by .loc
  to line 66. On Cortex-M0 (no conditional-select, no IT) the branch sequence exposes those
  borrow bits through execution path and cycle count, as accepted FND-122570 measured for
  clang 19.1.7 (1512 + 2/3 cycles per borrow bit in one scalar addition). Medium rather than
  high: returned values are unchanged, only the compiler version 18.1.3 and Thumb-1 at
  -O1/-O2/-O3 are affected, and arm-none-eabi-gcc 13.2.1 and clang Thumb-2 (Cortex-M3/M4)
  stay branchless; FND-122570 accepted the same class as medium for clang 19.1.7.
claim: >-
  At PIN-EXT-ext-hashstone-crypto commit 99618baa373ec6071356d464ae70a91950b965db
  (bitcoin-hashstone/bitcoin), p521_u64_subb (src/secp521r1/p521/src/scalar_impl.h:59-70)
  takes the 32-bit-half path (L64-69) when SECP256K1_WIDEMUL_INT128 is not defined
  (util.h:332-343 selects SECP256K1_WIDEMUL_INT64 on 32-bit Cortex-M), and its borrow line
  uint64_t hi = (a >> 32) - (b >> 32) - (lo >> 63) at L66 is inlined into p521_sc_gte_n
  (L73-81, call at L78 with the static constant p521_sc_n[i]) and p521_sc_csub_n (L90-102,
  call at L99 with the same constants). Compile-only builds of the pinned translation unit
  with Ubuntu clang 18.1.3 (--target=armv6m-none-eabi, the -DECMULT_WINDOW_SIZE=13
  -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_SCHNORRSIG -DSECP521R1_STATIC
  -DSECP521R1_NO_API_VISIBILITY_ATTRIBUTES flags from src/crypto/p521/CMakeLists.txt, VERIFY
  off) emit conditional branches on the line-66 borrow inside p521_scalar_add (25 branches
  at -O2, 23 at L66: 16 at col 29, 6 at col 47, 1 at col 41; 26 at -O3, all at L66; 1 at
  -O1), p521_scalar_set_b66_wide (26/-O2 with 23 at L66; 30/-O3 with 28; 1/-O1),
  p521_scalar_set_b66 (28/-O2 with 25; 28/-O3 with 25) and p521_scalar_mul (27/-O2 with 26;
  26/-O3 with 26), while -Os and -Oz have no L66 branch (loop latches only). At -O2 the
  sequence is ldr/ands/subs/sbcs; ldr r4,.LCPI65_0; cmp r2,r4; blo .LBB65_4; ...; cmp; blo
  (two branches per 64-bit borrow step). Controls on the same pinned TU: clang 18.1.3
  thumbv7m/thumbv7em (Cortex-M3/M4 Thumb-2) has 0 L66 conditional branches at every level
  (predicated via IT blocks), and arm-none-eabi-gcc 13.2.1.20231009 at -march=armv6-m,
  armv7-m and armv7e-m has 0 L66 branches at every level; standalone p521_u64_addc, add3 and
  subb wrappers have 0 conditional branches on all tested compilers/targets at -O0..-Oz.
  On the pinned signing path p521_scalar_set_b66_wide consumes the secret nonce at
  modules/schnorrsig/main_impl.h:57 and p521_scalar_add sums the secret s at L67.
targets:
  - "COD-hashstone-pr6-p521-subtree"
assumptions:
  - "Target is a 32-bit Cortex-M0-class Thumb-1 processor compiled with clang 18.1.3 (--target=armv6m-none-eabi) at -O1, -O2 or -O3 with the pinned CMake defines and VERIFY off; SECP256K1_WIDEMUL_INT128 is undefined so util.h selects SECP256K1_WIDEMUL_INT64 and p521_u64_subb uses the 32-bit-half path at scalar_impl.h:64-69."
  - "All source reading and compilation is read-only at commit 99618baa373ec6071356d464ae70a91950b965db; only -S output was inspected and no upstream test, script or binary was linked or executed."
  - "An observer able to measure execution path, timing, power or emission during a scalar addition learns the affected borrow bits of the secret scalar/nonce words; returned values are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified bitcoin-hashstone/bitcoin at PIN-EXT-ext-hashstone-crypto
  commit 99618baa373ec6071356d464ae70a91950b965db. git hash-object matched the pin manifest for
  src/secp521r1/p521/src/scalar_impl.h (2b1db5ee2d62b02d8b3678046214755c3e34c448),
  p521_impl.h (29479f18c197f1da6e1aa32b99e9f9f96c8ca56f), p521/src/secp521r1.c
  (6b26ba3e853d80ac7edbd0381e8336998f962657), modules/schnorrsig/main_impl.h
  (46a54c4ed8c7a70d2532139a04828c2695c5ccf2), src/util.h
  (3a8797debe09271ebc3a9519e16d6a8fba2d48c3) and src/crypto/p521/CMakeLists.txt
  (2bdebe8e35b63e82f15647707bbd60534b6ddf07). clang-18 18.1.3 --target=armv6m-none-eabi -O2 -g1
  -ffreestanding -std=gnu90 -S of p521/src/secp521r1.c yields 25 conditional branches in
  p521_scalar_add, 23 attributed by .loc to scalar_impl.h:66 (16 col 29, 6 col 47, 1 col 41);
  p521_scalar_set_b66_wide 26/23, p521_scalar_set_b66 28/25, p521_scalar_mul 27/26; at -O3
  26/26, 30/28, 28/25, 26/26; at -O1 4/1, 6/1, 5/1, 7/1; at -Os/-Oz 0 L66 branches (1/3/3/4
  loop-latch branches only). arm-none-eabi-gcc 13.2.1 and clang-18 thumbv7m/thumbv7em have 0
  L66 branches at every level. Evidence file
  findings/FND-302450/evidence/clang-18-armv6m-p521_u64_subb-branches.txt records commands,
  compiler versions, the full per-level per-function branch table with .loc attribution, the
  verbatim -O2 excerpt, controls and production call sites.
evidence_receipts:
  - claim: "At commit 99618baa, scalar_impl.h:78 and L99 pass the static constant p521_sc_n[i] to p521_u64_subb, whose 32-bit-half borrow is computed at L66 (L64-69 selected when SECP256K1_WIDEMUL_INT128 is undefined)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers; the hashstone copy differs from libsecp521r1 only in three unrelated get_bits return-type spellings."
  - claim: "clang 18.1.3 armv6m -O2 -g1 -S: p521_scalar_add 25 branches/23 at scalar_impl.h:66; set_b66_wide 26/23; set_b66 28/25; scalar_mul 27/26. -O3 26/26, 30/28, 28/25, 26/26; -O1 4/1, 6/1, 5/1, 7/1; -Os/-Oz 0 L66 branches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection of the pinned TU with a declarative freestanding header shim; no binary was linked or executed."
    evidence_path: "findings/FND-302450/evidence/clang-18-armv6m-p521_u64_subb-branches.txt"
  - claim: "Controls: clang 18.1.3 thumbv7m/thumbv7em have 0 L66 branches at every level (IT-predicated); arm-none-eabi-gcc 13.2.1 armv6-m/armv7-m/armv7e-m has 0; standalone addc/add3/subb wrappers 0 on all compilers and targets at -O0..-Oz."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection; counts from the pinned TU and standalone wrappers, not hardware measurements."
  - claim: "The pinned signing path calls p521_scalar_set_b66_wide on the nonce at modules/schnorrsig/main_impl.h:57 and p521_scalar_add at L67, so the affected functions run on secret scalar data."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only grep of the pinned tree at commit 99618baa."
finder_confidence: 0.88
prior_art: "Checked merged records on upstream/main with MCP search on p521_u64_subb Cortex-M0 clang, p521_scalar_add Thumb-1 branches, clang 18.1.3 armv6m and hashstone p521_u64_subb; gh pr list --state all for p521_u64_subb, armv6m, thumbv6m and 18.1.3; the lane drafts and w1712/w1715/w1725 progress notes; and duplicate_check on a record-style title (duplicate: false). FND-122570 (merged, medium) reports the same defect under clang 19.1.7 for Thumb-1/Cortex-M0, and FND-139645 (merged, informational) extends it to clang 21.1.8 via a GRV-089302 discrepancy; this record is the first for clang 18.1.3 and the first on PIN-EXT-ext-hashstone-crypto commit 99618baa (its scalar_impl.h blob 2b1db5ee differs from the libsecp521r1 blob 8278df4b only in three get_bits return types). FND-139327 (merged) reports clang 21.1.8 set_b66/seckey flag checks, different lines and version. FND-128094 and FND-145856 (duplicate/closed) and FND-135139 are earlier 32-bit clang records of the same class on libsecp521r1; FND-171970 (Xtensa GCC) and FND-172249/FND-223755 (or1k GCC) and FND-225074 (clang AVR) are other targets/compilers for p521_u64_subb. GRV-116549 (merged) records GCC 14.2 ARMv7/32-bit x86 branchless subb; GRV-098099 (merged) covers 32-bit clang 14 addc/add3 only; GRV-125758 (merged, subject COD-hashstone-pr6-p521-subtree) records 32-bit ARM (arm-linux-gnueabihf, Cortex-A) cmov/normalize branch-free, not p521_u64_subb on Cortex-M0. No record found reports clang 18.1.3 armv6m p521_u64_subb branches at this pin."
pins:
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/scalar_impl.h"
    blob: "2b1db5ee2d62b02d8b3678046214755c3e34c448"
    lines: "59-70"
    symbol: "p521_u64_subb 32-bit half-word borrow at L66"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/scalar_impl.h#L59-L70"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/scalar_impl.h"
    blob: "2b1db5ee2d62b02d8b3678046214755c3e34c448"
    lines: "72-102"
    symbol: "p521_sc_gte_n and p521_sc_csub_n subb calls at L78/L99"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/scalar_impl.h#L72-L102"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/scalar_impl.h"
    blob: "2b1db5ee2d62b02d8b3678046214755c3e34c448"
    lines: "176-224"
    symbol: "p521_scalar_set_b66_wide and p521_scalar_set_b66 gte/csub calls"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/scalar_impl.h#L176-L224"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/scalar_impl.h"
    blob: "2b1db5ee2d62b02d8b3678046214755c3e34c448"
    lines: "252-267"
    symbol: "p521_scalar_add addc loop and gte/csub calls"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/scalar_impl.h#L252-L267"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/modules/schnorrsig/main_impl.h"
    blob: "46a54c4ed8c7a70d2532139a04828c2695c5ccf2"
    lines: "57-67"
    symbol: "sign path p521_scalar_set_b66_wide and p521_scalar_add"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/modules/schnorrsig/main_impl.h#L57-L67"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "332-343"
    symbol: "SECP256K1_WIDEMUL_INT64 fallback selection"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/src/util.h#L332-L343"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/crypto/p521/CMakeLists.txt"
    blob: "2bdebe8e35b63e82f15647707bbd60534b6ddf07"
    lines: "1-39"
    symbol: "bitcoin_p521 build definitions"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/crypto/p521/CMakeLists.txt#L1-L39"
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/secp521r1/p521/src/p521_impl.h"
    blob: "29479f18c197f1da6e1aa32b99e9f9f96c8ca56f"
    lines: "12-24"
    symbol: "p521_impl.h includes scalar_impl.h at L20"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/secp521r1/p521/src/p521_impl.h#L12-L24"
links:
  - type: "about"
    target: "COD-hashstone-pr6-p521-subtree"
  - type: "cites"
    target: "GRV-125758"
    note: "Merged null on COD-hashstone-pr6-p521-subtree for 32-bit ARM cmov/normalize branch-free; does not cover p521_u64_subb on Cortex-M0."
  - type: "cites"
    target: "FND-122570"
    note: "Merged clang 19.1.7 Thumb-1/Cortex-M0 p521_u64_subb branches; this record reports clang 18.1.3 on the hashstone pin."
  - type: "cites"
    target: "FND-139645"
    note: "Merged clang 21.1.8 extension of FND-122570; version distinct from clang 18.1.3."
follow_ups: []
---

# clang-18 18.1.3 for Cortex-M0 branches on the hashstone p521_u64_subb borrow at scalar_impl.h:66

## What the text says

In src/secp521r1/p521/src/scalar_impl.h, lines 59-70, p521_u64_subb computes a 64-bit subtraction in 32-bit halves. The comment says the halves keep 32-bit compilers from turning 64-bit carry tests into secret-dependent branches. Line 66 computes the high half as (a >> 32) - (b >> 32) - (lo >> 63), and line 68 takes its sign bit as the borrow.

## The issue

This finding concerns the secp521r1 subtree copied into bitcoin-hashstone/bitcoin, not SHRINCS itself. On clang 18.1.3 for armv6m (Cortex-M0, Thumb-1) at -O1, -O2 and -O3, the line-66 borrow becomes conditional branches when the second operand is the constant p521_sc_n[i]. In p521_scalar_add at -O2 there are 25 conditional branches, 23 at line 66 (16 at column 29, 6 at column 47, 1 at column 41); at -O3 all 26 are at line 66. p521_scalar_set_b66_wide has 26 branches (23 at line 66), p521_scalar_set_b66 28 (25) and p521_scalar_mul 27 (26).

## Does it matter

The helper is meant to propagate borrows without branches. On Cortex-M0 there is no conditional-select or IT predication, so the taken path and cycle count depend on the borrow bits of the secret scalar and nonce. The signing path calls p521_scalar_set_b66_wide on the nonce at modules/schnorrsig/main_impl.h line 57 and p521_scalar_add at line 67. Returned values are unchanged.

## What would fix it

Compute the borrow without a comparison a backend can lower to a branch, for example a volatile read-back or a 32-bit word formulation, then re-check clang 18.1.3 for armv6m at -O1/-O2/-O3.

## Words I introduce

- armv6m: the ARMv6-M Thumb-1 architecture (Cortex-M0/M0+/M1), which has no IT predication or conditional-select instruction.
- line 66: the hi = (a >> 32) - (b >> 32) - (lo >> 63) borrow expression in scalar_impl.h.
- .loc attribution: the DWARF line record clang emits with -g1 that assigns each branch to a source line and column.
- Thumb-2: the armv7m/armv7em Cortex-M3/M4 instruction set that provides IT predication, used here as the control.

## Prior art and differences

FND-122570 (merged, medium) reports the same defect for clang 19.1.7 Thumb-1/Cortex-M0 on libsecp521r1; FND-139645 (merged, informational) extends it to clang 21.1.8 through a GRV-089302 discrepancy. This record reports clang 18.1.3 and the hashstone pin 99618baa (scalar_impl.h blob 2b1db5ee differs only in three get_bits return-type spellings from libsecp521r1 blob 8278df4b). FND-139327 is clang 21.1.8 set_b66/seckey flag checks; FND-128094/FND-145856/FND-135139 are earlier 32-bit clang records of the class; FND-171970 (Xtensa), FND-172249/FND-223755 (or1k) and FND-225074 (clang AVR) are other targets/compilers. GRV-116549 is GCC 14.2 ARMv7/32-bit x86 branchless; GRV-098099 is clang 14 addc/add3 only; GRV-125758 (subject COD-hashstone-pr6-p521-subtree) is arm-linux-gnueabihf Cortex-A cmov/normalize branch-free.

## Scope and method

Read-only static audit and compile-only (-S) builds of the pinned translation unit at commit 99618baa373ec6071356d464ae70a91950b965db; nothing was linked or executed. The task pin is PIN-EXT-ext-hashstone-crypto and the main pin entries are src/secp521r1/p521/src/scalar_impl.h (blob 2b1db5ee2d62b02d8b3678046214755c3e34c448) and p521_impl.h (blob 29479f18c197f1da6e1aa32b99e9f9f96c8ca56f).
