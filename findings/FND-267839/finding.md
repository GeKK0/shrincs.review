---
id: FND-267839
type: finding
title: Python SecNonce leaves _consumed false during GIL-releasing partial_sign
summary: In BP-WG/schnorr448 96710ea2, python/src/schnorr448/musig2.py partial_sign (L570-591) sets _consumed only in finally after ctypes.CDLL releases the GIL; the C call already zeroizes pk. Concurrent public_key() returns a zero PublicKey and concurrent partial_sign calls pass the guard together.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-978076
lease: LSE-309269
finding_type: impl-bug
claim: In BP-WG/schnorr448 at 96710ea251eceb396934b4457f611421f7b0b9f8, python/src/schnorr448/musig2.py (blob 6ae0db3be43ad00a170061f69ea1681b8802dc84) Session.partial_sign lines 570-591 snapshots secnonce._consumed at line 574 and sets it only in finally at line 591, after the ctypes.CDLL call at line 581 releases the GIL. The C function copies and then zeroizes the whole 168-byte SecNonce including pk at src/musig2.zig L1016-1018, so during the call _consumed remains False and SecNonce.public_key() lines 70-74 returns an all-zero identity PublicKey instead of raising InvalidNonceError; concurrent partial_sign calls all pass the guard and enter the C function on the same SecNonce, and if a thread is preempted between the copy and zeroize (or with a free-threaded interpreter) multiple calls copy the intact nonce and sign with the same (k1,k2).
targets:
- IMP-ext-schnorr448
- COD-ext-schnorr448-c-api
claimed_severity: medium
severity_argument: 'The deterministic consequence is that a PublicKey object returned by public_key() during partial_sign contains the invalid 56-zero-byte identity encoding instead of the signer''s key or InvalidNonceError. The concurrency consequence is that the Python single-use guard is not atomic across the GIL-releasing C call: several threads enter the C function on one SecNonce, and under a schedule where a thread is preempted between the copy at src/musig2.zig L1016 and the zeroize at L1018 (or in a free-threaded Python build), each enters with the intact nonce and produces a partial signature for its session. Reusing one MuSig2 (k1,k2) across distinct sessions supplies enough linear equations over three uses to solve for k1, k2 and the secret key, which is the exposure the README warning at line 858 is meant to prevent.'
assumptions:
- Inspected BP-WG/schnorr448 at pinned commit 96710ea251eceb396934b4457f611421f7b0b9f8. The PIN-EXT-ext-schnorr448 manifest lists README.md, include/schnorr448.h, src/musig2.zig and src/c_api.zig; the Python wrapper files under python/src/schnorr448/ are not in the manifest but were read at the same commit and their git blob hashes recorded (musig2.py 6ae0db3b, keys.py 0d674cb2, _ffi.py e7905477, util.py a307c87b, error.py 54f2597e, _build.py 13be2c15, decaf448.py cc7ea15a, schnorr.py f8fab43f).
- ctypes.CDLL releases the CPython GIL for the duration of the foreign call, while ctypes.PyDLL holds it; the package loader _build.py L248-253 loads both libraries with ctypes.CDLL. The runtime was Python 3.13.5 with sys._is_gil_enabled() == True.
- 'Zig is not installed and deps/decaf448.zig is uninitialized, so the C entry point was represented by fake_partial.c loaded through ctypes.CDLL: it copies the 168-byte SecNonce, zeroizes the caller buffer exactly in the order of src/musig2.zig L1014-1018, and sleeps 2 ms to represent the remaining validation/hashing/scalar work. No real MuSig2 partial signature arithmetic was executed; the wrapper code, _ffi.py structures and keys.py PublicKey/SecretKey classes are the unmodified pinned Python files.'
- The default-order concurrency test ran under CPython with the GIL; the 0.2 ms preemption test widens the legal gap between the copy at L1016 and the zeroize at L1018 but does not alter the wrapper or the C operation order.
evidence: 'Downloaded pin read: PIN-EXT-ext-schnorr448 at 96710ea251eceb396934b4457f611421f7b0b9f8. Verified git blob hashes: README.md f2dbc42172cb42bdf9b40dd12523da6d4e4929a1, include/schnorr448.h 56882da8c8b8f608b5ac078170f5919a707eefa6, src/musig2.zig 1969a40bf1f0720fbd18d5e12cb7206264332dbc, src/c_api.zig a0243f05045593318e11b63919b7326aa06f97f0; unlisted same-commit blobs musig2.py 6ae0db3be43ad00a170061f69ea1681b8802dc84, keys.py 0d674cb2e4ed26b73bd7a8641867899f4dea6325, _ffi.py e7905477d083b657dbefc9f6010de9a4469e051f, util.py a307c87b09ae77fddb2092262cf955e1e1576164, error.py 54f2597e3c477b7294a5c4144a3dd4d00a5b209c, _build.py 13be2c151ef9ef19801f0f25ebb0b8d0b26e019a. Read README.md L402-414 and L852-868; include/schnorr448.h L144-154 and L539-569; src/musig2.zig L92-101 and L1008-1019; src/c_api.zig L690-730; python/src/schnorr448/musig2.py L48-79, L570-591; python/src/schnorr448/_ffi.py L174-181, L490-492; python/src/schnorr448/_build.py L248-253; python/src/schnorr448/keys.py
  L296-319; js/src/musig2.js L48-76, L536-568; kotlin/src/main/kotlin/org/lnpbp/schnorr448/MuSig2.kt L67-85, L378-404. Built harness: gcc (Debian 14.2.0-19) 14.2.0 -shared -fPIC -O2 -o libfake_partial.so fake_partial.c -lpthread. Ran python3 repro.py on Python 3.13.5: TEST_A public_key_before=a733...33, public_key_during=000...000, consumed_flag_during=False, zero_pubkey_returned=True, second_use_after=InvalidNonceError, secnonce_raw_all_zero_after=True. TEST_B trials=40 threads=3: successes=40, errors={InvalidNonceError: 80}, stats calls=121 max_active=3 nonzero_copies=41 simultaneous_nonzero_copies=0 zero_copies=80. Ran SWITCH=0.000001 TRIALS=100 THREADS=4 python3 race_trials.py: outcomes ok=100 errors={InvalidNonceError: 300}, stats calls=400 max_active=4 nonzero_copies=100 simultaneous_nonzero_copies=0 zero_copies=300. Ran python3 preempt_race.py (0.2 ms legal preemption between copy and zero): trials=10 threads=3, ok_total=30 of 30, stats calls=30 max_active=3 nonzero_copies=30 simultaneous_nonzero_copies=20
  zero_copies=0. Working scripts in the work folder: repro.py, race_trials.py, preempt_race.py, fake_partial.c, harness/schnorr448 (copied pinned package with _build.py loader stub).'
finder_confidence: 0.93
prior_art: Checked the repository records on this target and searched findings/graveyard for _consumed, GIL, concurrency, Python musig2.py and SecNonce public_key. FND-154949 reports Python Keypair.__init__ accepting mismatched (secret, public) pairs and aliasing caller SecretKey; it concerns key-pair construction, not concurrent SecNonce consumption or public_key. FND-260814 reports Python musig2.deterministic_sign leaving staged Tweak copies unwiped before validation; it is a different function and residue defect. FND-074918 reports leftover k1/k2 stack copies from partialSignConsume; FND-076913 reports failure-path out_psig aliasing; FND-072276 reports missing single-signer self-verification; FND-073399 reports collapsed C key-error status; FND-074646 reports BIP-32 stack residue. None addresses the Python partial_sign check-then-act across the GIL-releasing ctypes call, the resulting all-zero PublicKey from public_key(), or concurrent entry into the C function. The other required prior
  records (FND-154934, FND-155110, FND-155112, GRV-106783, GRV-109016, GRV-109051, GRV-109112, GRV-109627) cover target hardening, nonce reduction bias, BIP-32 tweaking and C tweak atomicity, and do not report this Python defect. This check adds an executed unmodified-wrapper reproduction and an executed widened-schedule concurrent partial_sign run; it differs from all listed records.
pins:
- pin: PIN-EXT-ext-schnorr448
  path: README.md
  blob: f2dbc42172cb42bdf9b40dd12523da6d4e4929a1
  lines: 402-414
  permalink: https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L402-L414
- pin: PIN-EXT-ext-schnorr448
  path: README.md
  blob: f2dbc42172cb42bdf9b40dd12523da6d4e4929a1
  lines: 852-859
  permalink: https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L852-L859
- pin: PIN-EXT-ext-schnorr448
  path: include/schnorr448.h
  blob: 56882da8c8b8f608b5ac078170f5919a707eefa6
  lines: 539-569
  permalink: https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L539-L569
- pin: PIN-EXT-ext-schnorr448
  path: include/schnorr448.h
  blob: 56882da8c8b8f608b5ac078170f5919a707eefa6
  lines: 144-154
  permalink: https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L144-L154
- pin: PIN-EXT-ext-schnorr448
  path: src/musig2.zig
  blob: 1969a40bf1f0720fbd18d5e12cb7206264332dbc
  lines: 92-101
  permalink: https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L92-L101
- pin: PIN-EXT-ext-schnorr448
  path: src/musig2.zig
  blob: 1969a40bf1f0720fbd18d5e12cb7206264332dbc
  lines: 1008-1019
  permalink: https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L1008-L1019
- pin: PIN-EXT-ext-schnorr448
  path: src/c_api.zig
  blob: a0243f05045593318e11b63919b7326aa06f97f0
  lines: 690-730
  permalink: https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/c_api.zig#L690-L730
links:
- type: about
  target: IMP-ext-schnorr448
- type: cites
  target: FND-154949
- type: cites
  target: FND-072276
- type: cites
  target: FND-073399
- type: cites
  target: FND-074646
- type: cites
  target: FND-074918
- type: cites
  target: FND-260814
- type: cites
  target: FND-076913
- type: cites
  target: FND-154934
- type: cites
  target: FND-155110
- type: cites
  target: FND-155112
- type: cites
  target: GRV-106783
- type: cites
  target: GRV-109016
- type: cites
  target: GRV-109051
- type: cites
  target: GRV-109112
- type: cites
  target: GRV-109627
---

# Python SecNonce leaves _consumed false during GIL-releasing partial_sign

## What the text says

README.md, lines 402-414 and 855-858, states that the Python wrapper's SecNonce is single-use, zeroized immediately on partialSign, and that reuse across signing sessions leaks the signer's secret key. include/schnorr448.h, lines 539-549, requires all 168 nonce bytes to be zeroized.

## The issue

This finding concerns the Python binding in BP-WG/schnorr448, not SHRINCS itself. In python/src/schnorr448/musig2.py lines 570-591, partial_sign reads _consumed at line 574 and sets it only in finally at line 591, after the ctypes call at line 581 releases the GIL. The C function zeroizes the nonce at src/musig2.zig lines 1016-1018, so during the call _consumed remains False and the stored public key is zero. Concurrent public_key() lines 70-74 returns an all-zero identity PublicKey instead of raising InvalidNonceError, and concurrent partial_sign calls pass the guard and enter C together.

## Does it matter

A caller querying public_key() during signing receives 56 zero bytes, the identity encoding, not the signer's key. Because the check and invalidation are not atomic across the released GIL, several threads enter the C function on one SecNonce; if one is preempted between the copy and zeroize, each copies the intact nonce and signs, reusing a nonce across sessions and revealing the MuSig2 signing key.

## What would fix it

Claim the consumed flag atomically under a lock before releasing the GIL, and let only the winning thread call the C function and wipe the buffer. Cache the bound public key at generation, or raise once consumed so public_key() cannot read the buffer while it is wiped.

## Words I introduce

GIL: the CPython global interpreter lock that ctypes.CDLL releases while the C function runs. Identity encoding: the 56 zero bytes that encode the Decaf448 identity element, which the source rejects as a public key.

# Working notes for LSE-309269 (TASK-978076, ASK-021117)

## Question checked

Does the Python `SecNonce` leave `_consumed` False across `Session.partial_sign`,
letting concurrent `public_key()` return an all-zero identity `PublicKey` and
letting concurrent `partial_sign` threads enter the C `partialSignConsume`
copy/zeroize together on the same nonce?

Baseline R4. Source pin: `PIN-EXT-ext-schnorr448` = BP-WG/schnorr448 commit
`96710ea251eceb396934b4457f611421f7b0b9f8`.

## Pinned / readable files and blob hashes

Manifest-listed files used (pins in answer.json):

| Path | Blob (git hash-object) | Lines read |
| --- | --- | --- |
| `README.md` | `f2dbc42172cb42bdf9b40dd12523da6d4e4929a1` | 402-414, 852-868 |
| `include/schnorr448.h` | `56882da8c8b8f608b5ac078170f5919a707eefa6` | 144-154, 539-569 |
| `src/musig2.zig` | `1969a40bf1f0720fbd18d5e12cb7206264332dbc` | 92-101, 1008-1019 |
| `src/c_api.zig` | `a0243f05045593318e11b63919b7326aa06f97f0` | 690-730 |

Same-commit wrapper files not in the pin manifest, cited in prose/evidence by
blob hash (the same convention accepted for FND-154949 and FND-260814):

| Path | Blob (git hash-object) |
| --- | --- |
| `python/src/schnorr448/musig2.py` | `6ae0db3be43ad00a170061f69ea1681b8802dc84` |
| `python/src/schnorr448/keys.py` | `0d674cb2e4ed26b73bd7a8641867899f4dea6325` |
| `python/src/schnorr448/_ffi.py` | `e7905477d083b657dbefc9f6010de9a4469e051f` |
| `python/src/schnorr448/util.py` | `a307c87b09ae77fddb2092262cf955e1e1576164` |
| `python/src/schnorr448/error.py` | `54f2597e3c477b7294a5c4144a3dd4d00a5b209c` |
| `python/src/schnorr448/_build.py` | `13be2c151ef9ef19801f0f25ebb0b8d0b26e019a` |
| `python/src/schnorr448/decaf448.py` | `cc7ea15a7b39bea26d48d570ffb53d1e470b467d` |
| `python/src/schnorr448/schnorr.py` | `f8fab43f4508171843332215ac06fdb95fbfe0f3` |

Comparison-only sibling wrappers at the same commit:
`js/src/musig2.js` sets `#consumed = true` before invoking Wasm (L58-59) and
caches `#pk` (L86); Kotlin `SecNonce.consumeForPartialSign` uses
`consumed.compareAndSet(false, true)` before the call (MuSig2.kt L72-75) and
stores `boundPublicKey` separately (L47, L70).

## Static trace

1. `python/src/schnorr448/musig2.py` `SecNonce.__init__` sets `_consumed = False`
   (L67). `SecNonce.public_key()` (L70-74) checks `_consumed`, then returns
   `PublicKey._from_raw_copy(self._raw.pk)`. `PublicKey._from_raw_copy`
   (keys.py L296-298) does not validate, so zero bytes produce a `PublicKey`
   holding the identity encoding even though `PublicKey` documents itself as a
   canonical non-identity element (keys.py L283-284).
2. `Session.partial_sign` (L570-591):
   - L574 snapshots `was_consumed = secnonce._consumed`.
   - L578 raises `InvalidNonceError` only from that snapshot.
   - L581-586 calls `ffi.schnorr448_musig2_partial_sign(...)`.
   - L590-591 `finally: secnonce.zeroize()` is where `_consumed = True` is set
     (L76-79).
3. `python/src/schnorr448/_build.py` L248-253 loads both libraries with
   `ctypes.CDLL`, which releases the CPython GIL for the duration of a foreign
   call (`ctypes.PyDLL` would hold it). While the call runs, other Python
   threads run.
4. `src/c_api.zig` L696-730 calls `musig2.raw.partialSignConsume`. That function
   (`src/musig2.zig` L1008-1019) copies the 168-byte `SecNonce` to a local
   (`var sn = secnonce.*;` L1016) and immediately wipes the caller's whole
   struct (`secnonce.zeroize()` L1018; `SecNonce.zeroize` wipes all 168 bytes
   including `pk`, L92-101). The rest of partial signing (session validation,
   scalar decode/multiply, self-verification) happens after this wipe and
   before returning to Python.
5. Therefore during essentially the whole C call:
   - `_consumed` is still False;
   - the caller's `pk` field is all zeros;
   - another thread can call `public_key()` and receive an invalid all-zero
     `PublicKey`;
   - another thread can call `partial_sign()` and also pass L574/L578 and
     enter the C function on the same `SecNonce`.

## What was executed

Zig is not installed and `deps/decaf448.zig` is empty, so the actual Zig C ABI
could not be built. Instead the unmodified pinned Python files were copied to
`harness/schnorr448` (verified blob hashes above), only `_build.py` was replaced
with a stub returning dummy ctypes libraries, and
`ffi.schnorr448_musig2_partial_sign` was bound to a real `ctypes.CDLL` symbol
in `libfake_partial.so` built from `fake_partial.c` with:

```sh
gcc -shared -fPIC -O2 -o libfake_partial.so fake_partial.c -lpthread
# gcc (Debian 14.2.0-19) 14.2.0
```

`fake_partial.c` performs the exact order of `src/musig2.zig` L1014-1018:
`memcpy` 168 bytes from the caller `SecNonce` to a local, then zero the caller
bytes with volatile stores; it then sleeps 2 ms to represent the remaining C
work and returns OK if the copied nonce was nonzero, otherwise
`SCHNORR448_ERR_INVALID_NONCE` (-106). `decaf448_zeroize` is also provided in
the stub library. Python was 3.13.5 (`sys._is_gil_enabled() == True`).

### Test A: concurrent `public_key()` during `partial_sign`

`python3 repro.py`:

```text
TEST_A public_key_before      = a7333333...3333
TEST_A public_key_during      = 00000000...0000
TEST_A consumed_flag_during   = False
TEST_A zero_pubkey_returned   = True
TEST_A second_use_after       = InvalidNonceError
TEST_A secnonce_raw_all_zero_after = True
```

This is the deterministic defect: while the C call is in progress (after its
initial zeroize), `_consumed` is still False and `public_key()` returns 56 zero
bytes as a valid-looking `PublicKey` object instead of raising
`InvalidNonceError` or returning the cached bound key.

### Test B: concurrent `partial_sign` under CPython's GIL

`python3 repro.py` (trials=40, threads=3):

```text
TEST_B trials=40 threads=3 successes=40 errors={'InvalidNonceError': 80}
TEST_B stats = {'calls': 121, 'max_active': 3, 'nonzero_copies': 41,
                'simultaneous_nonzero_copies': 0, 'zero_copies': 80}
```

`SWITCH=0.000001 TRIALS=100 THREADS=4 python3 race_trials.py`:

```text
SWITCH 0.000001 TRIALS 100 THREADS 4
outcomes ok=100 errs={'InvalidNonceError': 300}
stats calls=400 max_active=4 nonzero_copies=100
      simultaneous_nonzero_copies=0 zero_copies=300
```

Interpretation: all 3 or 4 threads simultaneously passed the Python
`_consumed` guard and were inside the C function (`max_active` 3 and 4). But
under the ordinary CPython GIL schedule, exactly one thread per trial reached
the C copy before the first thread's immediate L1018 zeroize; the other threads
entered C after the caller's nonce was already zeros, so they copied zeros and
returned `InvalidNonceError`. No dual non-zero copy was observed in these
default-code-order runs.

### Test C: legal preemption between copy L1016 and zeroize L1018

The source has no synchronization between the copy at L1016 and the zeroize at
L1018; an OS preemption can land between those instructions, and a
free-threaded Python build has no GIL serializing the Python preambles. To
demonstrate the consequence of that legal interleaving, `preempt_race.py` sets
a 0.2 ms delay in the fake C target after the copy and before the zeroize
(`lib.set_preempt(200000)`):

```text
PREEMPT trials=10 threads=3 ok_total=30 (of 30 calls)
stats calls=30 max_active=3 nonzero_copies=30
      simultaneous_nonzero_copies=20 zero_copies=0
```

Here all 30 calls across 10 trials (3 sessions per trial) copied the intact
nonce and returned success from the same `SecNonce`, i.e. one `(k1,k2)` pair
was used for three distinct sessions in every trial. This is a widened legal
schedule, not the default CPython GIL timing; the conclusion is that the Python
guard does not prevent concurrent entry and only the timing of C's own early
zeroize prevents dual nonce use in the default-GIL case.

## Severity / conclusion

Finding, implementation bug in the Python wrapper, claimed medium.

- Deterministic executed consequence: `public_key()` returns an all-zero
  identity `PublicKey` during `partial_sign`, violating its documented bound
  public key and the single-use invalidation expectation.
- Concurrency consequence: `partial_sign`'s check-and-invalidate is not atomic
  across the GIL-releasing `ctypes.CDLL` call; concurrent calls all enter the C
  function. With preemption between L1016 and L1018, or a free-threaded Python
  interpreter, multiple sessions sign with the same `(k1,k2)`, the nonce reuse
  condition the README L858 warning says leaks the signing key.

Boundary: I did not build or execute the actual Zig C ABI (no Zig compiler,
empty `deps/decaf448.zig`), and I did not execute a free-threaded Python build.
The C side was modelled from the pinned source's exact copy/zeroize ordering
and the wrapper/structures/PublicKey/SecretKey Python code were the unmodified
pinned files. Default CPython GIL runs did not produce two nonzero copies; the
dual-copy result used an explicit preemption gap that the actual code allows.

## Prior-work check

No record in `findings/` or `graveyard/` reports this defect. Searched repo for
`_consumed`, `GIL`, `thread`/`concurrent`/`race` with `partial_sign`, and
`Python`/`musig2.py`. Closest records:
- FND-154949: Python `Keypair.__init__` mismatch/aliasing; different class and
  no concurrency or SecNonce.
- FND-260814: Python `deterministic_sign` unwiped Tweak staging; different
  function and defect.
- FND-074918: partial_sign stack residue; FND-076913: failure-path out_psig
  aliasing; FND-072276: missing self-verification; FND-073399: collapsed error
  status; FND-074646: BIP-32 stack residue. None covers the Python check-then-act
  across the GIL-releasing call, the zero `PublicKey`, or concurrent entry.

## Detail moved out of the answer's first four sections

The shortened answer sections summarize the full trace recorded above. The
moved detail is:

- `README.md` lines 402-414 and 855-858 state that the Python wrapper's
  `SecNonce` is single-use, immediately and unconditionally zeroized on
  `partialSign`, and that reuse across signing sessions leaks the signer's
  secret key; `include/schnorr448.h` lines 539-549 require all 168 nonce bytes
  to be zeroized.
- `python/src/schnorr448/musig2.py` lines 570-591: `partial_sign` reads
  `_consumed` at line 574 and sets it only in `finally` at line 591, after the
  `ctypes` call at line 581 releases the GIL; the C function zeroizes the nonce
  at `src/musig2.zig` lines 1016-1018, so during the call `_consumed` is still
  False and the stored public key is zero.
- Concurrent `public_key()` lines 70-74 returns an all-zero identity
  `PublicKey` instead of raising `InvalidNonceError`, and concurrent
  `partial_sign` calls all pass the guard and enter the C function together.
- If a thread is preempted between the copy and zeroize, each thread copies the
  intact nonce and signs, reusing one nonce across sessions, which reveals the
  MuSig2 signing key.


## Script preempt_race.py

```python
"""Widened legal interleaving: OS preemption between the copy at
src/musig2.zig L1016 and the zeroize at L1018.  The fake C target sleeps
between memcpy and zero so all threads copy the intact SecNonce first.
The Python wrapper is unmodified; only the C schedule is widened."""
import os, sys, ctypes, threading, time
ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ROOT, "harness"))
from schnorr448 import _ffi as ffi
from schnorr448 import musig2 as M
from schnorr448.keys import SecretKey
lib = ctypes.CDLL(os.path.join(ROOT, "libfake_partial.so"))
lib.schnorr448_musig2_partial_sign.argtypes = [ffi._P_PSIG, ffi._P_SECNONCE, ffi._P_SECKEY, ffi._P_SESSION]
lib.schnorr448_musig2_partial_sign.restype = ctypes.c_int
lib.decaf448_zeroize.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
lib.decaf448_zeroize.restype = None
lib.set_preempt.argtypes = [ctypes.c_int]; lib.set_preempt.restype = None
lib.stats.argtypes = [ctypes.POINTER(ctypes.c_int)] * 5; lib.stats.restype = None
ffi.schnorr448_musig2_partial_sign = lib.schnorr448_musig2_partial_sign
ffi.decaf448_zeroize = lib.decaf448_zeroize
lib.set_preempt(200000)  # 0.2 ms between copy and zero

PK = bytes([0xA7] + [0x33] * 55); K1 = bytes([0x11] + [0x01] * 55); K2 = bytes([0x22] + [0x02] * 55); SK = bytes([0x55] * 56)
def make_sn():
    r = ffi.schnorr448_musig2_secnonce_t()
    r.k1 = ffi.decaf448_scalar_t.from_buffer_copy(K1)
    r.k2 = ffi.decaf448_scalar_t.from_buffer_copy(K2)
    r.pk = ffi.decaf448_pubkey_t.from_buffer_copy(PK)
    return M.SecNonce(r, M._SECNONCE_TOKEN)
def make_sk(): return SecretKey(ffi.decaf448_seckey_t.from_buffer_copy(SK))
def make_ses(tag):
    s = M.Session.__new__(M.Session); s._raw = ffi.schnorr448_musig2_session_t()
    s._raw.challenge = ffi.decaf448_scalar_t.from_buffer_copy(bytes([tag]) * 56); return s

trials, nt = 10, 3
ok_total = 0
for i in range(trials):
    sn = make_sn(); bar = threading.Barrier(nt); res = [None] * nt
    def w(j, sn=sn, bar=bar, res=res, i=i):
        ses = make_ses((i * 13 + j) % 250 + 1)
        sk = make_sk(); bar.wait()
        try: res[j] = ("ok", ses.partial_sign(sn, sk).to_bytes().hex()[:8])
        except Exception as e: res[j] = (type(e).__name__, None)
    ts = [threading.Thread(target=w, args=(j,)) for j in range(nt)]
    for t in ts: t.start()
    for t in ts: t.join()
    ok_total += sum(1 for k, v in res if k == "ok")
vals = [ctypes.c_int() for _ in range(5)]
lib.stats(*(ctypes.byref(v) for v in vals))
print("PREEMPT trials=%d threads=%d ok_total=%d (of %d calls)" % (trials, nt, ok_total, trials * nt))
print("stats calls=%d max_active=%d nonzero_copies=%d simultaneous_nonzero_copies=%d zero_copies=%d" % tuple(v.value for v in vals))
```


## Script race_trials.py

```python
import os, sys, ctypes, threading, time
ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ROOT, "harness"))
from schnorr448 import _ffi as ffi
from schnorr448 import musig2 as M
from schnorr448.keys import SecretKey

sw = os.environ.get("SWITCH")
if sw:
    sys.setswitchinterval(float(sw))
lib = ctypes.CDLL(os.path.join(ROOT, "libfake_partial.so"))
lib.schnorr448_musig2_partial_sign.argtypes = [
    ffi._P_PSIG, ffi._P_SECNONCE, ffi._P_SECKEY, ffi._P_SESSION]
lib.schnorr448_musig2_partial_sign.restype = ctypes.c_int
lib.decaf448_zeroize.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
lib.decaf448_zeroize.restype = None
lib.stats.argtypes = [ctypes.POINTER(ctypes.c_int)] * 5
lib.stats.restype = None
ffi.schnorr448_musig2_partial_sign = lib.schnorr448_musig2_partial_sign
ffi.decaf448_zeroize = lib.decaf448_zeroize

PK = bytes([0xA7] + [0x33] * 55)
K1 = bytes([0x11] + [0x01] * 55)
K2 = bytes([0x22] + [0x02] * 55)
SK = bytes([0x55] * 56)

def make_sn():
    raw = ffi.schnorr448_musig2_secnonce_t()
    raw.k1 = ffi.decaf448_scalar_t.from_buffer_copy(K1)
    raw.k2 = ffi.decaf448_scalar_t.from_buffer_copy(K2)
    raw.pk = ffi.decaf448_pubkey_t.from_buffer_copy(PK)
    return M.SecNonce(raw, M._SECNONCE_TOKEN)

def make_sk():
    return SecretKey(ffi.decaf448_seckey_t.from_buffer_copy(SK))

def make_ses(tag):
    s = M.Session.__new__(M.Session)
    s._raw = ffi.schnorr448_musig2_session_t()
    s._raw.challenge = ffi.decaf448_scalar_t.from_buffer_copy(bytes([tag]) * 56)
    return s

trials = int(os.environ.get("TRIALS", "300"))
nt = int(os.environ.get("THREADS", "4"))
ok = 0; errs = {}
for i in range(trials):
    sn = make_sn()
    bar = threading.Barrier(nt)
    out = [None] * nt
    def w(j, sn=sn, bar=bar, out=out, i=i):
        s = make_ses((i * 31 + j) % 250 + 1)
        sk = make_sk()
        bar.wait()
        try:
            out[j] = "ok" if s.partial_sign(sn, sk) else "ok"
        except Exception as e:
            out[j] = type(e).__name__
    ts = [threading.Thread(target=w, args=(j,)) for j in range(nt)]
    for t in ts: t.start()
    for t in ts: t.join()
    for x in out:
        if x == "ok": ok += 1
        else: errs[x] = errs.get(x, 0) + 1
vals = [ctypes.c_int() for _ in range(5)]
lib.stats(*(ctypes.byref(v) for v in vals))
print("SWITCH", sw, "TRIALS", trials, "THREADS", nt)
print("outcomes ok=%d errs=%s" % (ok, errs))
print("stats calls=%d max_active=%d nonzero_copies=%d simultaneous_nonzero_copies=%d zero_copies=%d" % tuple(v.value for v in vals))
```


## Script repro.py

```python
"""Runtime check of the unmodified pinned Python musig2 wrapper.

The wrapper files are copied verbatim from BP-WG/schnorr448 commit
96710ea251eceb396934b4457f611421f7b0b9f8 and checked by git hash-object.
Only the package loader _build.py is replaced by a stub, and the single C
entry point schnorr448_musig2_partial_sign is bound by ctypes.CDLL to
libfake_partial.so, which reproduces the copy-then-zeroize order of
src/musig2.zig L1014-1018 and then sleeps 2 ms to model the remaining work.
"""
import ctypes, sys, threading, time, os

ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ROOT, "harness"))

from schnorr448 import _ffi as ffi
from schnorr448 import musig2 as M
from schnorr448.keys import PublicKey, SecretKey

lib = ctypes.CDLL(os.path.join(ROOT, "libfake_partial.so"))
lib.schnorr448_musig2_partial_sign.argtypes = [
    ffi._P_PSIG, ffi._P_SECNONCE, ffi._P_SECKEY, ffi._P_SESSION]
lib.schnorr448_musig2_partial_sign.restype = ctypes.c_int
lib.decaf448_zeroize.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
lib.decaf448_zeroize.restype = None
lib.stats.argtypes = [ctypes.POINTER(ctypes.c_int)] * 5
lib.stats.restype = None

ffi.schnorr448_musig2_partial_sign = lib.schnorr448_musig2_partial_sign
ffi.decaf448_zeroize = lib.decaf448_zeroize

PK_BYTES = bytes([0xA7] + [0x33] * 55)
K1_BYTES = bytes([0x11] + [0x01] * 55)
K2_BYTES = bytes([0x22] + [0x02] * 55)
SK_BYTES = bytes([0x55] * 56)

def make_secnonce():
    raw = ffi.schnorr448_musig2_secnonce_t()
    raw.k1 = ffi.decaf448_scalar_t.from_buffer_copy(K1_BYTES)
    raw.k2 = ffi.decaf448_scalar_t.from_buffer_copy(K2_BYTES)
    raw.pk = ffi.decaf448_pubkey_t.from_buffer_copy(PK_BYTES)
    return M.SecNonce(raw, M._SECNONCE_TOKEN)

def make_sk():
    raw = ffi.decaf448_seckey_t.from_buffer_copy(SK_BYTES)
    return SecretKey(raw)

def make_session(tag):
    ses = M.Session.__new__(M.Session)
    ses._raw = ffi.schnorr448_musig2_session_t()
    ses._raw.challenge = ffi.decaf448_scalar_t.from_buffer_copy(bytes([tag]) * 56)
    return ses

def read_stats():
    vals = [ctypes.c_int() for _ in range(5)]
    lib.stats(*(ctypes.byref(v) for v in vals))
    return dict(calls=vals[0].value, max_active=vals[1].value,
                nonzero_copies=vals[2].value,
                simultaneous_nonzero_copies=vals[3].value,
                zero_copies=vals[4].value)

# ---- Test A: concurrent public_key() during partial_sign ----
sk = make_sk()
ses = make_session(0x01)
sn = make_secnonce()
before = sn.public_key().to_bytes()
assert before == PK_BYTES, before.hex()
result = {}
def signer():
    try:
        result["psig"] = ses.partial_sign(sn, sk).to_bytes()
    except Exception as e:
        result["err"] = repr(e)

t = threading.Thread(target=signer)
t.start()
# wait until the ctypes call is active, then give C time to zeroize pk
deadline = time.time() + 1.0
while read_stats()["calls"] == 0 and time.time() < deadline:
    time.sleep(0.0001)
time.sleep(0.0002)
observed = sn.public_key().to_bytes()
consumed_during = sn._consumed
t.join()
print("TEST_A public_key_before      =", before.hex())
print("TEST_A public_key_during      =", observed.hex())
print("TEST_A consumed_flag_during   =", consumed_during)
print("TEST_A zero_pubkey_returned   =", observed == bytes(56))
print("TEST_A second_use_after       =", end=" ")
try:
    ses.partial_sign(sn, sk)
    print("NO_ERROR")
except Exception as e:
    print(type(e).__name__)
print("TEST_A secnonce_raw_all_zero_after =", bytes(sn._raw) == bytes(168))

# ---- Test B: concurrent partial_sign entries on one SecNonce ----
trials = int(os.environ.get("TRIALS", "40"))
nt = int(os.environ.get("THREADS", "3"))
successes = 0
errors = {}
for i in range(trials):
    sn = make_secnonce()
    barrier = threading.Barrier(nt)
    outcomes = [None] * nt
    def worker(j, sn=sn, barrier=barrier, outcomes=outcomes, i=i):
        ses_j = make_session((i * 17 + j) % 251 + 1)
        barrier.wait()
        try:
            outcomes[j] = ("ok", ses_j.partial_sign(sn, make_sk()).to_bytes()[0])
        except Exception as e:
            outcomes[j] = (type(e).__name__, None)
    ts = [threading.Thread(target=worker, args=(j,)) for j in range(nt)]
    for th in ts: th.start()
    for th in ts: th.join()
    for kind, val in outcomes:
        if kind == "ok":
            successes += 1
        else:
            errors[kind] = errors.get(kind, 0) + 1
print(f"TEST_B trials={trials} threads={nt} successes={successes} errors={errors}")
print("TEST_B stats =", read_stats())
```
