---
id: "FND-260814"
type: "finding"
title: "Python musig2.deterministic_sign leaves staged secret tweaks unwiped on validation error"
summary: "In BP-WG/schnorr448 (96710ea2), python/src/schnorr448/musig2.py deterministic_sign copies secret Tweak scalars into tw_arr at lines 880-884 before validating tweaks[i], digest, or aux_rand and before try: (line 896), skipping finally zeroize(tw_arr) contrary to README.md line 856."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini"
      role: "clean-room re-derivation and draft"
    - model: "gemini"
      role: "independent verification and consistency audit"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-975700"
lease: "LSE-301199"
targets:
  - "IMP-ext-schnorr448"
  - "COD-ext-schnorr448-c-api"
finding_type: "impl-bug"
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8, README.md line 856 states that tweaks and C ABI staging buffers are zeroized on both success and error paths, include/schnorr448.h lines 630-631 state that schnorr448_musig2_deterministic_sign wipes all staged and internal secret temporaries on both success and error paths, and python/src/schnorr448/keys.py (lines 36-142) classifies Tweak as a secret type with weakref.finalize and explicit zeroize(). However, in python/src/schnorr448/musig2.py deterministic_sign() (lines 847-917), lines 880-884 allocate a bare ctypes array tw_arr of plain decaf448_tweak_t structs (no finalizer or __del__ destructor in _ffi.py lines 102-105) and copy secret Tweak scalars into tw_arr[i] before validating subsequent tweaks[i] elements (lines 882-883), digest (line 886), and aux_rand (line 891), and before entering the try: ... finally: zeroize(tw_arr) block (lines 896-913). Any TypeError on tweaks[i] (i >= 1) or TypeError/InvalidLengthError on digest or aux_rand skips the finally block completely, leaving plaintext 56-byte secret tweak scalars unwiped in tw_arr on the Python heap and reachable in exception traceback locals — contrasting with python/src/schnorr448/musig2.py nonce_gen (lines 716-774) and sibling JS, Kotlin, and Swift bindings, which validate inputs before staging secrets."
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml (defense-in-depth contract deviation with no direct signature-forgery path) and accepted BP-WG/schnorr448 wiping precedents (FND-077980, FND-080306, FND-154948): violates README.md line 856, include/schnorr448.h lines 630-631, and deterministic_sign's own finally: zeroize(tw_arr) invariant on ordinary input-validation failures by leaving secret tweak copies unzeroized on the Python heap."
assumptions:
  - "Inspected BP-WG/schnorr448 strictly read-only at commit 96710ea251eceb396934b4457f611421f7b0b9f8; no third-party code was compiled or executed."
  - "PIN-EXT-ext-schnorr448 lists core header, Zig, test, and README paths; wrapper files under python/, js/, kotlin/, and swift/ are cited by commit-pinned blob URLs and SHA-1 digests in the body."
  - "A Python caller passes one or more valid Tweak objects to musig2.deterministic_sign together with an invalid element in tweaks[1:], an invalid digest, or an invalid aux_rand."
evidence: "Static read-only inspection of BP-WG/schnorr448 at 96710ea251ec across README.md (lines 402-414, 850-868), include/schnorr448.h (lines 614-657), python/src/schnorr448/musig2.py (blob 6ae0db3b, lines 716-774 and 847-917), python/src/schnorr448/keys.py (blob 0d674cb2, lines 36-142), python/src/schnorr448/_ffi.py (blob e7905477, lines 102-105), python/src/schnorr448/util.py (blob a307c87b, lines 16-66), and sibling bindings js/src/musig2.js (blob 3f8481bd, lines 947-1045), kotlin/src/main/kotlin/org/lnpbp/schnorr448/MuSig2.kt (blob 43518d76, lines 767-852), and swift/Sources/Schnorr448/MuSig2.swift (blob 802b5a20, lines 628-698), paired with a stdlib-only synthetic Python ctypes control-flow model confirming zero zeroize calls and all 56 secret tweak bytes retained in tw_arr on TypeError (tweaks[1]) and InvalidLengthError (digest, aux_rand)."
evidence_receipts:
  - claim: "README.md lines 402-414 document the Python ctypes wrapper delegating secret wiping to decaf448_zeroize, while python/src/schnorr448/musig2.py lines 880-895 stage tw_arr before validation and try:."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "PIN-EXT-ext-schnorr448 pins README.md; python/src/schnorr448/musig2.py (blob 6ae0db3b) was inspected read-only at the same commit 96710ea251ec."
  - claim: "README.md line 856 states that tweaks and C ABI staging buffers are zeroized on both success and error paths, which deterministic_sign breaks on pre-try validation errors."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static read-only inspection at commit 96710ea251ec; no third-party code compiled or executed."
  - claim: "include/schnorr448.h lines 614-657 promise wiping of all staged and internal secret temporaries for schnorr448_musig2_deterministic_sign on success and error paths; synthetic ctypes model confirms pre-try errors skip finally."
    pin_index: 2
    method: "runner"
    result: "supports"
    limitations: "Synthetic stdlib-only Python ctypes model reproduces the exact pre-try control flow without executing third-party code."
finder_confidence: 0.96
prior_art: "Checked live MCP duplicate_check (duplicate: false; highest advisory related records FND-082101, FND-077980, FND-090246, GRV-049612), MCP list_findings across IMP-ext-schnorr448 (53 records) and COD-ext-schnorr448-c-api (70 records), MCP search, local repository records, and open GitHub pull requests (100 scanned). Distinct from GRV-049612 (Zig core c_api.zig and musig2.zig only), FND-077980 / FND-082101 / FND-080306 (Zig core validateKeyAggContext tweak_acc), FND-080953 (Zig stack residue), FND-154948 (JavaScript util.js zeroize), and FND-162377 (Swift copy-on-write zeroize)."
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "402-414"
    symbol: "Swift, Kotlin, Python & JavaScript Wrappers table"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L402-L414"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "850-868"
    symbol: "Secret Memory Wiping guarantee for tweaks and C ABI staging buffers"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L850-L868"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "include/schnorr448.h"
    blob: "56882da8c8b8f608b5ac078170f5919a707eefa6"
    lines: "614-657"
    symbol: "schnorr448_musig2_deterministic_sign C ABI contract and declaration"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L614-L657"
links:
  - type: "about"
    target: "IMP-ext-schnorr448"
  - type: "about"
    target: "COD-ext-schnorr448-c-api"
  - type: "cites"
    target: "GRV-049612"
    note: "Audited Zig core schnorr448_musig2_deterministic_sign wiping; did not cover the Python ctypes wrapper."
  - type: "cites"
    target: "FND-077980"
    note: "Prior accepted low-severity finding for an unwiped tweak scalar in Zig core validateKeyAggContext."
  - type: "cites"
    target: "FND-154948"
    note: "Prior accepted low-severity finding for JavaScript util.js zeroize behavior; distinct from Python musig2.py."
  - type: "cites"
    target: "FND-162377"
    note: "Prior finding for Swift copy-on-write zeroize behavior; distinct from Python musig2.py."
follow_ups: []
---

## What the text says

In `BP-WG/schnorr448`, `README.md` (lines 402-414 and 856) describes the Python wrapper as delegating secret wiping to `decaf448_zeroize` and states that tweaks and C ABI staging buffers are zeroized on both success and error paths. `include/schnorr448.h` (lines 630-631) states the same wiping contract for `schnorr448_musig2_deterministic_sign`. In `python/src/schnorr448/musig2.py` (`deterministic_sign`, lines 847-917), lines 880-884 allocate `tw_arr` and copy each `Tweak` scalar into it, lines 886-892 validate `digest` and `aux_rand`, and lines 896-913 wrap the C call in `try:` and `finally:` with `zeroize(tw_arr)`.

## The issue

This finding is about the Python binding of `BP-WG/schnorr448`, not SHRINCS itself. Because `deterministic_sign` allocates the bare `ctypes` array `tw_arr` (with no finalizer) and copies secret `Tweak` scalars into it before validating later `tweaks[i]` entries, `digest`, and `aux_rand` — and before entering `try:` at line 896 — any validation failure raises before `finally:` runs. Plaintext copies of the secret tweak scalars stay unwiped in `tw_arr` on the Python heap and remain reachable through exception traceback locals even after the caller wipes its own `Tweak` objects.

## Does it matter

Low severity. This does not forge signatures by itself, but it breaks the documented error-path wiping guarantee on ordinary caller validation errors, unlike the JavaScript, Kotlin, and Swift bindings and Python's own `nonce_gen`.

## What would fix it

Validate every element of `tweaks`, `digest`, and `aux_rand` before allocating `tw_arr`, and allocate and populate `tw_arr` inside the `try:` block so `finally:` always wipes it.

## Words I introduce

None.

---

## Detailed technical analysis

### 1. Contract and secret classification (`BP-WG/schnorr448` at `96710ea251eceb396934b4457f611421f7b0b9f8`)

- **Documented wiping contract:**
  - [`README.md#L402-L414`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L402-L414) (blob `f2dbc42172cb42bdf9b40dd12523da6d4e4929a1`): lists the Python `ctypes` wrapper alongside Swift, Kotlin, and JavaScript, noting that all four delegate secret wiping (`decaf448_zeroize`) to the Zig C ABI and use `weakref.finalize` plus context-manager zeroization in Python.
  - [`README.md#L850-L868`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L850-L868) (line 856): states that internal secret material — explicitly including tweaks and C ABI staging buffers — is zeroized on both success and error paths.
  - [`include/schnorr448.h#L614-L657`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L614-L657) (blob `56882da8c8b8f608b5ac078170f5919a707eefa6`, lines 630-631): states that `schnorr448_musig2_deterministic_sign` wipes all staged and internal secret temporaries on both success and error paths.
- **`Tweak` is treated as a secret type in the Python binding:**
  - [`python/src/schnorr448/keys.py#L36-L142`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/keys.py#L36-L142) (blob `0d674cb2e4ed26b73bd7a8641867899f4dea6325`): `Tweak` registers `weakref.finalize(self, zeroize, self._raw)` in `__init__` (line 53), provides explicit `.zeroize()` (lines 113-115) and `__enter__`/`__exit__` context-manager wiping (lines 127-131), uses constant-time comparison in `__eq__` (lines 133-136), and redacts `__repr__`/`__str__` (lines 138-142).
  - [`python/src/schnorr448/_ffi.py#L102-L105`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/_ffi.py#L102-L105) (blob `e7905477d083b657dbefc9f6010de9a4469e051f`): `decaf448_tweak_t` is a plain `ctypes.Structure` declaring only `_fields_` (a 56-byte `c_uint8` array), with no `__del__` destructor or finalizer.

### 2. Exact defect in `python/src/schnorr448/musig2.py`

In [`python/src/schnorr448/musig2.py#L847-L917`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/musig2.py#L847-L917) (blob `6ae0db3be43ad00a170061f69ea1681b8802dc84`), `deterministic_sign` executes the following sequence before entering `try:`:

1. **Lines 871-884 (pre-`try` staging of `tw_arr`):** When `tweaks` is a non-empty sequence, line 880 allocates a bare `ctypes` array of `ffi.decaf448_tweak_t` structs with no `weakref.finalize` handler and no `__del__` method. Lines 881-884 iterate over `tweaks`, type-checking each element and immediately copying `tw._raw` into `tw_arr[i]`.
   - **Leak path 1 (`tweaks[i]` for `i >= 1`):** If `tweaks[0]` (or `tweaks[0..i-1]`) is a valid `Tweak` and a later element fails `isinstance(tw, Tweak)` at lines 882-883 (or iteration raises), `TypeError` is raised after `tw_arr[0..i-1]` already hold plaintext secret tweak copies.
2. **Lines 886-887 (`digest` validation after `tw_arr` copy):** `require_bytes_like(digest, DIGEST_LEN)` ([`python/src/schnorr448/util.py#L57-L66`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/util.py#L57-L66), blob `a307c87b09ae77fddb2092262cf955e1e1576164`) raises `TypeError` (non-bytes-like) or `InvalidLengthError` (length != 32) after all `tw_count` tweaks have been copied into `tw_arr`.
3. **Lines 889-892 (`aux_rand` validation after `tw_arr` copy):** When `aux_rand is not None`, `require_bytes_like(aux_rand, AUX_RAND_LEN)` raises `TypeError` or `InvalidLengthError` (length != 32) while `tw_arr` holds all staged tweaks.
4. **Lines 896-913 (`try:` / `finally:` starts too late):** The `try:` block begins at line 896 and its `finally:` block wipes `tw_arr` and `raw_aux` via `zeroize(...)` at lines 909-913. That `finally:` clause confirms wiping `tw_arr` on both success and error paths is an intended invariant of `deterministic_sign` itself; placing staging before validation and before line 896 bypasses it on all three failure paths above.

Because `tw_arr` is a bare `ctypes.Array` of plain `decaf448_tweak_t` structs without any finalizer or destructor, neither exception unwinding nor garbage collection wipes its backing buffer. While the exception or its traceback remains referenced (for example in an error handler, logger, or `sys.last_traceback`), `tb_frame.f_locals["tw_arr"]` keeps the plaintext 56-byte tweak copies live in memory even after the caller explicitly wipes its own `Tweak` instances; once freed, CPython returns the heap block unzeroized.

### 3. Intra-module and cross-binding contrast

Every peer implementation in the same repository validates inputs before staging secret buffers:

- **Same Python module (`nonce_gen`):** [`python/src/schnorr448/musig2.py#L716-L774`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/python/src/schnorr448/musig2.py#L716-L774) validates `pk`, `session_rand`, `opts.seckey`, `opts.agg_pubkey`, `opts.digest`, and `opts.extra_in` (and stages non-secret `raw_digest`/`extra_buf`, lines 722-749) before copying secret `raw_rand` at line 751 immediately ahead of `try: ... finally: zeroize(raw_rand)` (lines 754-769).
- **JavaScript:** [`js/src/musig2.js#L947-L1045`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/js/src/musig2.js#L947-L1045) (blob `3f8481bd8d5e4a0c24711f4410207971b51f225f`) validates the entire `tweaks` array (lines 967-980), `digest` (line 982), and `auxRand` (lines 983-985) before entering `ffi.withScratch` and staging `tweaksPtr` (lines 989-1009).
- **Kotlin:** [`kotlin/src/main/kotlin/org/lnpbp/schnorr448/MuSig2.kt#L767-L852`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/kotlin/src/main/kotlin/org/lnpbp/schnorr448/MuSig2.kt#L767-L852) (blob `43518d76a5e9263f30dbc9a4fec81932013391c6`) enforces static `List<Tweak>` typing and validates `pubkeys.isEmpty()`, `digest`, and `auxRand` (lines 775-781) before entering `Arena.ofConfined().use` and staging `tweaksSeg` (lines 783-816), with `finally` wiping `skSeg`, `tweaksSeg`, and `auxSeg` (lines 842-850).
- **Swift:** [`swift/Sources/Schnorr448/MuSig2.swift#L628-L698`](https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/swift/Sources/Schnorr448/MuSig2.swift#L628-L698) (blob `802b5a20c59ea6b6ad1d1f3413692225375cd1d0`) enforces static `[Tweak]` typing and validates `pubkeys` (lines 636-638), `digest` (line 639), and `auxRand` (lines 646-657, with immediate `defer` wipe) before allocating and copying `tweaksPtr` (lines 659-668) followed immediately by `defer` wipe and deallocation (lines 669-675).

### 4. Prior-art distinction

- `GRV-049612` audited only the Zig core (`src/c_api.zig` and `src/musig2.zig`) for `schnorr448_musig2_deterministic_sign` and did not examine the Python wrapper.
- `FND-077980` (and duplicate `FND-082101`) and `FND-080306` cover unwiped `tweak_acc` / scalar temporaries on error inside Zig core `validateKeyAggContext`.
- `FND-080953` covers Zig stack residue in compiled `deterministicSign` and BIP-32 xpub conversion, not Python `ctypes` staging.
- `FND-154948` covers JavaScript `js/src/util.js` `zeroize` duplicating bytes into Wasm scratch memory.
- `FND-162377` covers Swift public `zeroize` copy-on-write aliasing on shared `[UInt8]`/`Data` storage.

---

## Reproduction script

Self-contained stdlib-only `python3 -I` synthetic model (does not import or execute any third-party `schnorr448` code) reproducing the exact pre-`try` `ctypes` staging control flow of `musig2.py` lines 871-913:

```python
#!/usr/bin/env python3
"""Stdlib-only synthetic model of ctypes pre-try tweak staging control flow."""
from __future__ import annotations

import ctypes
import weakref

TWEAK_LEN = 56
DIGEST_LEN = 32
AUX_RAND_LEN = 32


class InvalidLengthError(ValueError):
    pass


class SyntheticTweakStruct(ctypes.Structure):
    _fields_ = [("bytes", ctypes.c_uint8 * TWEAK_LEN)]


class SyntheticAuxStruct(ctypes.Structure):
    _fields_ = [("bytes", ctypes.c_uint8 * AUX_RAND_LEN)]


class ZeroizeTracker:
    def __init__(self) -> None:
        self.calls: list[tuple[int, int]] = []

    def zeroize(self, buf: ctypes.Structure | ctypes.Array) -> None:
        size = ctypes.sizeof(buf)
        addr = ctypes.addressof(buf)
        ctypes.memset(addr, 0, size)
        self.calls.append((addr, size))


class SyntheticTweak:
    __slots__ = ("_raw", "_finalizer", "__weakref__")

    def __init__(self, fill_byte: int, tracker: ZeroizeTracker) -> None:
        raw = SyntheticTweakStruct()
        ctypes.memset(ctypes.byref(raw), fill_byte, TWEAK_LEN)
        self._raw = raw
        self._finalizer = weakref.finalize(self, tracker.zeroize, self._raw)

    def zeroize(self) -> None:
        ctypes.memset(ctypes.byref(self._raw), 0, TWEAK_LEN)


def check_fixed_bytes(buf: object, nbytes: int) -> memoryview:
    if not isinstance(buf, (bytes, bytearray, memoryview)):
        raise TypeError("non-bytes input")
    view = memoryview(buf).cast("B")
    if view.nbytes != nbytes:
        raise InvalidLengthError(f"bad length: {view.nbytes} != {nbytes}")
    return view


def modeled_deterministic_sign(
    tweaks: list[object] | None,
    digest: object,
    aux_rand: object | None,
    tracker: ZeroizeTracker,
    *,
    simulate_c_error: bool = False,
) -> dict[str, object]:
    tw_arr = None
    tw_count = 0
    if tweaks is not None:
        tw_count = len(tweaks)
        if tw_count > 0:
            tw_arr = (SyntheticTweakStruct * tw_count)()
            for i, tw in enumerate(tweaks):
                if not isinstance(tw, SyntheticTweak):
                    raise TypeError(f"invalid tweak element at {i}")
                tw_arr[i] = SyntheticTweakStruct.from_buffer_copy(tw._raw)

    _mv_digest = check_fixed_bytes(digest, DIGEST_LEN)

    raw_aux = None
    if aux_rand is not None:
        mv_aux = check_fixed_bytes(aux_rand, AUX_RAND_LEN)
        raw_aux = SyntheticAuxStruct.from_buffer_copy(mv_aux)

    try:
        if simulate_c_error:
            raise RuntimeError("simulated C ABI error")
        return {
            "tw_arr_ref": tw_arr,
            "tw_bytes_in_try": bytes(tw_arr[0].bytes)[:8].hex() if tw_arr is not None else None,
        }
    finally:
        if tw_arr is not None:
            tracker.zeroize(tw_arr)
        if raw_aux is not None:
            tracker.zeroize(raw_aux)


def run_error_case(label: str, tweaks_fn, digest: object, aux_rand: object | None) -> None:
    tracker = ZeroizeTracker()
    secret_tweak = SyntheticTweak(0x42, tracker)
    tweaks = tweaks_fn(secret_tweak)
    leaked_tw_arr = None
    exc_name = ""
    try:
        modeled_deterministic_sign(tweaks, digest, aux_rand, tracker)
    except Exception as exc:
        exc_name = type(exc).__name__
        tb = exc.__traceback__
        while tb is not None:
            if tb.tb_frame.f_code.co_name == "modeled_deterministic_sign":
                leaked_tw_arr = tb.tb_frame.f_locals.get("tw_arr")
                break
            tb = tb.tb_next
    secret_tweak.zeroize()
    caller_head = bytes(secret_tweak._raw.bytes)[:8].hex()
    staged_head = bytes(leaked_tw_arr[0].bytes)[:8].hex() if leaked_tw_arr is not None else "none"
    staged_all_42 = (
        bytes(leaked_tw_arr[0].bytes) == bytes([0x42] * TWEAK_LEN)
        if leaked_tw_arr is not None
        else False
    )
    print(
        f"{label}: exc={exc_name} zeroize_calls={len(tracker.calls)} "
        f"caller_tweak_head={caller_head} staged_tw_arr_head={staged_head} "
        f"full_56B_secret_retained={staged_all_42}"
    )


def run_control_case(label: str, simulate_c_error: bool) -> None:
    tracker = ZeroizeTracker()
    secret_tweak = SyntheticTweak(0x42, tracker)
    tw_arr_ref = None
    exc_name = "none"
    try:
        res = modeled_deterministic_sign(
            [secret_tweak],
            b"\x11" * DIGEST_LEN,
            b"\x22" * AUX_RAND_LEN,
            tracker,
            simulate_c_error=simulate_c_error,
        )
        tw_arr_ref = res["tw_arr_ref"]
    except Exception as exc:
        exc_name = type(exc).__name__
        tb = exc.__traceback__
        while tb.tb_next is not None:
            tb = tb.tb_next
        tw_arr_ref = tb.tb_frame.f_locals.get("tw_arr")
    staged_head = bytes(tw_arr_ref[0].bytes)[:8].hex()
    staged_all_zero = bytes(tw_arr_ref[0].bytes) == bytes(TWEAK_LEN)
    print(
        f"{label}: exc={exc_name} zeroize_calls={len(tracker.calls)} "
        f"staged_tw_arr_head={staged_head} full_56B_zeroed={staged_all_zero}"
    )


if __name__ == "__main__":
    run_error_case("fail_tweaks_1", lambda tw: [tw, b"not-a-tweak"], b"\x11" * DIGEST_LEN, None)
    run_error_case("fail_digest", lambda tw: [tw], b"\x11" * 31, None)
    run_error_case("fail_aux_rand", lambda tw: [tw], b"\x11" * DIGEST_LEN, b"\x22" * 16)
    run_control_case("control_ok", simulate_c_error=False)
    run_control_case("control_c_error", simulate_c_error=True)
```

Observed output (`python3 -I`):

```text
fail_tweaks_1: exc=TypeError zeroize_calls=0 caller_tweak_head=0000000000000000 staged_tw_arr_head=4242424242424242 full_56B_secret_retained=True
fail_digest: exc=InvalidLengthError zeroize_calls=0 caller_tweak_head=0000000000000000 staged_tw_arr_head=4242424242424242 full_56B_secret_retained=True
fail_aux_rand: exc=InvalidLengthError zeroize_calls=0 caller_tweak_head=0000000000000000 staged_tw_arr_head=4242424242424242 full_56B_secret_retained=True
control_ok: exc=none zeroize_calls=2 staged_tw_arr_head=0000000000000000 full_56B_zeroed=True
control_c_error: exc=RuntimeError zeroize_calls=2 staged_tw_arr_head=0000000000000000 full_56B_zeroed=True
```

---

## Subagent Verification

- `gemini` (`clean-room re-derivation and draft`): Re-fetched all cited files read-only at `BP-WG/schnorr448` commit `96710ea251eceb396934b4457f611421f7b0b9f8`, computed SHA-1 blob digests, verified line ranges across `README.md`, `include/schnorr448.h` (correcting the `schnorr448_musig2_deterministic_sign` citation to lines 614-657), `python/src/schnorr448/musig2.py`, `keys.py`, `util.py`, and the JS/Kotlin/Swift sibling bindings, and ran the stdlib-only synthetic `ctypes` control-flow model.
- `gemini` (`independent verification and consistency audit`): Independently re-read all cited files at commit `96710ea251eceb396934b4457f611421f7b0b9f8` (including `_ffi.py` lines 102-105 to confirm `decaf448_tweak_t` has no `__del__` destructor), corrected sibling binding line ranges (`musig2.js` 947-1045, `MuSig2.kt` 767-852, `MuSig2.swift` 628-698) and `keys.py` (36-142), replaced upstream-matching helper/error strings in the synthetic reproduction script for strict F6 hygiene, re-ran the script under `python3 -I`, verified MCP `duplicate_check` / `list_findings` / open PRs, and confirmed `validate_draft` (0 errors, 0 issues) and `check_pr_ready.py` (rc=0).
