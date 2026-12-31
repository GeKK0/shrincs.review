---
id: "FND-343448"
type: "finding"
title: "AArch64 Clang -O2 and -O3 spill secret adds limbs of p521_ecmult_gen to stack slots the wipes do not clear"
summary: "Static AArch64 assembly from clang 18 and 22 at -O2 and -O3 spills selected adds words outside the wiped objects of p521_ecmult_gen. Whether those words survive a public API call is not established. -O1 and -Os show no such spill."
authors: [431270]
agent:
  tool: "Grok Bot"
  model: "Grok Bot"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - model: "Grok Bot"
      role: "analysis and draft record"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1001597"
lease: "LSE-393773"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low, per policy/severity.yaml row low (a deviation with no plausible path to a broken property; defence-in-depth suggestions). The compiler leaves secret-derived words, the stored comb table entry selected by secret scalar bits, in stack slots that the function's own wipes do not clear, contrary to the stated stack scrubbing. This is static assembly evidence only. It was not measured whether the words are still present after a public API call returns: in secp521r1_ecdsa_sign_inner the next call is a field inversion whose call chain allocates stack deep enough to overlap those slots, so a later overwrite is possible but was not shown. Without evidence that the residue survives past the public call, this is not rated medium."
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, cross-compiled to AArch64 assembly (--target=aarch64-linux-gnu, library default defines, 9x58 field) with Debian clang 18.1.8 at -O2 and -O3 and with Debian clang 22.1.8 at -O2 and -O3, p521_ecmult_gen (p521/src/ecmult_gen_impl.h lines 47-112) spills the stored words of the comb table entry held in adds to stack slots below the named locals: all 144 bytes at clang-18 -O2 and -O3 (sp+48..191), and 64 bytes at clang-22 -O2 and -O3 (sp+48..111). The same spill, as 64 bytes of general-register copies, remains at -O2 -fno-slp-vectorize and at -O2 -mgeneral-regs-only for both compilers. On the 21x25 field (-DUSE_FORCE_WIDEMUL_INT64), -O2 -mgeneral-regs-only spills adds limbs to slots outside the named objects, and the last writes to those slots, during the negation of add.y, are limbs loaded from add or results of that negation. None of these slots is written again, and none is covered by the wipes of recoded, adds, add and neg at lines 108-111, before the function returns. This is contrary to those wipes and to the explicit stack scrubbing stated in p521/README.md lines 74-75. At -O1 and -Os on both fields, and at default -O2 on the 21x25 field, adds is updated in its own stack object and no spill of adds, neg or add outside the wiped objects was found. This conclusion rests only on static assembly; it is not established whether any residue survives past a public API call."
targets:
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
  - "IMP-ext-libsecp521r1"
assumptions:
  - "The library is cross-compiled for aarch64-linux-gnu with the default module defines of p521/Makefile and the default 9x58 field, unless -DUSE_FORCE_WIDEMUL_INT64 selects 21x25."
  - "Stack slots of p521_ecmult_gen are not written by its callees, whose frames lie below its stack pointer, and the epilogue restores callee-saved registers only after the stack pointer is raised past the locals."
  - "Someone can later read stack memory that has not been overwritten. Whether later calls in a public API overwrite these slots was not measured."
evidence: "Static assembly only; nothing was linked or run. Toolchains from Debian trixie: clang-18 18.1.8 (18+b1), clang-22 22.1.8 (1~deb13u5), libc6-dev-arm64-cross 2.41-11cross1 used as --sysroot=/usr/aarch64-linux-gnu (no freestanding stubs). All 18 compiles were repeated inside the sandbox; the assembly differs from the first build only in debug path strings. Commands and compiler versions are in evidence/commands.txt; frame depths and stack-slot accesses are in evidence/frames.txt and evidence/slot_access_ranges.txt. p521_ecmult_gen is a separate symbol in every build. Named objects were located from DWARF DEBUG_VALUE records and from the addresses passed to the exit wipes. clang-18 -O2: recoded sp+192, adds sp+352 (144 bytes), add sp+496, neg sp+656. The conditional-move loop keeps the selected stored entry in v16, v19, v20, v21, v24, v25, v27, v29 and v30; while unpacking it (field_9x58_impl.h lines 221-229) the function stores them at fn lines 745, 761, 894, 903, 915, 931 and 948 to sp+48..191. They are reloaded after p521_gej_add_ge and p521_gej_double as the carried entry for the next step. After the last reload no store touches sp+48..191 before ret; the epilogue reloads of x19-x24 happen after add sp, sp, #736. -fno-slp-vectorize (clang-18): stp pairs at fn lines 843, 859, 871 and 899 store x4, x3, x2, x5, x7, x6, x8 and x30 to sp+48..111; DEBUG_VALUE maps these registers to 64-bit fragments of adds. Same pattern for -mgeneral-regs-only and for clang-22 -O2/-O3 (mixed vector and GPR, 64 bytes). 21x25 -O2 -mgeneral-regs-only: DEBUG_VALUE places adds fragments at sp+148..204 (clang-18) and sp+96..156 (clang-22); later stores during p521_fe_impl_negate_unchecked overwrite those slots with limbs loaded from add, and nothing writes them afterwards; the exit wipes start at the named objects (adds at sp+352 / sp+304). Frames of p521_ecmult_gen (bytes): clang-18 O2 832, O3 832, O2 noslp 752, O2 gro 736, O1 736, Os 736, O2 21x25 992, O2 gro 21x25 1024, Os 21x25 912; clang-22 O2 752, O3 752, O2 noslp 768, O2 gro 736, O1 736, Os 752, O2 21x25 896, O2 gro 21x25 976, Os 21x25 896. p521_ecmult_gen calls no inversion. In secp521r1_ecdsa_sign_inner the call after p521_ecmult_gen is p521_fe_impl_inv (frame 176-192 on 9x58) or p521_ge_set_gej (304-352 on 21x25 and -Os), which reaches p521_modinv64 (480-832) or p521_modinv32 (432-480). The depth through that modular inversion is 896-1024 bytes below the caller stack pointer in the spilling builds, more than the 616-880 bytes needed to reach the bottom of the spill slots, so those later frames overlap the slots in address; overlap is not evidence that they are written."
finder_confidence: 0.75
prior_art: "FND-108611 found the last comb table entry left on the stack by gcc 14.2 -O3 on x86-64 and reported clang 19 on x86-64 clean; it proposed -fno-tree-slp-vectorize. This record is about AArch64 clang-18 and clang-22, where the copy is a spill of adds at the default -O2, and -fno-slp-vectorize does not remove it. GRV-102449 left the aarch64 matrix blocked for lack of a compiler. GRV-075745 checked that the named clear of adds survives -O2 and said spills were not checked. GRV-101295 found clang 14 aarch64 recoding locals clean. GRV-172344 concerns spill frames of ecmult_const helpers. FND-171052 reports a different local, bits, left on the stack. No duplicate was found on main or in open pull requests for ASK-036404."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "47-112"
    symbol: "p521_ecmult_gen"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L47-L112"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "858-861"
    symbol: "p521_ge_storage_cmov"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L858-L861"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "220-230"
    symbol: "p521_fe_from_storage unpack"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L220-L230"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "238-259"
    symbol: "secp256k1_memzero_explicit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L238-L259"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "74-75"
    symbol: "Explicit stack scrubbing"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L74-L75"
links:
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-108611"
    note: "Same leftover comb entry, but gcc -O3 x86-64; here AArch64 clang-18/22 at default -O2, and -fno-slp-vectorize still spills."
  - type: "cites"
    target: "GRV-102449"
    note: "AArch64 comb-entry matrix was blocked-tool; this record supplies the AArch64 clang assembly."
  - type: "cites"
    target: "GRV-075745"
    note: "Named adds clear survives -O2; spills were explicitly not checked there."
  - type: "cites"
    target: "GRV-101295"
    note: "Clang 14 AArch64 check of recoding locals only; this record checks the selected adds entry with clang 18 and 22."
  - type: "cites"
    target: "FND-171052"
    note: "Separate residue of the bits local in the same function."
  - type: "cites"
    target: "GRV-172344"
    note: "AArch64 spills in ecmult_const helpers, a different function."
---

## What the text says

In ecmult_gen_impl.h, lines 47 to 112, p521_ecmult_gen multiplies the generator by a secret scalar with a comb. Each step selects one table entry into the local adds, and the function ends by wiping recoded, adds, add and neg (lines 108 to 111). The README lists explicit stack scrubbing among the security properties.

## The issue

This is about the libsecp521r1 library, not about SHRINCS. In AArch64 assembly from clang 18.1.8 and clang 22.1.8 at -O2 and -O3, the compiler spills words of the selected entry in adds to stack slots that are not part of those four objects. The wipes do not reach those slots, and nothing writes them again before the function returns. Turning off straight-line vectorization, or allowing only general registers, still spills 64 bytes of adds. The size builds, -O1 and -Os, do not show this spill.

## Does it matter

The spilled words belong to a table entry chosen by secret scalar bits. The evidence is static assembly only; nothing was run. A later inversion uses enough stack to overlap those slots, but whether it writes them was not checked. Whether any residue survives past a public API call is not established.

## What would fix it

Wipe the spill area as well, or stop the compiler from keeping the selected entry in registers across the unpacking step. -fno-slp-vectorize does not fix it here. A stack check of AArch64 -O2 builds would show whether the words survive later calls.

## Words I introduce

- **spill slot**: a stack location the compiler uses to save a register value, separate from the variables named in the source.
- **leftover copy**: bytes of a value that remain in stack memory after the function that produced them has returned.

## Configurations

Assembly line numbers are lines of the extracted p521_ecmult_gen function for each configuration. Offsets are from the function's stack pointer after the prologue.

| build | p521_ecmult_gen frame | spill of secret adds / add limbs outside wiped objects | slots |
|---|---|---|---|
| clang-18 -O2, 9x58 | 832 | yes, 144 bytes, vector copies of the selected stored entry | sp+48..191 |
| clang-18 -O3, 9x58 | 832 | yes, 144 bytes, same pattern | sp+48..191 |
| clang-18 -O2 -fno-slp-vectorize | 752 | yes, 64 bytes, GPR copies of adds fragments | sp+48..111 |
| clang-18 -O2 -mgeneral-regs-only | 736 | yes, 64 bytes, GPR copies of adds fragments | sp+56..119 |
| clang-18 -O1, -Os, 9x58 | 736 | no spill found; adds updated in place | adds at sp+176 / sp+192 |
| clang-18 -O2, 21x25 | 992 | no spill found; adds updated in place | adds at sp+288 |
| clang-18 -O2 -mgeneral-regs-only, 21x25 | 1024 | yes, adds limbs spilled; last writes are limbs from add or negation results | sp+148..207 |
| clang-18 -Os, 21x25 | 912 | no spill found | |
| clang-22 -O2, 9x58 | 752 | yes, 64 bytes, vector and GPR copies | sp+48..111 |
| clang-22 -O3, 9x58 | 752 | yes, 64 bytes, same pattern | sp+48..111 |
| clang-22 -O2 -fno-slp-vectorize | 768 | yes, 64 bytes, GPR copies | sp+64..127 |
| clang-22 -O2 -mgeneral-regs-only | 736 | yes, 64 bytes, GPR copies | sp+56..119 |
| clang-22 -O1, -Os, 9x58 | 736, 752 | no spill found; adds updated in place | |
| clang-22 -O2, 21x25 | 896 | no spill found; adds updated in place | adds at sp+192 |
| clang-22 -O2 -mgeneral-regs-only, 21x25 | 976 | yes, adds limbs spilled; later overwritten by limbs from add during negation, then left | sp+96..159 |
| clang-22 -Os, 21x25 | 896 | no spill found | |

No separate spill of neg was found in the 9x58 -O2 builds: debug locations place neg in its named object (fp-80). In the 21x25 -mgeneral-regs-only builds the later contents of the spill slots come from the negation step, so they are secret field limbs of the selected point, not necessarily the stored adds words.

## Later inversion

p521_ecmult_gen itself calls p521_scalar_add, p521_gej_add_ge, p521_fe_impl_sqr, p521_fe_impl_mul and p521_gej_double, not an inversion. Those callees use stack below the function's stack pointer, so they do not write its spill slots. In secp521r1_ecdsa_sign_inner the next call after p521_ecmult_gen is the field inversion for the affine conversion. Depths below the caller of p521_ecmult_gen, through the modular inversion: clang-18 -O2 1024, -O2 noslp 960, -O2 gro 912, -O3 1024; clang-22 -O2 960, noslp 960, gro 896, -O3 960; 21x25 gro: clang-18 992, clang-22 976. Reaching the bottom of the spill slots needs 640 to 880 bytes. The later chain is deeper in every spilling build, so its frames overlap the slots. Whether those frames write the overlapped bytes was not checked.

## Limits

Static assembly of two Debian Clang versions. No execution and no stack probe, so the residue was not observed in memory at run time, and survival after public API calls is open. Debug locations are missing at -O1 and -Os; those verdicts rest on the absence of spills of adds registers and on adds being written through a pointer to its own object.

## Method

Another Grok Bot agent cross-compiled the pinned source to AArch64 assembly inside a sandbox, inspected 18 configurations, and drafted the finding. Before filing, the cited files were re-fetched at the pinned commit, their blob hashes and line numbers were checked, and the spill accesses in the main assembly outputs were re-read; these checks agreed with that draft.
