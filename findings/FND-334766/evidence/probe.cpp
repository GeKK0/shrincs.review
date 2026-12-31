// Probe for ASK-033238: do the c2/2swap and c2/2rot rows in pq_script_assets.json
// distinguish the order inside the moved pair?  It includes the pinned
// script/interpreter.cpp (PIN-EXT-ext-hashstone-rest b469e9c9, blob 49112ff9) or one of
// the copies that differ only in the OP_2ROT / OP_2SWAP body, replays the exact rows
// through VerifyScript (the assertion pq_script_assets_tests.cpp makes), and prints the
// C2 stack the leaf leaves.
//
// modes  0 row bytes, row leaf            1 distinct short bytes, row leaf
//        2 all-zero 600-byte item, row leaf
//        3 distinct short bytes, fix leaf  4 row bytes, fix leaf
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

#include <streams.h>
#include <primitives/transaction.h>
#include <script/interpreter.h>
#include <script/script.h>
#include <script/script_error.h>
#include <util/strencodings.h>

#include INTERP_TU
#include "rows.h"

// Leaf scripts that would discriminate, one per row (see "what would fix it" in the record).
// Row 0 (2swap): OP_2SWAP OP_DROP OP_DROP OP_DROP OP_3 OP_EQUAL
// Row 1 (2rot) : OP_2ROT OP_2 OP_EQUAL OP_TOALTSTACK OP_DROP OP_2DROP OP_2DROP OP_FROMALTSTACK
static const char* FIX_SCRIPT[] = {"727575755387", "7152876b756d6d6c"};

static std::string Hex(const std::vector<unsigned char>& v, size_t max_prefix)
{
    static const char* d = "0123456789abcdef";
    std::string s;
    const size_t n = v.size() <= max_prefix ? v.size() : max_prefix;
    for (size_t i = 0; i < n; ++i) { s += d[v[i] >> 4]; s += d[v[i] & 15]; }
    if (v.size() > n) s += "..";
    return s;
}

static std::string Short(const std::vector<unsigned char>& v)
{
    return Hex(v, 4) + "(" + std::to_string(v.size()) + "B)";
}

static script_verify_flags RowFlags()
{
    return SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_DERSIG | SCRIPT_VERIFY_CHECKLOCKTIMEVERIFY |
           SCRIPT_VERIFY_CHECKSEQUENCEVERIFY | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_NULLDUMMY |
           SCRIPT_VERIFY_TAPROOT | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_TAPSCRIPT_C2;
}

static void Dump(const char* label, const std::vector<SharedStackItem>& st)
{
    std::string line;
    for (size_t i = 0; i < st.size(); ++i)
        line += (i ? "," : "") + Short(static_cast<const std::vector<unsigned char>&>(st[i]));
    std::printf("  %-7s size=%zu [%s]\n", label, st.size(), line.c_str());
}

static const char* ModeName(int m)
{
    switch (m) {
    case 0: return "row-bytes";
    case 1: return "distinct";
    case 2: return "zero-big";
    case 3: return "fix+distinct";
    case 4: return "fix+row-bytes";
    }
    return "?";
}

static void Run(int row, int mode)
{
    const size_t nwit = static_cast<size_t>(ROWS_NWIT[row]);
    std::vector<std::vector<unsigned char>> items;
    for (size_t i = 0; i < nwit; ++i) items.push_back(ParseHex(ROWS_WIT[row][i]));
    std::vector<std::vector<unsigned char>> initial(items.begin(), items.end() - 2);
    std::vector<unsigned char> leaf_bytes = items[nwit - 2];
    if (mode >= 3) leaf_bytes = ParseHex(FIX_SCRIPT[row]);
    const CScript leaf(leaf_bytes.begin(), leaf_bytes.end());

    if (mode == 1 || mode == 3) {
        unsigned char b = 2;
        for (auto& it : initial) if (it.size() == 1) it[0] = b++;
    }
    if (mode == 2) {
        initial[0] = std::vector<unsigned char>(initial[0].size(), 0x00);
    }

    std::printf("row %d %-46s mode=%d %-13s leaf=%s\n", row, ROWS_NAME[row], mode, ModeName(mode),
                Hex(leaf_bytes, 16).c_str());

    // VerifyScript, the assertion pq_script_assets_tests.cpp makes.  Modes 3/4 change the leaf,
    // which the real harness would only see after the generator rebuilds the tree; this probe's
    // CheckTapTweak stub accepts any control block, so the commitment check is skipped there.
    if (mode < 3) {
        CMutableTransaction mtx;
        SpanReader{ParseHex(ROWS_TX[row])} >> TX_NO_WITNESS(mtx);
        CTxOut prevout;
        SpanReader{ParseHex(ROWS_PREV[row])} >> prevout;
        const std::vector<CTxOut> prevouts{prevout};
        std::vector<std::vector<unsigned char>> wit_stack = initial;
        wit_stack.push_back(leaf_bytes);
        wit_stack.push_back(items[nwit - 1]);
        mtx.vin[0].scriptWitness = CScriptWitness{wit_stack};
        const CTransaction tx{mtx};
        PrecomputedTransactionData txdata;
        txdata.Init(tx, std::vector<CTxOut>(prevouts));
        GenericTransactionSignatureChecker checker{&tx, 0u, prevouts[0].nValue, txdata, MissingDataBehavior::FAIL};
        ScriptError err = SCRIPT_ERR_OK;
        const bool ok = VerifyScript(CScript{}, prevouts[0].scriptPubKey, &mtx.vin[0].scriptWitness,
                                     RowFlags(), checker, &err);
        std::printf("  verify=%d err=%-2d %s\n", ok ? 1 : 0, static_cast<int>(err), ScriptErrorString(err).c_str());
    }

    // The C2 instantiation ExecuteWitnessScript uses, on the same initial stack.
    std::vector<SharedStackItem> st;
    for (auto& b : initial) st.emplace_back(b);
    ScriptExecutionData execdata;
    execdata.m_validation_weight_left = 1'000'000;
    execdata.m_validation_weight_left_init = true;
    ScriptError e = SCRIPT_ERR_OK;
    BaseSignatureChecker plain;
    const bool acted = EvalScriptImpl(st, leaf, RowFlags(), plain, SigVersion::TAPSCRIPT_C2, execdata, &e);
    const bool verdict = acted && st.size() == 1 && CastToBool(st.back());
    std::printf("  leaf    eval=%d err=%-2d %-20s verdict=%d\n", acted ? 1 : 0, static_cast<int>(e),
                ScriptErrorString(e).c_str(), verdict ? 1 : 0);
    Dump("stack", st);
}

int main()
{
    std::printf("interp_tu=%s\n", INTERP_NAME);
    std::printf("row flags = 0x%016llx\n", static_cast<unsigned long long>(RowFlags().as_int()));
    for (int r = 0; r < ROW_COUNT; ++r) {
        for (int m = 0; m < 5; ++m) Run(r, m);
    }
    return 0;
}
