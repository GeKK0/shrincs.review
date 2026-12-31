---
id: "FND-245980"
type: "finding"
title: "Example Schnorr keygen and sign underflow k[-1] and xy[-1] and leak sig[1..66] on zeroed schnorr struct"
summary: "In notes/000002-fast-p521-p384/examples/schnorr/schnorr.h, runtime s->size is never checked against 66. On a zeroed schnorr struct (s->size == 0), schnorr_keygen and schnorr_sign write k[-1], read xy[-1] and uninitialized wide[32..97], and leave sig[1..66] unzeroed."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "clean-room re-derivation and draft"
    - model: "gemini"
      tool: "antigravity"
      role: "independent verification and consistency audit"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969787"
lease: "LSE-285197"
targets:
  - "SPC-anthropic-000002-implementations"
  - "CON-anthropic-000002-fast-p521-p384"
links:
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "CON-anthropic-000002-fast-p521-p384"
  - type: "cites"
    target: "GRV-118446"
    note: "Audited s->size < 66 (L = 48, 65) against fixed buffers and wide uninitialized reads in schnorr.h and concluded writes stay in bounds below 66; missed s->size == 0 underflow at k[-1] and xy[-1] and unzeroed sig[1..66]."
  - type: "cites"
    target: "GRV-127421"
    note: "Audits schnorr_expand and schnorr_respond public-key handling without testing a zero-initialized schnorr struct with s->size == 0."
  - type: "cites"
    target: "FND-184860"
    note: "Reports faults.sh missing fastp_decompress mutations in examples/schnorr; does not cover runtime s->size == 0 underflow."
  - type: "cites"
    target: "FND-184712"
    note: "Reports faults.sh missing zero R or s mutations in examples/schnorr; does not cover s->size == 0 bounds errors."
  - type: "cites"
    target: "FND-199247"
    note: "Audits schnorr_wipe_below stack and register clearing in examples/schnorr/schnorr.h; distinct from s->size == 0 underflow and unzeroed sig[1..66]."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/schnorr.h"
    lines: "1-21"
    blob: "4d09af06b46878c87bf1e7f88b5c508ec8864fb0"
    symbol: "schnorr struct and schnorr_init"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L1-L21"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/schnorr.h"
    lines: "57-128"
    blob: "4d09af06b46878c87bf1e7f88b5c508ec8864fb0"
    symbol: "schnorr_nonzero, schnorr_secret, schnorr_challenge, schnorr_expand, schnorr_keygen, schnorr_respond, schnorr_sign"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L57-L128"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/order.h"
    lines: "17-86"
    blob: "6910fd92bd9ef6f9428935b7ec5da97860c98d84"
    symbol: "order_load, order_finish, order_reduce_by, order_multiply_add_by, order_reduce, order_multiply_add"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/order.h#L17-L86"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/test.c"
    lines: "123-133"
    blob: "9a0bdee1b63e22c87e6e57c653c811d96a6068b0"
    symbol: "refused"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/test.c#L123-L133"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/faults.sh"
    lines: "33-33"
    blob: "ec9377b09c69578132bd72eb7ddc14fef0c4eee9"
    symbol: "schnorr_keep(sig, ...) deletion fault row"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/faults.sh#L33"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/c/fastp.h"
    lines: "4-55"
    blob: "19afb79137f3dcf128181d82e586d5bff2ee32da"
    symbol: "fastp_curve refusal contract"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/fastp.h#L4-L55"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/c/curve.c"
    lines: "202-233"
    blob: "77f6e352795b4ba10a3fc11ebe064042ee95d467"
    symbol: "stamps, stamp, usable, usable_by"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/curve.c#L202-L233"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/c/curve.c"
    lines: "808-815"
    blob: "77f6e352795b4ba10a3fc11ebe064042ee95d467"
    symbol: "fastp_public_key"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/curve.c#L808-L815"
finding_type: "impl-bug"
claim: "In anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, notes/000002-fast-p521-p384/examples/schnorr/schnorr.h hardcodes all P-521 buffers and 98-byte order_reduce / 66-byte order_multiply_add calls to L = 66, yet indexes the signed int field s->size at runtime without verifying s->size == 66. When a caller passes a zero-initialized schnorr struct (s->size == 0, skipping schnorr_init), schnorr_keygen and schnorr_sign perform a 1-byte out-of-bounds read-modify-write at k[-1] (key->a[-1] or stack r[-1]), a 1-byte out-of-bounds stack read at xy[-1], 66-byte uninitialized stack reads of wide[32..97] inside schnorr_secret and schnorr_challenge, and in schnorr_sign write 66 bytes of r + c*a mod n to sig[1..66] while schnorr_keep clears only sig[0], violating the schnorr.h line 1-2 all-zero-on-failure contract."
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'). Although the bug causes concrete out-of-bounds memory corruption, uninitialized stack reads, and unzeroed signature scalar output (sig[1..66]) violating schnorr.h lines 1-2 (whose refusal-zeroing contract is explicitly treated as load-bearing by examples/schnorr/faults.sh line 33), examples/schnorr is a non-standard demonstration workload and normal callers invoke schnorr_init first (which sets s->size = 66 on line 19 even if fastp_init fails). Triggering s->size == 0 requires passing a zero-initialized or layout-mismatched schnorr struct without calling schnorr_init, so there is no plausible attack path in normal use."
assumptions:
  - "Evaluated against anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000002)."
  - "Static line-by-line inspection of commit-pinned headers and C sources plus an independent clean-room Python 3 index/bounds model; no pinned code was compiled or executed."
evidence: "Static inspection of PIN-R4-anthropic-000002 files at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: examples/schnorr/schnorr.h (blob 4d09af06, L1-2, L12-13, L18-21, L38-40, L57-128), examples/schnorr/order.h (blob 6910fd92, L13-23, L48-86), examples/schnorr/test.c (blob 9a0bdee1, L123-133), examples/schnorr/faults.sh (blob ec9377b0, L33), code/small/c/fastp.h (blob 19afb791, L4-6, L54-55), code/small/c/curve.c (blob 77f6e352, L100-115, L202-233, L808-815), and examples/schnorr/shake256.h (blob ce5f941d, L230-261). Independently verified all signed index expressions, uninitialized byte ranges, and clearing ranges with a clean-room Python 3 bounds/liveness model (included below with verbatim output). Static inspection only; test_network: none."
finder_confidence: 0.98
prior_art: "Ran MCP search (14 queries covering schnorr.h, schnorr_keygen, schnorr_sign, schnorr_nonzero, schnorr_secret, schnorr_respond, s->size, order_reduce, examples/schnorr, GRV-127421, FND-184860), duplicate_check, context_pack, and expanded open/merged/closed PR sweeps on shrincsnet/shrincs.review (9 queries). duplicate_check returned duplicate: false (no record covers s->size == 0 underflow). GRV-118446 audited s->size < 66 (L = 48, 65) against fixed buffers and wide uninitialized reads and concluded writes stay in bounds below 66 without testing s->size == 0, which this finding overturns at k[-1], xy[-1], and unzeroed sig[1..66]. GRV-127421 checks key->pk reuse in schnorr_respond; FND-184860 and FND-184712 cover faults.sh mutation gaps; FND-199247 covers schnorr_wipe_below; FND-210859 covers faulted R without self-check; FND-217661 and FND-223549 cover schnorr_nonzero zero-clamping fault and OpenRISC branching."
---

## What the text says

In `code/small/c/fastp.h` (lines 4-6 and 54-55), curve calls refuse an invalid or cross-version `fastp_curve` struct and return 1. In `examples/schnorr/schnorr.h` (lines 1-2), functions return 0 on success and 1 on failure, with keys and signatures all zeros on failure. The `schnorr` struct (line 12) stores a signed `int` field `size` set to 66 by `schnorr_init` (lines 18-21).

## The issue

This bug is in Anthropic's example P-521 Schnorr C header, not in SHRINCS itself. Although `schnorr.h` hardcodes all buffers and `order.h` calls to 66 bytes, lines 57-120 index runtime `s->size` without checking `s->size == 66`. On a zeroed `schnorr` struct (`s->size == 0`), `schnorr_keygen` and `schnorr_sign` write bit 0 out of bounds at `k[-1]`, read `xy[-1]` and uninitialized `wide[32..97]`, and `schnorr_sign` leaves `sig[1..66]` holding `r + c * a mod n`.

## Does it matter

Normal callers run `schnorr_init`, which sets `s->size = 66` before `fastp_init` can fail, and `examples/schnorr` is a demonstration. Still, a zeroed `schnorr` struct turns safe refusal into memory corruption, undefined behavior, and an unzeroed scalar in `sig[1..66]` — violating the refusal-zeroing check guarded by `faults.sh` line 33. `test.c` line 129 hides this by copying `s.size` (66) into `spoilt.size`.

## What would fix it

Replace runtime `s->size` with constant 66 (or reject `s->size != 66` up front after zeroing outputs) and remove line 129 from `test.c` `refused()`.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Exact Static Trace on a Zero-Initialized `schnorr` Struct (`s->size == 0`)

Every blob below was verified against `PIN-R4-anthropic-000002` at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`.

1. **Struct definition and redundant runtime size (`examples/schnorr/schnorr.h`, blob `4d09af06`, lines 12-21):**
   - Line 12 defines `schnorr` with a `fastp_curve` member `curve`, a `fastp_extra` member `extra`, and a **signed `int`** member `size`.
   - Line 13 hardcodes `schnorr_key` to P-521 byte sizes: `a[66]`, `prefix[66]`, and `pk[67]` (199 bytes total; `a` starts at offset 0 of the struct).
   - Lines 18-21 define `schnorr_init`, which assigns 66 to `s->size` on line 19 and then calls `fastp_init` for the 521-bit curve followed by `fastp_extend` on `s->extra` (line 20). There is no P-384 branch anywhere in `schnorr.h`, and every local buffer (`wide[98]`, `xy[132]`, `r[66]`, `c[66]`, `R[67]`, `both[2 * 67]`, `claim[6 * 66]`, `pairs[16 * 67]`, `points[16 * 132]`) and every `order.h` helper called by `schnorr.h` (`order_reduce` and `order_multiply_add`, lines 81-86, bound to `order521` with `bits = 521`) is hardcoded to `L = 66`.
   - Because setting `s->size` to 66 runs before `fastp_init`, a failed `schnorr_init` leaves `s->size == 66`. However, any zero-initialized `schnorr` struct (such as a static or zero-braced `schnorr` struct when `schnorr_init` is skipped, or a cross-version/mismatched buffer where `size` is zero) has `s->size == 0` and all-zero `s->curve`.

2. **Curve refusal inside `fastp_public_key` (`code/small/c/curve.c`, blob `77f6e352`, lines 100-115, 202-233, 808-815):**
   - `fastp_public_key` (line 810) validates the curve via `usable_by(storage)`, which calls `usable(storage)` (lines 224-227).
   - On an all-zero `fastp_curve`, `c->bits`, `c->field`, `c->method`, `c->stamp`, and `c->constants[CPU]` are all zero. Although `choose(0, 0)` (lines 100-115) returns `0`, `stamp(c)` (line 221) returns `stamps[0]` (`0xe4aea07ec1c0526a`, line 203), which does not match `c->stamp == 0`.
   - Therefore `usable_by` returns null and `fastp_public_key` returns `1` immediately on line 811 without writing to `xy`, matching `fastp.h` lines 4-6 and 54-55.

3. **Three defects triggered inside `schnorr_secret` (`examples/schnorr/schnorr.h`, lines 57-74) for both `schnorr_keygen` and `schnorr_sign`:**
   - **66-byte uninitialized stack read of `wide[32..97]` (lines 65, 67-68; `order.h` lines 17-23, 66-70, 81):** Line 65 declares `wide[98]` without an initializer (only `xy[132]` is zero-initialized). Line 67 calls `shake256_squeeze` requesting `s->size + 32` bytes (cast to `size_t`), which for `s->size == 0` writes only 32 bytes (`wide[0..31]`; verified in `shake256.h` lines 247-261). Line 68 then calls `order_reduce` on `k` and `wide`, which forwards `order521` and fixed length 98 into `order_reduce_by` (`order.h` line 81 -> lines 66-70) and `order_load` (`order.h` lines 17-23). `order_load` reads all 98 bytes (`wide[0..97]`), consuming 66 uninitialized stack bytes `wide[32..97]` and writing 66 reduced bytes into `k`.
   - **1-byte out-of-bounds read-modify-write at `k[-1]` (lines 57-61, 69):** Line 69 calls `schnorr_nonzero` on `s` and `k`. Line 58 initializes `any` to zero. The loop on line 59 scans `i` from `0` while signed `int i < s->size`; with `s->size == 0`, it executes zero iterations, leaving `any == 0`. Line 60 then indexes `k` at `s->size - 1` and bitwise-ORs the top bit of `(any - 1)` shifted right by 63 (narrowed to `uint8_t`). Because `s->size` has signed type `int`, `s->size - 1` evaluates to signed `-1` (not unsigned `SIZE_MAX`), and subtracting 1 from `uint64_t` zero yields all-ones whose bit 63 is `1`. Thus line 60 performs a 1-byte out-of-bounds read-modify-write setting bit 0 of `k[-1]`:
     - In `schnorr_keygen` (`schnorr_expand`, line 93), `k` is `key->a`, which lies at offset 0 of the caller's `schnorr_key` struct (`schnorr.h` line 13). `k[-1]` corrupts the byte immediately preceding the caller's `key` object. Although `schnorr_expand` line 95 clears all 199 bytes of `*key` via `schnorr_keep`, the out-of-bounds mutation at byte offset `-1` before `key` is never undone.
     - In `schnorr_sign` (`schnorr_respond`, line 114), `k` is the local stack array `r[66]` (line 108), so `k[-1]` corrupts the byte immediately below `r` in `schnorr_respond`'s stack frame.
   - **1-byte out-of-bounds stack read at `xy[-1]` (lines 70-71):** Line 70 receives `status = 1` from `fastp_public_key`, yet line 71 executes unconditionally without checking `status`, indexing `xy` at `2 * s->size - 1`. Because `s->size` is signed `int` `0`, `2 * s->size - 1` evaluates to signed `-1`, performing a 1-byte out-of-bounds stack read at `xy[-1]` and storing `2 | (xy[-1] & 1)` into `point[0]`. Line 72 then copies `s->size` (zero) bytes.

4. **Additional defects specific to `schnorr_sign` / `schnorr_respond` (`examples/schnorr/schnorr.h`, lines 76-87, 105-120):**
   - **Second 66-byte uninitialized stack read of `wide[32..97]` in `schnorr_challenge` (lines 79, 85-86, 115):** Line 115 calls `schnorr_challenge` unconditionally even though `status == 1`. Inside `schnorr_challenge`, line 79 declares uninitialized `wide[98]`, line 85 squeezes only `s->size + 32 == 32` bytes into `wide[0..31]`, and line 86 calls `order_reduce` on `c` and `wide`, again reading 66 uninitialized stack bytes `wide[32..97]`.
   - **66 bytes of `r + c * key->a mod n` written to `sig[1..66]` and left unzeroed on failure (lines 109, 116-118; `order.h` lines 72-78, 84-86):** Line 109 sets `L` to `s->size` (`0`). Line 116 invokes `order_multiply_add` with destination `sig + L + 1` (i.e. `sig + 1`) and operands `r`, `c`, and `key->a`. Because `order_multiply_add` hardcodes `order521` (66 output bytes, `order.h` line 74), it computes `r + c * key->a mod n` using the caller's 66-byte secret scalar `key->a` and writes all 66 bytes into `sig[1..66]`. Line 117 copies `L + 1 == 1` byte (`R[0]`) into `sig[0]`. Line 118 then calls `schnorr_keep` on `sig` with length `2 * L + 1 == 1` and `status == 1`, zeroing **only `sig[0]`**.
   - As a result, `schnorr_sign` returns `1` while leaving `sig[1..66]` populated with 66 unzeroed response bytes (`s = (r + c * key->a) mod n`, derived from `key->a`) and leaving `sig[67..132]` untouched if the buffer held prior contents, directly contradicting both the top-of-file all-zero-on-failure contract (`schnorr.h` lines 1-2) and the line 118 comment noting that releasing `s` without `R` exposes key material.
   - Note that prior record `GRV-118446` audited `s->size < 66` (`L = 48` and `65`) for uninitialized reads of `wide[98]` and concluded that writes stay in bounds below 66; `s->size == 0` overturns that conclusion by underflowing `k[-1]` and `xy[-1]` and leaving `sig[1..66]` unzeroed.

5. **Why `test.c` misses the bug (`examples/schnorr/test.c`, blob `9a0bdee1`, lines 123-133; `examples/schnorr/faults.sh`, blob `ec9377b0`, line 33):**
   - `refused()` declares a zero-initialized static `schnorr` variable named `spoilt` (line 125), but line 129 manually copies `s.size` (66) into `spoilt.size` before invoking `schnorr_sign` (line 131) and `schnorr_keygen` (line 132). With `spoilt.size == 66`, `wide` receives all 98 bytes, `s->size - 1 == 65` and `2 * s->size - 1 == 131` stay in bounds, and `schnorr_keep` clears all 133 bytes of `sig`.
   - Crucially, `examples/schnorr/faults.sh` line 33 plants a dedicated regression fault deleting the `schnorr_keep` call on `sig` and requires `test.c` to fail, showing the author explicitly treats zeroing `sig` on refused curves as a load-bearing security invariant. Yet `test.c` line 129 masks the `s->size == 0` path; removing line 129 exposes all four defects.
   - Similarly, `fastp.h` lines 53-55 anticipate persisted or cross-build `fastp_curve` structs with mismatched layouts; in `struct schnorr` (`schnorr.h` line 12), `int size` sits at the end of a ~398 KiB struct after `curve` and `extra`, so a cross-build layout mismatch or zeroed struct causes `schnorr.h` to index an unvalidated `s->size` before `fastp_public_key` ever checks `stamp`.

6. **Comparison with verification entry points (`schnorr.h`, lines 130-208; `code/small/c/public.h`, lines 595-598, 723-731):**
   - `schnorr_verify` (lines 130-138) calls `fastp_decompress` on line 135 before `schnorr_challenge` (line 136); `fastp_decompress` checks curve validity (`public.h` lines 595-598 and 723-731), so a zeroed `schnorr` struct returns `1` immediately without out-of-bounds or uninitialized reads.
   - `schnorr_verify_batch` (lines 170-208) for `m >= 3` calls `schnorr_challenges` on line 195 before `fastp_decompress` on line 196, so `s->size == 0` also causes `wide[32..97]` uninitialized reads in `schnorr_challenges` (lines 147, 158-159, 164) and collapses `t` onto `claims` (line 179), though without the negative-index underflows of `schnorr_nonzero` and `schnorr_secret`.

---

## Reproduction script

Per protocol F2, no pinned C code was compiled or executed. The standalone clean-room Python 3 script below models the exact fixed P-521 buffer dimensions, signed `int` index arithmetic, byte liveness, and `schnorr_keep` clearing ranges for both `s->size == 0` (zero-initialized `schnorr` struct) and `spoilt.size == 66` (`test.c` line 129).

```python
"""Clean-room bounds and byte-liveness model for schnorr_keygen and schnorr_sign."""

P521_L = 66
WIDE_LEN = 98
XY_LEN = 132
KEY_A_LEN = 66
KEY_PREFIX_LEN = 66
KEY_PK_LEN = 67
KEY_TOTAL_LEN = KEY_A_LEN + KEY_PREFIX_LEN + KEY_PK_LEN
SIG_LEN = 2 * P521_L + 1
ORDER_REDUCE_IN = 98
ORDER_OUT = 66


def check_access(name: str, buf_len: int, idx: int) -> str:
    if 0 <= idx < buf_len:
        return f"IN-BOUNDS {name}[{idx}] (len={buf_len})"
    return f"OOB {name}[{idx}] (valid 0..{buf_len - 1})"


def model_nonzero(s_size: int, k_name: str, k_len: int) -> dict:
    # Signed int loop scanning i from 0 up to s->size - 1, OR-ing each k[i] into any
    iters = max(0, s_size)
    any_val = 0 if iters == 0 else 1  # nonzero scalar assumed when scanned
    mask = ((any_val - 1) & 0xFFFFFFFFFFFFFFFF) >> 63
    idx = s_size - 1  # signed int subtraction
    return {
        "loop_iters": iters,
        "any": any_val,
        "or_mask": mask,
        "write_idx": idx,
        "access": check_access(k_name, k_len, idx),
    }


def model_secret(s_size: int, k_name: str, k_len: int) -> dict:
    squeezed = s_size + 32
    uninit_wide = [i for i in range(ORDER_REDUCE_IN) if i >= squeezed]
    nz = model_nonzero(s_size, k_name, k_len)
    # fastp_public_key rejects zeroed fastp_curve (stamp 0 != stamps[0]) -> status = 1
    xy_idx = 2 * s_size - 1  # signed int arithmetic
    return {
        "wide_squeezed_bytes": squeezed,
        "wide_read_by_order_reduce": ORDER_REDUCE_IN,
        "wide_uninit_count": len(uninit_wide),
        "wide_uninit_range": (
            f"{uninit_wide[0]}..{uninit_wide[-1]}" if uninit_wide else "none"
        ),
        "nonzero": nz,
        "xy_read_idx": xy_idx,
        "xy_access": check_access("xy", XY_LEN, xy_idx),
        "memcpy_len": s_size,
        "status": 1,
    }


def model_keygen(s_size: int) -> dict:
    sec = model_secret(s_size, "key->a", KEY_A_LEN)
    # schnorr_keep zeroes sizeof(schnorr_key) = 199 bytes when status == 1
    return {
        "seed_absorbed": s_size,
        "secret": sec,
        "prefix_squeezed": s_size,
        "keep_cleared_bytes": KEY_TOTAL_LEN,
        "oob_write_undone": False if sec["nonzero"]["write_idx"] < 0 else True,
    }


def model_sign(s_size: int) -> dict:
    L = s_size
    sec = model_secret(s_size, "r", P521_L)
    # schnorr_challenge squeezes L + 32 bytes into uninitialized wide[98], then order_reduce reads 98
    ch_squeezed = s_size + 32
    ch_uninit = [i for i in range(ORDER_REDUCE_IN) if i >= ch_squeezed]
    # order_multiply_add writes 66 response bytes starting at offset L + 1
    s_start = L + 1
    s_end = s_start + ORDER_OUT - 1
    # Copy of R writes L + 1 bytes at [0 .. L]; schnorr_keep clears 2*L + 1 bytes at [0 .. 2*L]
    cleared_len = 2 * L + 1
    leaked_s_indices = [i for i in range(s_start, s_end + 1) if i >= cleared_len]
    untouched_tail = [i for i in range(SIG_LEN) if i >= cleared_len and i > s_end]
    return {
        "L": L,
        "secret": sec,
        "challenge_wide_squeezed": ch_squeezed,
        "challenge_wide_uninit_count": len(ch_uninit),
        "challenge_wide_uninit_range": (
            f"{ch_uninit[0]}..{ch_uninit[-1]}" if ch_uninit else "none"
        ),
        "order_mul_add_write_range": f"sig[{s_start}..{s_end}]",
        "keep_cleared_range": f"sig[0..{cleared_len - 1}] ({cleared_len} B)",
        "unzeroed_s_count": len(leaked_s_indices),
        "unzeroed_s_range": (
            f"sig[{leaked_s_indices[0]}..{leaked_s_indices[-1]}]"
            if leaked_s_indices
            else "none"
        ),
        "untouched_tail_count": len(untouched_tail),
        "untouched_tail_range": (
            f"sig[{untouched_tail[0]}..{untouched_tail[-1]}]"
            if untouched_tail
            else "none"
        ),
    }


for label, sz in [("zeroed struct (s->size == 0)", 0), ("test.c refused() (spoilt.size == 66)", 66)]:
    print(f"=== {label} ===")
    kg = model_keygen(sz)
    sg = model_sign(sz)
    print(f"keygen: wide_uninit={kg['secret']['wide_uninit_count']} ({kg['secret']['wide_uninit_range']}), "
          f"nonzero={kg['secret']['nonzero']['access']} (mask={kg['secret']['nonzero']['or_mask']}), "
          f"xy={kg['secret']['xy_access']}, keep_cleared={kg['keep_cleared_bytes']} B")
    print(f"sign:   secret_wide_uninit={sg['secret']['wide_uninit_count']} ({sg['secret']['wide_uninit_range']}), "
          f"challenge_wide_uninit={sg['challenge_wide_uninit_count']} ({sg['challenge_wide_uninit_range']}), "
          f"nonzero={sg['secret']['nonzero']['access']} (mask={sg['secret']['nonzero']['or_mask']}), "
          f"xy={sg['secret']['xy_access']}")
    print(f"        order_multiply_add -> {sg['order_mul_add_write_range']}, "
          f"schnorr_keep -> {sg['keep_cleared_range']}, "
          f"unzeroed s bytes -> {sg['unzeroed_s_count']} ({sg['unzeroed_s_range']}), "
          f"untouched tail -> {sg['untouched_tail_count']} ({sg['untouched_tail_range']})")
```

### Exact stdout (`python3 -I`)

```text
=== zeroed struct (s->size == 0) ===
keygen: wide_uninit=66 (32..97), nonzero=OOB key->a[-1] (valid 0..65) (mask=1), xy=OOB xy[-1] (valid 0..131), keep_cleared=199 B
sign:   secret_wide_uninit=66 (32..97), challenge_wide_uninit=66 (32..97), nonzero=OOB r[-1] (valid 0..65) (mask=1), xy=OOB xy[-1] (valid 0..131)
        order_multiply_add -> sig[1..66], schnorr_keep -> sig[0..0] (1 B), unzeroed s bytes -> 66 (sig[1..66]), untouched tail -> 66 (sig[67..132])
=== test.c refused() (spoilt.size == 66) ===
keygen: wide_uninit=0 (none), nonzero=IN-BOUNDS key->a[65] (len=66) (mask=0), xy=IN-BOUNDS xy[131] (len=132), keep_cleared=199 B
sign:   secret_wide_uninit=0 (none), challenge_wide_uninit=0 (none), nonzero=IN-BOUNDS r[65] (len=66) (mask=0), xy=IN-BOUNDS xy[131] (len=132)
        order_multiply_add -> sig[67..132], schnorr_keep -> sig[0..132] (133 B), unzeroed s bytes -> 0 (none), untouched tail -> 0 (none)
```

---

## Subagent verification

The `clean-room re-derivation and draft` subagent inspected the commit-pinned `PIN-R4-anthropic-000002` source blobs (`schnorr.h`, `order.h`, `test.c`, `faults.sh`, `fastp.h`, `curve.c`, `public.h`, and `shake256.h`), ran MCP duplicate and prior-art searches, constructed the clean-room Python 3 bounds/liveness model, and drafted this finding. The `independent verification and consistency audit` subagent re-verified every blob SHA-1, line number, signed `int` underflow expression, uninitialized byte range, prior-art disposition, plain-writing word budget, and validator check; its audit identified `GRV-118446` as essential prior art (`s->size < 66` in-bounds assumption overturned at `s->size == 0`) along with F6 verbatim expression paraphrases and precision wording updates, all of which were corrected and re-verified before submission. The operator reviewed the submission before opening the PR.
