#!/usr/bin/env python3
"""Own script (A7): SLH-DSA (FIPS 205) key and signature sizes from the Table 2 parameters,
against the bip-tapscript-c2 6,000-byte element limit and the 32/48/66-byte key lengths 0xc2 assigns.
sig = n*(1 + k*(1+a) + h + d*len), len = 2n + 3 (w = 16), pk = 2n."""
P = {  # name: (n, h, d, a, k) ; the SHA2 and SHAKE variants share sizes
    "128s": (16, 63, 7, 12, 14), "128f": (16, 66, 22, 6, 33),
    "192s": (24, 63, 7, 14, 17), "192f": (24, 66, 22, 8, 33),
    "256s": (32, 64, 8, 14, 22), "256f": (32, 68, 17, 9, 35),
}
LIMIT, TAKEN = 6000, {32: "secp256k1 (BIP340)", 48: "SHRINCS", 66: "P-521"}
for name, (n, h, d, a, k) in P.items():
    ln = 2 * n + 3
    sig = n * (1 + k * (1 + a) + h + d * ln)
    pk = 2 * n
    print(f"SLH-DSA-{name}: pk {pk} B ({'taken by ' + TAKEN[pk] if pk in TAKEN else 'free'} in 0xc2; "
          f"prefixed {pk + 1} B {'taken' if pk + 1 in TAKEN else 'free'}), sig {sig} B, +hash_type {sig + 1} B, "
          f"over 6,000 by {sig + 1 - LIMIT}")
