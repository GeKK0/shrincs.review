// Throwaway timing harness (own code, MIT). It times one leaf-version-0xc2 script two ways
// with the interpreter of the build it is linked against:
//   shared: VerifyScript on a P2MR output whose only leaf is the script (the node's 0xc2
//           path, a stack of shared items with kept hashes and truth values);
//   naive:  EvalScript on a std::vector<valtype> stack with SigVersion::TAPSCRIPT_C2 (the
//           same opcode rules and limits, no sharing and no kept results).
// The script is N rounds of OP_DUP <op> OP_DROP on one 6,000-byte witness item; for
// "verify" N rounds of OP_DUP OP_VERIFY; for "ifdup" N rounds of OP_IFDUP on an all-zero
// item, then OP_DROP OP_1. Both runs must succeed; the program prints seconds.
// The item is 6,000 bytes of 0x5a ("fill"), or 5,999 zero bytes and then 0x01 ("last"),
// a true item whose truth test must read every byte.
//
// Usage: naive_vs_shared <ripemd160|sha1|sha256|hash160|hash256|verify|ifdup> <rounds> <auto|standard> [fill|last]
//
// Build against a configured and built bitcoin-hashstone/bitcoin tree at 50004e9dcfe7
// (T = source tree, B = its CMake build directory; both given by the user):
//   c++ -std=c++20 -O2 -I$T/src -I$B/src -I$T/src/secp256k1/include naive_vs_shared.cpp \
//     $B/lib/libbitcoin_consensus.a $B/src/crypto/p521/CMakeFiles/bitcoin_p521.dir/*.o \
//     $B/lib/libbitcoin_crypto.a $B/lib/libbitcoin_util.a $B/lib/libbitcoin_crypto.a \
//     $B/src/secp256k1/lib/libsecp256k1.a -o naive_vs_shared

#include <crypto/sha256.h>
#include <script/interpreter.h>
#include <script/script.h>
#include <script/script_error.h>
#include <serialize.h>
#include <uint256.h>

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

using valtype = std::vector<unsigned char>;

static constexpr script_verify_flags FLAGS{SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_TAPROOT |
                                           SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_TAPSCRIPT_C2};

int main(int argc, char** argv)
{
    if (argc != 4 && argc != 5) {
        std::fprintf(stderr, "usage: %s <op> <rounds> <auto|standard> [fill|last]\n", argv[0]);
        return 2;
    }
    const std::string op_name{argv[1]};
    const long rounds{std::strtol(argv[2], nullptr, 10)};
    const bool standard{std::strcmp(argv[3], "standard") == 0};
    const std::string impl{SHA256AutoDetect(standard ? sha256_implementation::STANDARD : sha256_implementation::USE_ALL)};

    opcodetype op;
    bool verify{false};
    bool ifdup{false};
    if (op_name == "ripemd160") op = OP_RIPEMD160;
    else if (op_name == "sha1") op = OP_SHA1;
    else if (op_name == "sha256") op = OP_SHA256;
    else if (op_name == "hash160") op = OP_HASH160;
    else if (op_name == "hash256") op = OP_HASH256;
    else if (op_name == "verify") { op = OP_VERIFY; verify = true; }
    else if (op_name == "ifdup") { op = OP_IFDUP; ifdup = true; }
    else { std::fprintf(stderr, "unknown op\n"); return 2; }

    // One 6,000-byte item, the leaf-0xc2 maximum.
    const bool last{argc == 5 && std::strcmp(argv[4], "last") == 0};
    valtype item(MAX_TAPSCRIPT_C2_ELEMENT_SIZE, ifdup || last ? 0x00 : 0x5a);
    if (last) item.back() = 0x01;

    CScript script;
    for (long i = 0; i < rounds; ++i) {
        if (verify) script << OP_DUP << OP_VERIFY;
        else if (ifdup) script << OP_IFDUP;
        else script << OP_DUP << op << OP_DROP;
    }
    if (ifdup) script << OP_DROP << OP_1;
    const valtype expected_final{ifdup ? valtype{1} : item};

    // Shared path: P2MR output with the script as its only leaf (control byte 0xc3).
    const valtype control{TAPROOT_LEAF_TAPSCRIPT_C2 | 1};
    const uint256 root{ComputeP2MRMerkleRoot(control, ComputeTapleafHash(TAPROOT_LEAF_TAPSCRIPT_C2, script))};
    const CScript script_pubkey{CScript() << OP_2 << std::vector<unsigned char>(root.begin(), root.end())};
    const CScriptWitness witness{std::vector<valtype>{item, valtype(script.begin(), script.end()), control}};
    const size_t witness_size{::GetSerializeSize(witness)};

    const BaseSignatureChecker checker; // no signature opcode is executed
    ScriptError err_shared;
    const auto t0{std::chrono::steady_clock::now()};
    const bool ok_shared{VerifyScript(CScript(), script_pubkey, &witness, FLAGS, checker, &err_shared)};
    const auto t1{std::chrono::steady_clock::now()};

    // Naive path: the same script on a stack of vectors, with the same budget.
    std::vector<valtype> stack{item};
    ScriptExecutionData execdata;
    execdata.m_validation_weight_left = witness_size + VALIDATION_WEIGHT_OFFSET;
    execdata.m_validation_weight_left_init = true;
    ScriptError err_naive;
    const auto t2{std::chrono::steady_clock::now()};
    const bool ok_naive{EvalScript(stack, script, FLAGS, checker, SigVersion::TAPSCRIPT_C2, execdata, &err_naive)};
    const auto t3{std::chrono::steady_clock::now()};
    const bool naive_final_true{ok_naive && stack.size() == 1 && stack[0] == expected_final};

    const double s_shared{std::chrono::duration<double>(t1 - t0).count()};
    const double s_naive{std::chrono::duration<double>(t3 - t2).count()};
    std::printf("op=%s item=%s rounds=%ld sha256=%s script_bytes=%zu witness_bytes=%zu "
                "shared_ok=%d shared_err=%s shared_s=%.3f naive_ok=%d naive_final_true=%d naive_err=%s naive_s=%.3f ratio=%.1f\n",
                op_name.c_str(), ifdup ? "zeros" : last ? "last" : "fill", rounds, impl.c_str(), script.size(), witness_size,
                ok_shared, ScriptErrorString(err_shared).c_str(), s_shared,
                ok_naive, naive_final_true, ScriptErrorString(err_naive).c_str(), s_naive, s_naive / s_shared);
    return (ok_shared && naive_final_true) ? 0 : 1;
}
