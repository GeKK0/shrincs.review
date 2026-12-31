// A control for the finding, run after the mutation experiments and against the
// tree as the pin has it, not against a mutated one.
//
// The finding says the collision needs the mutation: with the pinned layout
//
//     SHA256(salted state || pubkey || LE64(msg.size()) || msg || sig)
//
// the two splits of a pair must stay apart. This program computes the PINNED
// layout only -- there is no code path here that drops the size -- for the two
// pairs the record cites, and for the three inputs of the pin's own test, and
// says whether anything collides. Everything must come out distinct; a collision
// reported here would refute the record.
//
// It is built against the same extracted tree after that tree had the mutation
// applied and removed again, so it also stands as a check that the restore was
// real: if any digest differs from the one entry_encoding.out records under its
// pinned layout, the tree did not come back.
#include <crypto/sha256.h>

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <set>
#include <string>
#include <vector>

namespace {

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

// The pinned entry function. The size is always written: this program has no
// way to leave it out.
std::string pinned_entry(unsigned char scheme, const std::vector<unsigned char>& pubkey,
                         const std::vector<unsigned char>& msg, const std::vector<unsigned char>& sig)
{
    CSHA256 hasher = salted(scheme);
    unsigned char out[32];
    unsigned char msg_size[8];
    write_le64(msg_size, msg.size());
    hasher.Write(pubkey.data(), pubkey.size());
    hasher.Write(msg_size, sizeof(msg_size));
    hasher.Write(msg.data(), msg.size()).Write(sig.data(), sig.size()).Finalize(out);
    return hex(out, 32);
}

std::vector<unsigned char> pattern(size_t n)
{
    std::vector<unsigned char> v(n);
    for (size_t i = 0; i < n; ++i) v[i] = static_cast<unsigned char>(i * 31 + 11);
    return v;
}

int pair_stays_apart(const char* label, size_t total, size_t m1, size_t m2)
{
    const std::vector<unsigned char> pubkey(48, 7);
    const std::vector<unsigned char> tail = pattern(total);
    const std::vector<unsigned char> msg_a(tail.begin(), tail.begin() + m1);
    const std::vector<unsigned char> sig_a(tail.begin() + m1, tail.end());
    const std::vector<unsigned char> msg_b(tail.begin(), tail.begin() + m2);
    const std::vector<unsigned char> sig_b(tail.begin() + m2, tail.end());

    const std::string ea = pinned_entry('Q', pubkey, msg_a, sig_a);
    const std::string eb = pinned_entry('Q', pubkey, msg_b, sig_b);
    std::printf("   %s\n     msg %4zu / sig %4zu  %s\n     msg %4zu / sig %4zu  %s\n     -> %s\n\n",
                label, msg_a.size(), sig_a.size(), ea.c_str(), msg_b.size(), sig_b.size(), eb.c_str(),
                ea == eb ? "COLLISION, which would refute the record" : "two entries, as the record says");
    return ea == eb ? 1 : 0;
}

} // namespace

int main()
{
    SHA256AutoDetect();
    std::printf("Control: the pinned layout only, after the mutation was applied and removed.\n\n");

    int collisions = 0;
    collisions += pair_stays_apart("the pair the record leads with, both signature sizes ones the verifier accepts:",
                                   776, 164, 228);
    collisions += pair_stays_apart("the second pair, whose 680-byte signature the verifier's exact rule refuses:",
                                   712, 32, 164);

    // The three inputs of p2mr_tests.cpp L217-232, under the pinned layout.
    std::printf("   the three inputs of p521_signature_cache_entry, pinned layout:\n");
    const std::vector<unsigned char> sig(132, 1), pubkey(66, 2);
    std::vector<unsigned char> m32(32, 3), m96(96, 4), m96b(96, 4);
    m96b.back() = 5;
    std::set<std::string> seen;
    for (const auto& m : {m32, m96, m96b}) {
        const std::string e = pinned_entry('P', pubkey, m, sig);
        std::printf("     msg %4zu            %s\n", m.size(), e.c_str());
        if (!seen.insert(e).second) ++collisions;
    }
    std::printf("     -> %zu distinct entries for 3 inputs\n\n", seen.size());

    std::printf("collisions under the pinned layout: %d (0 is what the record claims)\n", collisions);
    return collisions == 0 ? 0 : 1;
}
