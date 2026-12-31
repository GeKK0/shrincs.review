// Drives the pinned VerifyScript (src/script/interpreter.cpp) with P2MR spends built here.
// Prints one line per case: label, verdict, ScriptError name. Also dumps every valid tree as
// "TREE <leafver> <script hex> <control hex> <program hex>" for an independent Python check.
#include <script/interpreter.h>
#include <script/script.h>
#include <script/script_error.h>
#include <uint256.h>
#include <util/strencodings.h>
#include <random>
#include <cstdio>
#include <string>
#include <vector>

#ifndef TREES_OUT
#define TREES_OUT "/work/repro/trees.txt"
#endif
using valtype = std::vector<unsigned char>;
static std::mt19937_64 rng(998019);
static script_verify_flags FLAGS = script_verify_flags::from_int(0);

static valtype rnd(size_t n) { valtype v(n); for (auto& b : v) b = rng() & 0xff; return v; }

struct Spend { valtype script, control, program; };

// Build a valid spend of 'script' at leaf version 'lv' at depth d, using the pinned hash functions.
static Spend make(uint8_t lv, const valtype& script, size_t d, uint8_t ctrl0_extra = 1)
{
    Spend s; s.script = script;
    s.control.push_back((lv & TAPROOT_LEAF_MASK) | (ctrl0_extra & 1));
    uint256 k = ComputeTapleafHash(lv & TAPROOT_LEAF_MASK, script);
    for (size_t i = 0; i < d; ++i) {
        valtype sib = rnd(32);
        s.control.insert(s.control.end(), sib.begin(), sib.end());
        k = ComputeTapbranchHash(k, sib);
    }
    s.program.assign(k.begin(), k.end());
    return s;
}

static int n_cases = 0;
static bool run(const std::string& label, const Spend& s, std::vector<valtype> extra_front = {}, std::vector<valtype> extra_back = {}, bool print = true)
{
    CScript spk; spk << OP_2 << s.program;
    std::vector<valtype> st;
    for (auto& e : extra_front) st.push_back(e);
    st.push_back(s.script);
    st.push_back(s.control);
    for (auto& e : extra_back) st.push_back(e);
    CScriptWitness w{st};
    ScriptError err;
    BaseSignatureChecker checker;
    bool ok = VerifyScript(CScript(), spk, &w, FLAGS, checker, &err);
    ++n_cases;
    if (print) std::printf("%-58s %s %s\n", label.c_str(), ok ? "ACCEPT" : "reject", ScriptErrorString(err).c_str());
    return ok;
}

int main()
{
    FLAGS = SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_TAPROOT | SCRIPT_VERIFY_P2MR |
#ifndef NO_C2
            SCRIPT_VERIFY_TAPSCRIPT_C2 |
#endif
            SCRIPT_VERIFY_CLEANSTACK | SCRIPT_VERIFY_NULLFAIL | SCRIPT_VERIFY_MINIMALIF;
    const valtype optrue{0x51};
    FILE* trees = std::fopen(TREES_OUT, "w");
    // 1. Depth sweep 0..129 (129 is one past the 128-node maximum)
    int acc = 0;
    for (size_t d = 0; d <= 129; ++d) {
        Spend s = make(0xc0, optrue, d);
        bool ok = run("depth " + std::to_string(d), s, {}, {}, d <= 2 || d >= 127);
        acc += ok;
        if (ok) std::fprintf(trees, "TREE c0 %s %s %s\n", HexStr(s.script).c_str(), HexStr(s.control).c_str(), HexStr(s.program).c_str());
    }
    std::printf("depth sweep 0..129: %d accepted\n", acc);
    // 2. Byte order: program reversed, root compared as uint256 GetHex order
    {
        Spend s = make(0xc0, optrue, 3);
        Spend r = s; std::reverse(r.program.begin(), r.program.end());
        run("program = root bytes reversed", r);
        Spend f = s; f.program[0] ^= 1; run("program first byte flipped", f);
        Spend l = s; l.program[31] ^= 0x80; run("program last byte flipped", l);
        Spend sib = s; std::swap_ranges(sib.control.begin() + 1, sib.control.begin() + 33, sib.control.begin() + 33); run("first two siblings swapped", sib);
        Spend rs = s; std::reverse(rs.control.begin() + 1, rs.control.begin() + 33); run("first sibling bytes reversed", rs);
    }
    // 3. Control sizes 0..70 around the base and node sizes
    for (size_t n : {0, 1, 2, 31, 32, 33, 34, 64, 65, 66, 4097, 4098, 4129}) {
        Spend s = make(0xc0, optrue, 0);
        s.control.resize(n, 0x11); if (n) s.control[0] = 0xc1;
        run("control size " + std::to_string(n), s);
    }
    // 4. Control bit and leaf versions
    {
        Spend s = make(0xc0, optrue, 2, 0); run("control low bit clear", s);
        int unknown_ok = 0, total = 0;
        for (int lv = 0; lv < 256; lv += 2) {
            Spend t = make(lv, optrue, 1);
            bool ok = run("leaf version " + std::to_string(lv), t, {}, {}, lv == 0xc0 || lv == 0xc2 || lv == 0xc4 || lv == 0x50 || lv == 0);
            total++; unknown_ok += ok;
        }
        std::printf("leaf versions: %d of %d even versions accepted with OP_TRUE\n", unknown_ok, total);
    }
    // 5. Witness stack shapes and annex
    {
        Spend s = make(0xc0, optrue, 1);
        run("annex 0x50 appended", s, {}, {valtype{0x50}});
        run("annex 0x50 0x00.. appended", s, {}, {valtype{0x50, 0, 0}});
        run("extra element below script", s, {valtype{0x01}});
        CScript spk; spk << OP_2 << s.program; CScriptWitness w; ScriptError err; BaseSignatureChecker c;
        bool ok = VerifyScript(CScript(), spk, &w, FLAGS, c, &err); std::printf("%-58s %s %s\n", "empty witness", ok ? "ACCEPT" : "reject", ScriptErrorString(err).c_str());
        w = CScriptWitness{std::vector<valtype>{s.control}}; ok = VerifyScript(CScript(), spk, &w, FLAGS, c, &err); std::printf("%-58s %s %s\n", "witness = [control] only", ok ? "ACCEPT" : "reject", ScriptErrorString(err).c_str());
        w = CScriptWitness{std::vector<valtype>{valtype{0x50}, valtype{0x50}}}; ok = VerifyScript(CScript(), spk, &w, FLAGS, c, &err); std::printf("%-58s %s %s\n", "witness = [0x50, 0x50]", ok ? "ACCEPT" : "reject", ScriptErrorString(err).c_str());
        CScript sig; sig << OP_0; ok = VerifyScript(sig, spk, nullptr, FLAGS, c, &err);
        w = CScriptWitness{std::vector<valtype>{s.script, s.control}}; ok = VerifyScript(sig, spk, &w, FLAGS, c, &err); std::printf("%-58s %s %s\n", "non-empty scriptSig", ok ? "ACCEPT" : "reject", ScriptErrorString(err).c_str());
    }
    // 6. Program sizes other than 32 under witness v2
    for (size_t n : {31, 33, 40}) {
        Spend s = make(0xc0, optrue, 0); s.program.resize(n, 0); run("witness v2 program size " + std::to_string(n), s);
    }
    // 7. Without SCRIPT_VERIFY_P2MR: a garbage spend must be accepted as an unknown witness program
    {
        auto saved = FLAGS; FLAGS = SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_TAPROOT;
        Spend s = make(0xc0, valtype{0x00}, 0); s.program[0] ^= 1; run("no P2MR flag, wrong root and failing script", s);
        FLAGS = saved;
    }
    std::fclose(trees);
    std::printf("cases: %d\n", n_cases);
}
