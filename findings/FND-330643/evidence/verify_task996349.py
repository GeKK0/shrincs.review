#!/usr/bin/env python3
"""verify_task996349.py — self-contained stdlib verification for FND-330643.

Question (untrusted data, TASK-996349 / ASK-032178): does
src/test/data/pq_script_assets.json verify that OP_2 OP_PUSHDATA1 0x20
<32 bytes> is NOT matched by IsWitnessProgram as P2MR?

The pinned IsWitnessProgram (src/script/script.cpp lines 260-274 at
b469e9c9409301429f46a1fbeda005df702e7ca0) matches a witness program only
when the script is 4-42 bytes, its first byte is OP_0 through OP_16, and its
second byte plus two equals its size. The non-minimal 35-byte form
52 4c 20 <32B> has second byte 0x4c, and 0x4c + 2 = 78 != 35, so it never
matches. Verifying the non-match needs a row whose scriptPubKey is that
form; the census below checks whether any row has one.

Verdict: the file does NOT verify it — a census of all 168 rows and all 338
scriptPubKeys (168 tx outputs + 170 spent prevouts) finds every program
minimal (51 20 / 52 20 with a direct 0x20 push); zero non-minimal encodings;
a raw scan of every hex string in the file finds zero '524c20' sequences.

Files checked (git blob oids recomputed below). All are
PIN-EXT-ext-hashstone-rest = bitcoin-hashstone/bitcoin at
b469e9c9409301429f46a1fbeda005df702e7ca0; the cited blobs are identical at
PR 6 99618baa373ec6071356d464ae70a91950b965db and at
PIN-EXT-ext-hashstone-rest-r2 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2:

  src/test/data/pq_script_assets.json   bbd10b27dfb115ee1d99ebb7a78e48ca36281e44
  src/script/script.cpp                 a23b3433484458fd0d57a14415bee5b0669fd0fb
  src/script/interpreter.cpp            49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  src/script/solver.cpp                 cf883f7a0f91f0a81babf2a171e44040fabef0c5
  src/script/script_error.cpp           ccb6010a032cfc3b628d8ee3006440aa6297dcc0
  src/test/pq_script_assets_tests.cpp   be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c
  src/test/script_standard_tests.cpp    21bd925c6a2c4195981992a9e37a97952735cff4
  src/test/script_tests.cpp             c5e716eabb322c20ac170a89c7de72d31771cde7
  test/functional/feature_p2mr.py        c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0

Usage: python3 verify_task996349.py [SRC_DIR]

SRC_DIR may hold local copies of the files above (flat names such as
pq_assets.json, script.cpp, ...). Any file not found locally is fetched from
raw.githubusercontent.com at the pinned commit. No node, C++ test or other
contributor code is executed; the JSON is read strictly as data.
"""
import hashlib
import json
import os
import sys
import urllib.request

COMMIT = "b469e9c9409301429f46a1fbeda005df702e7ca0"
HERE = os.path.dirname(os.path.abspath(__file__))
SRC_DIRS = [d for d in (
    sys.argv[1] if len(sys.argv) > 1 else None,
    os.environ.get("R996138"),
    os.path.join(HERE, "..", "..", "..", "r996138"),
    os.path.join(HERE, "..", "..", "r996349"),
) if d]

# (local name, repo path in bitcoin-hashstone/bitcoin, expected git blob oid)
FILES = [
    ("pq_assets.json", "src/test/data/pq_script_assets.json",
     "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"),
    ("script.cpp", "src/script/script.cpp",
     "a23b3433484458fd0d57a14415bee5b0669fd0fb"),
    ("interpreter.cpp", "src/script/interpreter.cpp",
     "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"),
    ("solver.cpp", "src/script/solver.cpp",
     "cf883f7a0f91f0a81babf2a171e44040fabef0c5"),
    ("script_error.cpp", "src/script/script_error.cpp",
     "ccb6010a032cfc3b628d8ee3006440aa6297dcc0"),
    ("pq_assets_tests.cpp", "src/test/pq_script_assets_tests.cpp",
     "be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c"),
    ("script_standard_tests.cpp", "src/test/script_standard_tests.cpp",
     "21bd925c6a2c4195981992a9e37a97952735cff4"),
    ("script_tests.cpp", "src/test/script_tests.cpp",
     "c5e716eabb322c20ac170a89c7de72d31771cde7"),
    ("feature_p2mr.py", "test/functional/feature_p2mr.py",
     "c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0"),
]

PASS = FAIL = 0


def check(name, cond):
    global PASS, FAIL
    if cond:
        PASS += 1
        print(f"PASS {name}")
    else:
        FAIL += 1
        print(f"FAIL {name}")


def blob_hash(data):
    h = hashlib.sha1()
    h.update(b"blob %d\0" % len(data))
    h.update(data)
    return h.hexdigest()


def load(name):
    """Local copy if available, else fetch at the pinned commit; verify blob."""
    for d in SRC_DIRS:
        p = os.path.join(d, name)
        if os.path.isfile(p):
            with open(p, "rb") as f:
                data = f.read()
            src = f"local {p}"
            break
    else:
        url = f"https://raw.githubusercontent.com/bitcoin-hashstone/bitcoin/{COMMIT}/{dict((n, rp) for n, rp, _ in FILES)[name]}"
        req = urllib.request.Request(url, headers={"User-Agent": "shrincs-review-evidence"})
        data = urllib.request.urlopen(req, timeout=120).read()
        src = f"fetched {url}"
    expect = dict((n, oid) for n, _, oid in FILES)[name]
    got = blob_hash(data)
    check(f"blob {name} == {expect[:12]} ({src})", got == expect)
    return data


def lines(data):
    return data.decode("utf-8", errors="replace").split("\n")


# ------------------------------------------------------------- 1. blob hashes
data = {name: load(name) for name, _, _ in FILES}

# ------------------------------------------- 2. the strict matcher (script.cpp)
sc = lines(data["script.cpp"])
check("script.cpp L260-274: IsWitnessProgram is a strict byte-pattern rule ([1]+2 == size)",
      "bool CScript::IsWitnessProgram(int& version, std::vector<unsigned char>& program) const" in sc[259]
      and "if (this->size() < 4 || this->size() > 42) {" in sc[261]
      and "if ((*this)[0] != OP_0 && ((*this)[0] < OP_1 || (*this)[0] > OP_16)) {" in sc[264]
      and "if ((size_t)((*this)[1] + 2) == this->size()) {" in sc[267])
check("script.cpp L421-422: 'minimal' appears only in CheckMinimalPush",
      "bool CheckMinimalPush(const std::vector<unsigned char>& data, opcodetype opcode) {" in sc[420]
      and "by definition minimal" in sc[421])

# ------------------------------- 3. call sites: VerifyScript and the Solver
ic = lines(data["interpreter.cpp"])
check("interpreter.cpp L2297-2298: VerifyScript calls IsWitnessProgram on the scriptPubKey (bare witness path)",
      "if (flags & SCRIPT_VERIFY_WITNESS) {" in ic[2296]
      and "if (scriptPubKey.IsWitnessProgram(witnessversion, witnessprogram)) {" in ic[2297])
check("interpreter.cpp L2377-2378: non-empty witness with no witness-program match -> WITNESS_UNEXPECTED",
      "if (!hadWitness && !witness->empty()) {" in ic[2376]
      and "return set_error(serror, SCRIPT_ERR_WITNESS_UNEXPECTED);" in ic[2377])
se = lines(data["script_error.cpp"])
check("script_error.cpp L96-97: WITNESS_UNEXPECTED string is 'Witness provided for non-witness script'",
      "case SCRIPT_ERR_WITNESS_UNEXPECTED:" in se[95]
      and 'return "Witness provided for non-witness script";' in se[96])
sv = lines(data["solver.cpp"])
check("solver.cpp L157/L170-172: Solver classifies via IsWitnessProgram; version 2 + 32 bytes -> WITNESS_V2_P2MR",
      "if (scriptPubKey.IsWitnessProgram(witnessversion, witnessprogram)) {" in sv[156]
      and "if (witnessversion == 2 && witnessprogram.size() == WITNESS_V2_P2MR_SIZE) {" in sv[169])
check("solver.cpp L214-215: unmatched scripts fall through to NONSTANDARD",
      "vSolutionsRet.clear();" in sv[213]
      and "return TxoutType::NONSTANDARD;" in sv[214])

# ------------------------------- 4. the replay harness spends the scriptPubKey
pt = lines(data["pq_assets_tests.cpp"])
check("pq_assets_tests.cpp L60-62: harness spends prevouts[idx].scriptPubKey through VerifyScript",
      "txdata.Init(tx, std::vector<CTxOut>(prevouts));" in pt[59]
      and "return VerifyScript(tx.vin[idx].scriptSig, prevouts[idx].scriptPubKey, &tx.vin[idx].scriptWitness, flags, checker, &err);" in pt[61])
check("pq_assets_tests.cpp L75-122: replay loop checks own flags, required-deployment subset, flag subsets/supersets",
      "BOOST_AUTO_TEST_CASE(pq_script_assets)" in pt[74]
      and 'ParseScriptFlags(test["flags"].get_str())' in pt[92]
      and "const bool own{Verify(spend, mtx, prevouts, idx, test_flags, cache, err)};" in pt[97]
      and "test_flags & ~(deployments & ~required)" in pt[107]
      and "(superset of flags)" in pt[117])

# ------------------------------- 5. nearest pinned coverage: wrong-size case
st = lines(data["script_standard_tests.cpp"])
check("script_standard_tests.cpp L134-135: OP_2 with a 33-byte program -> WITNESS_UNKNOWN (size gate, not minimality)",
      "s << OP_2 << std::vector<unsigned char>(33, 1);" in st[133]
      and "BOOST_CHECK_EQUAL(Solver(s, solutions), TxoutType::WITNESS_UNKNOWN);" in st[134])

# ------------------------------- 5b. PUSHDATA1 push equivalence, not classification
st2 = lines(data["script_tests.cpp"])
check("script_tests.cpp L990-1004: script_PushData pins OP_PUSHDATA1 stack equivalence inside EvalScript, not witness-program classification",
      "create the same value on" in st2[989]
      and "static const unsigned char pushdata1[] = { OP_PUSHDATA1, 1, 0x5a };" in st2[992]
      and "BOOST_CHECK(pushdata1Stack == directStack);" in st2[1003])

# ------------------------------- 6. the functional signer builds minimal forms only
fp = lines(data["feature_p2mr.py"])
check("feature_p2mr.py L90/L105: both P2MR scriptPubKeys are CScript([OP_2, ...]), the minimal 34-byte form",
      "self.spk = CScript([OP_2, root])" in fp[89]
      and "self.spk = CScript([OP_2, k])" in fp[104])

# ------------------------------------------------------------- 7. the census
rows = json.loads(data["pq_assets.json"])


def varint(d, pos):
    n = 0
    for i in range(9):
        b = d[pos + i]
        if i == 8:
            return (n << 8) | b, pos + 9
        n |= (b & 0x7F) << (7 * i)
        if not (b & 0x80):
            return n, pos + i + 1
    raise ValueError("varint overflow")


def is_witness_program(script):
    """The pinned IsWitnessProgram byte-pattern rule, modelled."""
    n = len(script)
    if n < 4 or n > 42:
        return False
    if script[0] != 0x00 and not (0x51 <= script[0] <= 0x60):
        return False
    return (script[1] + 2) == n


# Control: the model must accept the minimal forms and reject the non-minimal one.
check("CONTROL: model accepts 52 20 <32B> and 51 20 <32B>, rejects 52 4c 20 <32B> and 51 4c 20 <32B>",
      is_witness_program(bytes([0x52, 0x20] + [0xAB] * 32))
      and is_witness_program(bytes([0x51, 0x20] + [0xAB] * 32))
      and not is_witness_program(bytes([0x52, 0x4C, 0x20] + [0xAB] * 32))
      and not is_witness_program(bytes([0x51, 0x4C, 0x20] + [0xAB] * 32)))

n_rows = len(rows)
out_enc = {}
spent_enc = {}
nonminimal = []
scriptsigs_with_pattern = 0
all_hex = []


def harvest(obj):
    if isinstance(obj, str):
        all_hex.append(obj.lower())
    elif isinstance(obj, dict):
        for v in obj.values():
            harvest(v)
    elif isinstance(obj, list):
        for v in obj:
            harvest(v)


for i, row in enumerate(rows):
    harvest(row)
    tx = bytes.fromhex(row["tx"])
    pos = 4
    if tx[pos] == 0x00 and tx[pos + 1] == 0x01:  # segwit marker/flag
        pos += 2
    vin, pos = varint(tx, pos)
    for _ in range(vin):
        pos += 36
        slen, pos = varint(tx, pos)
        if b"\x52\x4c\x20" in tx[pos:pos + slen]:
            scriptsigs_with_pattern += 1
        pos += slen + 4
    vout, pos = varint(tx, pos)
    for _ in range(vout):
        pos += 8
        slen, pos = varint(tx, pos)
        script = tx[pos:pos + slen]
        pos += slen
        key = f"{len(script)}B:{script[0]:02x}{script[1]:02x}" if len(script) >= 2 else script.hex()
        out_enc[key] = out_enc.get(key, 0) + 1
        if not is_witness_program(script):
            nonminimal.append((i, "output", script.hex()[:12]))
    for po in row.get("prevouts", []):
        b = bytes.fromhex(po)
        n, p2 = varint(b, 8)
        script = b[p2:p2 + n]
        key = f"{len(script)}B:{script[0]:02x}{script[1]:02x}" if len(script) >= 2 else script.hex()
        spent_enc[key] = spent_enc.get(key, 0) + 1
        if not is_witness_program(script):
            nonminimal.append((i, "spent", script.hex()[:12]))

joined = "".join(all_hex)
raw_524c20 = joined.count("524c20")
raw_514c20 = joined.count("514c20")
raw_4c20 = joined.count("4c20")

print(f"\ncensus: {n_rows} rows; output encodings {out_enc}; spent encodings {spent_enc}")
print(f"non-minimal scriptPubKeys: {nonminimal}")
print(f"scriptSigs containing 524c20: {scriptsigs_with_pattern}")
print(f"raw hits: 524c20={raw_524c20}, 514c20={raw_514c20}, 4c20={raw_4c20} (incidental mid-data)")

check("CENSUS: 168 rows", n_rows == 168)
check("CENSUS: every tx output is the minimal taproot program 51 20 <32B>",
      set(out_enc) == {"34B:5120"} and sum(out_enc.values()) == 168)
check("CENSUS: 36 spent prevouts are minimal P2MR 52 20 <32B>, 134 minimal taproot 51 20 <32B>, nothing else",
      spent_enc.get("34B:5220") == 36 and spent_enc.get("34B:5120") == 134
      and set(spent_enc) == {"34B:5220", "34B:5120"})
check("CENSUS: zero non-minimal scriptPubKeys anywhere (spent or created)", nonminimal == [])
check("CENSUS: zero '524c20' and zero '514c20' in every hex string of the file",
      raw_524c20 == 0 and raw_514c20 == 0)
check("CENSUS: no scriptSig contains the 524c20 pattern", scriptsigs_with_pattern == 0)
check("CENSUS: the four 4c20 sequences are incidental (present but never after 52)",
      raw_4c20 == 4 and raw_524c20 == 0)

# ------------------------------------------------------------- 8. conclusion
check("CONCLUSION: no row spends or creates the 35-byte non-minimal form, so the file never exercises the strict match",
      nonminimal == [] and raw_524c20 == 0)

print()
print(f"{PASS}/{PASS + FAIL} checks passed")
if FAIL:
    sys.exit(1)
print("ALL CHECKS PASSED")
