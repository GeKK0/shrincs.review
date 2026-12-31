---
id: FND-212916
type: finding
title: Example Schnorr signer releases an out-of-range s after a reduction fault
summary: The pinned example Schnorr signer writes s = r + c a mod n and returns success without checking s < n. A fault in the order reduction can leave a 66-byte s >= n in the signature; verification rejects it, but the signer does not check it.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-24'
updated: '2026-12-24'
license: MIT
baseline: R4
task: TASK-144694
lease: LSE-249127
finding_type: impl-bug
claim: At anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9, examples/schnorr/schnorr_respond (blob 4d09af06, L105-120) writes s = order_multiply_add(r, c, key->a) into sig at L116 and returns the fastp_public_key status from L114 through schnorr_keep at L118 without checking s < n; schnorr_sign (L123-128) adds only a stack wipe. An arithmetic fault in order.h's reduction (blob 6910fd92, L25-64; demonstrated by faults.sh rows L22 and L24) can make the emitted 66-byte s be >= n, which the signer releases as success even though SPEC.md L19 requires s = (r + c a) mod n and verification (SPEC.md L20; public.h L942-947) rejects s >= n.
targets:
- SPC-anthropic-000002-implementations
- SPC-net-node-p521-schnorr
claimed_severity: low
severity_argument: 'Low: the specification''s verifier rejects s >= n, so the faulted output does not verify and no forgery or key-recovery property follows. The defect is a missing canonical-range check in shipped signer code: schnorr_respond returns success and releases a 66-byte s >= n into the caller''s signature buffer, unlike the verifier path that rejects it.'
assumptions:
- A single transient arithmetic fault occurs in examples/schnorr/order.h during the scalar reduction for s, after r, c and a are formed and without changing them or the status returned by fastp_public_key.
- 'The documented contract of order_multiply_add applies: r, c and a are canonical values below n; order_multiply_add has no status return and order_finish writes 66 bytes.'
- No claim is made that a signature with faulted s >= n verifies, or that the fault is producible on particular hardware; verification is expected to reject it through its s < n gate.
- The library states that callers are responsible for fault checks (code/small/README.md L67) and excludes faults from its security claims (L94); the example is a caller that provides no check, so this is a defence-in-depth interface gap.
evidence: 'Pinned at PIN-R4-anthropic-000002, commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Read examples/schnorr/order.h blob 6910fd92bd9ef6f9428935b7ec5da97860c98d84 L1-3, L13-14, L25-35, L47-64, L72-86: two folds reduce the product-plus-scalar below 2n, order_finish adds delta, derives take = -(less[8] >> 9), masks it through an asm barrier, and selects x or x-n into 66 bytes; order_multiply_add returns void. Read examples/schnorr/schnorr.h blob 4d09af06b46878c87bf1e7f88b5c508ec8864fb0 L105-128: L114 sets status from schnorr_secret/fastp_public_key, L116 writes s with order_multiply_add, L118 clears sig only when status is nonzero, and L125-127 schnorr_sign returns that status with only a stack wipe. Read examples/schnorr/SPEC.md blob 031086e76251cc4de96b2c044785e0284d77b28b L19-20: s = (r + c a) mod n and verification requires s < n. Read examples/schnorr/faults.sh blob ec9377b09c69578132bd72eb7ddc14fef0c4eee9 L22-24: row L22 deletes the second order_fold and row L24 sets take = 0.
  Read code/small/c/public.h blob 6c5a72c1df2044d8b25063da42bf518154b1e3cd L615-618 and L942-947: halved calls under(k, N) and returns 1 when !under, so fastp_check_claim rejects s >= n. Read code/small/README.md blob 03a05e008526041d908f68af90bf5f312b8fa9d8 L67 and L94: fault checks are assigned to the caller and the security claims exclude faults. Read examples/schnorr/spec.py blob 5ea7ac09711d110a391c4463fd3d0a9a0f450cdb L31-35: the model verifier rejects s >= c.n. Ran python3 check_s_range_fault.py (exact integer model of order.h): normal (r,c,a)=(1,1,n-1) gives s=0 (<n); fault take=0 gives s=n (>=n); fault skip_fold2 with (1,n-1,n-1) gives a 528-bit encoded s >= n; range gate accepts 0..n-1 and rejects n and n+2. Also copied order.h into work, mutated L56 take=0 and deleted L53, compiled each with gcc 14.2.0 -O2 -std=gnu99 -fno-jump-tables -Wall -Wextra -Wno-unused-function against a harness calling order_multiply_add with r=1, c=n-1, a=n-1: normal emitted s=2 (<n), take=0 emitted 0x01ff...640b
  (= n+2 >= n), nofold emitted 0x89df... >= n. Did not build the full example suite, run faults.sh, or test hardware fault feasibility.'
finder_confidence: 0.95
prior_art: Unlike FND-106430, which concerns unchecked libsecp521r1 packed66 serializers returning a valid point on failure, this check concerns the examples/schnorr signer releasing s >= n after an order.h reduction fault. FND-210859 reports the same signer's absence of output verification when a fault changes R after the nonce and leaks the key; this check assumes r, c and R are fixed, injects two order.h faults, and asks only whether the emitted s can be out of range. GRV-135829 checked the unfaulted range s < n and exact reduction of r + c*a but did not inject faults; FND-184712 surveyed faults.sh for zero R or s and did not check whether any row leaves s >= n; FND-131716 reports the analogous unchecked faulted scalar sum in libsecp521r1 adapt, not this signer or order.h.
follow_ups:
- title: Which example fault rows leave s at or above the group order?
  question: For each order.h mutation in rows 20-26 of notes/000002-fast-p521-p384/examples/schnorr/faults.sh, does running the example signer emit a 66-byte s >= n, and does test.c fail because of the range violation or only because the in-range bytes differ from spec.py?
  why: A signer range check would catch only faults that leave s >= n, so knowing which planted reduction faults cross that boundary separates what the proposed guard detects from what still needs exact-output tests or self-verification.
  targets:
  - SPC-anthropic-000002-implementations
  - SPC-net-node-p521-schnorr
  severity_guess: informational
  suggested_kind: lead-research
- title: Can a faulty challenge reduction feed c >= n into the signature scalar?
  question: If a fault in the 98-byte reduction at notes/000002-fast-p521-p384/examples/schnorr/schnorr.h line 86 leaves the challenge c >= n, does order_multiply_add_by at notes/000002-fast-p521-p384/examples/schnorr/order.h lines 72-78 produce an s >= n or a wrong in-range s, given its documented c < n precondition at line 83?
  why: The signer checks neither c before the scalar product nor s after it; the answer shows whether a range check on s alone covers faults in challenge reduction or whether the challenge precondition also needs a guard.
  targets:
  - SPC-anthropic-000002-implementations
  - SPC-net-node-p521-schnorr
  severity_guess: low
  suggested_kind: lead-research
pins:
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/order.h
  blob: 6910fd92bd9ef6f9428935b7ec5da97860c98d84
  lines: 25-86
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/order.h#L25-L86
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/schnorr.h
  blob: 4d09af06b46878c87bf1e7f88b5c508ec8864fb0
  lines: 105-128
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L105-L128
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/SPEC.md
  blob: 031086e76251cc4de96b2c044785e0284d77b28b
  lines: 19-20
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/SPEC.md#L19-L20
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/examples/schnorr/faults.sh
  blob: ec9377b09c69578132bd72eb7ddc14fef0c4eee9
  lines: 22-24
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/faults.sh#L22-L24
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/public.h
  blob: 6c5a72c1df2044d8b25063da42bf518154b1e3cd
  lines: 942-947
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/public.h#L942-L947
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/README.md
  blob: 03a05e008526041d908f68af90bf5f312b8fa9d8
  lines: 67-94
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/README.md#L67-L94
links:
- type: about
  target: SPC-anthropic-000002-implementations
- type: cites
  target: FND-106430
- type: cites
  target: FND-210859
- type: cites
  target: GRV-135829
- type: cites
  target: FND-184712
- type: cites
  target: FND-131716
---

# Example Schnorr signer releases an out-of-range s after a reduction fault

## What the text says

The specification defines the signature as the encoded point followed by the big-endian encoding of s = r + c a mod n, and its verifier requires decoded s < n. The order arithmetic reduces the sum with two folds and a masked subtraction; the signer writes the result into the signature and returns the point routine's status.

## The issue

This is about the example implementation, not the scheme itself. The signer never checks that s is below the order before writing the signature or returning success: the only output scrub depends on the point routine's status, which is fixed before the sum is computed. A forced fault in the reduction, such as zeroing the final selection mask or skipping the second fold, can leave a 66-byte s at or above the order, and the signer still returns success with those bytes in the buffer.

## Does it matter

A caller that trusts the signer's success status and forwards the signature can send an out-of-range s. Verification rejects it, so this is a fault-detection and defence-in-depth gap rather than a forgery or key-recovery path.

## What would fix it

Compare the encoded s with the order before setting success and clear the output on failure, or return a status from the reduction routine. A signature self-check would also catch this and other faults in the same step.

## Words I introduce

None.

# TASK-144694 / LSE-249127 — working notes

## Outcome

Finding at low severity: `examples/schnorr/schnorr_respond` releases an out-of-range `s >= n` under an arithmetic fault in `order.h`'s reduction, returning success without checking `s < n`. The verifier rejects such an `s`, so this is a missing canonical-range/defence-in-depth check in shipped signer code, not a forgery or key-recovery path.

- Baseline R4, pin `PIN-R4-anthropic-000002`, commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`.
- Answer: `answer.json`.
- Repro script: `check_s_range_fault.py` (exact Python model, no imports from the pin).
- Compiled C harness and mutated header copies: `work/` (not part of the answer JSON; commands below).

## Pinned text and blobs checked

- `notes/000002-fast-p521-p384/examples/schnorr/order.h`
  - blob `6910fd92bd9ef6f9428935b7ec5da97860c98d84`
  - L1-3: fold and constant-time claim; L13-14: `order521` (bits 521, delta words); L25-35: `order_add_product`; L38-45: `order_fold`; L47-64: `order_finish` (two folds, `less = x + delta`, `take = -(less[8] >> 9)`, asm barrier, mask select, 66-byte output); L72-78: `order_multiply_add_by`; L83-86: `order_multiply_add`, documented for `r, c, a < n`, return `void`.
- `notes/000002-fast-p521-p384/examples/schnorr/schnorr.h`
  - blob `4d09af06b46878c87bf1e7f88b5c508ec8864fb0`
  - L105-120: `schnorr_respond`; L114 obtains `status` from `schnorr_secret`/`fastp_public_key` (which computes `R`); L115 computes `c`; L116 calls `order_multiply_add(sig + L + 1, r, c, key->a)`; L118 `schnorr_keep(sig, 2*L+1, status)` clears only when `status` is nonzero; L119 returns `status`.
  - L123-128: `schnorr_sign` adds only `schnorr_wipe_below()` and returns `status`.
- `notes/000002-fast-p521-p384/examples/schnorr/SPEC.md`
  - blob `031086e76251cc4de96b2c044785e0284d77b28b`
  - L19: `s = (r + c a) mod n`, `sig = R || be(s)`.
  - L20: verification requires `s = int(sig[L+1..2L+1]) < n`. Note that `s = 0` is explicitly accepted by this rule; the task text's suggested assertion `0 < s < n` is too strong.
- `notes/000002-fast-p521-p384/examples/schnorr/faults.sh`
  - blob `ec9377b09c69578132bd72eb7ddc14fef0c4eee9`
  - L22 deletes the second `order_fold`; L24 sets `take = 0`; these are existing fault-injection rows, caught by the tests, not claimed as test gaps.
- `notes/000002-fast-p521-p384/code/small/c/public.h`
  - blob `6c5a72c1df2044d8b25063da42bf518154b1e3cd`
  - L615-618: `under`; L942-947: `halved` returns 1 if `!under(k, n)`; L956 rejects when either `halved` fails. Thus `fastp_check_claim` rejects `s >= n`.
- `notes/000002-fast-p521-p384/code/small/README.md`
  - blob `03a05e008526041d908f68af90bf5f312b8fa9d8`
  - L67 assigns fault checks to the caller; L94 excludes faults from security claims. The example is itself a caller and provides no range check on `s`.
- `notes/000002-fast-p521-p384/examples/schnorr/spec.py`
  - blob `5ea7ac09711d110a391c4463fd3d0a9a0f450cdb`
  - L31-35: model verifier rejects `s >= c.n`.
- `notes/000002-fast-p521-p384/examples/schnorr/test.c`
  - blob `9a0bdee1b63e22c87e6e57c653c811d96a6068b0`
  - L33 compares the signer output byte-for-byte with vectors; L67-72 tests `order_multiply_add` against `cases.py` sums. No runtime check of `s` in the signer.

## Why the unfaulted path holds

For canonical `r, c, a < n`, `r + c*a < n + n^2 < 2^1045`. The two folds reduce this to a representative `< 2n`; `order_finish` tests `x >= n` by computing `x + delta` (which reaches bit 521 iff `x >= n`) and selects `x - n` branchlessly when `take = -1`. Therefore an unfaulted run emits exactly `(r + c*a) mod n` in `[0, n-1]`, including `s = 0`. This agrees with GRV-135829's verified range claim.

## Why a fault can still emit `s >= n`

`order_multiply_add` returns `void`, and `schnorr_respond` does not check the encoded `s` before copying `R` and returning the cached `status` from `fastp_public_key`. If an arithmetic fault in `order_finish` prevents the folded value from being reduced into `[0, n)`—for example, forcing the final mask to zero at L56 or deleting the second fold at L53—the byte loop still writes 66 bytes from the selected words. Those bytes can represent a value `>= n`.

The signer's only output guard is `schnorr_keep` at L118, controlled by `status` from L114, which was fixed before L116 runs. A fault confined to the L116 reduction leaves `status == 0`, so the malformed signature is returned as success. The verifier (`public.h` L942-947 and `SPEC.md` L20) rejects `s >= n`; hence callers/verifiers are the only range gate.

## Exact checks performed

### Python exact model

Command:

```
python3 check_s_range_fault.py
```

Output:

```
normal (1, 1, n-1): 0 (< n)
fault take=0 (1, 1, n-1): emitted s == n: True bits 521
fault skip_fold2 (1, n-1, n-1): emitted s >= n: True bits 528
range gate accepts 0..n-1 and rejects n and n+2
```

The script embeds `n` and `delta = 2^521 - n` and models `order_load`, `order_add_product`, `order_fold`, and `order_finish` word-for-word; normal cases match `(r + c*a) % n`.

### Compiled harness against the real pinned header

In `work`, copied `order.h` to `order_normal.h`; produced `order_take0.h` by replacing `take = -(less[at] >> shift)` with `take = 0` (faults.sh L24); produced `order_nofold.h` by deleting `order_fold(o, x, o->middle)` (faults.sh L22). Compiled with:

```
gcc 14.2.0 -O2 -std=gnu99 -fno-jump-tables -Wall -Wextra -Wno-unused-function
```

Harness called `order_multiply_add(s, r, c, a)` with `r=1`, `c=a=n-1` (`n` as 66-byte big-endian `0x01ff...6409`):

```
normal s = 0x00...0002                         (< n; equals (1+(n-1)^2) mod n = 2)
take=0 s = 0x01ff...640b                       (= n + 2 >= n)
nofold s = 0x89dfb857...c093b9                 (528-bit value >= n)
```

This confirms the Model's fault outputs against the actual C implementation at the pinned commit.

## Relation to prior records

- **FND-106430** (required prior): unchecked libsecp521r1 packed66 serializers leaving a valid point on failure. Different implementation and failure; this check is about the `examples/schnorr` signer emitting `s >= n` after an `order.h` reduction fault.
- **FND-210859**: same signer, no output verification when a fault changes `R` after the nonce, leading to key recovery. This check fixes `R`, `r`, `c` and injects only `order.h` reduction faults; the observable is an out-of-range `s` rejected by verification, not key leakage.
- **GRV-135829**: verified the unfaulted range `0 <= s < n` and exact reduction of `r+c*a`; this check adds fault injection and follows the output through the signer, finding the missing runtime range check.
- **FND-184712**: audited `faults.sh` rows for zero `R`/`s`; did not claim none leaves `s >= n`, and this check shows rows L22 and L24 do.
- **FND-131716**: analogous unchecked faulted scalar sum in libsecp521r1 adapt; different code and target.
- **FND-106428 / FND-106429** and other records read from `context/records/` and `/data/repo` were checked for overlap; none states this signer/range defect.

## Lead-premise correction

The task text asks whether `schnorr_sign` asserts `0 < s < n`. The correct canonical predicate is `s < n`; `s = 0` is legal per `SPEC.md` L20 and GRV-135829. The normal input `(r,c,a) = (1,1,n-1)` yields `s = 0`, which is valid. The defect is specifically the absence of a `s < n` check, and a fault at `take = 0` on that same input emits `s = n` (out of range), not `s = 0`.

## What was not checked

- Did not build or run the full example test suite or `faults.sh`; only the isolated header model/C harness.
- Did not test hardware fault production or whether a particular CPU/glitch can make the reduction fail.
- Did not attempt a full signature acceptance or batch-verifier run for faulted `s`; the rejection follows from `SPEC.md` L20 and `public.h` L942-947.
- Did not exhaustively classify all 21 `faults.sh` rows by emitted range; that is follow-up 1.
- Did not test an out-of-range `c` from a faulty 98-byte challenge reduction flowing into `order_multiply_add`; that is follow-up 2.

## Follow-ups included (exactly 2)

1. Which `order.h` mutations in `faults.sh` rows 20-26 make the signer emit `s >= n`, versus only wrong in-range bytes?
2. If a fault leaves `c >= n` after the 98-byte challenge reduction at `schnorr.h` L86, what does `order_multiply_add_by` emit given its documented `c < n` precondition at `order.h` L83?

## Refused

None.


## Script check_s_range_fault.py

```python
#!/usr/bin/env python3
"""Exact-integer model of examples/schnorr/order.h's s = r + c*a mod n
and two arithmetic-fault cases. Read-only; no upstream imports or files."""

N = int('01ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff'
        'fa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409', 16)
DELTA = 2**521 - N
DW = [DELTA >> (64*i) & ((1 << 64) - 1) for i in range(5)]
assert DELTA == int('5ae79787c40d069948033feb708f65a2fc44a36477663b851449048e16ec79bf7', 16)
assert DW == [0x449048e16ec79bf7, 0xc44a36477663b851, 0x8033feb708f65a2f,
              0xae79787c40d06994, 5]
M = (1 << 64) - 1

def load(v):
    b = v.to_bytes(66, 'big')
    return [int.from_bytes(b[max(0,58-8*i):66-8*i], 'big') for i in range(9)] + [0]*9

def add_product(z, total, x, m, y, n):
    prod = [0]*18
    for i in range(m):
        t = 0
        for j in range(n):
            t += x[i]*y[j] + prod[i+j]
            prod[i+j] = t & M
            t >>= 64
        prod[i+n] = t & M
    t = 0
    for i in range(total):
        t += z[i] + prod[i]
        z[i] = t & M
        t >>= 64

def fold(x, n):
    at, shift = 8, 9
    high = [0]*(n-at)
    for i in range(at, n):
        high[i-at] = (x[i] >> shift) | (((x[i+1] << (64-shift)) & M) if i+1 < n else 0)
    x[at] &= (1 << shift) - 1
    for i in range(at+1, n):
        x[i] = 0
    add_product(x, n, high, n-at, DW, 5)

def muladd(r, c, a, fault=None):
    x, y, z = load(c), load(a), load(r)
    add_product(z, 18, x, 9, y, 9)
    fold(z, 18)
    if fault != 'skip_fold2':
        fold(z, 13)
    x2 = sum(w << (64*i) for i, w in enumerate(z))
    less = z[:]
    add_product(less, 9, [1], 1, DW, 5)
    take = (-(less[8] >> 9)) & M
    if fault == 'take_zero':
        take = 0
    less[8] &= (1 << 9) - 1
    out = 0
    for i in range(9):
        word = (less[i] & take) | (z[i] & (~take & M))
        out |= word << (64*i)
    return out & ((1 << 528) - 1), x2, take

# Normal operation: order_multiply_add matches (r + c*a) mod n.
for r, c, a in [(1, 1, N-1), (1, N-1, N-1), (N-1, N-1, N-1), (0, 1, N-1)]:
    out, _, _ = muladd(r, c, a)
    assert out == (r + c*a) % N
print('normal (1, 1, n-1):', muladd(1, 1, N-1)[0], '(< n)')

# Fault row faults.sh L24: take = 0 at order.h L56.
out, x2, _ = muladd(1, 1, N-1, 'take_zero')
assert out == N and out >= N
print('fault take=0 (1, 1, n-1): emitted s == n:', out >= N, 'bits', out.bit_length())

# Fault row faults.sh L22: delete the second order_fold at order.h L53.
out2, x2, _ = muladd(1, N-1, N-1, 'skip_fold2')
assert out2 >= N
print('fault skip_fold2 (1, n-1, n-1): emitted s >= n:', out2 >= N, 'bits', out2.bit_length())

# Verification range gate: s < n (SPEC.md L20; public.h halved/under L942-947).
assert N-1 < N and not (N < N) and not ((N+2) < N)
print('range gate accepts 0..n-1 and rejects n and n+2')
```
