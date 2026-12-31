---
id: "FND-316447"
type: "finding"
title: "Note 000015 Isa.Link and tools/Images mishandle standalone AArch64 adrp symbol relocations and holes"
summary: "In anthropics/crypto-notes 000015, Isa.Link.row omits standalone A64.Ins.adrp so Link.one rejects valid linked code for d < 31 when target % 4096 != pc % 4096 and fails Passes on covered holed adrp, while tools/Images.lean emits a bogus hole at pos[i]+4 that corrupts Object and can fail pieceOk."
authors: [95519094]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "claude-code"
      model: "claude-opus-5-6"
      role: "independent cross-vendor technical, Lean 4 Link/LinkHoles, and severity audit"
    - tool: "codex"
      model: "gpt-6.3-astra"
      role: "independent cross-vendor technical, citation, and severity audit"
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-992961"
lease: "LSE-363877"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Matches policy/severity.yaml (severity-4) low ("A deviation with no plausible
  path to a broken property; defence-in-depth suggestions; edge-case
  non-interoperability with no security effect"): in
  `notes/000015-processor-model` (`PIN-R4-anthropic-000015`, commit
  `a9d52cd52f439085d5bcb306a8c318cd258878e9`), `Isa.Link.one`
  (`lean/Isa/Link.lean` lines 143-158) enforces unmasked byte-offset equality
  (`t == a + o`), which implies 4096-byte page equality (`((base + t) &&&
  ~~~0xfff) == ((base + a + o) &&& ~~~0xfff)`) under the 4096-byte base
  alignment assumption. The demonstrated defects in `Isa.Link` and
  `lean/tools/Images.lean` (lines 78-105) therefore reject valid inputs or
  prevent pre-link/post-link `Object` certificate validation (`README.md` line
  62 is conditional on checker acceptance), establishing no false acceptance,
  broken cryptographic property, or security-margin loss.
  However, this is a concrete `low` implementation bug (not `informational`,
  which covers editorial defects or minor test-coverage gaps) in the formal
  text-to-bytes verification checker and its `Object` certificate generator
  (`README.md` lines 10, 26, and 62; `SOUNDNESS.md` lines 9-11 and 69) for a
  supported AArch64 instruction (`adrp x<d>, <sym>`) listed in
  `test/a64/used.txt` line 174, parsed in strict certificate mode (`lenient =
  false`) by `A64.parseA64` (`lean/Isa/A64/Parse.lean` line 521) and
  `Program.ofA64Text` (`lean/Isa/Text.lean` lines 464-468), modeled in
  `A64.sem` (`lean/Isa/A64/Sem.lean` lines 42-45 and 874-878), decoded by
  `A64.decode` (`lean/Isa/A64/Decode.lean` lines 249 and 341-348), and
  explicitly special-cased in `X86.DiffTest.byOffset`
  (`lean/Isa/X86/DiffTest.lean` lines 34-35) and `lean/tools/Agree.lean` (lines
  4 and 46):
  (1) in `lean/Isa/Link.lean`, `Link.row` (lines 160-167) handles `.a (.adr d)`
  (`FASTP_ADR`) via `Owed.pair` without decoding the relocation bytes during
  `row`, but has no arm for standalone `.a (.adrp d)` and delegates to
  `Link.one` (lines 143-158). Post-link, for `d < 31`, `normAll` preserves the
  `.and _ (.c (~~~0xfff))` mask and `same` recurses structurally into `.op .and`
  without accounting for the mask, requiring `t == a + o` (which holds iff `t %
  4096 == a % 4096`) and falsely rejecting valid linked AArch64 binaries across
  4,095 of 4,096 relative within-page byte residue classes (1,023 of 1,024
  4-byte-aligned residue classes); pre-link, because `Link.one` decodes the
  4-byte word at `a`, `Isa.Link.Passes` fails under `Worst` for any `Object`
  whose checked pieces cover that instruction (`p.code.length <= m * n`,
  `LinkHoles.lean` line 89) and place a 4-byte relocation hole at `a` (even when
  `t % 4096 == a % 4096` or `d = 31`); and
  (2) independently in `lean/tools/Images.lean` line 79 (`if a64 then holes :=
  holes ++ #[pos[i]!, pos[i]! + 4]`), every decoded AArch64 instruction naming
  `.data _` emits two 4-byte relocation holes, turning an unpadded non-data
  successor whose row check inspects its bytes (such as `ret` at `pos[i]! + 4`)
  into an arbitrary linker hole (independently refuting `Passes` even if
  `Link.row` deferred `adrp` decoding) or — when every row check `ok
  Observer.standard` at `Images.lean` lines 72-73 (`(Link.row I o code[i]!
  pos[i]! pos[i + 1]! ws).any (·.all (·.ok I))`) succeeds and unpadded `code[i +
  1]!` at `pos[i]! + 4` also names `.data _` — exiting 0 (`0 refused`) while
  duplicating offset `pos[i]! + 4`, saturating `(pos[i]! + 4) - (pos[i]! + 8)` to
  `0` in Lean `Nat` at line 101, corrupting `(NAME.object p).link NAME.linked`
  in `Isa.Link.fill` (`lean/Isa/LinkHoles.lean` lines 16-18), and causing
  `Isa.Link.pieceOk` (line 57) to return `false` on the demonstrated
  4-instruction program (`[bti c, adrp x0, adrp x1, ret]`).
claim: >-
  In anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9
  (PIN-R4-anthropic-000015), standalone AArch64 `adrp x<d>, <sym>` is parsed in
  strict mode (`lenient = false`) into `{ mn := .a (.adrp d), ops := [.mem { sym
  := some s, disp }] }` (`lean/Isa/A64/Parse.lean` blob
  820f487fef3ad89303e2f8fac2ef669ecda8f2d0, lines 58-64, 268, and 521;
  `lean/Isa/Text.lean` blob eecca8a7e1b36b15853cbd5bf766841eac8f5024, lines
  406-468), given page-masked semantics `wr 64 d (.and m.addr (.c (~~~0xfff)))`
  in `A64.sem` (`lean/Isa/A64/Sem.lean` blob
  8c7356bc783134724476df00902ce1d2bf054bc8, lines 42-45 and 874-878), and
  decoded from 32-bit machine words (`Form.adrp`, `o = ((hi ++ lo) ++
  0#12).signExtend 64`) into `{ mn := .a (.adrp d), ops := [.mem { disp := o -
  4, rel := true }] }` (`lean/Isa/A64/Decode.lean` blob
  f3587551dde22bcbe6c5afb116f969ec0fbbf46f, lines 249 and 341-348;
  `lean/Isa/A64/Forms/Base.lean` blob 2ad755ec5b7dffab55071d3edacc94e72db28ae8,
  lines 151-153). Both `lean/Isa/Link.lean` (blob
  8d04133efd49ecd209a8d35d9fbf79b51133523e) and `lean/tools/Images.lean` (blob
  020abe6b35339d8d9c60af9eeb9abfd5576e1ae7) lack dedicated handling for
  standalone 4-byte `.a (.adrp d)` (special-casing only 8-byte `FASTP_ADR`, `.a
  (.adr d)`):
  (A) In `lean/Isa/Link.lean` lines 160-167, `Link.row` special-cases `.a (.adr
  d)` via `Owed.pair` (lines 99, 108-111, and 116-122, checking only `pads true
  (b - a) 8 ws` during `row` and masking with `&&& ~~~0xfff` in `Owed.ok`), but
  routes `.a (.adrp d)` to `Link.one` (lines 143-158). Post-link, for `d < 31`,
  `normAll` (lines 30-40) rewrites `exprs μ` to `[.and (rel t) (.c (~~~0xfff))]`
  (`t = off I s + disp`) and `exprs ν` at byte offset `a` (`n = 4`, `o = (t &&&
  ~~~0xfff) - (a &&& ~~~0xfff)`) to `[.and (rel (a + o)) (.c (~~~0xfff))]`, and
  `same` (lines 44-51) recurses structurally into `.op .and` without accounting
  for `~~~0xfff`, requiring `t == a + o` (via `Owed.eq` for `.data` symbols or
  `l.all (fun z => z.1 == z.2)` for `.code` symbols at line 156). Because `a + o
  = (t &&& ~~~0xfff) + (a &&& 0xfff)`, `t == a + o` holds if and only if `t %
  4096 == a % 4096`, causing `Link.partOk` (line 179) and `Images.lean` (lines
  72-77 and 106) to falsely reject valid linked AArch64 images for `d < 31`
  whenever `(off I s + disp) % 4096 != a % 4096` (including an initial
  `FASTP_FUNC` function at image offset `0`, where `bti c` occupies `a = 0`, the
  first body instruction sits at `a = 4`, and `.rodata` starts at `t = 0x1000`).
  Pre-link, because `Link.one` decodes the bytes at `a` during `piece` rather
  than deferring to `Owed`, any `Object` whose checked pieces cover that
  instruction (`p.code.length <= m * n`) and place a 4-byte relocation hole over
  the standalone `adrp` slot at `a` fails `Isa.Link.Passes` under `Worst`
  (`lean/Isa/LinkHoles.lean` blob 47240b475a2032422ba8006d4ff4a192fc00851d, lines
  41-54 and 89-91) at all page offsets and for all `d <= 31`; and
  (B) Independently, in `lean/tools/Images.lean` lines 78-79, for every decoded
  AArch64 instruction naming `.data _`, line 79 executes `if a64 then holes :=
  holes ++ #[pos[i]!, pos[i]! + 4]`, recording two 4-byte holes for a 4-byte
  `adrp`. When no alignment padding intervenes (`pos[i + 1]! = pos[i]! + 4`) and
  `code[i + 1]!` is a non-data instruction whose row check inspects its bytes
  (e.g., `ret` at `pos[i]! + 4`), its instruction word becomes a mutable linker
  hole in `NAME.object`, independently falsifying `Passes` under `Worst` on
  covered pieces even if `Link.row` deferred `adrp` decoding. When every row
  check `ok Observer.standard` at `Images.lean` lines 72-73 (`(Link.row I o
  code[i]! pos[i]! pos[i + 1]! ws).any (·.all (·.ok I))`) evaluates to `true`
  (e.g., `t % 4096 == a % 4096` for `d < 31`, or any offset for `d = 31` / `xzr`
  where `A64.wr 64 31` returns `some []`) and unpadded `code[i + 1]!` at `pos[i]!
  + 4` also names `.data _` (e.g., a second `adrp` or `FASTP_ADR`), `Images.lean`
  exits 0 (`0 refused`) with duplicate offset `pos[i]! + 4` in `holes`; at
  `Images.lean` line 101, `(hs.zip (lo :: hs.map (· + 4))).map fun h => h.1 -
  h.2` evaluates `(pos[i]! + 4) - (pos[i]! + 8) = 0` by Lean `Nat` saturating
  subtraction, causing `Isa.Link.fill` (`LinkHoles.lean` lines 16-18) on
  `(NAME.object p).link NAME.linked` to emit the word at `pos[i]! + 4` twice and
  misalign subsequent bytes relative to `Object.labels` (on the 4-instruction
  program `[bti c, adrp x0, adrp x1, ret]`, expanding 16 bytes to 20, displacing
  `ret` at `labels[3] = 12`, and causing `Isa.Link.pieceOk` at `LinkHoles.lean`
  line 57 to return `false`).
targets:
  - "SPC-anthropic-000002-proofs-soundness"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000015 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. The twenty-one repository files cited across this record have these SHA-1 git blobs at that commit: lean/Isa/Link.lean (8d04133efd49ecd209a8d35d9fbf79b51133523e), lean/tools/Images.lean (020abe6b35339d8d9c60af9eeb9abfd5576e1ae7), lean/Isa/LinkHoles.lean (47240b475a2032422ba8006d4ff4a192fc00851d), lean/Isa/LinkSound.lean (6a1a6b1e25ccb7e785c7e9e47b588fbb17ce48f1), lean/Isa/LinkTest.lean (d7aaaf8506ec3c3180d6d9896f9b1fade2950fa5), lean/Isa/A64/Parse.lean (820f487fef3ad89303e2f8fac2ef669ecda8f2d0), lean/Isa/A64/Sem.lean (8c7356bc783134724476df00902ce1d2bf054bc8), lean/Isa/A64/Decode.lean (f3587551dde22bcbe6c5afb116f969ec0fbbf46f), lean/Isa/A64/Forms/Base.lean (2ad755ec5b7dffab55071d3edacc94e72db28ae8), lean/Isa/Text.lean (eecca8a7e1b36b15853cbd5bf766841eac8f5024), lean/Isa/Lex.lean (722af0f364769f107dfdb768b24b2ed48f8f1910), lean/Isa/Fetch.lean (5e16f9963c0fccd63776862fddb8c776ee95c660), lean/Isa/Instr.lean (fa9454b60b00d851564c10d4a114f776c366eae1), lean/Isa/X86/DiffTest.lean (366d4d2be8019d18c78eadb2b89298d8e55a42f1), lean/tools/Agree.lean (a1da40ae3be65f4b89eab34f4c981f680d4024e3), test/include/fastp_a64_elf.inc (0c628553b36deaaf639d5eace95a8549a32bb839), test/a64/used.txt (8b16f7ddcd1c76b6c32cfc6730402e0fea0872d0), test/a64/hand.txt (12addd0cfed7277c538b3a99be169100898f2d58), test/seeds.txt (525efa7fb03c2f69d047df67a470cf9c2cbe79d0), README.md (076f282f138712701a736a49e05e3e6e3ec40b30), and SOUNDNESS.md (195ebf88e2d7ab920d16d7c836075f6843858a18)."
  - "Applies to any AArch64 assembly program verified through Isa.Link (`part`, `partOk`, `piece`, `pieceOk`, `Passes`) or packaged into a Lean `Object` / `Choice` module by `lean/tools/Images.lean` (`images a64 ...`) that uses the standalone `adrp x<d>, <sym>` instruction supported by `A64.parseA64` (`A64/Parse.lean` line 521) rather than the two-instruction `FASTP_ADR` macro. Linked AArch64 images are placed at a 4096-byte-aligned base address (`Images.lean` line 25 `. = 0x400000`, matching the `base.toNat % 4096 = 0` hypothesis of `Owed.holds` at `LinkSound.lean` line 542, `Resolved.of_ok` at `LinkHoles.lean` line 33, and `Resolved.ofPieces` at `LinkHoles.lean` line 95, documented above `Owed.ok` at `Link.lean` line 113)."
  - "No contributor code was compiled or executed on the audit host. The checker and hole-reconstruction results are derived by substitution into the pinned Lean definitions, with pre-link failure established by an explicit `Choice` counterexample and `Worst.all`. Predictions about `Images.lean` output and exit status assume successful GNU tool execution (`as`, `ld` under the `Images.lean` line 25 linker script, `objcopy`, `objdump`, and `nm`) producing the stated machine words, symbol addresses, and source-line mappings."
evidence: >-
  Verified from the pinned source files of PIN-R4-anthropic-000015
  (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9):
  (1) Standalone `adrp` is a supported strict-mode AArch64 instruction across the
  model: `test/a64/used.txt` (blob 8b16f7ddcd1c76b6c32cfc6730402e0fea0872d0,
  line 174) includes `adrp x1, D`; `lean/Isa/A64/Parse.lean` (blob
  820f487fef3ad89303e2f8fac2ef669ecda8f2d0, lines 58-64, 268, and 521) parses
  `"adrp", [.x d true, .name s]` (for `d` in `0..31`, rejecting `sp = 32` via
  `noSp`) into `rawOf (.adrp d) [{ op := .mem { sym := some (.code 0) }, name :=
  some s }]`, which `Isa.Core.parseFiles` (`lean/Isa/Text.lean` blob
  eecca8a7e1b36b15853cbd5bf766841eac8f5024, lines 406-468, default `lenient =
  false`) resolves via `RawInstr.resolve` (`lean/Isa/Lex.lean` blob
  722af0f364769f107dfdb768b24b2ed48f8f1910, lines 107-109) to `Operand.mem { sym
  := some (.data j), disp := BitVec.ofNat 64 o }` (or `sym := some (.code k),
  disp := 0`); `A64.sem` (`lean/Isa/A64/Sem.lean` blob
  8c7356bc783134724476df00902ce1d2bf054bc8, lines 42-45 and 874-878) assigns `wr
  64 d (.and m.addr (.c (~~~0xfff)))` (`some [(xLoc d, ...)]` for `d < 31`, `some
  []` for `d = 31`); `A64.decode` (`lean/Isa/A64/Decode.lean` blob
  f3587551dde22bcbe6c5afb116f969ec0fbbf46f, lines 57, 81, 249, and 341-348;
  `lean/Isa/A64/Forms/Base.lean` blob 2ad755ec5b7dffab55071d3edacc94e72db28ae8,
  lines 151-153 and 170-192) decodes 32-bit `ADRP` words (`w &&& 0x9f000000 ==
  0x90000000`) with `o = ((hi ++ lo) ++ 0#12).signExtend 64` to `{ mn := .a
  (.adrp d), ops := [.mem { disp := o - 4, rel := true }] }`, `0xd65f03c0` (`ret`)
  to `.a .ret`, and `0xd503245f` (`bti c`) to `.a .nop`; and both
  `X86.DiffTest.byOffset` (`lean/Isa/X86/DiffTest.lean` blob
  366d4d2be8019d18c78eadb2b89298d8e55a42f1, lines 34-35, matching `i.mn`) and
  `main` in `lean/tools/Agree.lean` (blob
  a1da40ae3be65f4b89eab34f4c981f680d4024e3, lines 4, 33, and 46, matching `y.mn`)
  explicitly special-case `.a (.adrp _)` for page-granular offsets;
  (2) In `lean/Isa/Link.lean` (blob 8d04133efd49ecd209a8d35d9fbf79b51133523e),
  `Link.row` (lines 160-167) matches only `.s .ud`, `.a .udf`, and `.a (.adr d)`
  (`FASTP_ADR`), sending `.a (.adrp d)` to `Link.one` (lines 143-158). On a
  minimal 3-instruction strict AArch64 `Program` (`[nop, adrp 0 (.data 0, disp =
  0), ret]`) and its 12-byte linked `Image` (`[0xd503245f, 0xb0000000,
  0xd65f03c0]`, `labels = [0, 4, 8, 12]`, `data = [(0x1000, ⟨8, 8, [1]⟩)]`,
  representing an initial `FASTP_FUNC` function with `bti c` at `a = 0`, `adrp
  x0, d_x` at `a = 4`, `ret` at `a = 8`, and `.rodata` `d_x` at `t = 0x1000`),
  `A64.sem` on both the parsed instruction and the decoded machine word evaluates
  `x0` to `(base + 0x1000) &&& ~~~0xfff = base + 0x1000` for every
  4096-byte-aligned `base`, yet `Link.one` normalizes `exprs μ` to `[.and (rel
  0x1000) (.c (~~~0xfff))]` and `exprs ν` (`m.disp = 0x1000 - 4 = 0xffc`, `a + n
  = 8`) to `[.and (rel 0x1004) (.c (~~~0xfff))]`, `same` returns `[(0x1000,
  0x1004)]`, `Link.row` returns `some [Owed.eq 0x1000 0x1004]`, and `Owed.ok`
  (`0x1000 == 0x1004`) evaluates to `false` (`Link.partOk = false`, causing
  `Images.lean` lines 72-77 and 106 to report `DIFFERS` and exit 1 under that
  assembled image). Moreover, for any `Object` whose checked pieces cover that
  instruction (`p.code.length <= m * n`) and place a 4-byte relocation hole over
  the standalone `adrp` slot at `a`, `Link.one` decodes the hole word during
  `piece`, so under `Worst.all` (`lean/Isa/LinkHoles.lean` blob
  47240b475a2032422ba8006d4ff4a192fc00851d, lines 41-54) setting that hole word
  to `0xd65f03c0#32` (`ret`, `.a .ret`, `Sem.lean` line 853) makes `Link.one`
  return `none` and `Passes` evaluate to `false` even at matching page offsets or
  `d = 31`;
  (3) In `lean/tools/Images.lean` (blob
  020abe6b35339d8d9c60af9eeb9abfd5576e1ae7, lines 78-79), for every decoded
  AArch64 instruction with `Link.names code[i]! (· matches .data _) == true`
  (independent of whether `Link.row` accepted or refused row `i`), line 79
  appends `#[pos[i]!, pos[i]! + 4]`. On a single accepted unpadded `adrp` (`[bti
  c, adrp x0 d1_x, ret]`, 12 bytes, `pos = [0, 4, 8, 12]`, `d1_x` at `.rodata +
  4` so `t = 0x1004 == a + o`), `Images.lean` exits 0 (`0 refused`) and emits
  `holes = [4, 8]` (`gaps = [4, 0]`), making byte 8 (`ret`) a mutable hole in
  `NAME.object` (under `Worst.all` with `m = 512, n = 1`, setting `c.2 0 1 =
  0xd503245f#32` replaces `ret` with `.a .nop`, whose `ν.next = .fall` mismatches
  `μ.next = .jump (.reg (xLoc 30))` at `Link.lean` line 153, independently
  refuting `Passes`). On a 4-instruction unpadded strict AArch64 program
  (`FASTP_FUNC f_x` at `pos[0] = 0`; `adrp x0, d1_x` at `pos[1] = 4` with `t1 =
  0x1004`; `adrp x1, d2_x` at `pos[2] = 8` with `t2 = 0x1008`; `ret` at `pos[3] =
  12`, `pos[4] = 16`, 16 `.text` bytes `[0xd503245f, 0xb0000000, 0xb0000001,
  0xd65f03c0]`), every row check `ok Observer.standard` at lines 72-73
  (`(Link.row I o code[i]! pos[i]! pos[i + 1]! ws).any (·.all (·.ok I))`)
  succeeds, so `Images.lean` exits `0` (`0
  refused`) and writes `holes = #[4, 8, 8, 12]`. At line 101, `(hs.zip (lo ::
  hs.map (· + 4))).map fun h => h.1 - h.2` computes `[(4, 0), (8, 8), (8, 12),
  (12, 12)] -> [4, 0, 0, 0]` (`8 - 12 = 0` in `Nat`) with `words = [[0xb0000000,
  0xb0000001, 0xb0000001, 0xd65f03c0]]`. Evaluating `Isa.Link.fill`
  (`LinkHoles.lean` lines 16-18) on `(NAME.object p).link NAME.linked` expands
  this 16-byte `.text` into the 20-byte image `[0xd503245f, 0xb0000000,
  0xb0000001, 0xb0000001, 0xd65f03c0]`, placing `0xb0000001` (`adrp x1`) at
  `labels[3] = 12` where `p.code[3]` expects `ret` (`0xd65f03c0`), so
  `Isa.Link.pieceOk p (NAME.object p) .standard 512 1 NAME.linked 0` evaluates to
  `false`.
finder_confidence: 0.98
prior_art: >-
  Investigated under TASK-992961 (auditing how ELF `.text` extraction via
  `objcopy -O binary -j .text` and AArch64 relocation handling validate code
  images and relocations in the formal verification pipeline). Checked existing
  findings, graveyards, and open PRs on PIN-R4-anthropic-000015 and
  SPC-anthropic-000002-proofs-soundness: GRV-147149 and GRV-161493 examine note
  000002's `images.py` and Sail ELF theorem scope without auditing note 000015's
  `lean/Isa/Link.lean` or `lean/tools/Images.lean` handling of standalone
  `A64.Ins.adrp`; FND-305756 and FND-305711 audit x86-64 `CrossCheckFormats.lean`
  `readPE` and `X86/CrossCheck.lean` padding-jump checks; and open unmerged PR
  #225861 (FND-306099) audits the `else` branch of `lean/tools/Images.lean`
  lines 80-83 (x86-64 first-match byte scanning for `disp32`), without examining
  the `if a64` branch at line 79 or `Isa.Link.row` / `Isa.Link.one` on AArch64
  `adrp`.
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Link.lean"
    blob: "8d04133efd49ecd209a8d35d9fbf79b51133523e"
    lines: "143-168"
    symbol: "Isa.Link.one and Isa.Link.row omitting standalone .a (.adrp d) and comparing unmasked rel offsets via sameAll"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Link.lean#L143-L168"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/tools/Images.lean"
    blob: "020abe6b35339d8d9c60af9eeb9abfd5576e1ae7"
    lines: "78-105"
    symbol: "main in lean/tools/Images.lean AArch64 relocation hole emission (#[pos[i]!, pos[i]! + 4]) and Nat gap subtraction (h.1 - h.2)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Images.lean#L78-L105"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/LinkHoles.lean"
    blob: "47240b475a2032422ba8006d4ff4a192fc00851d"
    lines: "16-58"
    symbol: "Isa.Link.fill, Object.link, piece, Passes, and pieceOk consuming generated hole gaps"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/LinkHoles.lean#L16-L58"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "521-543"
    symbol: "Isa.A64.parseA64 parsing standalone adrp alongside fastp_adr"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L521-L543"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "869-878"
    symbol: "Isa.A64.sem semantics of .adr and page-masked .adrp"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L869-L878"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Decode.lean"
    blob: "f3587551dde22bcbe6c5afb116f969ec0fbbf46f"
    lines: "340-349"
    symbol: "Isa.A64.Decode.operand and decode mapping Form.adrp page delta o to disp := o - 4, rel := true"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Decode.lean#L340-L349"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/a64/used.txt"
    blob: "8b16f7ddcd1c76b6c32cfc6730402e0fea0872d0"
    lines: "174-174"
    symbol: "Standalone adrp x1, D in test/a64/used.txt"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/a64/used.txt#L174"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "GRV-147149"
    note: "Audits note 000002 images.py whole-.text byte extraction without inspecting note 000015 Isa.Link or tools/Images.lean on standalone AArch64 adrp."
  - type: "cites"
    target: "GRV-161493"
    note: "Examines AArch64 ELF scope of Sail theorems without auditing Isa.Link.row page-masking or tools/Images.lean 8-byte hole emission on standalone adrp."
  - type: "cites"
    target: "FND-305756"
    note: "Audits note 000015 PE/COFF section checking in CrossCheckFormats.lean, distinct from AArch64 Isa.Link and tools/Images.lean adrp handling."
  - type: "cites"
    target: "FND-305711"
    note: "Audits note 000015 x86-64 CrossCheck.lean padding-jump exemption, distinct from AArch64 Isa.Link and tools/Images.lean adrp handling."
follow_ups: []
---

## What the text says

In note 000015 of `anthropics/crypto-notes`, the processor-model documentation states that `Link.lean` checks parsed assembly text against assembled bytes so text proofs transfer to machine code, while `Images.lean` generates pre-link object modules with four-byte data relocation holes for `LinkHoles.lean`. Standalone AArch64 `adrp` is listed in `used.txt` and supported across the parser, semantics, and byte decoder.

## The issue

In `anthropics/crypto-notes` note 000015, both `Link.lean` and `Images.lean` lack dedicated handling for four-byte standalone AArch64 `adrp` and special-case only eight-byte `FASTP_ADR` pairs. In `Link.lean`, `row` delegates `adrp` to `one`, which compares unmasked byte offsets (rejecting valid linked code for destinations other than `xzr` whenever symbol and instruction page offsets differ) and eagerly decodes holed `adrp` slots (breaking pre-link verification on covered pieces). Independently, `Images.lean` emits two four-byte holes for one four-byte `adrp`, exposing the next unpadded instruction as a linker hole or underflowing gap subtraction to zero.

## Does it matter

Low-severity implementation bug: the unmasked offset check implies page equality under aligned image bases, so no false theorem is accepted. However, `Link.lean` falsely rejects valid linked AArch64 `adrp` code across most page-offset pairs and rejects covered holed pre-link `adrp` objects, while `Images.lean` emits corrupt hole metadata that breaks pre-link and post-link checks.

## What would fix it

Add an architecture-guarded page-masked obligation to `Owed` in `Link.lean` (extending `LinkSound.lean`) and match standalone `adrp` in `row` without decoding the relocation word during `row`. In `Images.lean`, emit one four-byte hole for standalone `adrp` and validate piece bounds, global hole ordering, and complete piece coverage before reading hole words or gaps.

## Words I introduce

- `ADRP` (`A64.Ins.adrp`): a single 4-byte AArch64 instruction that adds a sign-extended 21-bit page-granular immediate (shifted left by 12 bits) to the 4,096-byte page base of its own program counter `(PC & ~0xfff)`, placing the target symbol's 4,096-byte page address in a 64-bit general register (`x0`..`x30`, or discarding it when writing `xzr`).
- `FASTP_ADR` (`A64.Ins.adr`): an 8-byte two-instruction assembler macro in `fastp_a64_elf.inc` expanding to `adrp reg, sym` followed by `add reg, reg, :lo12:sym` to materialize a full 64-bit symbol address.
- Relocation hole (`Isa.Link.Object`): a 4-byte slot in `Object.pieces` parameterized by `Choice` in `lean/Isa/LinkHoles.lean` so pre-link code verification (`Passes` quantified across all `Choice` values via `Worst.all`) holds universally across all data-section placements chosen by a linker.

## Detail

### 1. Audited components and standalone `adrp` support across `000015-processor-model`

In `PIN-R4-anthropic-000015` (`anthropics/crypto-notes` at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`), standalone `adrp x<d>, <sym>` is a supported AArch64 instruction across the parser, semantics, byte decoder, and differential/decoder test harnesses:

- **Forms lists (`test/a64/used.txt`, blob `8b16f7ddcd1c76b6c32cfc6730402e0fea0872d0`, line 174):** lists `adrp x1, D` (and `test/a64/hand.txt`, blob `12addd0cfed7277c538b3a99be169100898f2d58`, lines 439–440 list `adrp x1, D` and `adrp x30, D`, with dedicated mutants at `test/seeds.txt`, blob `525efa7fb03c2f69d047df67a470cf9c2cbe79d0`, lines 228–229).
- **Strict text parser (`lean/Isa/A64/Parse.lean`, blob `820f487fef3ad89303e2f8fac2ef669ecda8f2d0`, lines 58–64, 268, and 521; `lean/Isa/Text.lean`, blob `eecca8a7e1b36b15853cbd5bf766841eac8f5024`, lines 406–468):** `gpr` maps `x0`..`x30` to `.x n true` (`n < 31`), `xzr` to `.x 31 true`, and `sp` to `.x 32 true`; `parseA64` parses `"adrp", [.x d true, .name s]` into `rawOf (.adrp (← noSp d))` (allowing `d ≤ 31` and rejecting `sp = 32`) with one memory operand naming `s`. In strict certificate mode (`lenient = false`, the default of `Isa.Core.parseFiles` at line 406 and `Isa.Core.readFiles` at line 473, and used by `Program.ofA64Text` at line 464), `parseFiles` resolves `s` via `RawInstr.resolve` (`lean/Isa/Lex.lean`, blob `722af0f364769f107dfdb768b24b2ed48f8f1910`, lines 107–109) to `Operand.mem { sym := some (.data j), disp := BitVec.ofNat 64 o }` for a data label at byte offset `o` inside block `j` (or `sym := some (.code k), disp := 0` for a code label).
- **Instruction semantics (`lean/Isa/A64/Sem.lean`, blob `8c7356bc783134724476df00902ce1d2bf054bc8`, lines 42–45, 695, 853, and 874–878):** `.adrp d` writes `(.and m.addr (.c (~~~0xfff)))` via `A64.wr 64 d`, which returns `some [(xLoc d, (.and m.addr (.c (~~~0xfff))).trunc 64)]` for `d < 31` and `some []` when `d = 31` (`xzr`).
- **Machine-code decoder (`lean/Isa/A64/Decode.lean`, blob `f3587551dde22bcbe6c5afb116f969ec0fbbf46f`, lines 57, 81, 249, and 341–348; `lean/Isa/A64/Forms/Base.lean`, blob `2ad755ec5b7dffab55071d3edacc94e72db28ae8`, lines 151–153 and 170–192):** `Form.adrp` decodes 32-bit `ADRP` words (`w &&& 0x9f000000 == 0x90000000`) with page offset `o = ((hi ++ lo) ++ 0#12).signExtend 64` (a multiple of `4096`), and `Decode.operand` constructs `Operand.mem { disp := o - 4, rel := true }`. Because `A64.fetch` (`lean/Isa/Fetch.lean`, blob `5e16f9963c0fccd63776862fddb8c776ee95c660`, line 14) sets `nx = PC + 4`, `MemOp.addr` (`lean/Isa/Instr.lean`, blob `fa9454b60b00d851564c10d4a114f776c366eae1`, line 38) evaluates `.next + (o - 4) = PC + o`, and masking low 12 bits yields `(PC + o) &&& ~~~0xfff = (PC &&& ~~~0xfff) + o` (modulo `2^64`, since `o % 4096 == 0` generates no carry from bits `0..11` into bit `12`).
- **Special-casing in sibling tools (`lean/Isa/X86/DiffTest.lean`, blob `366d4d2be8019d18c78eadb2b89298d8e55a42f1`, lines 34–35; `lean/tools/Agree.lean`, blob `a1da40ae3be65f4b89eab34f4c981f680d4024e3`, lines 4, 33, and 46):** `X86.DiffTest.byOffset` branches on `i.mn matches .a (.adrp _)` and `main` in `Agree.lean` branches on `y.mn matches .a (.adrp _)` because `ADRP` encodes a page-aligned delta `(target_page - pc_page)` rather than a byte-exact `target - next` displacement.

### 2. Defect A: `Isa.Link.row` delegates standalone `adrp` to `Isa.Link.one`, breaking post-link `partOk` and pre-link `Passes` (`lean/Isa/Link.lean` lines 143–168)

In [`Link.lean`](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Link.lean#L143-L168) (blob `8d04133efd49ecd209a8d35d9fbf79b51133523e`), `Link.row` (lines 160–167) intercepts traps (`.s .ud`, `.a .udf`) and 8-byte `FASTP_ADR` pairs (`.a (.adr d)`). For `.a (.adr d)`, `Link.row` checks only `pads true (b - a) 8 ws` without decoding the two relocation words at `a` and `a + 4`, returning `some [.pair a d (off I s + disp)]` so decoding and page-masked comparison (`&&& ~~~0xfff`) are deferred to `Owed.ok` (lines 114–122). Standalone `.a (.adrp d)` has no pattern arm in `Link.row` and falls through to `Link.one I o x a b ws` (lines 143–158), causing two failures:

#### (A1) Post-link false rejection for `d < 31` whenever `t % 4096 != a % 4096`

Let `x = { mn := .a (.adrp d), ops := [.mem { sym := some s, disp }] }` with `d < 31` sit at image byte offset `a` (`b = a + 4` when unpadded, `n = 4`), and let `t = off I s + disp` be the target symbol's byte offset from the 4,096-byte-aligned image `base` (`Images.lean` line 25 `. = 0x400000`; `LinkSound.lean` line 542 and `LinkHoles.lean` lines 33 and 95 `base.toNat % 4096 = 0`, documented at `Link.lean` line 113). Under `R_AARCH64_ADR_PREL_PG_HI21`, a linked `ADRP` machine word encodes the representable page delta:

$$o = ((base + t) \ \& \ \neg\text{0xfff}) - ((base + a) \ \& \ \neg\text{0xfff}) = (t \ \& \ \neg\text{0xfff}) - (a \ \& \ \neg\text{0xfff}) \pmod{2^{64}}$$

which `A64.decode` decodes to `y = { mn := .a (.adrp d), ops := [.mem { disp := o - 4, rel := true }] }`. Inside `Link.one` (lines 150–157):

1. `names x (fun _ => true)` (line 147) is `true`, entering lines 150–157.
2. `normAll (fun s => some (off I s)) (.ofNat 64 b) (exprs μ)` (lines 30–40 and 152) rewrites `.sym s` to `rel (off I s)` and folds `.add (rel (off I s)) (.c disp)` via `plus` (lines 25–28), preserving the outer mask: `[.and (rel t) (.c (~~~0xfff))]`.
3. `normAll (fun _ => none) (.ofNat 64 (a + 4)) (exprs ν)` rewrites `.next` to `rel (a + 4)` and folds `.add (rel (a + 4)) (.c (o - 4))` via `plus` into `[.and (rel (a + o)) (.c (~~~0xfff))]`.
4. `sameAll` / `same` (lines 43–56) recurses structurally into `.op .and` without accounting for the `~~~0xfff` mask, matching `rel t` against `rel (a + o)` at line 47 and returning `l = [(t, a + o)]`.
5. At line 156, `Link.one` either checks `l.all (fun z => z.1 == z.2)` directly (when `s` is `.code k`, returning `none` if `t != a + o`) or emits `some [Owed.eq t (a + o)]` (when `s` is `.data j`, which `Owed.ok` at line 115 evaluates as `t == a + o`).

Writing $a = (a \ \& \ \neg\text{0xfff}) + (a \ \& \ \text{0xfff})$ and $t = (t \ \& \ \neg\text{0xfff}) + (t \ \& \ \text{0xfff})$, we have $a + o = (t \ \& \ \neg\text{0xfff}) + (a \ \& \ \text{0xfff}) \pmod{2^{64}}$, so:

$$t = a + o \iff (t \ \& \ \text{0xfff}) = (a \ \& \ \text{0xfff}) \iff t \equiv a \pmod{4096}$$

Even though `x` and `y` evaluate to the identical page address `(base + t) &&& ~~~0xfff` in `A64.sem` for every 4,096-byte-aligned `base`, `Link.partOk` rejects valid linked machine code for `d < 31` whenever `t % 4096 != a % 4096` — 4,095 of 4,096 relative within-page byte residue classes (and 1,023 of 1,024 residue classes when both `a` and `t` are 4-byte-aligned). Concretely, for an initial `FASTP_FUNC` function at image offset `0` (`Text.lean` lines 256–262; `test/include/fastp_a64_elf.inc` lines 29–42) with `.rodata` aligned to `0x401000` under `Images.lean` line 25 (`t = 0x1000`), `hint #34` (`bti c`, `0xd503245f`) occupies `a = 0` and an initial `adrp x0, d_x` (`0xb0000000`) occupies `a = 4`, followed by `ret` (`0xd65f03c0`) at `a = 8`. Evaluating `Isa.Link.partOk` on that 3-instruction `Program` (`[nop, adrp 0 (.data 0, disp = 0), ret]`) and 12-byte `Image` (`[0xd503245f, 0xb0000000, 0xd65f03c0]`, `labels = [0, 4, 8, 12]`, `data = [(0x1000, ⟨8, 8, [1]⟩)]`) produces `Owed.eq 0x1000 0x1004` and returns `false` (under the corresponding assembled bytes and line map, `Images.lean` lines 72–77 and 106 print `DIFFERS` and exit `1`).

#### (A2) Pre-link `Passes` failure on any covered holed standalone `adrp` (even when `t % 4096 == a % 4096` or `d = 31`)

In [`LinkHoles.lean`](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/LinkHoles.lean#L16-L58) (blob `47240b475a2032422ba8006d4ff4a192fc00851d`, lines 41–54 and 89–91), proving `Linked` pre-link via `Linked.ofHoles` requires `p.code.length ≤ m * n` and `Passes p O .standard m n w.1` for `w : Worst (Passes p O .standard m n)`. By `Worst.all` (lines 41–44), `Passes` must hold for *every* `Choice`, including every 32-bit word assigned to each 4-byte relocation hole. Because `Link.row` delegates standalone `.a (.adrp d)` to `Link.one`, `Link.one` decodes the bytes at `a` during `piece` (lines 144–145). For any well-formed `Object` whose checked pieces (`0 ..< n`, with `p.code.length ≤ m * n`) include a standalone `adrp` instruction at byte offset `a` and whose relocation hole occupies that 4-byte slot at `a` (even with a single hole, at `t % 4096 == a % 4096`, or with `d = 31`), instantiating that hole in `Choice` with `0xd65f03c0#32` (`ret`, which `A64.decode` line 57 and `Forms/Base.lean` line 172 decode to `.a .ret`, `Sem.lean` line 853 `{ next := .jump (.reg (xLoc 30)) }`) causes `Link.one` to compare `x = adrp d ...` against `y = ret` (failing `sameAll` for `d < 31` and `mapE` / `idle` for `d = 31` at lines 151–156, returning `none`), so `Passes p O .standard m n w.1` is `false`.

### 3. Defect B: `tools/Images.lean` emits a bogus second 4-byte relocation hole at `pos[i]! + 4`, independently corrupting `Object`, `Passes`, and `pieceOk` (`lean/tools/Images.lean` lines 78–105)

In [`Images.lean`](https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/tools/Images.lean#L78-L105) (blob `020abe6b35339d8d9c60af9eeb9abfd5576e1ae7`), lines 78–79 run on every instruction (independently of whether `Link.row` at line 72 accepted or refused row `i`):

- `if let (some (y, n), true) := (Link.decode a64 ws, Link.names code[i]! (· matches .data _))`
- `if a64 then holes := holes ++ #[pos[i]!, pos[i]! + 4]`

Whenever no alignment padding intervenes after `code[i]!`, a standalone 4-byte `adrp` satisfies `pos[i + 1]! = pos[i]! + 4`, so `pos[i]! + 4` is the byte offset of the *following* instruction `code[i + 1]!`. When every row check `ok Observer.standard` at `Images.lean` lines 72–73 (`(Link.row I o code[i]! pos[i]! pos[i + 1]! ws).any (·.all (·.ok I))`) evaluates to `true` (which occurs for standalone `adrp` whenever `(off I (.data j) + disp) % 4096 == a % 4096` for `d < 31`, and at *every* offset when `d = 31` / `xzr` because `A64.wr 64 31` returns `some []`, making `exprs μ = exprs ν = []`, `idle` equal `true`, and `l = []`), `Images.lean` reports `0 refused` and exits `0` (line 106) while emitting corrupt `Object` metadata in two distinct ways:

1. **Turning an unpadded non-data successor whose row check inspects its bytes into an unconstrained linker hole (independently falsifying `Passes` even if `Link.row` is fixed):** Consider a 3-instruction unpadded strict AArch64 program (`m = 512, n = 1`) where `d1_x` lies at `.rodata + 4` (`0x401004`, preceded by `.long 0`) and `adrp x0, d1_x` sits at `pos[1] = 4` followed by `ret` (`0xd65f03c0`) at `pos[2] = 8` (`pos = [0, 4, 8, 12]`, `12` `.text` bytes `[0xd503245f, 0xb0000000, 0xd65f03c0]`). Here `t = 0x1004 == a + o`, so `Images.lean` exits `0` (`3 instructions, 12 bytes, 0 refused`) and emits `holes = [4, 8]` (`piece0` gaps `[4, 0]`). Byte `8` (`ret`, which is not an `adrp` and has no `Owed` deferral) becomes hole `1` of `piece0`; even if `Link.row` were patched to defer `adrp` at byte `4`, `Worst.all` quantifies over `c.2 0 1 : BitVec 32` at byte `8`, and setting `c.2 0 1 = 0xd503245f#32` (`bti c`, decoded at `A64/Decode.lean` line 81 and `Forms/Base.lean` lines 190–192 to `.a .nop`) gives `ν.next = .fall` (`Sem.lean` line 695) whereas `μ.next` for `p.code[2] = .a .ret` is `.jump (.reg (xLoc 30))` (`Sem.lean` line 853), failing the `mapE` equality check at `Link.lean` line 153 and making `Passes` `false` (and if an unpadded `adrp` sits at piece boundary `i = 511` when a next piece exists, `pos[511]! + 4 == hi` spills into `piece1` at `lo`, turning the first instruction of `piece1` into a bogus hole).
2. **Duplicate hole offset, saturating `Nat` underflow, instruction misalignment, and `pieceOk = false` on `NAME.linked` itself:** Consider the 15-line strict AArch64 file:

```asm
#include "fastp_asm_a64.h"
FASTP_TEXT t_x
FASTP_FUNC f_x
  adrp x0, d1_x
  adrp x1, d2_x
  ret
FASTP_END f_x
FASTP_RODATA r_x
.p2align 3, 0
FASTP_DATA d0_x
  .long 0
FASTP_DATA d1_x
  .long 1
FASTP_DATA d2_x
  .long 2
```

   `Isa.Core.readFiles` (`Text.lean` lines 66–122, 246–277, 371–455, and 473–478, `lenient = false`, `a64 = true`) parses 4 instructions (`nop`, `adrp 0` with `disp = 4`, `adrp 1` with `disp = 8`, `ret`; `RState.falls` is `false` after `.a .ret`, so `st.trap` at line 397 emits no trailing `.ud`) and one 12-byte data block (`align = 8`, since `openBlock` remains `true` across `d0_x`, `d1_x`, and `d2_x`). Under the linker script in `Images.lean` lines 25–26, `.text` (16 unpadded bytes: `[0xd503245f, 0xb0000000, 0xb0000001, 0xd65f03c0]`, `pos = [0, 4, 8, 12, 16]`) sits at `0x400000` and `.rodata` (`dat = [0x1000]`) sits at `0x401000`. For both `i = 1` (`0x1004 == 0x1004`) and `i = 2` (`0x1008 == 0x1008`), `Link.row` returns `some [Owed.eq ...]` and `ok Observer.standard` (`(Link.row I o code[i]! pos[i]! pos[i + 1]! ws).any (·.all (·.ok I))`) at lines 72–73 evaluates to `true`, so `Images.lean` exits `0` (`4 instructions, 16 bytes, 0 refused`) with `holes = #[4, 8, 8, 12]`. At line 101, `(hs.zip (lo :: hs.map (· + 4))).map fun h => h.1 - h.2` zips `[4, 8, 8, 12]` with `[0, 8, 12, 12, 16]` and computes `[4 - 0, 8 - 8, 8 - 12, 12 - 12] = [4, 0, 0, 0]` (`8 - 12` saturates to `0` in Lean `Nat`), with `linked` hole words `[0xb0000000, 0xb0000001, 0xb0000001, 0xd65f03c0]`. When `Isa.Link.fill` (`LinkHoles.lean` lines 16–18) evaluates `(NAME.object p).link NAME.linked`:
   - `k = 0, g = 4`: keeps bytes `0..3` (`0xd503245f`), writes `0xb0000000`, drops `8` bytes (`8` bytes remain);
   - `k = 1, g = 0`: keeps `0` bytes, writes `0xb0000001`, drops `4` bytes (`4` bytes remain);
   - `k = 2, g = 0`: keeps `0` bytes, writes duplicate `0xb0000001`, drops `4` bytes (`0` bytes remain);
   - `k = 3, g = 0`: keeps `0` bytes, writes `0xd65f03c0`, drops `4` bytes from `[]` (`[]`).

   In this 16-byte program, `[].drop 4 = []` expands the reconstructed `.text` to 20 bytes (`[0xd503245f, 0xb0000000, 0xb0000001, 0xb0000001, 0xd65f03c0]`; when `≥ 4` trailing non-hole bytes remain in the same piece after the final hole, `(bs.drop 4)` instead consumes 4 extra trailing bytes while preserving total byte length). In both cases, `Object.link` preserves the original label list. In the demonstrated 16-byte program, that list is `labels = [0, 4, 8, 12, 16]`, placing `0xb0000001` (`adrp x1`) at `labels[3] = 12` where `p.code[3]` is `ret` (`0xd65f03c0`); because `j + 1 == n` (`0 + 1 == 1`) bypasses the non-final piece length check at `LinkHoles.lean` line 49, `rows` runs and fails at index `3`, flipping `Isa.Link.pieceOk p (NAME.object p) .standard 512 1 NAME.linked 0` (`LinkHoles.lean` line 57) to `false` (the same duplicate-offset underflow occurs when `adrp x0, d1_x` at `pos[1] = 4` precedes unrelaxed two-word `FASTP_ADR x1, d0_x` at `pos[2] = 8` and `ret` at `pos[3] = 16`, overwriting `ret` at bytes `16..19` with `add x1, x1, #0`).

### 4. Remediation

1. **Handle standalone `.a (.adrp d)` via an architecture-guarded deferred page obligation in `Isa.Link` (`lean/Isa/Link.lean` lines 97–123 and 160–167; `lean/Isa/LinkSound.lean` lines 404–460, 497–530, and 539–557):**
   - Extend `Owed` with `| page (a d : Nat) (t : W)`.
   - Define `Owed.Holds I base (.page a d t)` as `∃ δ, decode true (I.bytes.drop a) = some (adrp d δ, 4) ∧ (d = 31 ∨ ((base + t) &&& ~~~0xfff) = ((base + BitVec.ofNat 64 (a + 4) + δ) &&& ~~~0xfff))` (matching `A64.wr 64 31 = some []` for `xzr` and page-masked `xLoc d` equality for `d < 31`).
   - Define `Owed.ok I (.page a d t)` with the explicit `I.a64 &&` guard (mirroring `.pair` at `Link.lean` line 116): `I.a64 && match decode true (I.bytes.drop a) with | some (x, 4) => match x.ops with | [.mem m] => is x (adrp d m.disp) && (decide (d = 31) || (t &&& ~~~0xfff) == ((BitVec.ofNat 64 (a + 4) + m.disp) &&& ~~~0xfff)) | _ => false | _ => false`, and extend `Owed.holds` (`LinkSound.lean` lines 542–557) using `page_add _ _ (hb a64)` (`LinkSound.lean` line 539) under `hb : I.a64 = true → base.toNat % 4096 = 0`.
   - Preserve `part_idle` (`LinkSound.lean` lines 497–530, used for barrier preservation at `SOUNDNESS.md` line 68, whose existing statement lacks a `∀ z ∈ l, z.Holds I base` premise and discharges `.a (.adr d)` via `d < 31` at line 522) by **either**:
     (a) matching `d ≤ 31` in `Link.row` (`I.a64 && d ≤ 31 && a + 4 ≤ b`, `is (strip x) ...`, and `pads true (b - a) 4 ws` without decoding the 4-byte relocation word during `row`), strengthening `part_idle` with the resolved-obligation premise `∀ z ∈ l, z.Holds I base` (updating its proof and callers so `Owed.Holds (.page a 31 t)` supplies the decoded `.a (.adrp 31)` mnemonic), and extending `row_ok` (`LinkSound.lean` lines 436–460) with `page_ok` for `d ≤ 31`; **or**
     (b) matching `d < 31` in `Link.row` (mirroring `.a (.adr d)` at `Link.lean` line 165 so `adrp x<d>` is non-idle and `part_idle` holds unchanged with one additional `d < 31` case), while keeping eager mnemonic decoding for `d = 31` (`adrp xzr`) and rejecting `adrp xzr` from pre-link relocation-hole generation in `Images.lean`.
2. **Emit one 4-byte hole for standalone `.a (.adrp _)` and validate piece/hole invariants before indexing in `lean/tools/Images.lean` (lines 78–102):**
   - At line 79, distinguish 8-byte `FASTP_ADR` (`code[i]!.mn matches .a (.adr _)`, emitting `#[pos[i]!, pos[i]! + 4]`) from 4-byte standalone `adrp` (`code[i]!.mn matches .a (.adrp _)`, emitting `#[pos[i]!]`).
   - Before reading 4-byte fields via `hs.map (num · 4)` at line 99 or computing `h.1 - h.2` at line 101, validate `lo ≤ hi ≤ bin.size` on every piece, verify global non-overlap and bounds (`prev + 4 ≤ h` and `h + 4 ≤ bin.size`) across `holes`, verify `h.2 ≤ h.1` and `h.1 + 4 ≤ hi` within each piece, and assert that piece partitioning (`holes.toList.filter ...`) assigns every recorded hole to exactly one piece without silently discarding out-of-range offsets.
   - Add regression tests in `lean/Isa/LinkTest.lean` covering standalone `.a (.adrp d)` (`partOk`, `Passes` under `Worst`, and `Resolved.ofPieces`) for `d < 31` at non-matching within-page offsets (`a = 4`, `t = 0x1000`), `d = 31` (`xzr`), adjacent standalone `adrp` instructions, and piece boundaries.
