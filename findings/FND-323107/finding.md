---
id: "FND-323107"
type: "finding"
title: "Note 000011 sharing parse()/script() and channel helpers diverge from Bitcoin pushdata and CompactSize"
summary: "In anthropics/crypto-notes note 000011, sharing/model.py parse()/script() actively misparse OP_PUSHDATA2 and emit non-minimal 0x01 0x02 pushes (contradicting edges.py:30), while channel one_time_key.py and costs.py hardcode 1-byte pushdata and CompactSize lengths."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995464"
lease: "LSE-371205"
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/sharing/model.py"
    blob: "29d900b21543886f97627cca8a37d82099c255d2"
    lines: "105-122"
    symbol: "script and parse"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/sharing/model.py#L105-L122"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/sharing/model.py"
    blob: "29d900b21543886f97627cca8a37d82099c255d2"
    lines: "279-281"
    symbol: "Validator.run OP_SUCCESS scan"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/sharing/model.py#L279-L281"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/sharing/edges.py"
    blob: "1e9fa57a627577865b31ff53f8b44d57fab785e5"
    lines: "28-58"
    symbol: "OP_PUSHDATA2 and non-minimal push assertions"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/sharing/edges.py#L28-L58"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/channel/one_time_key.py"
    blob: "1bc9ca422c4b82884ba6dd7ae12a44793eb9db8a"
    lines: "28-48"
    symbol: "var, push, and leaf_hash"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/channel/one_time_key.py#L28-L48"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/channel/costs.py"
    blob: "b1257d24f6f8c1727cb966c98546716d1df3b11c"
    lines: "44-77"
    symbol: "witness, vb, and column"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/channel/costs.py#L44-L77"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/07-rules.md"
    blob: "d7b03efaa79db8b69ca859d36048dbad5e9fe600"
    lines: "55-59"
    symbol: "hybrid key bare-length-byte push warning"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/07-rules.md#L55-L59"
links:
  - type: "about"
    target: "SPC-anthropic-000011-extensions"
  - type: "about"
    target: "SPC-anthropic-000011-proposal"
  - type: "cites"
    target: "FND-286703"
  - type: "cites"
    target: "FND-265955"
  - type: "cites"
    target: "FND-267630"
  - type: "cites"
    target: "GRV-118302"
  - type: "cites"
    target: "GRV-165998"
targets: ["SPC-anthropic-000011-extensions", "SPC-anthropic-000011-proposal"]
finding_type: "impl-bug"
claim: "In anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000011), Bitcoin Script pushdata and CompactSize serialization helpers across notes/000011-bitcoin-upgrade/scripts/sharing/ and scripts/channel/ diverge from Bitcoin rules beyond tx_out_count at one_time_key.py L77 (FND-286703), fixed timelocks / OP_DROP at one_time_key.py L44-45 and costs.py L28-31 (FND-265955), and weights.py push() L36-37 (FND-267630): (1) actively executed sharing/model.py parse() (L111-122) stops decoding pushdata at op <= 0x4C, omitting OP_PUSHDATA2 (0x4d) and OP_PUSHDATA4 (0x4e); edges.py L29 actively asserts parse(script(0x4D, bytes(n))) == [0x4D, bytes(n)] for n in (1, 75, 76, 255) (all four of which are truncated/invalid OP_PUSHDATA2 scripts in Bitcoin reading lengths 1, 75, 19,532, and 65,356) immediately before L30 asserts 'Numbers, lengths and pushes are encoded as in Bitcoin', and on a valid 256-byte OP_PUSHDATA2 push containing 0x50 followed by OP_DROP OP_0 (FALSE in Bitcoin), parse() L111-122 misreads payload byte 0x50 as top-level OP_SUCCESS so Validator.run() L279-281 unconditionally accepts the script; (2) sharing/model.py script() (L105-108) actively emits non-minimal 2-byte pushes 0x01 0x02 (edges.py L33) and 0x01 0x81 (edges.py L58) for all 17 minimal 1-byte CScriptNum values (0x01..0x10 and 0x81, contradicting edges.py L30) and raises ValueError for len(b) >= 256 (including 548..5,777 B SHRINCS signatures); (3) channel/one_time_key.py L31 push() omits OP_PUSHDATA1/2/4, emitting bare opcodes 0x4c..0xff for 76..255 B (including bare OP_IF/OP_IFDUP/OP_ADD on the note's 99-, 115-, and 147-byte typed hybrid keys, the exact hazard warned against in 07-rules.md L57) and raising ValueError at >= 256 B, while L30 var() omits the 32-bit 0xfe branch and raises OverflowError at >= 65,536 B; and (4) channel/costs.py L44-45 witness() hardcodes a 1-byte item count and 3-byte item-prefix cap (-2 B at >= 253 items or >= 65,536 B items), while L48-50 vb() hardcodes a 10-byte base header (-2 vB at >= 253 inputs or outputs, -4 vB when both are in 253..65,535)."
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect') and decided precedents FND-286703 (accepted, low, on one_time_key.py L77) and FND-265955 (accepted, low, on one_time_key.py L44-45 and costs.py L28-31). Unlike an unexercised helper limitation, sharing/model.py parse() (L111-122) and script() (L105-108) actively execute non-Bitcoin OP_PUSHDATA2 and non-minimal 0x01 0x02 / 0x01 0x81 encodings on edges.py L29, L33, and L58 in direct contradiction to edges.py L30, and parse()'s omission of OP_PUSHDATA2 causes Validator.run() L279-281 to falsely accept a valid 256-byte OP_PUSHDATA2 script via spurious OP_SUCCESS; alongside one_time_key.py L31 reproducing 07-rules.md L57's bare-opcode hybrid-key hazard and costs.py L44-50 undercounting by 2-4 bytes, this is a concrete low-severity model and tooling defect rather than informational prose."
assumptions:
  - "Evaluated read-only against commit-pinned PIN-R4-anthropic-000011 (anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9)."
  - "Default checked-in channel runs stay below the channel thresholds (49-byte channel keys, costs.py L70 range(249) clamping len(outputs) <= 251), whereas sharing/edges.py L29, L33, and L58 actively execute the OP_PUSHDATA2 and non-minimal push divergences on every run."
evidence: "Independent read-only inspection of pinned scripts/sharing/model.py, scripts/sharing/edges.py, scripts/channel/one_time_key.py, scripts/channel/costs.py, and 07-rules.md, plus standalone stdlib Python verification script (evidence/repro.py, exit 0) testing exact parsed opcodes, false OP_SUCCESS acceptance, emitted bytes, exceptions, and witness/vB deltas alongside in-range clean controls."
evidence_receipts:
  - claim: "Actively executed sharing/model.py parse() (L111-122) omits 0x4d/0x4e (edges.py L29 treats truncated OP_PUSHDATA2 as valid and valid 256B OP_PUSHDATA2+0x50 triggers false OP_SUCCESS in run() L280), while script() (L105-108) emits non-minimal 0102/0181 (edges.py L33,58) contradicting L30."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Clean-room stdlib Python mirror of verbatim model.py L105-122/L279-281 and edges.py L29,33,58 fixtures (evidence/repro.py); pinned repository code was not executed."
  - claim: "channel/one_time_key.py L31 push() emits bare 0x4c..0xff for 76..255 B (including OP_IF/OP_IFDUP/OP_ADD on 99/115/147 B hybrid keys, matching 07-rules.md L57's warning) and raises ValueError at >= 256 B; L30 var() raises OverflowError at >= 65,536 B."
    pin_index: 3
    method: "derivation"
    result: "supports"
    limitations: "Clean-room stdlib Python mirror of verbatim L30-31 lambdas (evidence/repro.py); default channel keys are 49 B (< 76 B) and pinned repo code was not executed."
  - claim: "channel/costs.py L44-45 witness() undercounts by 2 B at >= 253 witness items or item length >= 65,536 B; L48-50 vb() undercounts by 2 vB at >= 253 inputs or outputs and 4 vB when both are in 253..65,535."
    pin_index: 4
    method: "derivation"
    result: "supports"
    limitations: "Clean-room stdlib Python mirror of verbatim L44-50 formulas (evidence/repro.py); default column() L70 clamps range(249) so len(outputs) <= 251 and costs.out is unchanged."
finder_confidence: 0.96
prior_art: "Strictly distinct from FND-286703 (accepted, low, covering only tx_out_count at one_time_key.py L77), FND-265955 (accepted, low, covering fixed 2-/3-byte CScriptNum timelocks with OP_VERIFY at one_time_key.py L44-45 and missing OP_DROP in costs.py L28-31), and FND-267630 (accepted, low, covering only scripts/weights.py L36-37 push(n)). Also distinct from FND-185598 (leaves.py 1-block CSV), FND-260364 (peer balance Taproot tree), FND-281765 (model.py control-block depth cap), GRV-118302, and GRV-165998."
---

## What the text says
In notes/000011-bitcoin-upgrade, `scripts/sharing/edges.py` (line 30) states that numbers, lengths, and pushes match Bitcoin, and `07-rules.md` (line 57) warns that pushing hybrid keys over 75 bytes with a bare length byte turns them into opcodes. Companion scripts `scripts/sharing/model.py` (lines 105 to 122), `scripts/channel/one_time_key.py` (lines 28 to 48), and `scripts/channel/costs.py` (lines 44 to 77) model these encodings and sizes.

## The issue
This finding covers note 000011's companion scripts, not SHRINCS itself. In `sharing/model.py`, `parse()` omits `OP_PUSHDATA2` and `OP_PUSHDATA4` (misparsing `0x4d` on `edges.py` line 29 and turning payload byte `0x50` inside a 256-byte push into a false `OP_SUCCESS` pass at line 280), while `script()` emits non-minimal 2-byte pushes (`0x01 0x02` on `edges.py` line 33) and crashes at 256 bytes. In `scripts/channel/`, `one_time_key.py` `push()` emits raw opcodes for 99-, 115-, and 147-byte hybrid keys and `var()` overflows at 65,536 bytes; `costs.py` `witness()` and `vb()` undercount by 2 to 4 bytes past 252 items/outputs or 65,535 bytes.

## Does it matter
The sharing test suite certifies non-Bitcoin `OP_PUSHDATA2` and non-minimal push behavior as Bitcoin-compliant, while channel helpers corrupt hybrid keys, undercount commitment weight, or crash on valid sizes.

## What would fix it
Decode `OP_PUSHDATA2`/`4` in `parse()`, emit minimal pushes and `OP_PUSHDATA2`/`4` in `script()` and `push()`, add `0xfe` CompactSize in `var()`, and use full CompactSize counts in `costs.py`.

## Words I introduce
None.

## Detailed Analysis

### Verified Pinned Files and Blob SHAs (`anthropics/crypto-notes` commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`)

| Path (`notes/000011-bitcoin-upgrade/...`) | Verified Blob SHA | Key Lines / Role |
|---|---|---|
| `scripts/sharing/model.py` | `29d900b21543886f97627cca8a37d82099c255d2` | L105-122 (`script`, `parse`), L279-281 (`Validator.run` `OP_SUCCESS` scan) |
| `scripts/sharing/edges.py` | `1e9fa57a627577865b31ff53f8b44d57fab785e5` | L29 (`0x4d` assertion), L30 (Bitcoin encoding claim), L33/L58 (`0102`/`0181` non-minimal pushes) |
| `scripts/channel/one_time_key.py` | `1bc9ca422c4b82884ba6dd7ae12a44793eb9db8a` | L29-31 (`le`, `var`, `push`), L35-48 (`leaf_hash`) |
| `scripts/channel/costs.py` | `b1257d24f6f8c1727cb966c98546716d1df3b11c` | L44-50 (`witness`, `vb`), L70 (`range(249)` clamp) |
| `07-rules.md` | `d7b03efaa79db8b69ca859d36048dbad5e9fe600` | L57 (explicit warning against bare 1-byte push on hybrid keys) |

### Defect-by-Defect Technical Trace

1. **Actively executed `scripts/sharing/model.py` `parse()` (L111-122) and `Validator.run()` (L279-281) vs `edges.py` L29-30 — omitted `OP_PUSHDATA2`/`OP_PUSHDATA4` and false `OP_SUCCESS` acceptance:**
   ```python
   def parse(code, last=None):
       ops, p = [], 0
       while p < len(code) and ops[-1:] != [last]:
           op, p = code[p], p + 1
           if op <= 0x4C:
               if op == 0x4C:
                   op, p = num(code[p : p + 1]), p + 1
               need(p + op <= len(code))
               op, p = code[p : p + op], p + op
           ops.append(op)
       return ops
   ```
   - Because L116 checks only `if op <= 0x4C:`, `0x4d` (`OP_PUSHDATA2`) and `0x4e` (`OP_PUSHDATA4`) are never decoded as 2-byte/4-byte length-prefixed data pushes; they fall through as bare integer opcodes.
   - `scripts/sharing/edges.py` L29 **actively executes**:
     `assert all(parse(script(0x4D, bytes(n))) == [0x4D, bytes(n)] and refused(parse, script(bytes(n))[:-1]) for n in (1, 75, 76, 255))`
     immediately followed on L30 by `print("Numbers, lengths and pushes are encoded as in Bitcoin.")`.
   - In Bitcoin Script, all four `script(0x4D, bytes(n))` byte strings (`4d 01 00`, `4d 4b 00...`, `4d 4c 4c 00...`, `4d 4c ff 00...`) begin with `OP_PUSHDATA2` reading 2-byte little-endian lengths `1`, `75`, `19,532`, and `65,356` with only `0`, `74`, `76`, and `255` bytes remaining — all four are **invalid/truncated** in Bitcoin Script, directly contradicting `edges.py` L30.
   - Conversely, on a valid Bitcoin script `b"\x4d\x00\x01" + b"\x00\x50" + b"\x00"*254 + b"\x75\x00"` (pushing a 256-byte data payload containing byte `0x50`, then `OP_DROP`, then `OP_0` — which evaluates to **FALSE** in Bitcoin Script), `parse(code, last=SUCCESS)` misparses `0x4d` as an integer opcode, `0x00` as `b""`, `0x01 0x00` as `b"\x00"`, and payload byte `0x50` as top-level `SUCCESS`, returning `[0x4d, b"", b"\x00", 0x50]`. In `Validator.run()` L279-281 (`if SUCCESS in ops and not self.rules.upgraded: return`), this causes the validator to **unconditionally accept** a script that fails in Bitcoin Script.

2. **Actively executed `scripts/sharing/model.py` `script()` (L105-108) vs `edges.py` L30, L33, L58 — non-minimal 1-byte numeric pushes and `ValueError` at `>= 256` B:**
   ```python
   def script(*items):
       push = lambda b: (b"" if len(b) < 76 else b"\x4c") + bytes([len(b)]) + b
       return b"".join(bytes([x]) if isinstance(x, int) else push(x) for x in items)
   ```
   - For all 17 minimal single-byte `CScriptNum` payloads (`0x01..0x10` and `0x81`), `script()` emits a non-minimal 2-byte push `0x01 <val>` instead of 1-byte `OP_1..OP_16` (`0x51..0x60`) / `OP_1NEGATE` (`0x4f`), violating Bitcoin's `SCRIPT_VERIFY_MINIMALDATA` standardness rule (BIP 62 rule 3) and contradicting `edges.py` L30.
   - `edges.py` L33 (`runs(TWO, b"\2", NUMEQUAL)` -> emits `52 0102 9c` instead of `52 52 9c`) and L58 (`runs(b"\x81", typed(A), CHECKSIGADD, b"\x81", NUMEQUAL, stack=[b""])` -> emits `0181` instead of `4f`) actively execute these non-minimal pushes because `model.py` `run()` (L289-319) does not implement `OP_1NEGATE` or `OP_3..OP_16`.
   - For any data push `>= 256` bytes (including Note 000011's own 548–5,777 B SHRINCS signatures), `bytes([len(b)])` raises unhandled `ValueError: bytes must be in range(0, 256)` instead of emitting `OP_PUSHDATA2`/`OP_PUSHDATA4`.

3. **`scripts/channel/one_time_key.py` L30-31 `push()` and `var()` vs `07-rules.md` L57 — bare opcodes `0x4c..0xff` on hybrid keys, `ValueError` at `>= 256` B, and `OverflowError` at `>= 65,536` B:**
   - L31 defines `push = lambda b: bytes([len(b)]) + b`, called by `leaf_hash()` (L37-45) on caller-supplied hex fields `K`, `K'`, `payment hash`, and `revocation hash`.
   - For `76 <= len(b) <= 255`, `push(b)` omits `OP_PUSHDATA1` (`0x4c`) and emits `len(b)` directly as an opcode byte before `b`. At `len(b) == 76`, `0x4c || b` causes Bitcoin Script to parse `b[0]` as the push length; on Note 000011's own typed hybrid keys (`b"\1" + key` of length `99` for P-521+secp256k1, `115` for SHRINCS+P-521, and `147` for SHRINCS+P-521+secp256k1), `push()` emits bare `0x63` (`OP_IF`), `0x73` (`OP_IFDUP`), and `0x93` (`OP_ADD`) followed by raw key bytes — reproducing the exact failure warned against in `07-rules.md` L57 ("Today's keys are short enough to be pushed with a length byte alone, and a hybrid key is not. Pushed in the old way, it is read as opcodes").
   - For `len(b) >= 256`, `bytes([len(b)])` raises `ValueError: bytes must be in range(0, 256)`.
   - L30 defines `var = lambda b: (bytes([len(b)]) if len(b) < 253 else b"\xfd" + le(len(b), 2)) + b`, omitting the 32-bit `0xfe` CompactSize branch and raising `OverflowError: int too big to convert` for `len(b) >= 65,536`.

4. **`scripts/channel/costs.py` L44-50 `witness(*items)` and `vb(witnesses, outputs)` — hardcoded 1-byte counts and 3-byte item-prefix cap:**
   ```python
   def witness(*items):
       return 1 + sum(n + (1 if n < 253 else 3) for n in items)

   def vb(witnesses, outputs):
       return -(-(4 * (10 + 41 * len(witnesses) + sum(outputs)) + 2 + sum(witnesses)) // 4)
   ```
   - `witness()` hardcodes `1 +` for the witness stack item count (-2 witness bytes whenever `len(items) >= 253`, within Bitcoin's 1,000-item witness stack limit) and caps item prefixes at 3 bytes (-2 witness bytes per item `>= 65,536` B).
   - `vb()` hardcodes `10` non-witness bytes (`4 version + 1 tx_in_count + 1 tx_out_count + 4 locktime`) instead of `8 + compact_size(len(witnesses)) + compact_size(len(outputs))`, undercounting by `2 vB` (`8 WU`) whenever `len(witnesses) >= 253` or `len(outputs) >= 253` (for example, a commitment transaction with `>= 250` HTLCs within BOLT 2's 483-HTLC cap; `column()` L70 masks this on default runs via `range(249)`, keeping `len(outputs) = 3 + h <= 251`) and by `4 vB` (`16 WU`) when both lie in `253..65,535`.

### Clean-Room Verification Output (`evidence/repro.py`)

Running `python3 -I evidence/repro.py` (exit 0) confirms every active `parse()`/`script()` divergence, false `OP_SUCCESS` trigger, byte prefix, exception, undercount, and in-range clean control:

```text
=== 1. Active scripts/sharing/model.py parse()/script() vs edges.py:29,30,33,58 ===
[PASS] edges.py:29 script(0x4D, bytes(1)): model.parse()=[0x4d, bytes(1)], Bitcoin OP_PUSHDATA2 reads len=1 with 0B left -> Invalid
[PASS] edges.py:29 script(0x4D, bytes(75)): model.parse()=[0x4d, bytes(75)], Bitcoin OP_PUSHDATA2 reads len=75 with 74B left -> Invalid
[PASS] edges.py:29 script(0x4D, bytes(76)): model.parse()=[0x4d, bytes(76)], Bitcoin OP_PUSHDATA2 reads len=19532 with 76B left -> Invalid
[PASS] edges.py:29 script(0x4D, bytes(255)): model.parse()=[0x4d, bytes(255)], Bitcoin OP_PUSHDATA2 reads len=65356 with 255B left -> Invalid
[PASS] model.parse() on valid 256B OP_PUSHDATA2+DROP+0: Bitcoin ops=[256B, DROP, b''] (FALSE), model.parse(last=0x50)=[77, b'', b'\x00', 80] -> false OP_SUCCESS accept in run() L280
[PASS] edges.py:33,58 non-minimal pushes: runs(TWO, b'\2', NUMEQUAL) emits 5201029c (0102 vs 52); 17/17 single-byte CScriptNums emit 2B (e.g., 0x81->0181 vs 4f)
[PASS] model.script(bytes(256)): raised ValueError (bytes must be in range(0, 256)) instead of 259B OP_PUSHDATA2
[PASS] model.script(bytes(548)): raised ValueError (bytes must be in range(0, 256)) instead of 551B OP_PUSHDATA2
[PASS] model.script(bytes(5777)): raised ValueError (bytes must be in range(0, 256)) instead of 5780B OP_PUSHDATA2

=== 2. scripts/channel/one_time_key.py push() & var() vs 07-rules.md:57 ===
[PASS] otk_push(76B): got 77B prefix=4caa (b[0]=0xaa parsed as PUSHDATA1 len), expected 78B prefix=4c4caa
[PASS] otk_push(P-521+secp256k1 (1+98B)): emits bare 0x63 (OP_IF) + payload (100B) instead of 4c63 (101B)
[PASS] otk_push(SHRINCS+P-521 (1+114B)): emits bare 0x73 (OP_IFDUP) + payload (116B) instead of 4c73 (117B)
[PASS] otk_push(SHRINCS+P-521+secp256k1 (1+146B)): emits bare 0x93 (OP_ADD) + payload (148B) instead of 4c93 (149B)
[PASS] otk_push(256B): raised ValueError (bytes must be in range(0, 256))
[PASS] otk_var(65536B): raised OverflowError (int too big to convert)

=== 3. scripts/channel/costs.py witness() & vb() ===
[PASS] costs.witness(len=253): got=507B, exact=509B, diff=-2B
[PASS] costs.witness(len=500): got=1001B, exact=1003B, diff=-2B
[PASS] costs.witness(len=1000): got=2001B, exact=2003B, diff=-2B
[PASS] costs.witness(item_len=65536): got=65540B, exact=65542B, diff=-2B
[PASS] costs.vb(ins=1, outs=253): got=10956vB, exact=10958vB, diff=-2vB
[PASS] costs.vb(ins=1, outs=486): got=20975vB, exact=20977vB, diff=-2vB
[PASS] costs.vb(ins=253, outs=1): got=16752vB, exact=16754vB, diff=-2vB
[PASS] costs.vb(ins=253, outs=253): got=27588vB, exact=27592vB, diff=-4vB

=== 4. Clean Controls (in-range inputs of the tested helpers) ===
[PASS] Controls: 49B channel keys, <=252 items/outputs, <=65535B items, and 0/2/75/76/255B model.script/parse round-trips match Bitcoin rules
```

### Controls & Distinction from Prior Art
- **In-range controls:** `one_time_key.py` `push()` matches Bitcoin rules for default 49 B channel keys and `var()` matches for `<= 65,535` B; `costs.py` `witness()` and `vb()` match for `<= 252` items/outputs and `<= 65,535` B items; and `sharing/model.py` `script()`/`parse()` round-trip matches Bitcoin rules on non-`CScriptNum` payloads in `0..255` B.
- **Prior art:** Disjoint from `FND-286703` (covers only `tx_out_count` at `one_time_key.py` L77), `FND-265955` (covers fixed 2-/3-byte CScriptNum timelocks with `OP_VERIFY` at `one_time_key.py` L44-45 and missing `OP_DROP` in `costs.py` L28-31), `FND-267630` (covers only `scripts/weights.py` L36-37 `push(n)`), `FND-185598` (`leaves.py` 1-block CSV), `FND-260364` (peer balance single-leaf Taproot tree), and `FND-281765` (`model.py` 128-node control-block depth cap).
