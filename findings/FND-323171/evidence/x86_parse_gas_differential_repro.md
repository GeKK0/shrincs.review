# Differential Reproducer Report: `X86/Parse.lean` & `Text.lean` Zero-Op Stripping/Suffixes, `{vex3}`/`{evex}` Prefixes, Intel `ptr` Size Wiping, and `byteImm` Negative Counts

- **Baseline / Pin:** `PIN-R4-anthropic-000015` (`anthropics/crypto-notes` commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`)
- **Pinned Blobs Verified:**
  - `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (`ca5d7d392b52017ed44e5a61a8a7e489dbde1452`)
  - `notes/000015-processor-model/lean/Isa/Text.lean` (`eecca8a7e1b36b15853cbd5bf766841eac8f5024`)
  - `notes/000015-processor-model/lean/Isa/X86/Scalar.lean` (`3e16501f59869ac8ad4c1fd8f44cda7336116898`)
  - `notes/000015-processor-model/lean/Isa/X86/Vector.lean` (`9c98e8788dbde069ace494f4611846ce0bcfb5d8`)
  - `notes/000015-processor-model/lean/Isa/Instr.lean` (`fa9454b60b00d851564c10d4a114f776c366eae1`)
  - `notes/000015-processor-model/SOUNDNESS.md` (`195ebf88e2d7ab920d16d7c836075f6843858a18`)
- **Assemblers Tested:**
  - GNU assembler: `GNU assembler (GNU Binutils for Ubuntu) 2.42` (`as --64 -o /dev/null -`)
  - Clang integrated assembler: `Ubuntu clang version 18.1.3 (1ubuntu1)` (`clang-18 -target x86_64-linux-gnu -x assembler -c - -o /dev/null`)

## 1. Exact Lean Source Sites & Semantic Reachability

### Group 1 — Zero-Operand Stripping & Bogus AT&T Suffixes
- `X86/Parse.lean:38-44` (`scalarTable`): maps `endbr64` -> `.nop`, `ud2`/`int3` -> `.ud`, `lfence` -> `.lfence`, `fwait`/`wait` -> `.fwait`, `cqto` -> `.cqo`, `cltd` -> `.cdq`, and includes `nop`, `cqo`, `cdq`, `clc`, `stc`, `cmc`, `jmp`, `call`, `jcc`, `ret`, `leave`.
- `X86/Parse.lean:288-289`: for any unrecognized mnemonic ending in `b`/`w`/`l`/`q`, strips the trailing character and invokes `finishScalar m (some n) ops`.
- `X86/Parse.lean:178`: `| .nop | .ud => if ops.length <= 1 && ops.all (·.name.isNone) then return { mn := .s m, ops := [] }` — ignores `sfx` and silently discards up to one non-symbol operand on `endbr64`, `ud2`, `int3`, and `nop` (including `nop $1`, `endbr64 %rax`, `endbr64 $1`, `ud2 %rax`, `int3 %rax`, and suffixed forms `endbr64q`, `ud2q`, `int3q`, `nopb %al`, `nopq %eax`, bare `nopb`/`nopw`/`nopl`/`nopq`).
- `X86/Parse.lean:179`: `| .lfence | .fwait => if ops.isEmpty then return { mn := .s m, ops := [] }` — ignores `sfx`, accepting `lfenceq`, `fwaitq`, `waitq`.
- `X86/Parse.lean:181-183`: `| .jmp | .call | .jcc _ | .ret | .leave => if sfx.isSome && sfx != some 8 then throw ...; return { mn := .s m, ops }` — permits `'q'` (`sfx = some 8`) on direct label jumps `jeq L1`, `jneq L1`, `jaq L1`, `jmpq L1`. (Valid `retq`, `leaveq`, `jmpq *%rax`, `nop %rax`, `nop (%rax)`, and `nopw`/`nopl`/`nopq (%rax)` are explicitly excluded as valid controls.)
- `X86/Parse.lean:194-195, 198, 220`: for zero-operand `cqo`/`cdq`/`cqto`/`cltd`/`clc`/`stc`/`cmc` with any suffix `'b'/'w'/'l'/'q'`, `size? := first <|> sfx <|> ... = sfx`, so `sfx != some size` is false and `{ mn := .s m, ops := [] }` is returned.
- **Execution (`X86/Scalar.lean`):** `semS` yields `some` for `.nop` (`endbr64`/bad `nop`, L251), `.lfence`/`.fwait` (L251), `.cqo`/`.cdq` (L272-273), `.clc`/`.stc`/`.cmc` (L371-373), `.jmp` (L392), and `.jcc` (L393). For `.ud` (`ud2`/`int3`), `Scalar.lean:252` returns `none` (parser-only over-acceptance into `Program`/`Instr`, since `Program.ofText` succeeds and `reachFrom` at `Sem.lean:32` treats `.ud` as a terminator).

### Group 2 — Unchecked `{vex3}` / `{evex}` Encoding Prefixes
- `Isa/Text.lean:209-210` (`strictLine` in strict `parseFiles` / `Program.ofText`):
  - Enforces `{vex}` only before `vpmadd52*`, bans `{vex2}`, enforces `{evex}` only before mnemonics starting with `v`, and bans `{vex3}` only when the line contains `vpmadd52` or `vpdp`.
  - Consequently, `strictLine` allows `{vex3}` on scalar instructions (`{vex3} addq %rax, %rbx`, `{vex3} nop`) and on EVEX-only AVX-512 forms (`{vex3} vpaddq %zmm0, %zmm1, %zmm2`, `{vex3} vpaddq %ymm0, %ymm1, %ymm2{%k1}`, `{vex3} vpaddq %ymm16, %ymm1, %ymm2`), and allows `{evex}` on VEX-only instructions starting with `v` (`{evex} vzeroupper`, `{evex} vzeroall`, `{evex} vptest %ymm0, %ymm1`, `{evex} vpblendd $1, %ymm1, %ymm2, %ymm0`).
- `X86/Parse.lean:224, 229-237, 268-274`: accepts all 8 prefixes in `encodingPrefixes`; sets `vex := (p == "{vex}")` and `evex := (p == "{evex}")`, silently discarding `{vex3}` and `{vex2}`. On vector dispatch (L268-273), only `vex` is checked (for `vpmadd52luq`/`vpmadd52huq`); `evex` is stored untouched into `Instr.evex`, which `Isa/Instr.lean:77` documents as unread by any semantics (`Vector.lean:637-638, 669, 733, 743` all return `some`). On scalar fallthrough (L274-290), neither `vex` nor `evex` is checked; thus direct `parseRaw`/`parseInstr` calls (or lenient `parseFiles`) additionally admit `{vex} addq %rax, %rbx`, `{vex2} addq %rax, %rbx`, `{evex} nop`, and `{evex} addq %rax, %rbx` (secondary `parseRaw`-only gap; strict `Text.lean:209-210` blocks those four).

### Group 3 — Intel-Mode Vector `ptr` Size Wiping
- `X86/Parse.lean:105-116, 145`: `ptrSizes` and `intelOperand` parse `byte` (1), `word` (2), `dword` (4), `qword` (8), `xmmword` (16), `ymmword` (32), and `zmmword` (64) `ptr [...]` into `Mem.size`.
- `X86/Parse.lean:163-166, 270-273`: unlike scalar `finishScalar` (L205), vector dispatch maps every non-immediate operand through `o.setSize 0` (L272), erasing `m.size` unconditionally before returning.
- `X86/Vector.lean:65-66, 236-248, 251-261, 641-646, 669`: `semV` ignores `m.size` and infers access width solely from the vector register or mnemonic, executing `vmovdqu64 zmm0, byte ptr [rax]` as a 64-byte load, `vpaddq ymm0, ymm1, byte ptr [rax]` as a 32-byte load, `vmovdqa xmm0, zmmword ptr [rax]` as a 16-byte aligned load, `vmovq xmm0, byte ptr [rax]` as an 8-byte load, and `vmovd xmm0, qword ptr [rax]` as a 4-byte load.
- **Entry-point scope:** Applies to Intel-mode entry points (`parseRaw false`, `parseInstr false`, and `parseFiles ... (lenient := true)` with `.intel_syntax noprefix` at `Text.lean:272, 470-474`), since strict `Text.lean:190` rejects `[`/`]` in x86 mode and `Text.lean:407` restricts strict `parseFiles` to AT&T syntax.

### Group 4 — GNU `as 2.42`-Only `byteImm` Negative & `0xffffffffffffffff` Shift/Bit-Test Counts
- `X86/Parse.lean:69-72` (`parseImm`): parses both `$-1` and `$0xffffffffffffffff` into `BitVec.ofInt 64 (-1) = 0xffffffffffffffff#64`, whose `.toInt` is `-1`.
- `X86/Parse.lean:199-208` (`finishScalar`): for `byteImm` mnemonics, permits `-128 <= v.toInt && v.toInt < 256` and truncates via `W.ext v 0 8` (`-1` / `0xffffffffffffffff` -> `0xff`; `-128` -> `0x80`).
- **Execution (`X86/Scalar.lean`):** Across the 11 GNU `as`-rejected mnemonics:
  - 9 execute with `semS = some`, masking `0xff` modulo operand width (`63` for 64-bit, `31` for 32-bit): `shl`, `shr`, `sar` (`L326-328` -> `shiftImm` `L142-161`), `shld`, `shrd` (`L336-337` -> `doubleShift` `L188-197`), and `bt`, `bts`, `btr`, `btc` (`L367-370` -> `bitTest` `L238-247`).
  - 2 (`rcl`, `rcr`) pass `Parse.lean:208` with `.imm 0xff`, while `Scalar.lean:331-335` only matches `[d, .imm 1]` (`semS = none`, parser-only over-acceptance).
- **Exclusions & Assembler Split:** `rol`, `ror`, and `rorx` are explicitly excluded because GNU `as 2.42` accepts negative counts on them. `clang-18` accepts all 11 mnemonics with `$-1`/`$0xffffffffffffffff` by encoding unsigned `0xff` (verified via `objdump -d`: `48 c1 e0 ff   shl $0xff,%rax`), whereas GNU `as 2.42` — the T6 reference assembler in `SOUNDNESS.md:32` — rejects all 11.

## 2. Live Assembler Differential Transcript

### Group 1 — Zero-Operand Stripping & Bogus AT&T Suffixes (28/28 Rejected by BOTH GAS 2.42 and clang-18)

| Probe | Assembly Input | `as --64` (2.42) | `clang-18` (18.1.3) | `Parse.lean` + `semS` |
|---|---|---|---|---|
| `endbr64_op_reg` | `endbr64 %rax` | exit 1: `Error: number of operands mismatch for 'endbr64'` | exit 1: `error: invalid operand for instruction` | `.nop []` (`semS = some`) |
| `endbr64_op_imm` | `endbr64 $1` | exit 1: `Error: number of operands mismatch for 'endbr64'` | exit 1: `error: invalid operand for instruction` | `.nop []` (`semS = some`) |
| `ud2_op_reg` | `ud2 %rax` | exit 1: `Error: number of operands mismatch for 'ud2'` | exit 1: `error: invalid operand for instruction` | `.ud []` (`semS = none`, L252) |
| `int3_op_reg` | `int3 %rax` | exit 1: `Error: number of operands mismatch for 'int3'` | exit 1: `error: invalid operand for instruction` | `.ud []` (`semS = none`, L252) |
| `nop_imm` | `nop $1` | exit 1: `Error: operand size mismatch for 'nop'` | exit 1: `error: unknown use of instruction mnemonic without a size suffix` | `.nop []` (`semS = some`) |
| `endbr64q` | `endbr64q` | exit 1: `Error: invalid instruction suffix for 'endbr64'` | exit 1: `error: invalid instruction mnemonic 'endbr64q'` | `.nop []` (`semS = some`) |
| `ud2q` | `ud2q` | exit 1: `Error: invalid instruction suffix for 'ud2'` | exit 1: `error: invalid instruction mnemonic 'ud2q'` | `.ud []` (`semS = none`, L252) |
| `int3q` | `int3q` | exit 1: `Error: invalid instruction suffix for 'int3'` | exit 1: `error: invalid instruction mnemonic 'int3q'` | `.ud []` (`semS = none`, L252) |
| `lfenceq` | `lfenceq` | exit 1: `Error: invalid instruction suffix for 'lfence'` | exit 1: `error: invalid instruction mnemonic 'lfenceq'` | `.lfence []` (`semS = some`) |
| `fwaitq` | `fwaitq` | exit 1: `Error: invalid instruction suffix for 'fwait'` | exit 1: `error: invalid instruction mnemonic 'fwaitq'` | `.fwait []` (`semS = some`) |
| `waitq` | `waitq` | exit 1: `Error: invalid instruction suffix for 'wait'` | exit 1: `error: invalid instruction mnemonic 'waitq'` | `.fwait []` (`semS = some`) |
| `cqoq` | `cqoq` | exit 1: `Error: invalid instruction suffix for 'cqo'` | exit 1: `error: invalid instruction mnemonic 'cqoq'` | `.cqo []` (`semS = some`) |
| `cdqq` | `cdqq` | exit 1: `Error: invalid instruction suffix for 'cdq'` | exit 1: `error: invalid instruction mnemonic 'cdqq'` | `.cdq []` (`semS = some`) |
| `cqtoq` | `cqtoq` | exit 1: `Error: invalid instruction suffix for 'cqto'` | exit 1: `error: invalid instruction mnemonic 'cqtoq'` | `.cqo []` (`semS = some`) |
| `cltdq` | `cltdq` | exit 1: `Error: invalid instruction suffix for 'cltd'` | exit 1: `error: invalid instruction mnemonic 'cltdq'` | `.cdq []` (`semS = some`) |
| `clcq` | `clcq` | exit 1: `Error: invalid instruction suffix for 'clc'` | exit 1: `error: invalid instruction mnemonic 'clcq'` | `.clc []` (`semS = some`) |
| `stcq` | `stcq` | exit 1: `Error: invalid instruction suffix for 'stc'` | exit 1: `error: invalid instruction mnemonic 'stcq'` | `.stc []` (`semS = some`) |
| `cmcq` | `cmcq` | exit 1: `Error: invalid instruction suffix for 'cmc'` | exit 1: `error: invalid instruction mnemonic 'cmcq'` | `.cmc []` (`semS = some`) |
| `nopb_al` | `nopb %al` | exit 1: `Error: invalid instruction suffix for 'nop'` | exit 1: `error: invalid instruction mnemonic 'nopb'` | `.nop []` (`semS = some`) |
| `nopq_eax` | `nopq %eax` | exit 1: `Error: incorrect register '%eax' used with 'q' suffix` | exit 1: `error: invalid operand for instruction` | `.nop []` (`semS = some`) |
| `nopb_bare` | `nopb` | exit 1: `Error: invalid instruction suffix for 'nop'` | exit 1: `error: invalid instruction mnemonic 'nopb'` | `.nop []` (`semS = some`) |
| `nopw_bare` | `nopw` | exit 1: `Error: invalid instruction suffix for 'nop'` | exit 1: `error: too few operands for instruction` | `.nop []` (`semS = some`) |
| `nopl_bare` | `nopl` | exit 1: `Error: invalid instruction suffix for 'nop'` | exit 1: `error: too few operands for instruction` | `.nop []` (`semS = some`) |
| `nopq_bare` | `nopq` | exit 1: `Error: invalid instruction suffix for 'nop'` | exit 1: `error: too few operands for instruction` | `.nop []` (`semS = some`) |
| `jeq_lbl` | `L1: jeq L1` | exit 1: `Error: invalid instruction suffix for 'je'` | exit 1: `error: invalid instruction mnemonic 'jeq'` | `.jcc .e [L1]` (`semS = some`) |
| `jneq_lbl` | `L1: jneq L1` | exit 1: `Error: invalid instruction suffix for 'jne'` | exit 1: `error: invalid instruction mnemonic 'jneq'` | `.jcc .ne [L1]` (`semS = some`) |
| `jaq_lbl` | `L1: jaq L1` | exit 1: `Error: invalid instruction suffix for 'ja'` | exit 1: `error: invalid instruction mnemonic 'jaq'` | `.jcc .a [L1]` (`semS = some`) |
| `jmpq_lbl` | `L1: jmpq L1` | exit 1: `Error: invalid instruction suffix for 'jmp'` | exit 1: `error: invalid operand for instruction` | `.jmp [L1]` (`semS = some`) |

**Group 1 Excluded Valid Controls (8):** `nop %rax` (GAS exit 0, clang exit 0), `nop (%rax)` (GAS exit 0; clang exit 1 ambiguous without suffix), `nopw (%rax)`, `nopl (%rax)`, `nopq (%rax)`, `retq`, `leaveq`, `jmpq *%rax` (all 6 GAS exit 0, clang exit 0).

### Group 2 — Unchecked `{vex3}` / `{evex}` Prefixes (9/9 Primary Probes Bypass `Text.lean:209-210` & `Parse.lean`, Rejected by BOTH GAS 2.42 and clang-18)

| Probe | Assembly Input | `as --64` (2.42) | `clang-18` (18.1.3) | `parseFiles` & `sem` |
|---|---|---|---|---|
| `vex3_addq` | `{vex3} addq %rax, %rbx` | exit 1: `Error: no VEX/XOP encoding for 'add'` | exit 1: `error: unsupported instruction` | strict PASS, `semS = some` |
| `vex3_nop` | `{vex3} nop` | exit 1: `Error: no VEX/XOP encoding for 'nop'` | exit 1: `error: unknown use of instruction mnemonic without a size suffix` | strict PASS, `semS = some` |
| `vex3_vpaddq_zmm` | `{vex3} vpaddq %zmm0, %zmm1, %zmm2` | exit 1: `Error: unsupported instruction 'vpaddq'` | exit 1: `error: unsupported instruction` | strict PASS, `semV = some` |
| `vex3_vpaddq_mask` | `{vex3} vpaddq %ymm0, %ymm1, %ymm2{%k1}` | exit 1: `Error: unsupported masking for 'vpaddq'` | exit 1: `error: unsupported instruction` | strict PASS, `semV = some` |
| `vex3_vpaddq_ymm16` | `{vex3} vpaddq %ymm16, %ymm1, %ymm2` | exit 1: `Error: unsupported instruction 'vpaddq'` | exit 1: `error: unsupported instruction` | strict PASS, `semV = some` |
| `evex_vzeroupper` | `{evex} vzeroupper` | exit 1: `Error: no EVEX encoding for 'vzeroupper'` | exit 1: `error: unsupported instruction` | strict PASS, `semV = some` |
| `evex_vzeroall` | `{evex} vzeroall` | exit 1: `Error: no EVEX encoding for 'vzeroall'` | exit 1: `error: unsupported instruction` | strict PASS, `semV = some` |
| `evex_vptest` | `{evex} vptest %ymm0, %ymm1` | exit 1: `Error: no EVEX encoding for 'vptest'` | exit 1: `error: unsupported instruction` | strict PASS, `semV = some` |
| `evex_vpblendd` | `{evex} vpblendd $1, %ymm1, %ymm2, %ymm0` | exit 1: `Error: no EVEX encoding for 'vpblendd'` | exit 1: `error: unsupported instruction` | strict PASS, `semV = some` |

**Group 2 Secondary `parseRaw`-Only Scalar Prefix Note (4 probes, caught by strict `Text.lean:209-210`):**
- `{vex} addq %rax, %rbx` — GAS exit 1 (`no VEX/XOP encoding for 'add'`), clang exit 1 (`unsupported instruction`).
- `{vex2} addq %rax, %rbx` — GAS exit 1 (`no VEX/XOP encoding for 'add'`), clang exit 1 (`unsupported instruction`).
- `{evex} nop` — GAS exit 1 (`no EVEX encoding for 'nop'`), clang exit 1 (`unknown use of instruction mnemonic without a size suffix`).
- `{evex} addq %rax, %rbx` — GAS exit 1 (`no EVEX encoding for 'add'`), clang exit 0 (APX EVEX scalar form).

**Group 2 Positive Controls (3):** `{vex3} vpaddq %ymm0, %ymm1, %ymm2`, `{evex} vpaddq %ymm0, %ymm1, %ymm2`, `{vex} vpmadd52luq %ymm0, %ymm1, %ymm2` — all 3 GAS exit 0, clang exit 0.

### Group 3 — Intel-Mode Vector `ptr` Size Wiping (5/5 Rejected by BOTH GAS 2.42 and clang-18)

| Probe | Assembly Input (`.intel_syntax noprefix`) | `as --64` (2.42) | `clang-18` (18.1.3) | `parseRaw false` + `semV` |
|---|---|---|---|---|
| `intel_vmovdqu64_byte` | `vmovdqu64 zmm0, byte ptr [rax]` | exit 1: `Error: operand size mismatch for 'vmovdqu64'` | exit 1: `error: invalid operand for instruction` | `size -> 0`, 64B load (`semV = some`) |
| `intel_vpaddq_byte` | `vpaddq ymm0, ymm1, byte ptr [rax]` | exit 1: `Error: operand size mismatch for 'vpaddq'` | exit 1: `error: invalid operand for instruction` | `size -> 0`, 32B load (`semV = some`) |
| `intel_vmovdqa_zmm` | `vmovdqa xmm0, zmmword ptr [rax]` | exit 1: `Error: operand size mismatch for 'vmovdqa'` | exit 1: `error: invalid operand for instruction` | `size -> 0`, 16B load (`semV = some`) |
| `intel_vmovq_byte` | `vmovq xmm0, byte ptr [rax]` | exit 1: `Error: operand size mismatch for 'vmovq'` | exit 1: `error: invalid operand for instruction` | `size -> 0`, 8B load (`semV = some`) |
| `intel_vmovd_qword` | `vmovd xmm0, qword ptr [rax]` | exit 1: `Error: operand type mismatch for 'vmovd'` | exit 1: `error: invalid operand for instruction` | `size -> 0`, 4B load (`semV = some`) |

**Group 3 Positive Controls (5):** `vmovdqu64 zmm0, zmmword ptr [rax]`, `vpaddq ymm0, ymm1, ymmword ptr [rax]`, `vmovdqa xmm0, xmmword ptr [rax]`, `vmovq xmm0, qword ptr [rax]`, `vmovd xmm0, dword ptr [rax]` — all 5 GAS exit 0, clang exit 0.

### Group 4 — GNU `as 2.42`-Only `byteImm` Negative / `0xffffffffffffffff` Counts (15/15 Across 11 Mnemonics Rejected by GAS 2.42; Accepted by clang-18 as Unsigned `0xff`/`0x80`)

| Probe | Assembly Input | `as --64` (2.42) | `clang-18` (18.1.3) | `Parse.lean:208` + `semS` |
|---|---|---|---|---|
| `shlq_neg1` | `shlq $-1, %rax` | exit 1: `Error: operand type mismatch for 'shl'` | exit 0 (`48 c1 e0 ff`) | `.imm 0xff`, count 63 (`semS = some`) |
| `shrq_neg1` | `shrq $-1, %rax` | exit 1: `Error: operand type mismatch for 'shr'` | exit 0 | `.imm 0xff`, count 63 (`semS = some`) |
| `sarq_neg1` | `sarq $-1, %rax` | exit 1: `Error: operand type mismatch for 'sar'` | exit 0 | `.imm 0xff`, count 63 (`semS = some`) |
| `rclq_neg1` | `rclq $-1, %rax` | exit 1: `Error: operand type mismatch for 'rcl'` | exit 0 | `.imm 0xff` (`semS = none`, L331) |
| `rcrq_neg1` | `rcrq $-1, %rax` | exit 1: `Error: operand type mismatch for 'rcr'` | exit 0 | `.imm 0xff` (`semS = none`, L333) |
| `shldq_neg1` | `shldq $-1, %rbx, %rax` | exit 1: `Error: operand type mismatch for 'shld'` | exit 0 | `.imm 0xff`, count 63 (`semS = some`) |
| `shrdq_neg1` | `shrdq $-1, %rbx, %rax` | exit 1: `Error: operand type mismatch for 'shrd'` | exit 0 | `.imm 0xff`, count 63 (`semS = some`) |
| `btq_neg1` | `btq $-1, %rax` | exit 1: `Error: operand type mismatch for 'bt'` | exit 0 | `.imm 0xff`, bit 63 (`semS = some`) |
| `btsq_neg1` | `btsq $-1, %rax` | exit 1: `Error: operand type mismatch for 'bts'` | exit 0 | `.imm 0xff`, bit 63 (`semS = some`) |
| `btrq_neg1` | `btrq $-1, %rax` | exit 1: `Error: operand type mismatch for 'btr'` | exit 0 | `.imm 0xff`, bit 63 (`semS = some`) |
| `btcq_neg1` | `btcq $-1, %rax` | exit 1: `Error: operand type mismatch for 'btc'` | exit 0 | `.imm 0xff`, bit 63 (`semS = some`) |
| `shlq_u64max` | `shlq $0xffffffffffffffff, %rax` | exit 1: `Error: operand type mismatch for 'shl'` | exit 0 | `.imm 0xff`, count 63 (`semS = some`) |
| `btq_u64max` | `btq $0xffffffffffffffff, %rax` | exit 1: `Error: operand type mismatch for 'bt'` | exit 0 | `.imm 0xff`, bit 63 (`semS = some`) |
| `shldq_u64max` | `shldq $0xffffffffffffffff, %rbx, %rax` | exit 1: `Error: operand type mismatch for 'shld'` | exit 0 | `.imm 0xff`, count 63 (`semS = some`) |
| `shlq_neg128` | `shlq $-128, %rax` | exit 1: `Error: operand type mismatch for 'shl'` | exit 0 | `.imm 0x80`, count 0 (`semS = some`, L146) |

**Group 4 Excluded / Positive Controls (6):** `rolq $-1, %rax`, `rorq $-1, %rax`, `rorxq $-1, %rbx, %rax` (all 3 GAS exit 0, clang exit 0 — explicitly excluded from Group 4), plus `shlq $255, %rax`, `shlq $63, %rax`, `btq $63, %rax` (all 3 GAS exit 0, clang exit 0).

## 3. Summary
- **Primary probes:** `57/57` rejected by GNU `as 2.42` (`42/42` across Groups 1–3 also rejected by `clang-18`; `15/15` across 11 Group 4 mnemonics rejected by GNU `as 2.42` and accepted by `clang-18` as unsigned `0xff`/`0x80`).
- **Secondary `parseRaw`-only scalar prefix probes:** `4/4` rejected by GNU `as 2.42` (`3/4` also rejected by `clang-18`; `{evex} addq` accepted by `clang-18` via APX), caught by strict `Text.lean:209-210`.
- **Controls:** `22/22` positive and exclusion controls behaved as expected (`22/22` GAS exit 0; `21/22` clang exit 0, with unsuffixed `nop (%rax)` rejected by `clang-18` as ambiguous).
- **Shipped Proof Impact:** Zero impact on note `000002` byte-level proofs (`Link.lean`/`Decode.lean` verify assembled machine-code bytes where GNU `as` rejects all 57 primary probes).
