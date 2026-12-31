// Feeds (msg, sig, pubkey) triples to the pinned node verifier p521::VerifySchnorr.
// Input lines: <label> <msg hex> <sig hex> <pubkey hex>
#include "crypto/p521.h"
#include <cstdio>
#include <iostream>
#include <span>
#include <sstream>
#include <string>
#include <vector>

static std::vector<unsigned char> unhex(const std::string& s)
{
    std::vector<unsigned char> v;
    for (size_t i = 0; i + 1 < s.size(); i += 2)
        v.push_back((unsigned char)std::stoul(s.substr(i, 2), nullptr, 16));
    return v;
}

int main()
{
    std::string line;
    while (std::getline(std::cin, line)) {
        if (line.empty()) continue;
        std::istringstream is(line);
        std::string label, m, s, p;
        if (!(is >> label >> m >> s >> p)) continue;
        auto mv = unhex(m), sv = unhex(s), pv = unhex(p);
        bool ok = p521::VerifySchnorr(std::span<const unsigned char>(mv),
                                      std::span<const unsigned char>(sv),
                                      std::span<const unsigned char>(pv));
        std::printf("  %-40s node VerifySchnorr: %s\n", label.c_str(), ok ? "ACCEPTS" : "rejects");
    }
    return 0;
}
