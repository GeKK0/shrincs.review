---
id: "FND-357415"
type: "finding"
title: "clang-18 18.1.3 riscv64 rv64i p521_ecmult_gen calls branching __multi3/__muldi3"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=riscv64-unknown-elf -march=rv64i at -O2 lowers p521_ecmult_gen's p521_fe_impl_mul/sqr to 126 __multi3 or 499 __muldi3 calls; unicorn 2.1.4 emulation for t_eff=1, n-1, random shows helper branch counts vary with the scalar."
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
task: "TASK-109176"
lease: "LSE-408881"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Medium row of policy/severity.yaml: a measurable loss of constant-time margin
  that keeps the result intact. p521/README.md:65-71 claims constant-time secret
  paths including 9x58 field arithmetic and the blinded comb ecmult_gen, and
  p521/src/modules/schnorrsig/main_impl.h:315 states that the secret t is
  multiplied in constant time with no timing or cache leak. On a 64-bit RISC-V
  target without the M multiply extension, clang-18 18.1.3 at -O2 lowers the
  field products inside p521_ecmult_gen to runtime helpers __multi3 (native
  int128) or __muldi3 (forced INT128_STRUCT) whose bit-serial loops branch on
  operand bits. Emulation of the -O2 code on t_eff = 1, n-1 and a random scalar
  gives different executed and taken branch counts on the helper branches
  while the returned point is unchanged. Same class as accepted FND-151362
  (clang 21.1.8 / GCC 14.2.0 on RV64I, medium); no hardware timing or key
  recovery is claimed.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_ecmult_gen (p521/src/ecmult_gen_impl.h:47-112) is the blinded comb
  multiplication called at p521/src/modules/schnorrsig/main_impl.h:317 on the
  secret scalar t_eff, where line 315 states it is constant-time and never
  leaks t through timing or cache. With clang 18.1.3 --target=riscv64-unknown-elf
  -march=rv64i -mabi=lp64 (no M extension), -ffreestanding, VERIFY off and
  EXHAUSTIVE_TEST_ORDER off, the default native-int128 build lowers
  p521_fe_impl_mul and p521_fe_impl_sqr (p521/src/field_9x58_impl.h:331-337,
  inlined into the group operations used by p521_ecmult_gen) to 81 and 45
  __multi3 call sites at -O2; -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers them to
  324 and 175 __muldi3 call sites. Linked with the rv64i/lp64 libgcc.a of
  riscv64-unknown-elf GCC 13.2.0 and emulated under unicorn 2.1.4 (RV64), the
  -O2 p521_ecmult_gen executes 9,275,049 / 9,273,403 / 9,279,303 conditional
  branches and 6,905,421 / 6,913,992 / 6,912,880 taken branches for 1, n-1 and
  a random scalar in the native build, and 17,776,363 / 17,772,329 / 17,891,897
  branches with 12,924,897 / 12,941,045 / 12,946,870 taken in the forced-struct
  build. The only varying sites are the helper loops: __multi3+0x30 beqz and
  +0x54 bnez, or __muldi3+0xc beqz and +0x1c bnez; the 7 branches in
  p521_ecmult_gen itself are identical for all three inputs. The default
  rv64gc target (with M) emits 0 __multi3/__muldi3 calls at -O2.
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
assumptions:
  - "Target is 64-bit RISC-V base ISA without the M multiply extension: Ubuntu clang 18.1.3 (1ubuntu1) --target=riscv64-unknown-elf -march=rv64i -mabi=lp64 at -O2, -ffreestanding, VERIFY off, EXHAUSTIVE_TEST_ORDER off. Default --target=riscv64 (rv64gc, with M) has no such calls and is a control, not the subject."
  - "Runtime helper bodies are the rv64i/lp64 libgcc.a shipped by riscv64-unknown-elf GCC 13.2.0 (Ubuntu package gcc-riscv64-unknown-elf 13.2.0-11ubuntu1+12); clang --target=riscv64-unknown-elf defaults to libgcc unless compiler-rt is explicitly selected. LLVM compiler-rt on rv64i was not linked or tested."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; compile-only (-S/-c) used the unmodified headers with declarative freestanding libc header shims. The -O2 objects and helper objects were emulated under unicorn 2.1.4; no upstream test, script or binary was linked or executed and no physical timing was measured."
  - "An observer able to measure timing, branch-predictor state or instruction path during p521_ecmult_gen learns bit patterns of the secret scalar-derived operands through the helper loop iterations; returned point values are unchanged (emulation completed with gej.infinity = 0 for all three inputs)."
evidence: >-
  Compile-only assembly audit plus unicorn 2.1.4 RV64 emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258.
  git hash-object matched the pinned manifest for p521/src/ecmult_gen_impl.h
  4aff7f1cfacda0895129a00726ce293943824a68, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_9x58.h
  f674335c7fd63473cfa05f61854f4f1e20b59d88, p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7, p521/src/modinv64_impl.h
  b86d096474e36aac0f0ac0b19f8201af70af7ffb, p521/src/modules/schnorrsig/main_impl.h
  1388b9f9aba2f0ae14d5b561a090cee6b1fba50e, src/int128_native_impl.h
  7f02e1590bbea0c446c57ad11162ebaf7c55ce72, src/int128_struct_impl.h
  962a71d13bc3a15016ce83cf7f1e800ec8d00803, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3 and p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=riscv64-unknown-elf -march=rv64i -O2 -S on the emu_ecmult_gen probe
  has 7 branches in the wrapper at -O2, with 126 __multi3 call sites in native
  mode and 499 __muldi3 sites in forced-struct mode (all in out-of-line
  p521_fe_impl_mul and p521_fe_impl_sqr); default rv64gc has 0. Evidence file
  findings/FND-357415/evidence/clang-18-riscv64-rv64i-p521_ecmult_gen.txt
  records commands, compiler version, static counts, helper disassembly and
  dynamic branch tables; the emulator is evidence/emu64.py and transcripts are
  evidence/eg_out_nat.txt and evidence/eg_out_str.txt.
evidence_receipts:
  - claim: "p521_ecmult_gen (ecmult_gen_impl.h:47-112) calls the field multiply/square helpers p521_fe_impl_mul and p521_fe_impl_sqr (field_9x58_impl.h:331-337), and schnorrsig main_impl.h:314-317 invokes it on secret t_eff with a constant-time claim."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of pinned headers at commit 5576d1da; no upstream code executed."
  - claim: "clang-18 18.1.3 --target=riscv64-unknown-elf -march=rv64i -mabi=lp64 -O2 emits 126 __multi3 call sites in the native-int128 probe (81 p521_fe_impl_mul, 45 p521_fe_impl_sqr) and 499 __muldi3 sites with -DUSE_FORCE_WIDEMUL_INT128_STRUCT; default rv64gc emits 0."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe with declarative libc shims; no compiler-rt test."
    evidence_path: "findings/FND-357415/evidence/clang-18-riscv64-rv64i-p521_ecmult_gen.txt"
  - claim: "Unicorn 2.1.4 RV64 emulation of the -O2 probe for t_eff = 1, n-1, random gives 9,275,049 / 9,273,403 / 9,279,303 branches (native) and 17,776,363 / 17,772,329 / 17,891,897 (forced struct), with helper-loop taken counts varying and p521_ecmult_gen's own branches constant."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Emulated the -O2 object linked with riscv64-unknown-elf GCC 13.2.0 rv64i/lp64 libgcc.a under unicorn; no physical RISC-V timing was measured."
    evidence_path: "findings/FND-357415/evidence/eg_out_nat.txt"
  - claim: "Forced 9x58 INT128_STRUCT build varies only at __muldi3+0xc beqz (4,331,496 / 4,349,661 / 4,345,702 taken) and +0x1c bnez (8,569,413 / 8,567,396 / 8,577,180 taken); native build varies only at __multi3+0x30 and +0x54."
    pin_index: 2
    method: "runner"
    result: "supports"
    limitations: "Same unicorn emulation; branch counts per helper loop reflect operand bit patterns, not a physical trace."
    evidence_path: "findings/FND-357415/evidence/eg_out_str.txt"
finder_confidence: 0.87
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on clang-18 rv64i ecmult_gen, rv64i p521_ecmult_gen __multi3, riscv64 __muldi3; all drafts/FND-* and wNNN progress files; gh pr list --state all for 18.1.3 in:title, rv64i and riscv64; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-151362 (accepted medium) reports RV64I builds with GCC 14.2.0 and clang 21.1.8 lowering modinv64 and 9x58 products to libgcc __multi3/__muldi3 and giving differing traces for p521_fe_inv/p521_scalar_inverse/p521_fe_mul_inner/p521_scalar_mul. This record differs by compiler version (clang-18 18.1.3), by using the rv64i/lp64 libgcc of GCC 13.2.0, and by giving a dynamic branch-count proof for p521_ecmult_gen on t_eff = 1, n-1, random in both default native-int128 and forced INT128_STRUCT builds. FND-158108 (accepted) is clang 14.0.6 riscv64 native-int128 p521_u64_subb inline branches, a different compiler version and mechanism. FND-354209 and FND-355693 are clang-18 18.1.3 riscv32 9x58 findings, different target ISA. On the schnorr nonce-protection node FND-107482 reports source-level variable-time wNAF and secret-label branches in the silentpayments sender/recipient paths, while this record is a compiler-introduced helper-call branch inside p521_ecmult_gen on clang-18 rv64i with a dynamic branch count. No prior record measures clang-18 18.1.3 RV64I helper branches inside p521_ecmult_gen."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "47-112"
    symbol: "p521_ecmult_gen"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L47-L112"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "331-337"
    symbol: "p521_fe_impl_mul / p521_fe_impl_sqr"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L331-L337"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "311-324"
    symbol: "p521_schnorr_adaptor_presign constant-time ecmult_gen call"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L311-L324"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "constant-time secret paths claim"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "315-329"
    symbol: "USE_FORCE_WIDEMUL_INT128_STRUCT and native int128 selection"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L315-L329"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-151362"
    note: "Accepted medium clang 21.1.8 and GCC 14.2.0 RV64I finding on 9x58/modinv64 __multi3; this record is the clang-18 18.1.3 version with GCC 13.2.0 rv64i libgcc and a dynamic p521_ecmult_gen branch-count proof."
  - type: "cites"
    target: "FND-158108"
    note: "Accepted clang 14.0.6 riscv64 native-int128 subb inline branches; different compiler version and mechanism."
  - type: "cites"
    target: "FND-354209"
    note: "Accepted clang-18 18.1.3 riscv32 9x58 field multiply/square branches; same compiler version, different target ISA."
  - type: "cites"
    target: "FND-355693"
    note: "Accepted clang-18 18.1.3 riscv32 9x58 scalar inverse branches; same compiler version, different target ISA and function."
  - type: "cites"
    target: "FND-107482"
    note: "Accepted finding on the schnorr/silentpayments nonce-protection graph node about source-level variable-time wNAF and secret-label branches; this record is a compiler-introduced helper-call branch inside p521_ecmult_gen on clang-18 rv64i, with a dynamic branch count."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=riscv64 -march=rv64i p521_ecmult_const call branching __multi3?"
    question: "With clang-18 18.1.3 --target=riscv64-unknown-elf -march=rv64i -mabi=lp64 at -O2 (VERIFY off), does p521_ecmult_const (p521/src/ecmult_const_impl.h:60-120) execute operand-dependent branches through linked rv64i/lp64 libgcc __multi3/__muldi3 on secret scalar inputs, and how do taken-branch counts compare for the secret scalars 1, n-1 and a random scalar?"
    why: "FND-357415 shows p521_ecmult_gen varies only through the __multi3/__muldi3 helper loops; p521_ecmult_const is the other constant-time scalar multiplication and was not dynamically traced on rv64i in this record."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=riscv64 -march=rv64i p521_modinv64 call branching __multi3?"
    question: "With clang-18 18.1.3 --target=riscv64-unknown-elf -march=rv64i -mabi=lp64 at -O2 (VERIFY off), do the signed secp256k1_i128_accum_mul products in p521_modinv64_update_de_62 and p521_modinv64_update_fg_62 lower to __multi3 call sites whose taken-branch counts differ between two secret field elements and two secret scalars?"
    why: "FND-151362 measured clang 21.1.8 and GCC 14.2.0 on RV64I; the clang-18 18.1.3 lowering of the modinv64 products and their dynamic branch spread on rv64i/lp64 libgcc was not measured here."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 riscv64 rv64i p521_ecmult_gen calls branching __multi3/__muldi3

## What the text says

p521/README.md:65-71 lists the 9x58 field and the blinded 11x6x8 comb
ecmult_gen as constant-time secret paths. Schnorrsig adaptor presign calls
p521_ecmult_gen at main_impl.h:317 on secret t_eff, commenting at line 315
that it is constant-time (ecmult_gen_impl.h:47-112; field helpers
field_9x58_impl.h:331-337).

## The issue

With clang 18.1.3 --target=riscv64-unknown-elf -march=rv64i -mabi=lp64 at
-O2, the default native-int128 probe has 126 __multi3 call sites (81
p521_fe_impl_mul, 45 p521_fe_impl_sqr) and the forced INT128_STRUCT build has
499 __muldi3 sites. The rv64i/lp64 libgcc helpers shift-add over operand bits
with branch loops. Under unicorn 2.1.4, t_eff = 1, n-1 and random execute
9,275,049 / 9,273,403 / 9,279,303 branches (native; taken 6,905,421 /
6,913,992 / 6,912,880) and 17,776,363 / 17,772,329 / 17,891,897 (struct;
taken 12,924,897 / 12,941,045 / 12,946,870). Only helper loops vary;
p521_ecmult_gen's 7 branches are constant; default rv64gc emits no helper
calls.

## Does it matter

The schnorrsig path at main_impl.h:314-317 relies on constant-time
p521_ecmult_gen on secret t_eff. On RV64I helper loop counts depend on
operand bits, so timing or branch-predictor observations reveal secret
scalar-derived information; returned points are unchanged.

## What would fix it

Require M or Zmmul on RV64I, or use a fixed-iteration branchless 64x64->128
multiply and document that multiplier-less builds are not constant-time.

## Words I introduce

- rv64i: 64-bit RISC-V base ISA without the M multiply extension.
- __multi3 / __muldi3: runtime multiply helpers of rv64i/lp64 libgcc.
- t_eff: the scalar argument of p521_ecmult_gen at schnorrsig main_impl.h:314-317.

## Prior art and differences

FND-151362 (accepted medium) audits RV64I with GCC 14.2.0 and clang 21.1.8
and reports differing traces for p521_fe_inv, p521_scalar_inverse,
p521_fe_mul_inner and p521_scalar_mul using GCC 14.2.0 libgcc. This record is
clang-18 18.1.3 with the GCC 13.2.0 rv64i/lp64 libgcc, and it adds a dynamic
branch count for p521_ecmult_gen on t_eff = 1, n-1 and a random scalar for
both the default native-int128 and the forced INT128_STRUCT builds. FND-158108
is clang 14.0.6 riscv64 native-int128 p521_u64_subb inline branches (different
compiler version and mechanism). FND-354209 and FND-355693 are clang-18
18.1.3 riscv32 9x58 findings (different target ISA).

## Scope and method

Unmodified headers at commit 5576d1da62415864b2046e0e208ad63f89d95258 were
compiled read-only with declarative freestanding libc shims; nothing upstream
was linked or executed. The -O2 objects were linked with the two helper
objects from riscv64-unknown-elf GCC 13.2.0 rv64i/lp64 libgcc.a and emulated
under unicorn 2.1.4 UC_MODE_RISCV64. Evidence:
findings/FND-357415/evidence/clang-18-riscv64-rv64i-p521_ecmult_gen.txt,
emu64.py, eg_out_nat.txt and eg_out_str.txt. No physical RISC-V timing was
measured and LLVM compiler-rt was not tested.
