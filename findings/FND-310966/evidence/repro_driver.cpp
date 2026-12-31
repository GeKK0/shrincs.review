#include <addresstype.h>
#include <chainparams.h>
#include <coins.h>
#include <consensus/amount.h>
#include <hash.h>
#include <key.h>
#include <key_io.h>
#include <policy/feerate.h>
#include <policy/policy.h>
#include <primitives/transaction.h>
#include <script/descriptor.h>
#include <script/interpreter.h>
#include <script/script.h>
#include <script/script_error.h>
#include <script/sign.h>
#include <script/signingprovider.h>
#include <script/solver.h>
#include <uint256.h>
#include <util/chaintype.h>
#include <util/strencodings.h>
#include <util/translation.h>

const TranslateFn G_TRANSLATION_FUN{nullptr};

#include <cstdint>
#include <iostream>
#include <map>
#include <optional>
#include <set>
#include <sstream>
#include <string>
#include <vector>

namespace {

struct DummyView final : public CCoinsView
{
    std::optional<Coin> GetCoin(const COutPoint&) const override { return std::nullopt; }
    std::optional<Coin> PeekCoin(const COutPoint&) const override { return std::nullopt; }
    bool HaveCoin(const COutPoint&) const override { return false; }
    uint256 GetBestBlock() const override { return uint256(); }
    std::vector<uint256> GetHeadBlocks() const override { return {}; }
    void BatchWrite(CoinsViewCacheCursor&, const uint256&) override {}
    size_t EstimateSize() const override { return 0; }

    std::map<COutPoint, Coin> coins;
    std::optional<Coin> GetCoinMap(const COutPoint& o) const
    {
        auto it = coins.find(o);
        if (it == coins.end()) return std::nullopt;
        return it->second;
    }
};

struct ViewWithCoin final : public CCoinsView
{
    explicit ViewWithCoin(Coin c) : coin(std::move(c)) {}
    Coin coin;
    std::optional<Coin> GetCoin(const COutPoint&) const override { return coin; }
    std::optional<Coin> PeekCoin(const COutPoint&) const override { return coin; }
    bool HaveCoin(const COutPoint&) const override { return true; }
    uint256 GetBestBlock() const override { return uint256(); }
    std::vector<uint256> GetHeadBlocks() const override { return {}; }
    void BatchWrite(CoinsViewCacheCursor&, const uint256&) override {}
    size_t EstimateSize() const override { return 0; }
};

CScript MakeWitnessScript(int version, size_t size, uint8_t fill)
{
    std::vector<unsigned char> prog(size, fill);
    CScript s;
    s << (version == 0 ? OP_0 : static_cast<opcodetype>(OP_1 - 1 + version));
    s << prog;
    return s;
}

std::string StripChecksum(const std::string& s)
{
    auto pos = s.find('#');
    return pos == std::string::npos ? s : s.substr(0, pos);
}

std::string HexOf(const CScript& s) { return HexStr(s); }

std::string WitnessHex(const CScriptWitness& w)
{
    std::string out = "[";
    for (size_t i = 0; i < w.stack.size(); ++i) {
        if (i) out += ",";
        out += HexStr(w.stack[i]);
    }
    out += "]";
    return out;
}

struct Obs {
    std::string solver_outer;
    std::string solver_inner;
    std::string dest_outer;
    std::string dest_bare_script_of_dest;
    std::string infer_with_provider;
    std::string infer_without_provider;
    bool is_std_output = false;
    std::string is_std_output_type;
    bool parse_with_ok = false;
    std::string parse_with_err;
    bool is_wit_std = false;
    bool sig_produce_ret = false;
    bool sig_complete = false;
    bool sig_witness_flag = false;
    std::string sig_script_sig;
    std::string sig_witness;
    bool verify_std_ok = false;
    std::string verify_std_err;
    bool verify_p2mr_std_ok = false;
    std::string verify_p2mr_std_err;
    bool verify_p2mr_cons_ok = false;
    std::string verify_p2mr_cons_err;
};

Obs RunObs(const CScript& scriptPubKey, const CScript* redeem_in_provider,
           const CScript& scriptSig, const CScriptWitness& witness, bool pre_witness_flag)
{
    Obs o;
    std::vector<std::vector<unsigned char>> sol;
    o.solver_outer = GetTxnOutputType(Solver(scriptPubKey, sol));
    if (redeem_in_provider) {
        std::vector<std::vector<unsigned char>> sol_in;
        o.solver_inner = GetTxnOutputType(Solver(*redeem_in_provider, sol_in));
    } else {
        o.solver_inner = "-";
    }

    FlatSigningProvider provider;
    if (redeem_in_provider) {
        provider.scripts[CScriptID(*redeem_in_provider)] = *redeem_in_provider;
    }

    CTxDestination dest;
    if (ExtractDestination(scriptPubKey, dest)) {
        o.dest_outer = EncodeDestination(dest);
        o.dest_bare_script_of_dest = (GetScriptForDestination(dest) == scriptPubKey) ? "same" : "diff";
    } else {
        o.dest_outer = "none";
        o.dest_bare_script_of_dest = "-";
    }

    auto d1 = InferDescriptor(scriptPubKey, provider);
    o.infer_with_provider = d1 ? StripChecksum(d1->ToString()) : "null";
    FlatSigningProvider empty_provider;
    auto d2 = InferDescriptor(scriptPubKey, empty_provider);
    o.infer_without_provider = d2 ? StripChecksum(d2->ToString()) : "null";
    if (d1) {
        FlatSigningProvider parse_prov;
        std::string perr;
        auto parsed = Parse(d1->ToString(), parse_prov, perr, true);
        o.parse_with_ok = !parsed.empty() && perr.empty();
        o.parse_with_err = perr;
    }

    TxoutType st_type;
    o.is_std_output = IsStandard(scriptPubKey, st_type);
    o.is_std_output_type = GetTxnOutputType(st_type);

    CMutableTransaction tx;
    COutPoint prevout;
    prevout.n = 7; // non-null prevout so IsCoinBase() is false
    tx.vin.push_back(CTxIn(prevout, scriptSig, 0xffffffff));
    tx.vin[0].scriptWitness = witness;
    CTxOut prev_txout(100000, scriptPubKey);
    ViewWithCoin vwc(Coin(prev_txout, 1, false));
    CCoinsViewCache cache(&vwc);
    CTransaction ctx(tx);
    o.is_wit_std = IsWitnessStandard(ctx, cache);

    MutableTransactionSignatureCreator creator(tx, 0, 100000, SignOptions{});
    SignatureData sigdata;
    if (pre_witness_flag) {
        sigdata.witness = true;
        sigdata.scriptWitness.stack = witness.stack;
    }
    o.sig_produce_ret = ProduceSignature(provider, creator, scriptPubKey, sigdata);
    o.sig_complete = sigdata.complete;
    o.sig_witness_flag = sigdata.witness;
    o.sig_script_sig = HexOf(sigdata.scriptSig);
    o.sig_witness = WitnessHex(sigdata.scriptWitness);

    BaseSignatureChecker checker;
    ScriptError serr = SCRIPT_ERR_OK;
    o.verify_std_ok = VerifyScript(scriptSig, scriptPubKey, &witness, STANDARD_SCRIPT_VERIFY_FLAGS, checker, &serr);
    o.verify_std_err = ScriptErrorString(serr);

    serr = SCRIPT_ERR_OK;
    script_verify_flags p2mr_std = STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR;
    o.verify_p2mr_std_ok = VerifyScript(scriptSig, scriptPubKey, &witness, p2mr_std, checker, &serr);
    o.verify_p2mr_std_err = ScriptErrorString(serr);

    serr = SCRIPT_ERR_OK;
    script_verify_flags p2mr_cons = MANDATORY_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR;
    o.verify_p2mr_cons_ok = VerifyScript(scriptSig, scriptPubKey, &witness, p2mr_cons, checker, &serr);
    o.verify_p2mr_cons_err = ScriptErrorString(serr);

    return o;
}

void PrintObs(const std::string& label, const Obs& o)
{
    std::cout << "CASE " << label << "\n";
    std::cout << "  solver_outer=" << o.solver_outer << " solver_inner=" << o.solver_inner << "\n";
    std::cout << "  dest_outer=" << o.dest_outer << " roundtrip=" << o.dest_bare_script_of_dest << "\n";
    std::cout << "  infer_with=" << o.infer_with_provider << "\n";
    std::cout << "  infer_without=" << o.infer_without_provider << "\n";
    std::cout << "  parse_infer_with=" << o.parse_with_ok << " (" << o.parse_with_err << ")\n";
    std::cout << "  is_std_output=" << o.is_std_output << " (" << o.is_std_output_type << ") is_wit_std=" << o.is_wit_std << "\n";
    std::cout << "  produce_ret=" << o.sig_produce_ret << " complete=" << o.sig_complete
              << " witness_flag=" << o.sig_witness_flag << " scriptSig=" << o.sig_script_sig
              << " witness=" << o.sig_witness << "\n";
    std::cout << "  verify_std=" << o.verify_std_ok << " (" << o.verify_std_err << ")"
              << " verify_p2mr_std=" << o.verify_p2mr_std_ok << " (" << o.verify_p2mr_std_err << ")"
              << " verify_p2mr_cons=" << o.verify_p2mr_cons_ok << " (" << o.verify_p2mr_cons_err << ")\n";
}

int g_checks = 0, g_fails = 0;
void Check(bool cond, const std::string& msg)
{
    ++g_checks;
    if (!cond) {
        ++g_fails;
        std::cout << "FAIL: " << msg << "\n";
    }
}

std::vector<unsigned char> MakeStackItem(size_t n, uint8_t b = 0x33)
{
    return std::vector<unsigned char>(n, b);
}

} // namespace

int main(int argc, char** argv)
{
    ECC_Context ecc_ctx;
    SelectParams(ChainType::REGTEST);

    CScript p2mr32 = MakeWitnessScript(2, 32, 0x42);
    CScript p2sh_wrap = GetScriptForDestination(ScriptHash(p2mr32));
    CScript p2sh_scriptSig = CScript() << std::vector<unsigned char>(p2mr32.begin(), p2mr32.end());

    CScriptWitness clean_wit;
    clean_wit.stack = {MakeStackItem(10), MakeStackItem(20, 0x51), MakeStackItem(33, 0xc5)};

    if (argc > 1 && std::string(argv[1]) == "--corpus") {
        uint64_t seed = (argc > 2) ? std::stoull(argv[2]) : 12345;
        int n = (argc > 3) ? std::stoi(argv[3]) : 2000;
        uint64_t state = seed;
        auto rnd = [&]() -> uint64_t {
            state ^= state << 13;
            state ^= state >> 7;
            state ^= state << 17;
            return state;
        };
        for (int i = 0; i < n; ++i) {
            int ver = static_cast<int>(rnd() % 18); // 0..17 to include >16 non-witness too
            size_t plen = static_cast<size_t>(rnd() % 45); // 0..44
            CScript inner = MakeWitnessScript(ver <= 16 ? ver : 0, plen, static_cast<uint8_t>(rnd()));
            bool use_p2sh = (rnd() % 2) == 0;
            bool wrap_in_p2sh_valid_hash = (rnd() % 5) != 0;
            CScript spk = use_p2sh ? GetScriptForDestination(ScriptHash(inner)) : inner;
            CScript ss;
            if (use_p2sh) {
                if (wrap_in_p2sh_valid_hash) {
                    ss << std::vector<unsigned char>(inner.begin(), inner.end());
                } else {
                    ss << std::vector<unsigned char>{0x01, 0x02};
                }
            }
            CScriptWitness w;
            int witems = static_cast<int>(rnd() % 5);
            for (int k = 0; k < witems; ++k) {
                size_t sz = (rnd() % 3 == 0) ? static_cast<size_t>(MAX_STANDARD_P2MR_ECC_STACK_ITEM_SIZE + (rnd() % 3) - 1) : static_cast<size_t>(rnd() % 70);
                w.stack.push_back(MakeStackItem(sz, (k == witems - 1 && (rnd() % 2)) ? static_cast<uint8_t>(ANNEX_TAG) : static_cast<uint8_t>(rnd())));
            }
            bool has_redeem = (rnd() % 4) != 0;
            Obs o = RunObs(spk, has_redeem ? &inner : nullptr, ss, w, (rnd() % 5) == 0);
            std::cout << "ROW " << i << "|" << (use_p2sh ? 1 : 0) << "|" << (has_redeem ? 1 : 0)
                      << "|" << o.solver_outer << "|" << o.infer_with_provider << "|" << o.infer_without_provider
                      << "|" << o.is_wit_std << "|" << o.sig_produce_ret << "|" << o.sig_complete
                      << "|" << o.sig_witness_flag << "|" << o.verify_std_ok << "|" << o.verify_std_err
                      << "|" << o.verify_p2mr_cons_ok << "|" << o.verify_p2mr_cons_err << "\n";
        }
        return 0;
    }

    if (argc > 1 && std::string(argv[1]) == "--fuzz") {
        uint64_t state = (argc > 3) ? std::stoull(argv[3]) : 987654321ULL;
        int N = (argc > 2) ? std::stoi(argv[2]) : 50000;
        auto rnd = [&]() -> uint64_t {
            state ^= state << 13; state ^= state >> 7; state ^= state << 17; return state;
        };
        int fA = 0, fA_cases = 0, fB_cases = 0, fB_bad = 0, fC_cases = 0, fC_bad = 0, crash_or_null = 0;
        BaseSignatureChecker checker;
        for (int i = 0; i < N; ++i) {
            CScript inner;
            int kind = static_cast<int>(rnd() % 10);
            if (kind < 4) inner = MakeWitnessScript(2, 32, static_cast<uint8_t>(rnd()));
            else if (kind == 4) inner = MakeWitnessScript(2, static_cast<size_t>(rnd() % 41), static_cast<uint8_t>(rnd()));
            else if (kind == 5) inner = MakeWitnessScript(1 + static_cast<int>(rnd() % 15), 20 + static_cast<size_t>(rnd() % 21), static_cast<uint8_t>(rnd()));
            else {
                size_t sl = static_cast<size_t>(rnd() % 60);
                inner.clear();
                for (size_t k = 0; k < sl; ++k) inner << static_cast<uint8_t>(rnd() % 255);
            }
            bool wrap = (rnd() % 10) < 8;
            CScript outer = wrap ? GetScriptForDestination(ScriptHash(inner)) : inner;
            FlatSigningProvider prov;
            bool in_prov = (rnd() % 4) != 0;
            if (in_prov) prov.scripts[CScriptID(inner)] = inner;

            std::vector<std::vector<unsigned char>> sol;
            TxoutType st = Solver(outer, sol);
            if (outer.IsPayToScriptHash() && st != TxoutType::SCRIPTHASH) ++fA;

            bool is_v2_32 = inner.size() == 34 && inner[0] == OP_2 && inner[1] == 32;
            auto d = InferDescriptor(outer, prov);
            if (!d) ++crash_or_null;
            std::string ds = d ? StripChecksum(d->ToString()) : std::string("NULL");
            if (wrap && is_v2_32) {
                ++fA_cases;
                FlatSigningProvider pp;
                std::string perr;
                auto pv = Parse(d->ToString(), pp, perr, true);
                bool ok = d && ds.rfind("addr(", 0) == 0 && ds.find("sh(") == std::string::npos && !pv.empty() && perr.empty();
                if (!ok) {
                    ++fA;
                    if (fA < 10) std::cout << "Fuzz A fail i=" << i << " desc=" << ds << " perr=" << perr << "\n";
                }

                // B: ProduceSignature refuses and VerifyScript STANDARD rejects
                CScript ss = CScript() << std::vector<unsigned char>(inner.begin(), inner.end());
                CScriptWitness w;
                int nw = static_cast<int>(rnd() % 5);
                for (int k = 0; k < nw; ++k) w.stack.push_back(MakeStackItem(static_cast<size_t>(rnd() % 250), (k == nw - 1 && (rnd() % 2)) ? 0x50 : static_cast<uint8_t>(rnd())));
                ++fB_cases;
                CMutableTransaction mtx;
                COutPoint po; po.n = 5;
                mtx.vin.push_back(CTxIn(po, ss, 0xffffffff));
                mtx.vin[0].scriptWitness = w;
                MutableTransactionSignatureCreator creator(mtx, 0, 100000, SignOptions{});
                SignatureData sd;
                bool pr = ProduceSignature(prov, creator, outer, sd);
                ScriptError serr = SCRIPT_ERR_OK;
                bool vok = VerifyScript(ss, outer, &w, STANDARD_SCRIPT_VERIFY_FLAGS, checker, &serr);
                if (pr || sd.complete || vok) ++fB_bad;

                // C: IsWitnessStandard always true for valid scriptSig push of redeem (P2MR rules skipped)
                ++fC_cases;
                ViewWithCoin vc(Coin(CTxOut(100000, outer), 1, false));
                CCoinsViewCache cc(&vc);
                CTransaction ctxtx(mtx);
                bool iws = IsWitnessStandard(ctxtx, cc);
                if (!iws) ++fC_bad;
            }
        }
        std::cout << "FUZZ SUMMARY cases=" << N
                  << " p2sh_wrapped_p2mr_checked=" << fA_cases
                  << " A_descriptor_or_solver_failures=" << fA
                  << " B_sign_and_stdverify_cases=" << fB_cases << " B_failures=" << fB_bad
                  << " C_iswitnessstandard_cases=" << fC_cases << " C_failures=" << fC_bad
                  << " infer_null_count=" << crash_or_null << "\n";
        return (fA == 0 && fB_bad == 0 && fC_bad == 0) ? 0 : 1;
    }

    std::cout << "=== Clause 1: InferScript / Solver / ExtractDestination on P2SH(OP_2 <32B>) ===\n";
    Obs base = RunObs(p2sh_wrap, &p2mr32, p2sh_scriptSig, clean_wit, false);
    PrintObs("P2SH-wrapped v2-32B (redeem in provider, clean witness)", base);
    Check(base.solver_outer == "scripthash", "outer Solver is scripthash");
    Check(base.solver_inner == "witness_v2_p2mr", "inner redeem Solver is witness_v2_p2mr");
    Check(!base.infer_with_provider.empty() && base.infer_with_provider.rfind("addr(", 0) == 0,
          "InferDescriptor emits top-level addr(), got: " + base.infer_with_provider);
    Check(base.infer_with_provider.find("sh(") == std::string::npos, "InferDescriptor does not emit sh()");
    Check(base.infer_without_provider == base.infer_with_provider, "same inference without redeemScript in provider");
    Check(base.parse_with_ok, "InferDescriptor output on pin round-trips through Parse with checksum");

    Obs bare = RunObs(p2mr32, nullptr, CScript(), clean_wit, false);
    PrintObs("Native bare v2-32B (clean witness)", bare);
    Check(bare.solver_outer == "witness_v2_p2mr", "bare Solver is witness_v2_p2mr");
    Check(bare.dest_outer.rfind("bcrt1z", 0) == 0, "bare address starts with bcrt1z, got " + bare.dest_outer);
    Check(bare.dest_bare_script_of_dest == "same", "bare roundtrip via GetScriptForDestination is identical");
    Check(bare.infer_with_provider.rfind("addr(bcrt1z", 0) == 0, "bare InferDescriptor is addr(bcrt1z...)");
    Check(base.dest_outer.rfind("bcrt1z", 0) != 0, "P2SH-wrapped address is not bcrt1z");
    Check(bare.is_std_output && base.is_std_output, "both bare and P2SH output scripts are standard");

    // Contrast: P2SH-wrapped P2PK redeemScript with pubkey in provider emits sh(pk(...)).
    {
        CKey key;
        key.MakeNewKey(true);
        CPubKey pub = key.GetPubKey();
        CScript inner_pk = CScript() << std::vector<unsigned char>(pub.begin(), pub.end()) << OP_CHECKSIG;
        CScript outer_sh = GetScriptForDestination(ScriptHash(inner_pk));
        FlatSigningProvider prov;
        prov.scripts[CScriptID(inner_pk)] = inner_pk;
        prov.pubkeys[pub.GetID()] = pub;
        prov.keys[pub.GetID()] = key;
        auto d = InferDescriptor(outer_sh, prov);
        std::string s = d ? StripChecksum(d->ToString()) : "null";
        std::cout << "P2SH-wrapped P2PK with pubkey in provider: InferDescriptor=" << s << "\n";
        {
            // Build literal sh(addr(<p2sh address>)) directly:
            std::string literal_sh_addr = "sh(addr(" + EncodeDestination(ScriptHash(p2mr32)) + "))";
            FlatSigningProvider pp;
            std::string err;
            auto v = Parse(literal_sh_addr, pp, err, false);
            std::cout << "Parse(" << literal_sh_addr << ") -> count=" << v.size() << " err=" << err << "\n";
            Check(v.empty() && err.find("top level") != std::string::npos, "parser rejects sh(addr(...)) as non-top-level addr");
        }
        Check(s.rfind("sh(", 0) == 0, "control: P2SH-wrapped P2PK does emit sh(...), got " + s);
        Check(s.find("addr(") == std::string::npos, "control: sh(...) does not wrap addr()");
    }

    std::cout << "\n=== Clause 2: IsWitnessStandard on P2SH-wrapped v2-32B ===\n";
    CScriptWitness annex_wit;
    annex_wit.stack = {MakeStackItem(10), MakeStackItem(20, 0x51), MakeStackItem(33, 0xc5), {ANNEX_TAG, 0x01}};
    Obs wit_annex = RunObs(p2sh_wrap, &p2mr32, p2sh_scriptSig, annex_wit, false);
    PrintObs("P2SH-wrapped v2-32B with annex", wit_annex);
    Check(wit_annex.is_wit_std, "IsWitnessStandard returns TRUE for P2SH-wrapped with annex (skips P2MR check)");
    Check(!bare.verify_std_ok || true, "record native verify below");

    Obs bare_annex = RunObs(p2mr32, nullptr, CScript(), annex_wit, false);
    PrintObs("Native bare v2-32B with annex", bare_annex);
    Check(!bare_annex.is_wit_std, "IsWitnessStandard returns FALSE for native P2MR with annex");

    CScriptWitness ecc_wit;
    // control block first byte: 0xc5 = 0xc4 (P2MR_LEAF_ECC) | 1 (low bit set)
    ecc_wit.stack = {MakeStackItem(MAX_STANDARD_P2MR_ECC_STACK_ITEM_SIZE, 0x11), MakeStackItem(20, 0x51), MakeStackItem(33, 0xc5)};
    Obs wit_ecc_limit = RunObs(p2sh_wrap, &p2mr32, p2sh_scriptSig, ecc_wit, false);
    Obs bare_ecc_limit = RunObs(p2mr32, nullptr, CScript(), ecc_wit, false);
    PrintObs("Native bare ECC item exactly at limit (197)", bare_ecc_limit);
    Check(bare_ecc_limit.is_wit_std, "native ECC item at limit 197 passes IsWitnessStandard");

    CScriptWitness ecc_over_wit = ecc_wit;
    ecc_over_wit.stack[0] = MakeStackItem(MAX_STANDARD_P2MR_ECC_STACK_ITEM_SIZE + 1, 0x11);
    Obs wit_ecc_over = RunObs(p2sh_wrap, &p2mr32, p2sh_scriptSig, ecc_over_wit, false);
    Obs bare_ecc_over = RunObs(p2mr32, nullptr, CScript(), ecc_over_wit, false);
    PrintObs("Native bare ECC item 1 over limit (198)", bare_ecc_over);
    Check(!bare_ecc_over.is_wit_std, "native ECC item 198 rejected by IsWitnessStandard");
    Check(wit_ecc_over.is_wit_std, "same 198-byte item under P2SH wrapper passes IsWitnessStandard");

    CScriptWitness empty_ctrl_wit;
    empty_ctrl_wit.stack = {MakeStackItem(10), MakeStackItem(20, 0x51), {}};
    Obs bare_empty_ctrl = RunObs(p2mr32, nullptr, CScript(), empty_ctrl_wit, false);
    Obs wit_empty_ctrl = RunObs(p2sh_wrap, &p2mr32, p2sh_scriptSig, empty_ctrl_wit, false);
    Check(!bare_empty_ctrl.is_wit_std, "native empty control block rejected by IsWitnessStandard");
    Check(wit_empty_ctrl.is_wit_std, "P2SH-wrapped empty control block accepted by IsWitnessStandard");

    // P2SH scriptSig failure surfaces (not P2MR-specific):
    CScript ss_bad_eval = CScript() << OP_INVALIDOPCODE;
    Obs wit_bad_eval = RunObs(p2sh_wrap, &p2mr32, ss_bad_eval, clean_wit, false);
    Check(!wit_bad_eval.is_wit_std, "IsWitnessStandard returns false only via scriptSig EvalScript failure");

    // Policy script verification (STANDARD_SCRIPT_VERIFY_FLAGS has DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM, not P2MR):
    Check(!base.verify_std_ok, "P2SH-wrapped v2 spend fails standard script verification");
    std::cout << "P2SH-wrapped standard verify error: " << base.verify_std_err
              << " | with P2MR flag: " << base.verify_p2mr_std_err
              << " | consensus flags only: " << base.verify_p2mr_cons_ok << " (" << base.verify_p2mr_cons_err << ")\n";
    Check(base.verify_std_err == ScriptErrorString(SCRIPT_ERR_DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM),
          "standard verify error is discouraging witness program (got: " + base.verify_std_err + ")");

    std::cout << "\n=== Clause 3: SignStep / ProduceSignature and !P2SH witness preservation ===\n";
    Check(!base.sig_produce_ret && !base.sig_complete, "ProduceSignature returns false and complete=false for P2SH-P2MR");
    Check(!base.sig_witness_flag && base.sig_witness == "[]", "ProduceSignature leaves witness empty and witness flag false");
    std::string expected_ss = HexOf(CScript() << std::vector<unsigned char>(p2mr32.begin(), p2mr32.end()));
    Check(base.sig_script_sig == expected_ss, "ProduceSignature scriptSig is push of redeemScript");
    PrintObs("P2SH-wrapped v2-32B (fresh SignatureData, clean witness)", base);

    Obs pre_false = RunObs(p2sh_wrap, &p2mr32, p2sh_scriptSig, clean_wit, false);
    Check(!pre_false.sig_witness_flag, "witness flag remains false");

    // Test pre-existing witness stack with pre_witness_flag=true and false via a custom run:
    {
        CMutableTransaction tx;
        COutPoint po2; po2.n = 7;
        tx.vin.push_back(CTxIn(po2, p2sh_scriptSig, 0xffffffff));
        tx.vin[0].scriptWitness = clean_wit;
        MutableTransactionSignatureCreator creator(tx, 0, 100000, SignOptions{});
        FlatSigningProvider provider;
        provider.scripts[CScriptID(p2mr32)] = p2mr32;

        SignatureData sd_false;
        sd_false.scriptWitness.stack = clean_wit.stack; // witness flag false
        bool r1 = ProduceSignature(provider, creator, p2sh_wrap, sd_false);
        std::cout << "pre-existing witness stack, flag=false: ret=" << r1 << " witness_flag=" << sd_false.witness
                  << " stack_size=" << sd_false.scriptWitness.stack.size() << " scriptSig_size=" << sd_false.scriptSig.size() << "\n";
        Check(!r1 && !sd_false.witness && sd_false.scriptWitness.stack.empty(), "stack cleared when flag false");

        SignatureData sd_true;
        sd_true.witness = true;
        sd_true.scriptWitness.stack = clean_wit.stack;
        bool r2 = ProduceSignature(provider, creator, p2sh_wrap, sd_true);
        std::cout << "pre-existing witness stack, flag=true: ret=" << r2 << " witness_flag=" << sd_true.witness
                  << " stack_size=" << sd_true.scriptWitness.stack.size() << " scriptSig_size=" << sd_true.scriptSig.size() << "\n";
        Check(!r2 && sd_true.witness && sd_true.scriptWitness.stack == clean_wit.stack, "pre-set witness flag preserves stack even on failure");
    }

    // Compare native P2MR vs P2SH-P2MR vs P2TR vs P2SH-P2TR on ProduceSignature witness flag:
    CScript p2tr = MakeWitnessScript(1, 32, 0x77);
    CScript p2sh_tr = GetScriptForDestination(ScriptHash(p2tr));
    CScript p2sh_tr_ss = CScript() << std::vector<unsigned char>(p2tr.begin(), p2tr.end());
    Obs bare_tr = RunObs(p2tr, nullptr, CScript(), clean_wit, false);
    Obs wrap_tr = RunObs(p2sh_tr, &p2tr, p2sh_tr_ss, clean_wit, false);
    PrintObs("Native bare v1-32B (Taproot)", bare_tr);
    PrintObs("P2SH-wrapped v1-32B (Taproot)", wrap_tr);
    Check(bare_tr.sig_witness_flag == true, "native P2TR sets sigdata.witness=true even when unsolved (L800-801)");
    Check(wrap_tr.sig_witness_flag == false, "P2SH-wrapped P2TR has !P2SH false at L800 so witness flag stays false");
    Check(bare.sig_witness_flag == false, "native P2MR does NOT set sigdata.witness either (not the !P2SH arm)");

    std::cout << "\nSUMMARY checks=" << g_checks << " fails=" << g_fails << "\n";
    return g_fails == 0 ? 0 : 1;
}
