// Replays the vector-driven test cases of src/test/shrincs_tests.cpp (PR 6 blob d2b5dde8;
// the PR 7 blob 3a19b084 has identical logic in these cases; its added cache test is not
// replayed) against shrincs::Verify, pinned or mutant.
// Input lines: pubkey msg ctx sig valid comment (comment without spaces). Files whose name
// contains "probe" hold single-Verify rows and skip the mutation replay.
#include <crypto/shrincs.h>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

static std::vector<unsigned char> hex(const std::string& s)
{
    std::vector<unsigned char> v;
    if (s == "-") return v;
    for (size_t i = 0; i + 1 < s.size(); i += 2) v.push_back(std::stoi(s.substr(i, 2), nullptr, 16));
    return v;
}

int main(int argc, char** argv)
{
    long lines{0}, vagree{0}, vdiff{0}, mchecks{0}, mfail{0}, deep{0}, valid{0}, stateless{0};
    long sztabdiff{0}, malchecks{0}, maldiff{0};
    for (int a = 1; a < argc; ++a) {
        const std::string file{argv[a]};
        const bool replay{file.find("probe") == std::string::npos};
        std::ifstream f(file);
        std::string line;
        while (std::getline(f, line)) {
            std::istringstream ss(line);
            std::string pk, msg, ctx, sig, valids, comment;
            ss >> pk >> msg >> ctx >> sig >> valids >> comment;
            auto P{hex(pk)}, M{hex(msg)}, C{hex(ctx)}, S{hex(sig)};
            const bool want{valids == "1"};
            const bool got{shrincs::Verify(M, S, C, P)};
            ++lines;
            if (got == want) ++vagree; else ++vdiff;
            if (got != want || !replay)
                std::printf("%s V want=%d got=%d %s\n", got == want ? "OK  " : "DIFF", (int)want, (int)got, comment.c_str());
            if (!replay || !want) continue;
            ++valid;
            stateless += S.size() == shrincs::STATELESS_SIGNATURE_SIZE;
            if (!(S.size() == shrincs::STATELESS_SIGNATURE_SIZE ||
                  (S.size() >= shrincs::STATEFUL_SIGNATURE_SIZE_MIN && S.size() <= shrincs::STATEFUL_SIGNATURE_SIZE_MAX)))
                std::printf("FAIL SZR %s\n", comment.c_str());
            // reference_vectors L44-49: signature byte flips (bit pos % 8, every byte below 32,
            // then every 7th stateful / 97th stateless byte).
            const size_t step{S.size() == shrincs::STATELESS_SIGNATURE_SIZE ? size_t{97} : size_t{7}};
            for (size_t pos = 0; pos < S.size(); pos += (pos < 32 ? 1 : step)) {
                auto bad{S}; bad[pos] ^= 1 << (pos % 8);
                const bool v{shrincs::Verify(M, bad, C, P)};
                ++mchecks; if (v) { ++mfail; std::printf("FAIL SIG pos=%zu %s\n", pos, comment.c_str()); }
            }
            // L50-54: pubkey bit-7 flips, all 48 positions.
            for (size_t pos = 0; pos < P.size(); ++pos) {
                auto bad{P}; bad[pos] ^= 0x80;
                const bool v{shrincs::Verify(M, S, C, bad)};
                ++mchecks; if (v) { ++mfail; std::printf("FAIL PK80 pos=%zu %s\n", pos, comment.c_str()); }
            }
            // L55-57: signature truncations.
            for (const size_t cut : {size_t{1}, size_t{16}, S.size() - 1, S.size()}) {
                const bool v{shrincs::Verify(M, std::span<const unsigned char>{S.data(), S.size() - cut}, C, P)};
                ++mchecks; if (v) { ++mfail; std::printf("FAIL TRUNC cut=%zu %s\n", cut, comment.c_str()); }
            }
            // L58-62: signature extensions with zero bytes.
            auto longer{S}; longer.push_back(0);
            { const bool v{shrincs::Verify(M, longer, C, P)}; ++mchecks; if (v) { ++mfail; std::printf("FAIL EXT1 %s\n", comment.c_str()); } }
            longer.resize(S.size() + 16);
            { const bool v{shrincs::Verify(M, longer, C, P)}; ++mchecks; if (v) { ++mfail; std::printf("FAIL EXT16 %s\n", comment.c_str()); } }
            // L63-65: message mutated only by appending one zero byte.
            auto om{M}; om.push_back(0);
            { const bool v{shrincs::Verify(om, S, C, P)}; ++mchecks; if (v) { ++mfail; std::printf("FAIL MSGAPP %s\n", comment.c_str()); } }
            // L66-72: context extended, or bit 0 of its last byte flipped at maximum size.
            auto oc{C};
            if (oc.size() < shrincs::CONTEXT_SIZE_MAX) oc.push_back(0); else oc.back() ^= 1;
            { const bool v{shrincs::Verify(M, S, oc, P)}; ++mchecks; if (v) { ++mfail; std::printf("FAIL CTX %s\n", comment.c_str()); } }
            // L73: pubkey truncated to 47 bytes.
            { const bool v{shrincs::Verify(M, S, C, std::span<const unsigned char>{P.data(), 47})}; ++mchecks; if (v) { ++mfail; std::printf("FAIL PKTRUNC %s\n", comment.c_str()); } }
            // leaf_index_of_four_bytes L85-92: four zero bytes inserted at signature offset 17.
            if (255 - S[0] >= 40 && S[0] != 255) {
                ++deep;
                auto wide{S}; wide.insert(wide.begin() + 17, 4, 0);
                const bool v{shrincs::Verify(M, wide, C, P)};
                ++mchecks; if (v) { ++mfail; std::printf("FAIL DEEP %s\n", comment.c_str()); }
            }
        }
    }
    // signature_size L100-103: the size table from BIP 363.
    const std::pair<uint8_t, size_t> sizes[]{
        {255, 5777}, {254, 548}, {247, 660}, {246, 677}, {239, 789}, {238, 806}, {231, 918}, {230, 935},
        {223, 1047}, {222, 1063}, {191, 1559}, {190, 1575}, {1, 4599}, {0, 4615}};
    for (const auto& [indicator, size] : sizes)
        if (shrincs::SignatureSize(indicator) != size) { ++sztabdiff; std::printf("FAIL SZT %u\n", indicator); }
    // malformed_input L112-126: zero signatures of every size for eight indicator bytes,
    // plus an over-long context.
    const std::vector<unsigned char> mp{shrincs::PUBKEY_SIZE, 0x42};
    const std::vector<unsigned char> mm{32, 0x01};
    for (const unsigned char indicator : {0x00, 0x01, 0x7f, 0xbf, 0xc0, 0xfd, 0xfe, 0xff}) {
        for (size_t size = 0; size <= shrincs::SIGNATURE_SIZE_MAX + 20; size += (size < 700 ? 1 : 13)) {
            std::vector<unsigned char> s(size, 0);
            if (size > 0) s[0] = indicator;
            const bool v{shrincs::Verify(mm, s, {}, mp)};
            ++malchecks; if (v) { ++maldiff; std::printf("FAIL MAL ind=%02x size=%zu\n", indicator, size); }
        }
    }
    {
        const bool v{shrincs::Verify(mm, std::vector<unsigned char>(548), std::vector<unsigned char>(256), mp)};
        ++malchecks; if (v) { ++maldiff; std::printf("FAIL MAL256\n"); }
    }
    std::printf("SUMMARY lines=%ld v_agree=%ld v_diff=%ld mutation_checks=%ld mutation_failures=%ld valid=%ld stateless=%ld deep=%ld size_table_diff=%ld malformed_checks=%ld malformed_failures=%ld\n",
                lines, vagree, vdiff, mchecks, mfail, valid, stateless, deep, sztabdiff, malchecks, maldiff);
    return 0;
}
