---
id: FND-288849
type: finding
title: Schnorr signing ignores packed-serializer failure for an infinite nonce point
summary: At libsecp521r1 commit 5576d1da, secp521r1_schnorrsig_sign line 64 ignores p521_eckey_pubkey_serialize_packed for infinite R, unlike adaptor presign line 166. r_enc stays uninitialised; self-verify accepts iff those bytes encode k*G, so rejection is not guaranteed, though the result is valid.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-27'
updated: '2026-12-27'
license: MIT
baseline: R4
task: TASK-932655
lease: LSE-332427
finding_type: impl-bug
claim: In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_schnorrsig_sign ignores the return value of p521_eckey_pubkey_serialize_packed at p521/src/modules/schnorrsig/main_impl.h line 64, unlike secp521r1_adaptor_presign which rejects an infinite R at line 166. If a fault leaves R infinite the serializer returns 0 without writing, so the function hashes and copies uninitialised r_enc bytes before self-verification; self-verification is not guaranteed to fail, because it accepts exactly when those indeterminate bytes equal the unique packed encoding of k*G, in which case the result is the ordinary valid signature, and otherwise it rejects and zeroes the output.
targets:
- IMP-ext-libsecp521r1
- COD-ext-libsecp521r1-schnorr-nonces-protections
- COD-ext-libsecp521r1-scalar-group-ecmult
claimed_severity: low
severity_argument: Under a fault that leaves R infinite, signing reads indeterminate stack bytes into the challenge and output buffer and its rejection depends on those bytes instead of the explicit infinity check its sibling presigning function makes. The accepting case releases only the ordinary valid signature and shows no invalid-signature or key-disclosure consequence, so this is the low-severity interface-validation defect, not a medium signature break.
assumptions:
- A fault model is in scope in which a transient fault in the signing multiplication makes the affine nonce point R the point at infinity; without a fault, line 58 rejects k == 0 and P-521 has prime order n, so R = k*G cannot be infinite.
- The self-verification at line 77 executes without an independent fault, as in the fault countermeasure comment at line 72.
- The acceptance condition is checked for the shipped 9x58/64-bit build with gcc 14.2.0 at -O2; the source-level uninitialised read and the algebra are not compiler-dependent, though what bytes an uninitialised stack buffer holds is.
evidence: 'Pinned files (PIN-EXT-ext-libsecp521r1, commit 5576d1da62415864b2046e0e208ad63f89d95258): p521/src/modules/schnorrsig/main_impl.h blob 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e lines 57-82 (sign: ignored serialize_packed return L64, challenge L65, copy L68, self-verify L77, zeroing L80-82), 120-124 (verify checks return), 160-178 (presign infinity check L166 and serialize L177); p521/src/eckey_impl.h blob ffa2d7c46d333bc5c2ac4d9864092369fae28f3c lines 41-53 (serializer returns 0 without writing on infinity); p521/src/group_impl.h blob e4879a33d4acb762f2fd5531d3a1b34d925a21b7 lines 113-129 (set_gej copies infinity flag); p521/src/p521_impl.h blob 96863a2cd061c76388cd4fe181b1edc6cbefa648 lines 857-891 (verify equation R + eP - sG == O). Computations: python3 verify_accept_condition.py parsed b, Gx, Gy and n from p521/src/curves/secp521r1.h, checked G on curve, n*G == O, x=0 on curve (all-zero 66-byte packed encoding is valid), and for sk=3, k, e with s = k + e*sk mod n confirmed
  sG - eP == kG so the equation accepts R'' = kG and rejects zero66 and -R. Implementation probe ./r_infinity_probe.sh copied the pin, added a #ifdef FAULT_HOOK after main_impl.h L62 that forces R infinite and optionally presets r_enc, compiled with gcc 14.2.0 -O2 -> output: honest ret=1 first6=80171d8a7680 (matches pinned vector p521/vectors/roasbeef_packed66/shake256.txt); fault untouched ret=0 out_zero=1; fault preset=honest_R ret=1 equal_honest=1; fault preset=zero66 ret=0 out_zero=1; fault preset=neg_y_R ret=0 out_zero=1. Valgrind on the same probe reports 4 conditional-jump errors on uninitialised values created by a stack allocation in secp521r1_schnorrsig_sign and consumed in p521_eckey_pubkey_parse_packed via secp521r1_schnorrsig_verify called from sign (no other contexts).'
finder_confidence: 0.9
prior_art: GRV-074902 (the parent record of this lead) injected an R = O fault into sign over 1,000 keys, saw return 0 with zeroed output, ran Valgrind and called the uninitialised r_enc a non-defect robustness caveat, then asked this question; it did not prove whether acceptance is impossible. GRV-073994 notes R infinity is caught in effect except by naming k*G but does not test that exception or treat the missing check. GRV-072650 proves that in the unfaulted path k != 0 makes R finite so L64's ignored return cannot fail; it does not cover the faulted R infinity state. GRV-071863 proves the ignored return at L48 is safe because keypair_load guarantees pk non-infinite; it is a different call site. GRV-073137 confirms canonical pk_enc across paths; GRV-080051 proves the packed66 parse/serialize bijection behind 'R=kG iff the bytes are the unique encoding of kG'; GRV-082232 proves serialize_packed normalizes R coordinates. This record differs by showing the self-verify is not guaranteed to
  reject (acceptance iff the indeterminate bytes encode kG, returning the honest signature) and by filing the omitted infinity/return check relative to presign L166 and verify L120 as a low implementation defect.
pins:
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/schnorrsig/main_impl.h
  blob: 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e
  lines: 57-82
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L57-L82
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/schnorrsig/main_impl.h
  blob: 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e
  lines: 120-124
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L120-L124
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/schnorrsig/main_impl.h
  blob: 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e
  lines: 160-178
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L160-L178
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/eckey_impl.h
  blob: ffa2d7c46d333bc5c2ac4d9864092369fae28f3c
  lines: 41-53
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L41-L53
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/group_impl.h
  blob: e4879a33d4acb762f2fd5531d3a1b34d925a21b7
  lines: 113-129
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L113-L129
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/p521_impl.h
  blob: 96863a2cd061c76388cd4fe181b1edc6cbefa648
  lines: 857-891
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L857-L891
links:
- type: about
  target: IMP-ext-libsecp521r1
- type: cites
  target: GRV-074902
- type: cites
  target: GRV-073994
- type: cites
  target: GRV-071863
- type: cites
  target: GRV-072650
- type: cites
  target: GRV-073137
- type: cites
  target: GRV-080051
- type: cites
  target: GRV-082232
---

# Schnorr signing ignores packed-serializer failure for an infinite nonce point

## What the text says

Schnorr signing (p521/src/modules/schnorrsig/main_impl.h, line 64) calls p521_eckey_pubkey_serialize_packed on the nonce point R and ignores its return. The serializer returns 0 without writing when R is infinity (p521/src/eckey_impl.h, lines 41-44). Adaptor presigning rejects an infinite R at line 166; verification checks the return at line 120. Signing hashes r_enc into the challenge and copies it into sig132.

## The issue

This is about the libsecp521r1 implementation, not the scheme. If a fault makes R infinite, signing reads sixty-six uninitialised bytes of r_enc into the challenge and output instead of rejecting. Self-verification accepts exactly when those bytes equal the unique packed encoding of k*G, returning the ordinary valid signature; otherwise it rejects and zeroes the output. Rejection thus depends on stack contents, not the fault.

## Does it matter

Under the fault model of the comment at line 72, rejection depends on uninitialised stack contents, and signing is less defensive than presigning and verification. The accepting case releases only a valid signature, so no invalid signature or key disclosure follows; the defect is the unchecked failure and indeterminate read.

## What would fix it

Check the serializer's return at line 64, or test p521_gej_is_infinity(&Rj) before line 62 as presign does at line 166, and set ret to 0 so sig132 is zeroed at lines 80-82 without reading r_enc.

## Words I introduce

Uninitialised bytes: the contents of r_enc when the serializer returns 0 without writing. Self-verification: the verify call at line 77. Indeterminate: not written by the program before being read.

# Working notes — LSE-332427 (LEAD-auto-GRV-074902-1, baseline R4)

## Question

From `task.md` / GRV-074902 follow-up: in libsecp521r1 at commit
`5576d1da62415864b2046e0e208ad63f89d95258`, `secp521r1_schnorrsig_sign`
(`p521/src/modules/schnorrsig/main_impl.h`) ignores the return of
`p521_eckey_pubkey_serialize_packed` at line 64. That serializer returns 0
without writing when R is the point at infinity (`p521/src/eckey_impl.h`
lines 41-44). `secp521r1_adaptor_presign` checks infinity first at line 166.
If a fault makes R infinite, r_enc stays uninitialised and is hashed into the
challenge and copied into sig132 before self-verification at line 77.

Questions answered:
1. Is rejection by self-verification guaranteed for every fault that leaves R
   infinite?
2. Should the sign path reject an infinite R explicitly as presign does?

## Answers

1. **Not guaranteed in the strict sense.** Let r_enc be the 66 uninitialised
   bytes; call the parsed point R'. Signing computes
   `e = H(r_enc || pk_enc || msg)` and `s = k + e*sk mod n`. Verification
   recomputes the same e from sig132[0..65] = r_enc and checks
   `R' + e*P - s*G = O` with P = sk*G. Substituting s gives `R' - k*G = O`.
   So self-verification accepts **iff** R' = k*G, and because packed66 parsing
   is injective (`p521_eckey_pubkey_parse_packed` accepts only canonical x<p and
   y-parity with reserved bits zero; `p521_eckey_pubkey_serialize_packed`
   inverts it; GRV-080051), that happens iff the indeterminate 66 bytes equal
   the unique packed encoding of k*G. If they do, the returned signature is
   byte-for-byte the ordinary valid signature (same e, same s). If they do not,
   verification returns 0 and lines 80-82 zero sig132. Thus the rejecting
   branch is the overwhelmingly likely case but is not a logical guarantee;
   the accepting branch releases no invalid signature, only the honest one.
2. **Yes, the explicit check belongs in sign.** Sign ignores the serializer's
   failure return at line 64 and has no infinity test, while sibling
   `secp521r1_adaptor_presign` rejects `p521_gej_is_infinity(&Rj)` at line 166
   before its own ignored serialize call at line 177, and verification checks
   the serializer's return at line 120. Under the fault-attack countermeasure
   comment at line 72, reading indeterminate r_enc makes rejection depend on
   stack contents. This is the low-severity omitted-validation defect; callers
   enforce R = k*G finite in the fault-free path, and the accepting case returns
   only a valid signature, so no invalid-signature or key-disclosure consequence
   is claimed.

## Verification performed

Pinned commit: `5576d1da62415864b2046e0e208ad63f89d95258`, pin
`PIN-EXT-ext-libsecp521r1`. Blob hashes checked with `git hash-object`:
- `p521/src/modules/schnorrsig/main_impl.h` = `1388b9f9aba2f0ae14d5b561a090cee6b1fba50e`
- `p521/src/eckey_impl.h` = `ffa2d7c46d333bc5c2ac4d9864092369fae28f3c`
- `p521/src/p521_impl.h` = `96863a2cd061c76388cd4fe181b1edc6cbefa648`
- `p521/src/group_impl.h` = `e4879a33d4acb762f2fd5531d3a1b34d925a21b7`
- `p521/src/group.h` = `ea63f532c92c0a352832d950a1f1f738dd79a781`
- `p521/include/secp521r1_schnorrsig.h` = `41155acf4828642b2cef74ea8528b48c5abc656a`

### Algebra script: `verify_accept_condition.py`

Parses the 9x58 limb constants from pinned `p521/src/curves/secp521r1.h`,
reconstructs p = 2^521-1, b, Gx, Gy and n, asserts G on curve and n*G = O,
checks b is a square so the all-zero 66-byte packed encoding is a valid point
(0, even-y), and checks the verification equation. Output:

```
R'=R=kG: verify_accepts=True (expected True)
R'=zero66=(0,y0): verify_accepts=False (expected False)
R'=-R: verify_accepts=False (expected False)
all checks passed
```

This confirms parse success alone does not imply accept (zero66 parses but
fails) and that acceptance is exactly R' = kG.

### Fault probe: `r_infinity_probe.sh`

Copies the pinned tree into `work-probe`, injects `#ifdef FAULT_HOOK` after
main_impl.h line 62 to force R infinite, optionally presetting r_enc, builds a
single-TU probe with gcc 14.2.0 `-O2` (9x58 default backend, modules EXTRAKEYS
and SCHNORRSIG) and runs:

```
honest ret=1 first6=80171d8a7680
fault untouched ret=0 out_zero=1
fault preset=honest_R ret=1 equal_honest=1
fault preset=zero66 ret=0 out_zero=1
fault preset=neg_y_R ret=0 out_zero=1
```

The honest signature prefix matches the pinned Roasbeef vector
`p521/vectors/roasbeef_packed66/shake256.txt` (and
`p521/src/testdata/roasbeef_vectors.h` `p521_rv_shake_signature`) for
sk = 3, aux[31] = 4, msg = "libp521". The `preset=honest_R` case shows the
accepting branch: if r_enc contains the encoding of k*G, sign returns 1 and
the 132 bytes are identical to the honest signature. `preset=zero66` is a
valid packed point (x=0) but not k*G, so self-verify rejects and zeroes.
`preset=neg_y_R` has the other y parity (point -R), also rejected.

Valgrind 3.24.0 on the same probe:

```
Conditional jump or move depends on uninitialised value(s)
   at p521_eckey_pubkey_parse_packed
   by secp521r1_schnorrsig_verify
   by secp521r1_schnorrsig_sign
   by main
 Uninitialised value was created by a stack allocation
   at secp521r1_schnorrsig_sign
...
ERROR SUMMARY: 4 errors from 4 contexts
```

All four contexts are the untouched-R=O call reading r_enc inside
self-verification; matches GRV-074902's Valgrind observation.

## Prior records and differences

- GRV-074902 (parent, source of this lead): injected R=O over 1,000 keys and
  observed return 0 with zeroed output; called the uninitialised r_enc a
  robustness caveat, "not a defect," and raised this follow-up. It did not prove
  whether acceptance is impossible; our algebra and preset probe show it is
  possible exactly when the bytes encode k*G, returning the honest signature.
- GRV-073994: says an infinite R is "caught in effect ... except by naming
  k*G" but does not test the exception or file the missing check.
- GRV-072650: proves in the unfaulted path k != 0 makes R = k*G finite, so
  line 64's ignored return cannot fail without a fault; does not cover the
  faulted R=O state.
- GRV-071863: proves line 48's ignored serializer return for pk is safe because
  keypair_load guarantees pk non-infinite; different call site.
- GRV-073137, GRV-080051, GRV-082232: canonical pk_enc; packed66 bijection;
  serialize_packed normalizes R coordinates and x=0 is valid.

## Boundary

The fault model is a transient fault that sets R infinite with the self-check
running normally; a second fault in the verification or a skipped check is out
of scope (as in GRV-073994). The probe uses a synthetic hook to set R infinite
and to preset r_enc; it demonstrates the source-level acceptance condition, not
a natural stack layout that happens to hold encoding(k*G). The uninitialised
read itself is reproduced naturally by the untouched fault call under Valgrind.
No hardware or compiler-specific claim is made.


## Script r_infinity_probe.sh

```sh
#!/bin/sh
# Build a copy of pinned libsecp521r1 with a fault hook that sets R to infinity
# after ecmult_gen in secp521r1_schnorrsig_sign, then run four cases:
#   mode 0: no fault (honest signature)
#   mode 1: fault, r_enc left uninitialised
#   mode 2: fault, r_enc preset to a chosen 66-byte buffer
# Requires the pinned libsecp521r1 directory and gcc; optional valgrind run.
set -e
PIN=${1:-/data/pins/rbitcoin-org--libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258}
WD=${2:-/work/LSE-332427/work-probe}
rm -rf "$WD"; mkdir -p "$WD"
cp -a "$PIN" "$WD/libsecp521r1"
python3 - "$WD/libsecp521r1/p521/src/modules/schnorrsig/main_impl.h" <<'PY'
import sys
p=sys.argv[1]; s=open(p).read()
old="""        p521_ge_set_gej(&R, &Rj);
        secp521r1_declassify(ctx, &R, sizeof(R));
        p521_eckey_pubkey_serialize_packed(&R, r_enc);
"""
new="""        p521_ge_set_gej(&R, &Rj);
#ifdef FAULT_HOOK
        if (g_fault_mode != 0) {
            if (g_fault_mode == 2) {
                memcpy(r_enc, g_preset, 66);
            }
            p521_ge_set_infinity(&R);
        }
#endif
        secp521r1_declassify(ctx, &R, sizeof(R));
        p521_eckey_pubkey_serialize_packed(&R, r_enc);
"""
assert old in s
open(p,'w').write(s.replace(old,new,1))
PY
cat > "$WD/probe.c" <<'C'
#include <stdio.h>
#include <string.h>
#include "secp521r1.h"
#include "secp521r1_extrakeys.h"
#include "secp521r1_schnorrsig.h"
int g_fault_mode = 0; unsigned char g_preset[66];
#include "libsecp521r1/p521/src/secp521r1.c"
int main(void) {
    secp521r1_context *ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    unsigned char sk66[66], msg[7]="libp521", aux32[32], honest[132], sig[132];
    secp521r1_keypair kp; int r;
    memset(sk66,0,66); sk66[65]=3; memset(aux32,0,32); aux32[31]=4;
    if (!ctx || !secp521r1_keypair_create(ctx,&kp,sk66)) return 2;
    g_fault_mode=0; r=secp521r1_schnorrsig_sign(ctx,honest,msg,7,&kp,aux32);
    printf("honest ret=%d first6=%02x%02x%02x%02x%02x%02x\n",r,honest[0],honest[1],honest[2],honest[3],honest[4],honest[5]);
    g_fault_mode=1; memset(sig,0xAA,132); r=secp521r1_schnorrsig_sign(ctx,sig,msg,7,&kp,aux32);
    printf("fault untouched ret=%d out_zero=%d\n",r,sig[0]==0&&sig[66]==0);
    memcpy(g_preset,honest,66); g_fault_mode=2; memset(sig,0xAA,132); r=secp521r1_schnorrsig_sign(ctx,sig,msg,7,&kp,aux32);
    printf("fault preset=honest_R ret=%d equal_honest=%d\n",r,memcmp(honest,sig,132)==0);
    memset(g_preset,0,66); g_fault_mode=2; memset(sig,0xAA,132); r=secp521r1_schnorrsig_sign(ctx,sig,msg,7,&kp,aux32);
    printf("fault preset=zero66 ret=%d out_zero=%d\n",r,sig[0]==0&&sig[66]==0);
    memcpy(g_preset,honest,66); g_preset[0]^=0x80; g_fault_mode=2; memset(sig,0xAA,132); r=secp521r1_schnorrsig_sign(ctx,sig,msg,7,&kp,aux32);
    printf("fault preset=neg_y_R ret=%d out_zero=%d\n",r,sig[0]==0&&sig[66]==0);
    g_fault_mode=0; secp521r1_context_destroy(ctx); return 0;
}
C
cd "$WD"
gcc -O2 -w -std=c89 -DFAULT_HOOK -DSECP521R1_STATIC -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_SCHNORRSIG -DECMULT_WINDOW_SIZE=13 \
  -Ilibsecp521r1/p521/include -Ilibsecp521r1/p521/src -Ilibsecp521r1/include -Ilibsecp521r1/src \
  probe.c libsecp521r1/p521/src/precomputed_ecmult.c libsecp521r1/p521/src/precomputed_ecmult_gen.c -o probe
./probe
```


## Script verify_accept_condition.py

```python
#!/usr/bin/env python3
"""Re-check the acceptance condition for schnorrsig_sign when R is infinity.

Reads P-521 curve constants from the pinned secp521r1.h (INT64 limbs), then
checks: G is on the curve, n*G = O, and for sk,k,e with s = k + e*sk, the
self-verification equation accepts a parsed nonce point R' iff R' = k*G.
Also checks that the all-zero 66-byte encoding parses to a valid curve point
(so parse success alone does not imply the equation passes).
Usage: python3 verify_accept_condition.py [path-to-secp521r1.h]
"""
import re, sys
hdr = sys.argv[1] if len(sys.argv) > 1 else "pins/rbitcoin-org--libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1.h"
txt = open(hdr).read()
# The header has a 21x25 branch and a 9x58/#else branch; use the 9x58 branch.
branch = txt.split("#else", 1)[1]
def limbs(name, bits=58):
    m = re.search(r"#define\s+" + name + r"\s+\{([^}]*)\}", branch)
    vals = [int(x, 16) for x in re.findall(r"0x[0-9a-fA-F]+", m.group(1))]
    out = 0
    for i, v in enumerate(vals):
        out |= v << (bits * i)
    return out
p = (1 << 521) - 1
b = limbs("P521_B_LIMBS")
Gx = limbs("P521_GX_LIMBS")
Gy = limbs("P521_GY_LIMBS")
n = limbs("P521_SC_N", 64)
assert (Gy*Gy - (Gx**3 - 3*Gx + b)) % p == 0, "G not on curve"
def inv(x): return pow(x, p-2, p)
def add(P, Q):
    if P is None: return Q
    if Q is None: return P
    x1, y1 = P; x2, y2 = Q
    if x1 == x2 and (y1 + y2) % p == 0: return None
    if P == Q:
        lam = (3*x1*x1 - 3) * inv(2*y1) % p
    else:
        lam = (y2 - y1) * inv(x2 - x1) % p
    x3 = (lam*lam - x1 - x2) % p
    y3 = (lam*(x1 - x3) - y1) % p
    return (x3, y3)
def mul(k, P):
    R = None
    while k:
        if k & 1: R = add(R, P)
        P = add(P, P); k >>= 1
    return R
G = (Gx, Gy)
assert mul(n, G) is None, "n*G != O"
# all-zero packed66 is x=0 with even y; x=0 is on P-521 iff b is a square
assert pow(b, (p-1)//2, p) == 1, "b not a square"
y0 = pow(b, (p+1)//4, p)
if y0 & 1: y0 = p - y0
assert (y0*y0 - b) % p == 0
P0 = (0, y0)
# The self-verify equation is s*G - e*P == R' (fallback) or an equivalent
# Antipa form; with P = sk*G and s = k + e*sk mod n, it is R' == k*G.
sk, k, e = 3, 0x123456789abcdef, 0x0fedcba987654321
P = mul(sk, G); R = mul(k, G); assert R is not None
s = (k + e*sk) % n
# fallback check: compute s*G - e*P
negP = (P[0], (-P[1]) % p)
lhs = add(mul(s, G), mul(e, negP))
assert lhs == R, "sG - eP should equal R == kG"
# sG - eP equals R, so the equation R' + eP - sG = O holds iff R' == R
for name, Rp in [("R=kG", R), ("zero66=(0,y0)", P0), ("-R", (R[0], (-R[1]) % p))]:
    lhs2 = add(add(Rp, mul(e, P)), mul((-s) % n, G))
    ok = lhs2 is None
    print(f"R'={name}: verify_accepts={ok} (expected {name == 'R=kG'})")
    assert ok == (name == "R=kG")
print("all checks passed")
```
