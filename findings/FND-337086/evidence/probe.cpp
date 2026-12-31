// Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
// OP_IF and OP_NOTIF arguments in leaf version 0xc2, run through the pinned EvalScript (TAPSCRIPT_C2) and,
// for arguments of at most 520 bytes, through leaf version 0xc0 (TAPSCRIPT), and compared with the rule of
// bip-tapscript-c2.md L143-144 and BIP342: an argument that is neither empty nor exactly 0x01 fails with
// SCRIPT_ERR_TAPSCRIPT_MINIMALIF; empty is false and 0x01 is true, NOTIF inverting.
// Usage: probe MODE where MODE is limits | fuzz | misuse.
#include <script/interpreter.h>
#include <script/script.h>
#include <script/script_error.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
#include <vector>

using valtype = std::vector<unsigned char>;

static const script_verify_flags FLAGS = SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_TAPROOT;

struct Result { bool ok; ScriptError err; std::vector<valtype> stack; };

static Result Run(const std::vector<valtype>& init, const CScript& script, SigVersion sv)
{
    std::vector<valtype> stack{init};
    ScriptExecutionData ed;
    ed.m_validation_weight_left = 1000000;
    ed.m_validation_weight_left_init = true;
    ed.m_codeseparator_pos_init = true;
    ed.m_codeseparator_pos = 0xffffffff;
    ScriptError err;
    BaseSignatureChecker checker;
    const bool ok = EvalScript(stack, script, FLAGS, checker, sv, ed, &err);
    return {ok, err, stack};
}

// The rule: for a script <IF|NOTIF> 0x51 <ELSE> 0x52 <ENDIF>, the expected outcome for argument a.
static Result Model(const valtype& a, bool notif)
{
    if (a.size() > 1 || (a.size() == 1 && a[0] != 1)) return {false, SCRIPT_ERR_TAPSCRIPT_MINIMALIF, {}};
    bool v = a.size() == 1;
    if (notif) v = !v;
    return {true, SCRIPT_ERR_OK, {valtype{(unsigned char)(v ? 1 : 2)}}};
}

static CScript Leaf(bool notif) { return CScript() << (notif ? OP_NOTIF : OP_IF) << OP_1 << OP_ELSE << OP_2 << OP_ENDIF; }

static bool Same(const Result& a, const Result& b) { return a.ok == b.ok && a.err == b.err && (!a.ok || a.stack == b.stack); }

static long g_cases, g_bad, g_c0cases, g_c0bad;

static void Check(const valtype& arg, bool notif)
{
    const Result want = Model(arg, notif);
    const Result got = Run({arg}, Leaf(notif), SigVersion::TAPSCRIPT_C2);
    ++g_cases;
    if (!Same(got, want)) {
        if (++g_bad <= 5) std::printf("MISMATCH c2 %s size %zu first %02x: got ok=%d err=%s\n", notif ? "NOTIF" : "IF", arg.size(), arg.empty() ? 0 : arg[0], got.ok, ScriptErrorString(got.err).c_str());
    }
    if (arg.size() <= 520) {
        const Result c0 = Run({arg}, Leaf(notif), SigVersion::TAPSCRIPT);
        ++g_c0cases;
        if (!Same(got, c0)) ++g_c0bad;
    }
}

int main(int argc, char** argv)
{
    const std::string mode = argc > 1 ? argv[1] : "limits";
    if (mode == "limits") {
        // every size 0..6000 with all-zero, 0x01-first, 0x01-last and 0x80-last contents, every one-byte value
        for (bool notif : {false, true}) {
            for (int v = 0; v < 256; ++v) Check(valtype{(unsigned char)v}, notif);
            for (size_t n = 0; n <= 6000; ++n) {
                valtype z(n); Check(z, notif);
                if (n) { valtype a(n); a[0] = 1; Check(a, notif); valtype b(n); b[n - 1] = 1; Check(b, notif); valtype c(n); c[n - 1] = 0x80; Check(c, notif); }
            }
        }
        std::printf("limits: swept argument size=0..6000 (all-zero, 0x01 first, 0x01 last, 0x80 last) and one-byte value=0..255, OP_IF and OP_NOTIF in 0xc2: %ld cases, %ld differ from the rule; %ld of them also run in 0xc0 (size <= 520): %ld differ from 0xc2\n", g_cases, g_bad, g_c0cases, g_c0bad);
    } else if (mode == "fuzz") {
        std::mt19937_64 rng(20261230);
        for (int i = 0; i < 200000; ++i) {
            size_t n = rng() % 4 == 0 ? rng() % 6001 : rng() % 4;
            valtype a(n);
            for (auto& b : a) b = rng() % 3 == 0 ? (unsigned char)rng() : (unsigned char)(rng() % 2);
            Check(a, rng() & 1);
        }
        // nested branches with random minimal and non-minimal arguments: 0xc2 against 0xc0 on the same script
        long nest = 0, nest_bad = 0, nest_fail = 0;
        for (int i = 0; i < 50000; ++i) {
            int k = 1 + rng() % 5;
            std::vector<valtype> init; CScript s;
            for (int j = 0; j < k; ++j) {
                int t = rng() % 4;
                init.push_back(t == 0 ? valtype{} : t == 1 ? valtype{1} : t == 2 ? valtype{2} : valtype{1, 0});
                s << ((rng() & 1) ? OP_NOTIF : OP_IF);
                if (rng() % 3 == 0) s << OP_1 << OP_ELSE;
            }
            for (int j = 0; j < k; ++j) s << OP_1 << OP_ENDIF;
            const Result c2 = Run(init, s, SigVersion::TAPSCRIPT_C2), c0 = Run(init, s, SigVersion::TAPSCRIPT);
            ++nest; if (!c2.ok) ++nest_fail;
            if (!Same(c2, c0)) ++nest_bad;
        }
        std::printf("fuzz: %ld cases of one OP_IF or OP_NOTIF with random arguments of size 0..6000, %ld differ from the rule, %ld of %ld differ from 0xc0; %ld nested branch scripts of depth 1..5 with arguments empty, 0x01, 0x02 or 0x0100 (%ld of them fail): %ld end differently in 0xc2 and 0xc0\n", g_cases, g_bad, g_c0bad, g_c0cases, nest, nest_fail, nest_bad);
    } else if (mode == "misuse") {
        // no argument, an unbalanced IF, ENDIF without IF, ELSE twice, IF in an unexecuted branch with a bad argument
        auto show = [](const char* what, const Result& r) { std::printf("misuse: %s -> %s\n", what, r.ok ? "ok" : ScriptErrorString(r.err).c_str()); };
        show("OP_IF with an empty stack", Run({}, CScript() << OP_IF << OP_1 << OP_ENDIF, SigVersion::TAPSCRIPT_C2));
        show("OP_IF 0x01 without OP_ENDIF", Run({valtype{1}}, CScript() << OP_IF << OP_1, SigVersion::TAPSCRIPT_C2));
        show("OP_ENDIF alone", Run({}, CScript() << OP_ENDIF, SigVersion::TAPSCRIPT_C2));
        show("OP_IF 0x01 OP_1 OP_ELSE OP_ELSE OP_ENDIF (ELSE twice)", Run({valtype{1}}, CScript() << OP_IF << OP_1 << OP_ELSE << OP_ELSE << OP_ENDIF, SigVersion::TAPSCRIPT_C2));
        show("a 0x02 argument to an OP_IF inside an unexecuted branch", Run({valtype{2}, valtype{}}, CScript() << OP_IF << OP_IF << OP_ENDIF << OP_ENDIF << OP_1, SigVersion::TAPSCRIPT_C2));
        show("the same 0x02 argument to an executed inner OP_IF", Run({valtype{2}, valtype{1}}, CScript() << OP_IF << OP_IF << OP_ENDIF << OP_ENDIF << OP_1, SigVersion::TAPSCRIPT_C2));
        show("a 6000-byte 0x01-first argument", Run({[] { valtype a(6000); a[0] = 1; return a; }()}, Leaf(false), SigVersion::TAPSCRIPT_C2));
    }
    return 0;
}
