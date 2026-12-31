// Move 1 harness: classify the same script set with the pinned Solver on each
// target and print a digest of the classifications. Written for this lease.
#include <script/solver.h>
#include <script/script.h>

#include <cstdint>
#include <cstdio>
#include <map>
#include <string>
#include <vector>

static uint64_t fnv(uint64_t h, const std::string& s)
{
    for (unsigned char c : s) { h ^= c; h *= 1099511628211ULL; }
    h ^= 0xff; h *= 1099511628211ULL;
    return h;
}

int main()
{
    uint64_t h = 1469598103934665603ULL;
    std::map<std::string, unsigned> counts;
    auto classify = [&](const std::vector<unsigned char>& b) {
        CScript s(b.begin(), b.end());
        std::vector<std::vector<unsigned char>> sol;
        TxoutType t = Solver(s, sol);
        std::string name = GetTxnOutputType(t);
        h = fnv(h, name);
        for (const auto& v : sol) h = fnv(h, std::string(v.begin(), v.end()));
        ++counts[name];
        // also the P2SH wrap of this script
        int ver; std::vector<unsigned char> prog;
        bool wp = s.IsWitnessProgram(ver, prog);
        h = fnv(h, wp ? std::to_string(ver) + ":" + std::to_string(prog.size()) : "-");
    };
    // every (opcode, push byte) header before a 32-byte body
    for (int op = 0; op < 256; ++op)
        for (int push = 0; push < 256; ++push) {
            std::vector<unsigned char> b{(unsigned char)op, (unsigned char)push};
            b.insert(b.end(), 32, 0x5a);
            classify(b);
        }
    // every witness version opcode with every length 0..80
    for (int v = 0; v <= 16; ++v)
        for (int len = 0; len <= 80; ++len) {
            std::vector<unsigned char> b{(unsigned char)(v == 0 ? 0 : 0x50 + v), (unsigned char)len};
            b.insert(b.end(), len, (unsigned char)(len * 7 + v));
            classify(b);
        }
    std::printf("sizeof(void*)=%u digest=%016llx\n", (unsigned)sizeof(void*), (unsigned long long)h);
    for (const auto& [k, n] : counts) std::printf("  %s=%u\n", k.c_str(), n);
    return 0;
}
