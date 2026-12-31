// Hunt harness for SignStep / ProduceSignature on native and P2SH-wrapped P2MR
// (TASK-998241). Written for this lease; not part of the pinned tree.

#include <addresstype.h>
#include <coins.h>
#include <consensus/amount.h>
#include <key.h>
#include <policy/policy.h>
#include <primitives/transaction.h>
#include <random.h>
#include <script/descriptor.h>
#include <script/interpreter.h>
#include <script/script.h>
#include <script/sign.h>
#include <script/signingprovider.h>
#include <script/solver.h>
#include <test/util/setup_common.h>
#include <util/strencodings.h>
#include <util/translation.h>
#include <tinyformat.h>

#include <boost/test/unit_test.hpp>

#include <atomic>
#include <cstdio>
#include <map>
#include <set>
#include <string>
#include <thread>
#include <vector>

namespace {

CScript WitProg(int version, const std::vector<unsigned char>& program)
{
    CScript s;
    s << (version == 0 ? OP_0 : CScript::EncodeOP_N(version)) << program;
    return s;
}

std::vector<unsigned char> Prog(size_t len, unsigned char fill = 0x42)
{
    return std::vector<unsigned char>(len, fill);
}

struct Spend {
    CMutableTransaction tx;
    CTxOut prevout;
};

Spend MakeSpend(const CScript& spk, CAmount value = 10000)
{
    Spend s;
    s.prevout = CTxOut{value, spk};
    s.tx.version = 2;
    s.tx.vin.emplace_back(COutPoint{Txid::FromUint256(uint256::ONE), 0});
    s.tx.vout.emplace_back(value - 1000, CScript() << OP_TRUE);
    return s;
}

struct Outcome {
    bool complete{false};
    bool witness{false};
    std::string scriptsig;
    size_t witness_items{0};
    std::string redeem;
    std::string missing_redeem;
    std::string type;
};

Outcome Produce(const SigningProvider& provider, const Spend& s, SignatureData sigdata = {})
{
    MutableTransactionSignatureCreator creator(s.tx, 0, s.prevout.nValue, SignOptions{});
    Outcome o;
    o.complete = ProduceSignature(provider, creator, s.prevout.scriptPubKey, sigdata);
    o.witness = sigdata.witness;
    o.scriptsig = HexStr(sigdata.scriptSig);
    o.witness_items = sigdata.scriptWitness.stack.size();
    o.redeem = HexStr(sigdata.redeem_script);
    o.missing_redeem = sigdata.missing_redeem_script.IsNull() ? "" : sigdata.missing_redeem_script.GetHex();
    std::vector<std::vector<unsigned char>> sol;
    o.type = GetTxnOutputType(Solver(s.prevout.scriptPubKey, sol));
    return o;
}

std::string Fmt(const Outcome& o)
{
    return strprintf("type=%s complete=%d witness=%d witness_items=%u scriptsig=%s redeem=%s missing_redeem=%s",
                     o.type, o.complete, o.witness, o.witness_items, o.scriptsig, o.redeem, o.missing_redeem);
}

std::string InnerType(const CScript& s)
{
    std::vector<std::vector<unsigned char>> sol;
    return GetTxnOutputType(Solver(s, sol));
}

} // namespace

BOOST_FIXTURE_TEST_SUITE(review_p2mr_sign_tests, BasicTestingSetup)

// The question: the outer SignStep returns the redeem script (SCRIPTHASH), the
// inner SignStep reaches the P2MR refusal.
BOOST_AUTO_TEST_CASE(question_wrapped_vs_native)
{
    const CScript p2mr = WitProg(2, Prog(32));
    const CScript p2sh = GetScriptForDestination(ScriptHash(p2mr));
    FlatSigningProvider prov;
    prov.scripts.emplace(CScriptID(p2mr), p2mr);

    Outcome native = Produce(prov, MakeSpend(p2mr));
    Outcome wrapped = Produce(prov, MakeSpend(p2sh));
    Outcome wrapped_noprov = Produce(FlatSigningProvider{}, MakeSpend(p2sh));
    BOOST_TEST_MESSAGE("Q native  : " << Fmt(native));
    BOOST_TEST_MESSAGE("Q wrapped : " << Fmt(wrapped) << " inner=" << InnerType(p2mr));
    BOOST_TEST_MESSAGE("Q wrapped without redeem script: " << Fmt(wrapped_noprov));

    BOOST_CHECK_EQUAL(native.type, "witness_v2_p2mr");
    BOOST_CHECK(!native.complete);
    BOOST_CHECK_EQUAL(native.scriptsig, "");
    BOOST_CHECK_EQUAL(wrapped.type, "scripthash");
    BOOST_CHECK(!wrapped.complete);
    BOOST_CHECK_EQUAL(wrapped.redeem, HexStr(p2mr));
    // scriptSig is exactly one push of the redeem script
    BOOST_CHECK_EQUAL(wrapped.scriptsig, HexStr(CScript() << std::vector<unsigned char>(p2mr.begin(), p2mr.end())));
    BOOST_CHECK_EQUAL(wrapped.witness_items, 0U);
    BOOST_CHECK_EQUAL(wrapped_noprov.missing_redeem, uint160(Hash160(p2mr)).GetHex());
}

// Move 2: sweep witness version 0..16 and program length 0..41, native and wrapped.
BOOST_AUTO_TEST_CASE(sweep_version_length)
{
    int p2mr_native = 0, p2mr_inner = 0, completes = 0, total = 0;
    for (int v = 0; v <= 16; ++v) {
        for (size_t len = 0; len <= 41; ++len) {
            const CScript inner = WitProg(v, Prog(len));
            const CScript p2sh = GetScriptForDestination(ScriptHash(inner));
            FlatSigningProvider prov;
            prov.scripts.emplace(CScriptID(inner), inner);
            Outcome n = Produce(prov, MakeSpend(inner));
            Outcome w = Produce(prov, MakeSpend(p2sh));
            ++total;
            if (n.type == "witness_v2_p2mr") ++p2mr_native;
            if (InnerType(inner) == "witness_v2_p2mr") ++p2mr_inner;
            if (n.complete || w.complete) ++completes;
            const bool expect_p2mr = (v == 2 && len == 32);
            BOOST_CHECK_EQUAL(n.type == "witness_v2_p2mr", expect_p2mr);
            if (expect_p2mr || InnerType(inner) == "witness_unknown") {
                BOOST_CHECK(!n.complete);
                BOOST_CHECK(!w.complete);
                BOOST_CHECK_EQUAL(w.witness_items, 0U);
            }
            if (v == 2 && (len == 31 || len == 32 || len == 33 || len == 2 || len == 40 || len == 41)) {
                BOOST_TEST_MESSAGE("S v=" << v << " len=" << len << " native: " << Fmt(n) << " | wrapped inner=" << InnerType(inner) << " " << Fmt(w));
            }
        }
    }
    BOOST_TEST_MESSAGE("S total=" << total << " p2mr_native=" << p2mr_native << " p2mr_inner=" << p2mr_inner << " any_complete=" << completes);
    BOOST_CHECK_EQUAL(p2mr_native, 1);
    BOOST_CHECK_EQUAL(completes, 0);
}

// Move 13: misuse of the entry points around the wrapped form.
BOOST_AUTO_TEST_CASE(misuse)
{
    const CScript p2mr = WitProg(2, Prog(32));
    const CScript p2sh = GetScriptForDestination(ScriptHash(p2mr));
    const CScript p2wsh_p2mr = GetScriptForDestination(WitnessV0ScriptHash(p2mr));
    const CScript p2sh_p2wsh_p2mr = GetScriptForDestination(ScriptHash(p2wsh_p2mr));
    const CScript p2sh_p2sh_p2mr = GetScriptForDestination(ScriptHash(p2sh));
    FlatSigningProvider prov;
    prov.scripts.emplace(CScriptID(p2mr), p2mr);
    prov.scripts.emplace(CScriptID(p2sh), p2sh);
    prov.scripts.emplace(CScriptID(p2wsh_p2mr), p2wsh_p2mr);

    // a provider that maps the P2SH hash to the wrong script
    FlatSigningProvider wrong;
    wrong.scripts.emplace(CScriptID(p2mr), CScript() << OP_TRUE);

    struct Case { const char* name; CScript spk; const SigningProvider* p; };
    const std::vector<Case> cases{
        {"empty spk", CScript(), &prov},
        {"p2wsh(p2mr) no witness script", p2wsh_p2mr, &prov},
        {"p2sh(p2wsh(p2mr))", p2sh_p2wsh_p2mr, &prov},
        {"p2sh(p2sh(p2mr))", p2sh_p2sh_p2mr, &prov},
        {"p2sh(p2mr) wrong redeem in provider", p2sh, &wrong},
    };
    for (const auto& c : cases) {
        Outcome o = Produce(*c.p, MakeSpend(c.spk));
        BOOST_TEST_MESSAGE("M " << c.name << ": " << Fmt(o));
        BOOST_CHECK(!o.complete);
    }

    // P2WSH whose witness script is the P2MR program, with the witness script known
    {
        FlatSigningProvider wp;
        wp.scripts.emplace(CScriptID(p2mr), p2mr);
        SignatureData sd;
        sd.witness_script = p2mr;
        Outcome o = Produce(wp, MakeSpend(p2wsh_p2mr), sd);
        BOOST_TEST_MESSAGE("M p2wsh(p2mr) with witness script: " << Fmt(o));
        BOOST_CHECK(!o.complete);
    }

    // sigdata.complete preset: ProduceSignature returns true without any check
    {
        SignatureData sd;
        sd.complete = true;
        Outcome o = Produce(prov, MakeSpend(p2mr), sd);
        BOOST_TEST_MESSAGE("M native p2mr with sigdata.complete preset: " << Fmt(o));
    }

    // A pre-existing witness on a wrapped P2MR input survives a signing round?
    for (const bool wrapped : {false, true}) {
        Spend s = MakeSpend(wrapped ? p2sh : p2mr);
        if (wrapped) s.tx.vin[0].scriptSig = CScript() << std::vector<unsigned char>(p2mr.begin(), p2mr.end());
        s.tx.vin[0].scriptWitness.stack = {Prog(64, 0x11), Prog(34, 0x22), Prog(33, 0xc3)};
        std::map<COutPoint, Coin> coins;
        coins.emplace(s.tx.vin[0].prevout, Coin(s.prevout, 1, false));
        std::map<int, bilingual_str> errors;
        CMutableTransaction mtx = s.tx;
        const bool ok = SignTransaction(mtx, &prov, coins, SignOptions{}, errors);
        BOOST_TEST_MESSAGE("M SignTransaction " << (wrapped ? "wrapped" : "native") << " with a 3-item witness: ok=" << ok
                           << " witness_items_after=" << mtx.vin[0].scriptWitness.stack.size()
                           << " scriptsig_after=" << HexStr(mtx.vin[0].scriptSig)
                           << " error=" << (errors.count(0) ? errors[0].original : std::string("none")));
    }

    // IsSegWitOutput and InferDescriptor on both forms
    BOOST_TEST_MESSAGE("M IsSegWitOutput native=" << IsSegWitOutput(prov, p2mr) << " wrapped=" << IsSegWitOutput(prov, p2sh)
                       << " wrapped_without_redeem=" << IsSegWitOutput(FlatSigningProvider{}, p2sh));
    auto dn = InferDescriptor(p2mr, prov);
    auto dw = InferDescriptor(p2sh, prov);
    BOOST_TEST_MESSAGE("M InferDescriptor native=" << (dn ? dn->ToString() : "null") << " wrapped=" << (dw ? dw->ToString() : "null"));
}

// Move 6: random and structured scripts through Solver and ProduceSignature.
BOOST_AUTO_TEST_CASE(fuzz_sign)
{
    FastRandomContext rng{uint256::ONE};
    size_t cases = 0, p2mr_hits = 0, wrapped_p2mr_hits = 0, violations = 0;
    std::map<std::string, size_t> types;
    for (int i = 0; i < 200000; ++i) {
        std::vector<unsigned char> bytes;
        const int mode = rng.randrange(4);
        if (mode == 0) {
            bytes = rng.randbytes(rng.randrange(50));
        } else {
            // structured: version opcode, push length, program, with mutations
            int v = rng.randrange(17);
            size_t len = (mode == 1) ? 32 : rng.randrange(45);
            CScript s = WitProg(v, rng.randbytes(len));
            bytes.assign(s.begin(), s.end());
            if (mode == 3 && !bytes.empty()) bytes[rng.randrange(bytes.size())] ^= (1 << rng.randrange(8));
        }
        const CScript inner(bytes.begin(), bytes.end());
        const bool wrap = rng.randbool();
        const CScript spk = wrap ? GetScriptForDestination(ScriptHash(inner)) : inner;
        FlatSigningProvider prov;
        prov.scripts.emplace(CScriptID(inner), inner);
        Outcome o = Produce(prov, MakeSpend(spk));
        ++cases;
        ++types[wrap ? "p2sh:" + InnerType(inner) : o.type];
        const bool is_p2mr = InnerType(inner) == "witness_v2_p2mr";
        if (is_p2mr && !wrap) ++p2mr_hits;
        if (is_p2mr && wrap) ++wrapped_p2mr_hits;
        // property: no P2MR program, native or wrapped, ever completes or gains a witness
        if (is_p2mr && (o.complete || o.witness_items != 0 || o.witness)) ++violations;
        // property: Solver says P2MR exactly for OP_2 <32 bytes>
        int ver; std::vector<unsigned char> prog;
        const bool expect = inner.IsWitnessProgram(ver, prog) && ver == 2 && prog.size() == 32;
        if (expect != is_p2mr) ++violations;
    }
    std::string t;
    for (const auto& [k, n] : types) t += strprintf(" %s=%u", k, n);
    BOOST_TEST_MESSAGE("F cases=" << cases << " native_p2mr=" << p2mr_hits << " wrapped_p2mr=" << wrapped_p2mr_hits << " violations=" << violations << " types:" << t);
    BOOST_CHECK_EQUAL(violations, 0U);
}

// Move 9: every two-byte header (opcode, push byte) in front of a 32-byte body,
// and every length 0..80 after OP_2, checked against the closed form.
BOOST_AUTO_TEST_CASE(bounded_headers)
{
    size_t checked = 0, p2mr = 0, mismatches = 0;
    for (int op = 0; op < 256; ++op) {
        for (int push = 0; push < 256; ++push) {
            std::vector<unsigned char> b{(unsigned char)op, (unsigned char)push};
            b.insert(b.end(), 32, 0x5a);
            const CScript s(b.begin(), b.end());
            std::vector<std::vector<unsigned char>> sol;
            const bool is = Solver(s, sol) == TxoutType::WITNESS_V2_P2MR;
            const bool closed = (op == OP_2 && push == 32);
            if (is) ++p2mr;
            if (is != closed) ++mismatches;
            ++checked;
        }
    }
    for (int len = 0; len <= 80; ++len) {
        std::vector<unsigned char> b{(unsigned char)OP_2, (unsigned char)len};
        b.insert(b.end(), len, 0x5a);
        const CScript s(b.begin(), b.end());
        std::vector<std::vector<unsigned char>> sol;
        const bool is = Solver(s, sol) == TxoutType::WITNESS_V2_P2MR;
        if (is != (len == 32)) ++mismatches;
        ++checked;
    }
    BOOST_TEST_MESSAGE("B checked=" << checked << " p2mr=" << p2mr << " mismatches=" << mismatches);
    BOOST_CHECK_EQUAL(mismatches, 0U);
}

// Move 5: Solver against the interpreter, which carries its own rule for a P2MR
// program. Empty witness: the interpreter's error tells which rule it applied.
BOOST_AUTO_TEST_CASE(solver_vs_interpreter)
{
    const script_verify_flags flags = STANDARD_SCRIPT_VERIFY_FLAGS | P2MR_SCRIPT_VERIFY_FLAGS;
    size_t disagreements = 0, rows = 0;
    for (int v = 1; v <= 16; ++v) {
        for (size_t len : {2, 20, 31, 32, 33, 40}) {
            for (const bool wrapped : {false, true}) {
                const CScript inner = WitProg(v, Prog(len));
                Spend s = MakeSpend(wrapped ? GetScriptForDestination(ScriptHash(inner)) : inner);
                if (wrapped) s.tx.vin[0].scriptSig = CScript() << std::vector<unsigned char>(inner.begin(), inner.end());
                const CTransaction tx{s.tx};
                PrecomputedTransactionData txdata;
                txdata.Init(tx, {s.prevout}, true);
                ScriptError err;
                VerifyScript(tx.vin[0].scriptSig, s.prevout.scriptPubKey, &tx.vin[0].scriptWitness, flags,
                             TransactionSignatureChecker{&tx, 0, s.prevout.nValue, txdata, MissingDataBehavior::FAIL}, &err);
                // a defined program (Taproot or P2MR) fails an empty witness with WITNESS_EMPTY;
                // an undefined one passes or fails as an upgradable program
                const bool interp_p2mr = (err == SCRIPT_ERR_WITNESS_PROGRAM_WITNESS_EMPTY);
                const std::string it = InnerType(inner);
                const bool solver_p2mr = (it == "witness_v2_p2mr" || it == "witness_v1_taproot");
                ++rows;
                if (!wrapped && interp_p2mr != solver_p2mr) ++disagreements;
                if (v == 2 || v == 1 || v == 3) {
                    BOOST_TEST_MESSAGE("I v=" << v << " len=" << len << " wrapped=" << wrapped << " solver=" << InnerType(inner) << " interpreter=" << ScriptErrorString(err));
                }
            }
        }
    }
    BOOST_TEST_MESSAGE("I rows=" << rows << " native_disagreements=" << disagreements);
    BOOST_CHECK_EQUAL(disagreements, 0U);
}

// Move 10: the same signing calls from 8 threads on one shared provider.
BOOST_AUTO_TEST_CASE(threads)
{
    const CScript p2mr = WitProg(2, Prog(32));
    const CScript p2sh = GetScriptForDestination(ScriptHash(p2mr));
    FlatSigningProvider prov;
    prov.scripts.emplace(CScriptID(p2mr), p2mr);
    const std::string ref_n = Fmt(Produce(prov, MakeSpend(p2mr)));
    const std::string ref_w = Fmt(Produce(prov, MakeSpend(p2sh)));
    std::atomic<size_t> diffs{0}, calls{0};
    std::vector<std::thread> ts;
    for (int t = 0; t < 8; ++t) {
        ts.emplace_back([&] {
            for (int i = 0; i < 2000; ++i) {
                if (Fmt(Produce(prov, MakeSpend(p2mr))) != ref_n) ++diffs;
                if (Fmt(Produce(prov, MakeSpend(p2sh))) != ref_w) ++diffs;
                calls += 2;
            }
        });
    }
    for (auto& th : ts) th.join();
    BOOST_TEST_MESSAGE("T threads=8 calls=" << calls.load() << " differing=" << diffs.load());
    BOOST_CHECK_EQUAL(diffs.load(), 0U);
}


// Port check (FND-050113's pattern): does any sighash type make the node sign a
// P2MR input, native or wrapped?
BOOST_AUTO_TEST_CASE(port_sighash_types)
{
    const CScript p2mr = WitProg(2, Prog(32));
    const CScript p2sh = GetScriptForDestination(ScriptHash(p2mr));
    FlatSigningProvider prov;
    prov.scripts.emplace(CScriptID(p2mr), p2mr);
    size_t signed_inputs = 0, runs = 0;
    for (int ht : {0x00, 0x01, 0x02, 0x03, 0x81, 0x82, 0x83, 0x04, 0xff}) {
        for (const bool wrapped : {false, true}) {
            Spend s = MakeSpend(wrapped ? p2sh : p2mr);
            std::map<COutPoint, Coin> coins;
            coins.emplace(s.tx.vin[0].prevout, Coin(s.prevout, 1, false));
            std::map<int, bilingual_str> errors;
            CMutableTransaction mtx = s.tx;
            SignOptions opts;
            opts.sighash_type = ht;
            const bool ok = SignTransaction(mtx, &prov, coins, opts, errors);
            ++runs;
            const bool any_sig = !mtx.vin[0].scriptWitness.IsNull() ||
                                 (mtx.vin[0].scriptSig.size() > 0 && mtx.vin[0].scriptSig != (CScript() << std::vector<unsigned char>(p2mr.begin(), p2mr.end())));
            if (ok || any_sig) ++signed_inputs;
            BOOST_TEST_MESSAGE("P sighash=0x" << strprintf("%02x", ht) << " wrapped=" << wrapped << " ok=" << ok
                               << " witness_items=" << mtx.vin[0].scriptWitness.stack.size() << " scriptsig=" << HexStr(mtx.vin[0].scriptSig)
                               << " error=" << (errors.count(0) ? errors[0].original : std::string("none")));
        }
    }
    BOOST_TEST_MESSAGE("P runs=" << runs << " signed_or_ok=" << signed_inputs);
    BOOST_CHECK_EQUAL(signed_inputs, 0U);
}

BOOST_AUTO_TEST_SUITE_END()
