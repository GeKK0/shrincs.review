// Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
// SignTransaction (src/script/sign.cpp L1027-1093) on bare P2MR inputs, against the pinned libraries.
// For each sighash type 0..255, input index 0..3 against 0..3 outputs, an empty and a non-empty caller scriptSig,
// and an empty and a non-empty caller witness, it records the error SignTransaction reports and whether it
// cleared the scriptSig and the witness, and compares with the rule the code states:
//   ProduceSignature runs unless the type is SINGLE (with or without ANYONECANPAY) and the index has no output;
//   when it runs, the P2MR input ends with an empty scriptSig and witness and the upgradable-witness error;
//   when it does not, the caller's fields stay, and a non-empty scriptSig gives WITNESS_MALLEATED, an empty one
//   the witness-program error of the caller's witness.
// Usage: probe limits | misuse | wrapped
#include <coins.h>
#include <key.h>
#include <primitives/transaction.h>
#include <script/interpreter.h>
#include <script/script.h>
#include <script/sign.h>
#include <script/signingprovider.h>
#include <addresstype.h>
#include <util/translation.h>

#include <cstdio>
#include <map>
#include <string>

const TranslateFn G_TRANSLATION_FUN{nullptr};

static CScript P2MR(unsigned char fill) { std::vector<unsigned char> p(32, fill); return CScript() << OP_2 << p; }

struct Out { std::string err; bool script_sig_empty; bool witness_empty; bool ran; };

static Out Run(int sighash, unsigned idx, unsigned nin, unsigned nout, bool dirty_sig, bool dirty_wit, const CScript& spk, CAmount amount = 1000)
{
    CMutableTransaction mtx;
    std::map<COutPoint, Coin> coins;
    for (unsigned i = 0; i < nin; ++i) {
        COutPoint op{Txid::FromUint256(uint256{(unsigned char)(i + 1)}), i};
        mtx.vin.emplace_back(op);
        coins[op] = Coin(CTxOut(amount, spk), 1, false);
        if (dirty_sig) mtx.vin[i].scriptSig = CScript() << OP_1;
        if (dirty_wit) mtx.vin[i].scriptWitness.stack = {{0x01}, {0x51}};
    }
    for (unsigned i = 0; i < nout; ++i) mtx.vout.emplace_back(900, CScript() << OP_RETURN);
    FlatSigningProvider provider;
    SignOptions options;
    options.sighash_type = sighash;
    std::map<int, bilingual_str> errors;
    SignTransaction(mtx, &provider, coins, options, errors);
    Out o;
    o.err = errors.count(idx) ? errors[idx].original : "(none)";
    o.script_sig_empty = mtx.vin[idx].scriptSig.empty();
    o.witness_empty = mtx.vin[idx].scriptWitness.IsNull();
    o.ran = !((sighash & ~SIGHASH_ANYONECANPAY) == SIGHASH_SINGLE && idx >= nout);
    return o;
}

static const std::string MALLEATED = ScriptErrorString(SCRIPT_ERR_WITNESS_MALLEATED);
static const std::string UPGRADABLE = ScriptErrorString(SCRIPT_ERR_DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM);

int main(int argc, char** argv)
{
    ECC_Context ecc;
    const std::string mode = argc > 1 ? argv[1] : "limits";
    if (mode == "limits") {
        long n = 0, bad = 0, malleated = 0, upgradable = 0, kept = 0;
        for (int sh = 0; sh <= 255; ++sh)
            for (unsigned nout = 0; nout <= 3; ++nout)
                for (unsigned idx = 0; idx <= 3; ++idx)
                    for (int ds = 0; ds < 2; ++ds)
                        for (int dw = 0; dw < 2; ++dw) {
                            Out o = Run(sh, idx, 4, nout, ds, dw, P2MR(0x11));
                            ++n;
                            bool good;
                            if (o.ran) {
                                good = o.script_sig_empty && o.witness_empty && o.err == UPGRADABLE;
                                ++upgradable;
                            } else if (ds) {
                                good = !o.script_sig_empty && o.witness_empty == !dw && o.err == MALLEATED;
                                ++malleated; ++kept;
                            } else {
                                good = o.script_sig_empty && o.witness_empty == !dw && o.err != MALLEATED && o.err != "(none)";
                                ++kept;
                            }
                            if (!good && ++bad <= 5) std::printf("MISMATCH sighash %d idx %u nout %u dirty_sig %d dirty_wit %d: err %s, scriptSig empty %d, witness empty %d\n", sh, idx, nout, ds, dw, o.err.c_str(), o.script_sig_empty, o.witness_empty);
                        }
        std::printf("limits: swept sighash=0..255, input_index=0..3, outputs=0..3, caller scriptSig empty or OP_1, caller witness empty or 2 items, 4 bare P2MR inputs: %ld cases, %ld differ from the rule; ProduceSignature ran in %ld (all cleared, upgradable-witness error); skipped in %ld (caller fields kept), %ld of them WITNESS_MALLEATED\n", n, bad, upgradable, kept, malleated);
    } else if (mode == "misuse") {
        auto show = [](const char* what, const Out& o) { std::printf("misuse: %s -> %s; scriptSig %s, witness %s\n", what, o.err.c_str(), o.script_sig_empty ? "empty" : "kept", o.witness_empty ? "empty" : "kept"); };
        show("SINGLE, index 0, no outputs, dirty scriptSig", Run(SIGHASH_SINGLE, 0, 1, 0, true, false, P2MR(0x11)));
        show("SINGLE|ANYONECANPAY, index 0, no outputs, dirty scriptSig", Run(SIGHASH_SINGLE | SIGHASH_ANYONECANPAY, 0, 1, 0, true, false, P2MR(0x11)));
        show("ALL, index 0, no outputs, dirty scriptSig", Run(SIGHASH_ALL, 0, 1, 0, true, false, P2MR(0x11)));
        show("SINGLE, index 0, no outputs, dirty scriptSig, amount MAX_MONEY, dirty witness", Run(SIGHASH_SINGLE, 0, 1, 0, true, true, P2MR(0x11), MAX_MONEY));
        show("SINGLE, index 0, no outputs, dirty witness only, amount MAX_MONEY", Run(SIGHASH_SINGLE, 0, 1, 0, false, true, P2MR(0x11), MAX_MONEY));
        show("SINGLE, all-zero P2MR program, dirty scriptSig", Run(SIGHASH_SINGLE, 0, 1, 0, true, false, P2MR(0x00)));
        show("SINGLE, all-zero P2MR program, clean", Run(SIGHASH_SINGLE, 0, 1, 0, false, false, P2MR(0x00)));
        show("ALL, all-zero P2MR program, clean", Run(SIGHASH_ALL, 0, 1, 1, false, false, P2MR(0x00)));
        show("SINGLE (0x83 with ANYONECANPAY), sighash 0x103 (out of byte range), dirty scriptSig", Run(0x103, 0, 1, 0, true, false, P2MR(0x11)));
    } else if (mode == "wrapped") {
        // the same rule for the other bare witness programs: v0 P2WPKH, v1 P2TR, v16, against P2MR
        struct S { const char* name; CScript spk; } v[] = {
            {"P2WPKH", CScript() << OP_0 << std::vector<unsigned char>(20, 0x22)},
            {"P2TR", CScript() << OP_1 << std::vector<unsigned char>(32, 0x33)},
            {"v16", CScript() << OP_16 << std::vector<unsigned char>(32, 0x44)},
            {"P2MR", P2MR(0x11)},
        };
        for (auto& s : v) {
            Out a = Run(SIGHASH_SINGLE, 0, 1, 0, true, false, s.spk), b = Run(SIGHASH_ALL, 0, 1, 0, true, false, s.spk);
            std::printf("variant %s: SINGLE past the outputs -> %s (scriptSig %s); ALL -> %s (scriptSig %s)\n", s.name, a.err.c_str(), a.script_sig_empty ? "empty" : "kept", b.err.c_str(), b.script_sig_empty ? "empty" : "kept");
        }
    } else if (mode == "sweep" || mode == "fuzz" || mode == "p2sh") {
        // IsSegWitOutput (sign.cpp L1008-1025) against a model of BIP141 written from its text: a script of 4 to
        // 42 bytes whose first byte is OP_0 or OP_1..OP_16 and whose second byte is a direct push of the rest,
        // 2 to 40 bytes.
        auto model = [](const CScript& s) {
            if (s.size() < 4 || s.size() > 42) return false;
            if (s[0] != OP_0 && (s[0] < OP_1 || s[0] > OP_16)) return false;
            return size_t(s[1]) + 2 == s.size();
        };
        FlatSigningProvider none;
        long n = 0, bad = 0, yes = 0;
        auto check = [&](const CScript& s) { bool got = IsSegWitOutput(none, s), want = model(s); ++n; yes += got; if (got != want && ++bad <= 5) std::printf("MISMATCH size %zu first %02x: got %d want %d\n", s.size(), s.empty() ? 0 : s[0], got, want); };
        if (mode == "sweep") {
            for (int v = -1; v <= 17; ++v)
                for (size_t len = 0; len <= 41; ++len) {
                    CScript s; s.push_back(v < 0 ? 0x4f : v == 0 ? OP_0 : v <= 16 ? (unsigned char)(OP_1 + v - 1) : 0x61);
                    s.push_back((unsigned char)len); s.insert(s.end(), len, 0x5a);
                    check(s);
                    CScript t = s; t.push_back(0x00); check(t);  // one byte too long for its push
                }
            std::printf("sweep: swept witness_version=0..16 (and the opcodes 0x4f and 0x61 either side), program_length=0..41, each also with one trailing byte: %ld scripts, %ld differ from the BIP141 model, %ld accepted\n", n, bad, yes);
        } else if (mode == "fuzz") {
            uint64_t x = 0x9e3779b97f4a7c15ULL;
            auto rnd = [&] { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return x; };
            for (int i = 0; i < 300000; ++i) {
                CScript s;
                if (rnd() % 2) { size_t len = rnd() % 43; s.push_back(rnd() % 3 ? (unsigned char)(rnd() % 3 == 0 ? OP_0 : OP_1 + rnd() % 16) : (unsigned char)rnd()); s.push_back(rnd() % 4 ? (unsigned char)len : (unsigned char)rnd()); for (size_t j = 0; j < len; ++j) s.push_back((unsigned char)rnd()); }
                else { size_t len = rnd() % 50; for (size_t j = 0; j < len; ++j) s.push_back((unsigned char)rnd()); }
                check(s);
            }
            std::printf("fuzz: %ld random scripts (half shaped like witness programs with random version, push length and size), %ld differ from the BIP141 model, %ld accepted\n", n, bad, yes);
        } else {
            // P2SH-wrapped: accepted only when the provider holds a redeem script that is itself a witness program
            long w = 0, wbad = 0;
            for (int v = 0; v <= 16; ++v) {
                CScript inner; inner.push_back(v == 0 ? OP_0 : (unsigned char)(OP_1 + v - 1)); inner.push_back(32); inner.insert(inner.end(), 32, 0x77);
                CScript outer = GetScriptForDestination(ScriptHash(inner));
                FlatSigningProvider with; with.scripts[CScriptID(inner)] = inner;
                bool a = IsSegWitOutput(with, outer), b = IsSegWitOutput(none, outer);
                ++w; if (!a || b) ++wbad;
            }
            CScript plain = CScript() << OP_1 << OP_DROP; FlatSigningProvider wp; wp.scripts[CScriptID(plain)] = plain;
            bool c = IsSegWitOutput(wp, GetScriptForDestination(ScriptHash(plain)));
            std::printf("p2sh: P2SH wrapping a 32-byte witness program of version 0..16: %ld cases, %ld where it is not accepted with the redeem script or accepted without it; a P2SH of a non-witness redeem script accepted: %d\n", w, wbad, c);
        }
    }
    return 0;
}
