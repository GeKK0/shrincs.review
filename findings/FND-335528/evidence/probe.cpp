// Recording checker: wraps the pinned GenericTransactionSignatureChecker, records
// execdata.m_validation_weight_left on entry to each signature method and after it returns,
// and runs the pinned VerifyScript on real signed spends written by gen.py.
#include <script/interpreter.h>
#include <script/script.h>
#include <primitives/transaction.h>
#include <streams.h>
#include <serialize.h>
#include <util/strencodings.h>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

struct Rec { std::string method; int64_t on_entry; int64_t after; bool ok; size_t sig_size; };

class Recording : public DeferringSignatureChecker {
public:
    mutable std::vector<Rec> recs;
    explicit Recording(const BaseSignatureChecker& c) : DeferringSignatureChecker(c) {}
    bool CheckSchnorrSignature(std::span<const unsigned char> sig, std::span<const unsigned char> pk, SigVersion sv, ScriptExecutionData& e, ScriptError* se) const override {
        int64_t in = e.m_validation_weight_left; bool r = m_checker.CheckSchnorrSignature(sig, pk, sv, e, se);
        recs.push_back({"Schnorr", in, e.m_validation_weight_left, r, sig.size()}); return r; }
    bool CheckP521Signature(std::span<const unsigned char> sig, std::span<const unsigned char> pk, SigVersion sv, ScriptExecutionData& e, ScriptError* se) const override {
        int64_t in = e.m_validation_weight_left; bool r = m_checker.CheckP521Signature(sig, pk, sv, e, se);
        recs.push_back({"P521", in, e.m_validation_weight_left, r, sig.size()}); return r; }
    bool CheckShrincsSignature(std::span<const unsigned char> sig, std::span<const unsigned char> pk, SigVersion sv, ScriptExecutionData& e, ScriptError* se) const override {
        int64_t in = e.m_validation_weight_left; bool r = m_checker.CheckShrincsSignature(sig, pk, sv, e, se);
        recs.push_back({"SHRINCS", in, e.m_validation_weight_left, r, sig.size()}); return r; }
};

int main() {
    std::string line;
    const script_verify_flags flags = SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_TAPROOT |
                                      SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_TAPSCRIPT_C2 | SCRIPT_VERIFY_NULLFAIL |
                                      SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE;
    int bad = 0, n = 0;
    while (std::getline(std::cin, line)) {
        std::istringstream ss(line);
        std::string name, txhex, spkhex; int64_t amount, W; size_t lsh, lp;
        if (!(ss >> name >> txhex >> spkhex >> amount >> W >> lsh >> lp)) continue;
        auto txb = ParseHex(txhex);
        DataStream ds{txb};
        CMutableTransaction mtx;
        ds >> TX_WITH_WITNESS(mtx);
        const CTransaction tx{mtx};
        auto spkb = ParseHex(spkhex);
        std::vector<CTxOut> spent{CTxOut(amount, CScript(spkb.begin(), spkb.end()))};
        PrecomputedTransactionData txdata;
        txdata.Init(tx, std::vector<CTxOut>(spent), /*force=*/true);
        TransactionSignatureChecker real(&tx, 0, amount, txdata, MissingDataBehavior::FAIL);
        Recording rec(real);
        ScriptError err;
        const int64_t Wc = ::GetSerializeSize(tx.vin[0].scriptWitness);
        bool ok = VerifyScript(tx.vin[0].scriptSig, spent[0].scriptPubKey, &tx.vin[0].scriptWitness, flags, rec, &err);
        n++;
        std::cout << name << ": VerifyScript=" << ok << " (" << ScriptErrorString(err) << ") W(python)=" << W
                  << " W(GetSerializeSize)=" << Wc << " budget at init W+50=" << W + 50
                  << " sig sizes SHRINCS=" << lsh << " P521=" << lp << "\n";
        for (const auto& r : rec.recs) {
            std::cout << "  " << r.method << " sig " << r.sig_size << " bytes: on entry " << r.on_entry << " = W"
                      << (r.on_entry - W >= 0 ? "+" : "") << (r.on_entry - W) << ", after return " << r.after
                      << ", result " << r.ok << "\n";
        }
        if (!ok || W != Wc) bad++;
    }
    std::cout << n << " spends, " << bad << " failed or with a witness size mismatch\n";
    return bad != 0;
}
