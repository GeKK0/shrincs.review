// Lead a lead from an earlier lease on this target, reproduced under this lease with the pinned hasher, and move 9
// on the pinned src/script/sigcache.cpp.
//
// The pinned entry layout of the two new schemes (sigcache.cpp L58-75) is
//
//     SHA256(salted state || pubkey || LE64(msg.size()) || msg || sig)
//
// The pin's only test of that layout is p521_signature_cache_entry
// (src/test/p2mr_tests.cpp L217-232), whose comment says "the cache entry
// commits to the message and its size".
//
// This program computes, with the pin's own CSHA256:
//
//   A. the three entries of that test, with the pinned layout and with
//      WriteLE64(msg_size) dropped, and re-checks the test's two assertions in
//      both, to see whether the test can tell the two layouts apart.
//   B. two cases the interpreter can reach on the SHRINCS path, with the same
//      48-byte public key and the same bytes of message and signature split in
//      two ways. The SHRINCS message is 32 bytes (key version 0x01, the sighash
//      alone), 164 (0x03, the sighash and a P-521 signature) or 228 (0x07, with
//      a secp256k1 signature as well), from interpreter.h L289-291 and
//      interpreter.cpp L1918-1930, L1967-1974. A stateful signature's size is 1 + 16 + index + 2 + 512 +
//      depth * 16 (shrincs.cpp L359), which gives 255 sizes from 548 to 4619,
//      and the stateless one is 5777.
//        B1, both sizes ones shrincs::Verify accepts, so either case can be a
//            real verification that gets stored:
//              msg 164 with a 612-byte signature
//              msg 228 with a 548-byte signature     (776 bytes in all)
//        B2, the pair the interpreter's size range admits but the verifier's
//            exact-size rule does not, so such a case can only take a cache
//            hit and never store one:
//              msg 32 with a 680-byte signature
//              msg 164 with a 548-byte signature     (712 bytes in all)
//      With the pinned layout the entries must differ; without the size the two
//      verifications of a pair share one entry.
//   C. the same two splits for the P-521 entry, where the signature is a fixed
//      132 bytes (p521.h L30-32) and the public key a fixed 66, to show
//      whether the size is load-bearing there at all.
#include <crypto/sha256.h>

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

namespace {

// The pinned WriteLE64 of crypto/common.h, copied so this program needs no
// other translation unit than sha256.cpp.
void write_le64(unsigned char* ptr, uint64_t x)
{
    for (int i = 0; i < 8; ++i) ptr[i] = static_cast<unsigned char>(x >> (8 * i));
}

std::string hex(const unsigned char* p, size_t n)
{
    static const char* d = "0123456789abcdef";
    std::string s;
    for (size_t i = 0; i < n; ++i) {
        s += d[p[i] >> 4];
        s += d[p[i] & 15];
    }
    return s;
}

// A stand-in for the salted state: the real one starts from a random nonce and
// a scheme byte, which changes nothing about whether two inputs collide.
CSHA256 salted(unsigned char scheme)
{
    CSHA256 h;
    unsigned char nonce[32];
    std::memset(nonce, 0xA5, sizeof(nonce));
    unsigned char padding[32] = {};
    padding[0] = scheme;
    h.Write(nonce, 32).Write(padding, 32);
    return h;
}

// The pinned ComputeEntryShrincs / ComputeEntryP521, with the size commitment
// either kept or dropped.
std::string entry(unsigned char scheme, const std::vector<unsigned char>& pubkey,
                  const std::vector<unsigned char>& msg, const std::vector<unsigned char>& sig,
                  bool with_size)
{
    CSHA256 hasher = salted(scheme);
    unsigned char out[32];
    unsigned char msg_size[8];
    write_le64(msg_size, msg.size());
    hasher.Write(pubkey.data(), pubkey.size());
    if (with_size) hasher.Write(msg_size, sizeof(msg_size));
    hasher.Write(msg.data(), msg.size()).Write(sig.data(), sig.size()).Finalize(out);
    return hex(out, 32);
}

int part_a()
{
    std::printf("A. the pin's own test, p2mr_tests.cpp L217-232\n");
    const std::vector<unsigned char> sig(132, 1), pubkey(66, 2);
    int failures = 0;
    for (int with_size = 1; with_size >= 0; --with_size) {
        std::vector<unsigned char> msg(32, 3);
        const std::string e32 = entry('P', pubkey, msg, sig, with_size);
        msg.resize(96, 4);
        const std::string e96 = entry('P', pubkey, msg, sig, with_size);
        msg.back() = 5;
        const std::string e96o = entry('P', pubkey, msg, sig, with_size);
        const bool first = e32 != e96;    // BOOST_CHECK(entry32 != entry96)
        const bool second = e96 != e96o;  // BOOST_CHECK(entry96 != entry96_other)
        std::printf("   %-28s entry32 != entry96: %-5s   entry96 != entry96_other: %-5s  -> the test %s\n",
                    with_size ? "pinned layout" : "size commitment dropped",
                    first ? "true" : "false", second ? "true" : "false",
                    (first && second) ? "PASSES" : "fails");
        if (!(first && second)) ++failures;
    }
    std::printf("   the test passes either way, so it cannot tell the two layouts apart.\n\n");
    return failures;
}

// One pair of splits of the same byte string, under one key.
int split_pair(const char* label, size_t total, size_t m1, size_t m2)
{
    const std::vector<unsigned char> pubkey(48, 7);
    std::vector<unsigned char> tail(total);
    for (size_t i = 0; i < tail.size(); ++i) tail[i] = static_cast<unsigned char>(i * 31 + 11);

    const std::vector<unsigned char> msg_a(tail.begin(), tail.begin() + m1);
    const std::vector<unsigned char> sig_a(tail.begin() + m1, tail.end());
    const std::vector<unsigned char> msg_b(tail.begin(), tail.begin() + m2);
    const std::vector<unsigned char> sig_b(tail.begin() + m2, tail.end());

    std::printf("   %s\n   case 1: msg %zu, sig %zu     case 2: msg %zu, sig %zu     %zu bytes in all\n",
                label, msg_a.size(), sig_a.size(), msg_b.size(), sig_b.size(), total);
    int collisions = 0;
    for (int with_size = 1; with_size >= 0; --with_size) {
        const std::string ea = entry('Q', pubkey, msg_a, sig_a, with_size);
        const std::string eb = entry('Q', pubkey, msg_b, sig_b, with_size);
        const bool same = ea == eb;
        std::printf("   %-28s 1 %s\n   %-28s 2 %s   -> %s\n",
                    with_size ? "pinned layout" : "size commitment dropped", ea.c_str(),
                    "", eb.c_str(), same ? "ONE ENTRY FOR BOTH" : "two entries");
        if (same && with_size) ++collisions; // a collision in the pinned layout would be the defect
    }
    std::printf("\n");
    return collisions;
}

int part_b()
{
    std::printf("B. two reachable SHRINCS cases, one byte string split in two ways\n");
    int collisions = 0;
    collisions += split_pair("B1, both signature sizes ones shrincs::Verify accepts "
                             "(key version 0x03 against 0x07):", 776, 164, 228);
    collisions += split_pair("B2, a size the interpreter's range admits and the verifier's "
                             "exact rule does not (680):", 712, 32, 164);
    return collisions;
}

void part_c()
{
    std::printf("C. the same two splits on the P-521 path, where the signature is 132 bytes\n");
    const std::vector<unsigned char> pubkey(66, 7);
    std::vector<unsigned char> tail(164 + 132);
    for (size_t i = 0; i < tail.size(); ++i) tail[i] = static_cast<unsigned char>(i * 31 + 11);
    // Both reachable message sizes on this path, with the one signature size.
    const std::vector<unsigned char> sig(tail.end() - 132, tail.end());
    const std::vector<unsigned char> msg32(tail.begin(), tail.begin() + 32);
    const std::vector<unsigned char> msg96(tail.begin(), tail.begin() + 96);
    for (int with_size = 1; with_size >= 0; --with_size) {
        const std::string e32 = entry('P', pubkey, msg32, sig, with_size);
        const std::string e96 = entry('P', pubkey, msg96, sig, with_size);
        std::printf("   %-28s msg 32 and msg 96 give %s\n",
                    with_size ? "pinned layout" : "size commitment dropped",
                    e32 == e96 ? "ONE ENTRY" : "two entries");
    }
    std::printf("   the public key and the signature are both fixed on this path, so the\n"
                "   message length is already determined by the total length.\n\n");
}

} // namespace

int main()
{
    const int bad = part_a() + part_b();
    part_c();
    std::printf("entries that collide under the pinned layout: %d\n", bad);
    return bad == 0 ? 0 : 1;
}
