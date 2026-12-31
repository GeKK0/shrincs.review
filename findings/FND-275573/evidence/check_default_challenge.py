#!/usr/bin/env python3
# Ports of the pinned code paths at shrincsnet/bitcoin-dev d8b78453 (not the C++ itself).
import hashlib
DEFAULT = bytes.fromhex("512103ad5e0edad18cb1f0fc0d28a3d4f1f3e445640337489abb10404f2d1e086be430210359ef5021964fe22d6f8e05b2463c9540ce96883fe3b278760f048f5189f2e6c452ae")  # kernel/chainparams.cpp L478
TIMESPAN = 14*24*60*60

def guard(challenge_hex, blocktime):  # chainparams.cpp L112-133
    challenge = bytes.fromhex(challenge_hex) if challenge_hex is not None else None
    spacing = None
    if blocktime is not None:
        if challenge_hex is None:
            raise RuntimeError("-signetblocktime needs a custom signet: set -signetchallenge.")
        if blocktime <= 0 or blocktime > TIMESPAN or TIMESPAN % blocktime:
            raise RuntimeError("bad blocktime")
        spacing = blocktime
    return challenge, spacing

def magic(ch):  # kernel/chainparams.cpp L537-541: HashWriter << vector = compactsize + bytes, sha256d
    assert len(ch) < 253
    ser = bytes([len(ch)]) + ch
    return hashlib.sha256(hashlib.sha256(ser).digest()).digest()[:4].hex()

def params(challenge, spacing):  # kernel/chainparams.cpp L477-541
    custom = challenge is not None
    bin_ = challenge if custom else DEFAULT
    return dict(branch="custom" if custom else "default", challenge_equal_default=(bin_ == DEFAULT),
                magic=magic(bin_), spacing=spacing or 600, interval=TIMESPAN // (spacing or 600),
                dns_seeds=0 if custom else 2, fixed_seeds="none" if custom else "chainparams_seed_signet",
                min_chain_work="0" if custom else "...1090e9dc1520", assumevalid="0" if custom else "00000002a5e0...f923 (321295)")

pub = params(*guard(None, None))
var = params(*guard(DEFAULT.hex(), 150))
ctl = params(*guard(DEFAULT.hex(), 600))
for name, p in (("public signet (no options)", pub), ("-signetchallenge=<default> -signetblocktime=150", var), ("control: same challenge, -signetblocktime=600", ctl)):
    print(name, p)
try:
    guard(None, 150)
except RuntimeError as e:
    print("control: -signetblocktime=150 without -signetchallenge ->", e)
assert pub["magic"] == var["magic"] == "0a03cf40"
assert var["interval"] == 8064 and pub["interval"] == 2016

# pow.cpp L89-136 PermittedDifficultyTransition: retarget heights each node allows
def allowed_change(height, interval):
    return height % interval == 0
first = [h for h in range(1, 20000) if allowed_change(h, 2016) != allowed_change(h, 8064)][:3]
print("first heights where the two schedules differ on whether nBits may change:", first)
print("heights where both may change (first 2):", [h for h in range(1, 20000) if allowed_change(h, 2016) and allowed_change(h, 8064)][:2])
