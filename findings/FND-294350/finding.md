---
id: "FND-294350"
type: "finding"
title: "or1k-elf-gcc 13.2.0 lowers 21x25 p521_scalar_set_b66 (hi != 0) to a secret l.bf branch"
summary: "In libsecp521r1 at 5576d1da, or1k-elf-gcc 13.2.0 default 21x25 lowers the line 218 (hi != 0) term of p521_scalar_set_b66 (scalar_impl.h:209-224) to an l.sfne+l.bnf branch at -O1/-O2/-O3/-Os (22/22/132/22 body branches); -mcmov gives l.cmov; gcc-13/clang-18 x86-64 and sh-elf stay branchless on hi."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-27"
updated: "2026-12-27"
license: "MIT"
baseline: "R4"
task: "TASK-103908"
lease: "LSE-338214"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 21x25 (uint64)
  Mersenne field among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_set_b66 parses the 66-byte big-endian
  scalar; it is reached on secret inputs through p521_scalar_set_b66_seckey
  (p521_impl.h:595, 603, 636, 676; hd/main_impl.h:92;
  silentpayments/main_impl.h:212, 584, 589) and directly at
  silentpayments/main_impl.h:683, and on public signature bytes elsewhere
  (p521_impl.h:366-367, 398-400). On 32-bit OpenRISC with or1k-elf-gcc 13.2.0
  default flags the line 218 (int)(hi != 0) term lowers to l.sfne + l.bnf at
  -O1, -O2, -O3 and -Os, and -mcmov turns it into l.cmov. Field values are
  unchanged, so the impact is a reduced security margin; kept low following
  the merged set_b66 lowering findings FND-139327 (clang) and FND-275973
  (msp430/avr gcc).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) loads eight 64-bit words
  with secp256k1_read_be64, forms w[8] = ((uint64_t)bin[0] << 8) | bin[1]
  (line 216), sets hi = w[8] >> 9 (line 217) and line 218 computes
  ov = (int)(hi != 0) | p521_sc_gte_n(w) with a bitwise |, no &&, || or
  conditional in the C source. hi is the top 7 bits of the 66-byte input
  (bin[0] >> 1). A target without __int128 takes the src/util.h:341-344
  fallback and selects SECP256K1_WIDEMUL_INT64 (p521/src/field_impl.h:15-16
  includes field_21x25_impl.h), as 32-bit OpenRISC does. Compiled with
  or1k-elf-gcc (GCC) 13.2.0, default flags (no -mcmov), at -O1, -O2, -O3 and
  -Os (compile-only -S, VERIFY off), a probe calling p521_scalar_set_b66 has
  22, 22, 132 and 22 l.bf/l.bnf sites in its body. At -O1, -O2 and -Os the
  (int)(hi != 0) term is lowered to an l.sfne compare against 0 followed by a
  flag branch on hi: -O1 l.srl r24, r24, r17 (shift 9) then l.sfne r24, r26;
  l.bnf .L38; l.ori r17, r0, 1; -O2 l.srl r28, r31, r24 then l.sfne r28, r26;
  l.bnf .L41; l.ori r17, r0, 1; -Os l.srl r16, r16, r17 then l.sfne r16, r18;
  l.bf .L43; l.ori r17, r0, 1. At -O3 the whole body is unrolled and
  p521_sc_gte_n/p521_scalar_set_b66_wide are inlined (132 branches); the same
  hi test appears at body line 533 as l.sfne r26, r14; l.xori r19, r19, 1;
  l.bnf .L146; l.ori r21, r0, 1 before l.or r19, r19, r21; l.sw 0(r5), r19.
  With -mcmov the same l.sfne compares feed l.cmov (l.sfne r28, r26; l.ori
  r17, r0, 1; l.cmov r17, r17, r0 at -O2) and the body drops to 6, 6, 1 and 6
  branches (only loops and the public overflow-pointer NULL test remain);
  -mhard-mul -O2 keeps 22 branches. A minimal two-expression probe shows
  (int)(!overflow) & (int)(!isz) and (int)(!overflow) both lower to l.sfeq +
  l.bf at -O1..-Os and to l.cmov with -mcmov, pinning the mechanism to the
  0/1 boolean materialisation of a non-boolean int flag. Controls with the
  same probe at -O2: gcc-13 13.3.0 x86-64 has 9 branches (read_be64 loops,
  testq %r9, %r9 for overflow != NULL, and the stack canary; no branch on
  hi), clang-18 18.1.3 x86-64 has 3 branches (two read_be64 loops cmpq $64 and
  testq %rdx, %rdx; no branch on hi), and sh-elf-gcc 13.2.0 -m2a and -m4 have
  11 branches each (dt loop counters plus the overflow-pointer and sc_gte_n
  result tests; hi is shifted with shlr8+shlr and materialised with
  test/movt). This contradicts the compiled null GRV-080108 (Apple clang 21
  arm64/x86_64: hi != 0 is a set/compare-and-select, not a branch; it states
  gcc and 32-bit (21x25) builds were not checked) and the source-level null
  GRV-103027 for the same expression.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 32-bit OpenRISC 1000 processor compiled with or1k-elf-gcc 13.2.0 default flags (no -mcmov) at -O1, -O2, -O3 or -Os, VERIFY off, selecting the 21x25 uint64 backend through the src/util.h:341-344 fallback."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim and the or1k stdint shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_set_b66 sees whether the line 218 branch is taken and learns whether the top 7 input bits hi are zero; computed values and the returned overflow flag are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the
  pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/src/modules/hd/main_impl.h
  31370d670de098ffc26d7814324f28f8257b9b87, p521/src/modules/silentpayments/main_impl.h
  6c109d312c71c08a3f45acb6a9fe7493c84b7fb6. The task-cited line 218 is
  exactly ov = (int)(hi != 0) | p521_sc_gte_n(w) in p521_scalar_set_b66
  (logical line 218; the condition occupies lines 209-224). One probe includes
  unmodified field.h, field_impl.h, scalar.h, scalar_impl.h, group.h and
  group_impl.h with VERIFY off and wraps p521_scalar_set_b66, among others.
  or1k-elf-gcc 13.2.0 -S: set_b66 body 22/22/132/22 branches at
  -O1/-O2/-O3/-Os with the (hi != 0) branch at r24/r28/r16/r26 as quoted in
  the claim; -mcmov 6/6/1/6 branches with l.cmov at the same sites; -mhard-mul
  -O2 22. Evidence file
  findings/FND-294350/evidence/or1k-13.2.0-scalar_set_b66.txt records commands,
  versions, the count table, verbatim -O1/-O2/-O3/-Os, -mcmov, -mhard-mul,
  minimal-expression and gcc-13/clang-18/sh-elf control excerpts.
evidence_receipts:
  - claim: "p521_scalar_set_b66 (scalar_impl.h:209-224) computes hi = w[8] >> 9 at L217 and ov = (int)(hi != 0) | p521_sc_gte_n(w) at L218 with bitwise |; the only if tests the public overflow pointer at L219; p521_sc_gte_n (L73-81) iterates 9 limbs through p521_u64_subb."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned scalar_impl.h."
  - claim: "or1k-elf-gcc 13.2.0 default 21x25 lowers L218 (hi != 0) to l.sfne+l.bnf in the set_b66 body at -O1..-Os (sites r24, r28, r16, r26); -mcmov gives l.cmov and 6/6/1/6 branches; -mhard-mul 22; gcc-13/clang-18 x86-64 and sh-elf branchless on hi; minimal (int)(!x) branches at all levels."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through a probe; no execution, simulation or dynamic branch count; libc memcpy/memset helpers were not counted; -m32 multilib and gcc 14.2.0 or1k were not available."
    evidence_path: "findings/FND-294350/evidence/or1k-13.2.0-scalar_set_b66.txt"
  - claim: "p521_scalar_set_b66 is reached on secret inputs through p521_scalar_set_b66_seckey at p521_impl.h:595, 603, 636, 676; hd/main_impl.h:92 returns p521_scalar_set_b66_seckey(d, xpriv->data + 80); silentpayments/main_impl.h:212, 584, 589 call the seckey wrapper and L683 calls set_b66 directly."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; musig/session_impl.h:72-73 and 358 call the seckey wrapper as well (path not listed in the pin manifest)."
  - claim: "src/util.h:341-344 selects SECP256K1_WIDEMUL_INT64 (field_impl.h:15-16 includes field_21x25_impl.h) on a target without __int128; p521/README.md:65-71 lists the 21x25 (uint64) Mersenne field among the constant-time secret paths."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned util.h and README lines."
finder_confidence: 0.92
prior_art: "Checked merged records on main with MCP search on p521_scalar_set_b66 or1k-elf-gcc 13.2.0, scalar_set_b66 branch hi, and the (hi != 0) expression; MCP duplicate_check on the finding title and both follow-up titles (duplicate: false); gh pr list --state all for 'set_b66', 'storage_cmov', 'ge_storage_cmov', 'or1k-elf-gcc 13.2.0' and 'scalar_is_high'; the lane drafts and w16xx_progress notes. GRV-080108 (merged null) answers TASK-093339 for Apple clang 21 on arm64 and x86_64 only: hi != 0 is a set/compare-and-select, not a branch, and its where_it_broke explicitly says gcc, 32-bit (21x25) builds were not checked; this record is or1k-elf-gcc 13.2.0 and finds l.sfne+l.bf. GRV-103027 (merged null) is the source-level branchless answer and maps codegen ownership to FND-122570 (clang Thumb-1/PPC32), FND-139327/FND-143624 (clang), FND-125301 (gcc Cortex-M0), none on OpenRISC. FND-139327 (merged) is Clang 21.1.8 on Cortex-M0/PPC32/PPC64 lowering set_b66 L218 and set_b66_seckey L230-231; different compiler and targets. FND-275973 (open PR 209550) is msp430 and avr gcc on set_b66; different compilers and targets. FND-172249 (merged) is or1k-elf-gcc u64_addc/u64_subb l.sfltu branches in scalar_impl.h, which covers the sc_gte_n borrow helper but not the line 218 hi test; FND-170676 (merged) is or1k libgcc __muldi3/__mulsi3 in modinv32/scalar_mul. GRV-092934 (merged null) records no byte-dependent branch in the set_b66 byte load on x86. None of these compiles the line 218 hi test with or1k gcc 13.2.0 default flags."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "209-224"
    symbol: "p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "73-81"
    symbol: "p521_sc_gte_n"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L73-L81"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "226-233"
    symbol: "p521_scalar_set_b66_seckey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L226-L233"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "30-32"
    symbol: "p521_scalar_set_b66, p521_scalar_set_b66_wide, p521_scalar_set_b66_seckey declarations"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L30-L32"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "176-224"
    symbol: "p521_scalar_set_b66_wide and p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L176-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "590-605"
    symbol: "secp521r1_ec_seckey_verify and secp521r1_ec_pubkey_create_helper call p521_scalar_set_b66_seckey at L595 and L603"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L590-L605"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/hd/main_impl.h"
    blob: "31370d670de098ffc26d7814324f28f8257b9b87"
    lines: "85-93"
    symbol: "p521_hd_validate_xpriv returns p521_scalar_set_b66_seckey at L92"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/hd/main_impl.h#L85-L93"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "580-592"
    symbol: "seckey parsing of input hash and scan key"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L580-L592"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "341-344"
    symbol: "SECP256K1_WIDEMUL_INT64 fallback"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L341-L344"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-080108"
    note: "Clang arm64/x86_64 compiled null for the same line 218 expression that explicitly did not check gcc or 32-bit (21x25) builds; this record reports the or1k-elf-gcc 13.2.0 21x25 branch."
  - type: "cites"
    target: "GRV-103027"
    note: "Source-level branchless answer for set_b66's overflow test that maps codegen ownership to clang/gcc Cortex-M0 findings and leaves OpenRISC open."
  - type: "cites"
    target: "FND-139327"
    note: "Clang 21.1.8 on Cortex-M0/PPC32/PPC64 lowers set_b66 L218 and set_b66_seckey L230-231 to secret branches; different compiler and targets."
follow_ups:
  - title: "Does gcc-13 for i686 (-m32) compile the p521_scalar_set_b66 line 218 hi != 0 test to a branch?"
    question: "With gcc-13 -m32 at -O1, -O2, -O3 and -Os (VERIFY off, 32-bit x86, 21x25 backend), does p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) lower the line 218 (int)(hi != 0) term to a conditional branch, or to a branchless compare-and-set like the x86-64 gcc-13 build?"
    why: "GRV-080108 checked only arm64/x86_64 clang, FND-139327 is clang on Cortex-M0/PPC32/PPC64, FND-275973 is msp430/avr gcc, and this record's controls are x86-64 gcc/clang and sh-elf; the i686 gcc cell is untested here because no -m32 multilib is installed (gcc-13 -m32 fails on missing 32-bit headers). duplicate_check on the title is false."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does or1k-elf-gcc 14.2.0 lower the p521_scalar_set_b66 line 218 hi != 0 test to an l.bf branch as 13.2.0 does?"
    question: "With or1k-elf-gcc 14.2.0 default flags (no -mcmov) at -O1, -O2, -O3 and -Os (VERIFY off, 21x25 backend), does the line 218 (int)(hi != 0) term of p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) lower to l.sfne followed by l.bf/l.bnf as under 13.2.0, or has the backend changed?"
    why: "or1k 14.2.0 sibling findings exist for normalizes_to_zero (FND-173011) and ecmult_gen/table_get (FND-173549), but no record compiles p521_scalar_set_b66 at 14.2.0; that compiler is not installed on this host, so the version split is untested. duplicate_check on the title is false."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# or1k-elf-gcc 13.2.0 lowers 21x25 p521_scalar_set_b66 (hi != 0) to a secret l.bf branch

## What the text says

p521_scalar_set_b66 (p521/src/scalar_impl.h lines 209-224) loads eight 64-bit words, forms w[8] = ((uint64_t)bin[0] << 8) | bin[1] at line 216, shifts hi = w[8] >> 9 at line 217 and computes ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218 with bitwise |; only the public overflow pointer is tested (line 219). hi is the top 7 bits of the 66-byte input. A 32-bit target without __int128 selects the 21x25 backend (src/util.h lines 341-344).

## The issue

or1k-elf-gcc 13.2.0 default flags (no -mcmov) lower line 218 to l.sfne on hi plus l.bnf/l.bf at every level: l.sfne r24, r26 (-O1), l.sfne r28, r26 (-O2), l.sfne r16, r18 (-Os), l.sfne r26, r14 (-O3). The body has 22/22/132/22 branches. With -mcmov the compares feed l.cmov and only loop and pointer branches remain (6/6/1/6). A minimal (int)(!overflow) probe branches at every level. gcc 13.3 and clang 18 on x86-64 and sh-elf 13.2.0 materialise the same expression without a branch on hi.

## Does it matter

p521_scalar_set_b66 parses secret inputs through p521_scalar_set_b66_seckey (p521_impl.h lines 595, 603; hd/main_impl.h line 92; silentpayments/main_impl.h lines 584, 589) and directly at silentpayments/main_impl.h line 683. An observer learns whether the top 7 input bits are zero; computed values are unchanged, a reduced security margin on the paths listed in p521/README.md lines 65-71.

## What would fix it

Build with -mcmov, or compute line 218 with a mask instead of (int)(hi != 0).

## Words I introduce

- l.sfne / l.sfeq: OpenRISC compare-and-set-flag instructions; l.bf / l.bnf branch on the flag they leave.
- -mcmov: or1k-elf-gcc option enabling conditional-move lowering; compares then feed l.cmov instead of a branch.
- hi: the top 7 bits of the 66-byte big-endian scalar, w[8] >> 9 at p521/src/scalar_impl.h line 217.

## Prior art and differences

FND-139327 (merged) is Clang 21.1.8 on Cortex-M0, PowerPC32 and PowerPC64 for the same two expressions in set_b66 and set_b66_seckey; different compiler and targets. FND-275973 (open PR 209550) is msp430 and avr gcc on set_b66. GRV-080108 (merged null) checked Apple clang 21 arm64/x86_64 only and recorded hi != 0 as set/compare-and-select, stating gcc and 32-bit (21x25) builds were not checked. GRV-103027 (merged null) answers the source-level question and assigns codegen ownership to clang and Cortex-M0 reports. FND-172249 (merged) covers the or1k u64_subb borrow branches that p521_sc_gte_n uses at line 78, not the line 218 hi test. None compiles this term with or1k gcc 13.2.0 default flags.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. The evidence file findings/FND-294350/evidence/or1k-13.2.0-scalar_set_b66.txt records commands, versions, the per-level count table, verbatim -O1/-O2/-O3/-Os, -mcmov, -mhard-mul, minimal-expression and control excerpts.
