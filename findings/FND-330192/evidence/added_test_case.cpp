// The test case the pin lacks: it fails with the message size removed from
// ComputeEntryShrincs and passes on the pinned code. Added to
// src/test/p2mr_tests.cpp beside p521_signature_cache_entry.
BOOST_AUTO_TEST_CASE(shrincs_signature_cache_entry_size)
{
    // A SHRINCS signature varies in size while its message does too, so two
    // spends can share their bytes and differ only in where the message ends.
    // The entry's message size is what keeps them apart.
    //
    // Both splits here are sizes shrincs::Verify accepts (1 + 16 + index +
    // 2 + 512 + depth * 16, src/crypto/shrincs.cpp line 359): a 164-byte
    // message with a 612-byte signature, as a key version 0x03 spend, and a
    // 228-byte message with a 548-byte signature, as a key version 0x07 spend.
    SignatureCache cache{DEFAULT_SIGNATURE_CACHE_BYTES};
    const std::vector<unsigned char> pubkey(shrincs::PUBKEY_SIZE, 7);
    std::vector<unsigned char> bytes(776);
    for (size_t i = 0; i < bytes.size(); ++i) bytes[i] = static_cast<unsigned char>(i * 31 + 11);
    const std::span<const unsigned char> all{bytes};
    uint256 entry_164, entry_228;
    cache.ComputeEntryShrincs(entry_164, all.first(164), all.subspan(164), pubkey);
    cache.ComputeEntryShrincs(entry_228, all.first(228), all.subspan(228), pubkey);
    BOOST_CHECK(entry_164 != entry_228);

    // And a split the interpreter's size range admits although the verifier's
    // exact-size rule does not: a 32-byte message with a 680-byte signature
    // against a 164-byte message with a 548-byte one. Such a spend can only
    // take a cache hit, never store one, which is the direction that matters.
    std::vector<unsigned char> other(712);
    for (size_t i = 0; i < other.size(); ++i) other[i] = static_cast<unsigned char>(i * 31 + 11);
    const std::span<const unsigned char> all_other{other};
    uint256 entry_32, entry_164_b;
    cache.ComputeEntryShrincs(entry_32, all_other.first(32), all_other.subspan(32), pubkey);
    cache.ComputeEntryShrincs(entry_164_b, all_other.first(164), all_other.subspan(164), pubkey);
    BOOST_CHECK(entry_32 != entry_164_b);
}
