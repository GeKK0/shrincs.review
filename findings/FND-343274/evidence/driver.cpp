// The draft's 200 rows, run through the pinned node's own interpreter.
//
// The node's src/test/pq_script_assets_tests.cpp runs rows of this shape against VerifyScript;
// this driver does the same for a file named on the command line, so that the draft's vectors can
// be put to the implementation and so that a changed interpreter can be measured against them. It
// prints one line per row and a tally, and its exit status is 0 only if every row agreed with its
// own expectation.
//
// Written from the row format the draft documents (tx, prevouts, index, flags, success or failure
// with scriptSig and witness, error, requires) and from the public interpreter API; the flag names
// are parsed here rather than taken from the test binary, which does not export its parser.

#include <core_io.h>
#include <policy/policy.h>
#include <primitives/transaction.h>
#include <script/interpreter.h>
#include <script/script.h>
#include <script/script_error.h>
#include <streams.h>
#include <univalue.h>
#include <util/strencodings.h>

#include <cstdio>
#include <fstream>
#include <functional>
#include <map>
#include <sstream>
#include <string>
#include <vector>

const std::function<std::string(const char*)> G_TRANSLATION_FUN{nullptr};

namespace {

const std::map<std::string, script_verify_flags> FLAG_NAMES{
    {"NONE", SCRIPT_VERIFY_NONE},
    {"P2SH", SCRIPT_VERIFY_P2SH},
    {"STRICTENC", SCRIPT_VERIFY_STRICTENC},
    {"DERSIG", SCRIPT_VERIFY_DERSIG},
    {"LOW_S", SCRIPT_VERIFY_LOW_S},
    {"NULLDUMMY", SCRIPT_VERIFY_NULLDUMMY},
    {"SIGPUSHONLY", SCRIPT_VERIFY_SIGPUSHONLY},
    {"MINIMALDATA", SCRIPT_VERIFY_MINIMALDATA},
    {"DISCOURAGE_UPGRADABLE_NOPS", SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_NOPS},
    {"CLEANSTACK", SCRIPT_VERIFY_CLEANSTACK},
    {"MINIMALIF", SCRIPT_VERIFY_MINIMALIF},
    {"NULLFAIL", SCRIPT_VERIFY_NULLFAIL},
    {"CHECKLOCKTIMEVERIFY", SCRIPT_VERIFY_CHECKLOCKTIMEVERIFY},
    {"CHECKSEQUENCEVERIFY", SCRIPT_VERIFY_CHECKSEQUENCEVERIFY},
    {"WITNESS", SCRIPT_VERIFY_WITNESS},
    {"DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM", SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM},
    {"WITNESS_PUBKEYTYPE", SCRIPT_VERIFY_WITNESS_PUBKEYTYPE},
    {"CONST_SCRIPTCODE", SCRIPT_VERIFY_CONST_SCRIPTCODE},
    {"TAPROOT", SCRIPT_VERIFY_TAPROOT},
    {"DISCOURAGE_UPGRADABLE_PUBKEYTYPE", SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE},
    {"DISCOURAGE_UPGRADABLE_TAPROOT_VERSION", SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_TAPROOT_VERSION},
    {"DISCOURAGE_OP_SUCCESS", SCRIPT_VERIFY_DISCOURAGE_OP_SUCCESS},
    {"P2MR", SCRIPT_VERIFY_P2MR},
    {"TAPSCRIPT_C2", SCRIPT_VERIFY_TAPSCRIPT_C2},
};

script_verify_flags ParseFlags(const std::string& text, bool& ok)
{
    script_verify_flags flags{SCRIPT_VERIFY_NONE};
    std::stringstream in{text};
    std::string name;
    while (std::getline(in, name, ',')) {
        if (name.empty()) continue;
        const auto it{FLAG_NAMES.find(name)};
        if (it == FLAG_NAMES.end()) {
            std::fprintf(stderr, "unknown flag name: %s\n", name.c_str());
            ok = false;
            continue;
        }
        flags |= it->second;
    }
    return flags;
}

struct Outcome {
    bool accepted;
    std::string error;
};

Outcome Run(const UniValue& spend, CMutableTransaction mtx, const std::vector<CTxOut>& prevouts,
            size_t idx, script_verify_flags flags)
{
    const auto script_sig{ParseHex(spend["scriptSig"].get_str())};
    mtx.vin[idx].scriptSig = CScript(script_sig.begin(), script_sig.end());
    std::vector<std::vector<unsigned char>> stack;
    for (const UniValue& item : spend["witness"].getValues()) {
        stack.push_back(ParseHex(item.get_str()));
    }
    mtx.vin[idx].scriptWitness = CScriptWitness{stack};
    const CTransaction tx{mtx};
    PrecomputedTransactionData txdata;
    txdata.Init(tx, std::vector<CTxOut>(prevouts));
    // The plain checker, not the caching one: the signature cache lives outside the consensus
    // library, and a cache would in any case hide a second verification of the same signature.
    const TransactionSignatureChecker checker{&tx, static_cast<unsigned>(idx),
                                              prevouts[idx].nValue, txdata,
                                              MissingDataBehavior::ASSERT_FAIL};
    ScriptError err{SCRIPT_ERR_UNKNOWN_ERROR};
    const bool ok{VerifyScript(tx.vin[idx].scriptSig, prevouts[idx].scriptPubKey,
                               &tx.vin[idx].scriptWitness, flags, checker, &err)};
    return {ok, ok ? std::string{} : ScriptErrorString(err)};
}

} // namespace

int main(int argc, char** argv)
{
    if (argc < 2) {
        std::fprintf(stderr, "usage: driver <vectors.json> [--quiet] [--rows a,b,c]\n");
        return 2;
    }
    bool quiet{false};
    std::string only;
    for (int i = 2; i < argc; ++i) {
        const std::string arg{argv[i]};
        if (arg == "--quiet") quiet = true;
        if (arg == "--rows" && i + 1 < argc) only = argv[++i];
    }
    std::ifstream in{argv[1]};
    if (!in) {
        std::fprintf(stderr, "cannot read %s\n", argv[1]);
        return 2;
    }
    std::stringstream buffer;
    buffer << in.rdbuf();
    UniValue rows;
    if (!rows.read(buffer.str()) || !rows.isArray()) {
        std::fprintf(stderr, "%s is not a JSON array\n", argv[1]);
        return 2;
    }

    size_t checked{0}, agreed{0}, disagreed{0};
    std::map<std::string, size_t> errors;
    bool flags_ok{true};
    size_t index{0};
    for (const UniValue& row : rows.getValues()) {
        const size_t row_number{index++};
        if (!only.empty()) {
            const std::string needle{"," + std::to_string(row_number) + ","};
            if (("," + only + ",").find(needle) == std::string::npos) continue;
        }
        const std::string comment{row["comment"].get_str()};
        CMutableTransaction mtx;
        SpanReader{ParseHex(row["tx"].get_str())} >> TX_NO_WITNESS(mtx);
        std::vector<CTxOut> prevouts;
        for (const UniValue& p : row["prevouts"].getValues()) {
            CTxOut txout;
            SpanReader{ParseHex(p.get_str())} >> txout;
            prevouts.push_back(txout);
        }
        const size_t idx{static_cast<size_t>(row["index"].getInt<int64_t>())};
        const script_verify_flags flags{ParseFlags(row["flags"].get_str(), flags_ok)};
        const bool expect_success{row.exists("success")};
        const UniValue& spend{expect_success ? row["success"] : row["failure"]};
        const std::string expected_error{expect_success ? std::string{}
                                                        : row["error"].get_str()};

        const Outcome got{Run(spend, mtx, prevouts, idx, flags)};
        const bool as_expected{got.accepted == expect_success
                               && (expect_success || got.error == expected_error)};
        checked++;
        agreed += as_expected;
        disagreed += !as_expected;
        errors[got.accepted ? std::string{"accepted"} : got.error]++;
        if (!as_expected || !quiet) {
            std::printf("  row %-4zu %-9s %-58s %s\n", row_number,
                        as_expected ? "agrees" : "DIFFERS",
                        (got.accepted ? std::string{"accepted"} : got.error).c_str(),
                        comment.substr(0, 58).c_str());
        }
    }
    std::printf("\n  rows checked: %zu, agreeing with their own expectation: %zu, differing: %zu\n",
                checked, agreed, disagreed);
    for (const auto& [what, count] : errors) {
        std::printf("    %-58s %zu\n", what.c_str(), count);
    }
    if (!flags_ok) {
        std::printf("  at least one flag name was not understood; see standard error\n");
        return 3;
    }
    return disagreed == 0 ? 0 : 1;
}
