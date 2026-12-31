#!/usr/bin/env python3
"""Reproduce the four invalid-signature classes accepted by Model.wots.shrincs_wots_verify
on SHRINCS/libshrincs tutorial@0c572e747430af5a4fa7ddd7d3089fdffeb59d7d.

Matches proof/model/{byte.v,address.v,iteration.v,wots.v} byte-for-byte.
"""
import hashlib

SF_SHRINCS_WOTS_HASH = 16
SF_SHRINCS_WOTS_PK = 17
SF_SHRINCS_WOTS_PRF = 21
SF_SHRINCS_WOTS_GRIND = 22
LEN = 32
W_PRED = 15
N = 16
CONST_SUM = 240
ZERO_BLOCK = b"\x00" * N
ZEROS_48 = b"\x00" * 48


def to_byte(x: int, y: int) -> bytes:
    """proof/model/address.v L232-236 + byte.v L68: Euclidean Z.div / Z.modulo mod 256."""
    out = bytearray()
    for _ in range(y):
        out.append(x % 256)
        x //= 256
    return bytes(reversed(out))


def adrs_bytes(adrs_type: int, chain: int = 0, hash_pos: int = 0, reserved: int = 0) -> bytes:
    """proof/model/address.v L240-246 for anchor (nh=0, ni=0)."""
    return (
        to_byte(0, 1)
        + to_byte(0, 8)
        + to_byte(adrs_type, 1)
        + to_byte(reserved, 4)
        + to_byte(chain, 4)
        + to_byte(hash_pos, 4)
    )


def thash(pk_seed: bytes, adrs: bytes, m: bytes) -> bytes:
    """proof/model/wots.v L113-114."""
    return hashlib.sha256(pk_seed + ZEROS_48 + adrs + m).digest()[:N]


def h_grind(pk_seed: bytes, m: bytes, counter: int) -> bytes:
    """proof/model/wots.v L130-132."""
    adrs10 = adrs_bytes(SF_SHRINCS_WOTS_GRIND)[:10]
    return hashlib.sha256(pk_seed + ZEROS_48 + adrs10 + m + b"\x00" * 4 + to_byte(counter, 2)).digest()[:N]


def digest_of(pk_seed: bytes, m: bytes, counter: int) -> list[int]:
    """proof/model/wots.v L178, L201."""
    raw = h_grind(pk_seed, m, counter)
    digits = []
    for b in raw:
        digits.append((b >> 4) & 0xF)
        digits.append(b & 0xF)
    return digits[:LEN]


def chain_iter(x: bytes, start: int, steps: int, pk_seed: bytes, chain: int) -> bytes:
    """proof/model/wots.v L162-170: steps == 0 returns x verbatim."""
    cur = x
    for k in range(steps):
        cur = thash(pk_seed, adrs_bytes(SF_SHRINCS_WOTS_HASH, chain=chain, hash_pos=start + k), cur)
    return cur


def derive_sk(chain: int, sk_seed: bytes, pk_seed: bytes) -> bytes:
    return thash(pk_seed, adrs_bytes(SF_SHRINCS_WOTS_PRF, chain=chain), sk_seed)


def pubkey_gen(sk_seed: bytes, pk_seed: bytes) -> bytes:
    tips = [chain_iter(derive_sk(i, sk_seed, pk_seed), 0, W_PRED, pk_seed, i) for i in range(LEN)]
    return thash(pk_seed, adrs_bytes(SF_SHRINCS_WOTS_PK), b"".join(tips))


def sign_chains(m: bytes, sk_seed: bytes, pk_seed: bytes, counter: int) -> list[bytes]:
    ds = digest_of(pk_seed, m, counter)
    return [chain_iter(derive_sk(i, sk_seed, pk_seed), 0, ds[i], pk_seed, i) for i in range(LEN)]


def model_verify(pk: bytes, sig: list[bytes], m: bytes, counter: int, pk_seed: bytes) -> bool:
    """proof/model/wots.v L346-366 + iteration.v L26 + wots.v L86-87."""
    ds = digest_of(pk_seed, m, counter)
    if sum(ds) != CONST_SUM:
        return False
    ends = []
    for i in range(LEN):
        si = sig[i] if i < len(sig) else ZERO_BLOCK
        ends.append(chain_iter(si, ds[i], W_PRED - ds[i], pk_seed, i))
    pk_cand = thash(pk_seed, adrs_bytes(SF_SHRINCS_WOTS_PK), b"".join(ends))
    return pk_cand == pk


def main() -> None:
    pk_seed = bytes(range(0x00, 0x10))
    sk_seed = bytes(range(0x10, 0x20))
    msg = b"\x00" * 32

    counter = 1459
    ds = digest_of(pk_seed, msg, counter)
    assert sum(ds) == CONST_SUM and ds[29] == 15 and ds[30] == 15

    pk = pubkey_gen(sk_seed, pk_seed)
    sig = sign_chains(msg, sk_seed, pk_seed, counter)
    assert model_verify(pk, sig, msg, counter, pk_seed)

    # 1. Overlong signature (33 blocks; trailing block ignored by range 32)
    r_overlong = model_verify(pk, sig + [b"\xaa" * 16], msg, counter, pk_seed)

    # 2. Empty (0 blocks) and short (1 block) signatures against pk_zero
    zero_ends = [chain_iter(ZERO_BLOCK, ds[i], W_PRED - ds[i], pk_seed, i) for i in range(LEN)]
    pk_zero = thash(pk_seed, adrs_bytes(SF_SHRINCS_WOTS_PK), b"".join(zero_ends))
    r_empty = model_verify(pk_zero, [], msg, counter, pk_seed)
    r_short = model_verify(pk_zero, [ZERO_BLOCK], msg, counter, pk_seed)

    # 3. Non-16-byte re-split blocks across adjacent 15-digit chains (29, 30)
    pair = sig[29] + sig[30]
    sig_17_15 = list(sig)
    sig_17_15[29], sig_17_15[30] = pair[:17], pair[17:]
    r_17_15 = model_verify(pk, sig_17_15, msg, counter, pk_seed)

    sig_32_0 = list(sig)
    sig_32_0[29], sig_32_0[30] = pair, b""
    r_32_0 = model_verify(pk, sig_32_0, msg, counter, pk_seed)

    # 4. Wrapped Z counters: negative (-64077) and >= 65536 (66995)
    c_neg = counter - 65536
    c_hi = counter + 65536
    assert to_byte(c_neg, 2) == to_byte(counter, 2) == to_byte(c_hi, 2) == bytes.fromhex("05b3")
    r_neg = model_verify(pk, sig, msg, c_neg, pk_seed)
    r_hi = model_verify(pk, sig, msg, c_hi, pk_seed)

    assert all([r_overlong, r_empty, r_short, r_17_15, r_32_0, r_neg, r_hi])
    print(f"counter={counter} sum(ds)={sum(ds)} ds[29]={ds[29]} ds[30]={ds[30]}")
    print(f"pk={pk.hex()}")
    print(f"pk_zero={pk_zero.hex()}")
    print(f"to_byte({counter},2) == to_byte({c_neg},2) == to_byte({c_hi},2) == {to_byte(counter,2).hex()}")
    print(f"overlong(33)={r_overlong} empty(0)={r_empty} short(1)={r_short}")
    print(f"resplit(17B,15B)={r_17_15} resplit(32B,0B)={r_32_0}")
    print(f"wrapped_neg({c_neg})={r_neg} wrapped_hi({c_hi})={r_hi}")


if __name__ == "__main__":
    main()
