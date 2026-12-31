# The three all-zero entries in src/test/data/shrincs_vectors.json

Blob 344ebb0debf052051d4db419e7034602fd44babb, identical at both hashstone pins:
PIN-EXT-ext-hashstone-crypto (99618baa373ec6071356d464ae70a91950b965db) and
PIN-EXT-ext-hashstone-rest (b469e9c9409301429f46a1fbeda005df702e7ca0).
44 entries total; the asker's "entry 39" / "entry 41" are 1-based, i.e. array indices 38 and 40.

| index | entry (1-based) | lines | comment | first byte | size (bytes) | exact size required | where it fails |
|---|---|---|---|---|---|---|---|
| 38 | 39 | 306-313 | all-zero 548-byte signature | 0x00 (leaf height 0, depth 255) | 544 | 4,615 | the exact-size check, src/crypto/shrincs.cpp line 361, before the leaf index is read and before any hashing |
| 39 | 40 | 314-321 | all-zero stateless signature | 0xff (stateless indicator) | 5,777 | 5,777 | inside the stateless SLH-DSA verification, on content |
| 40 | 41 | 322-329 | all-zero stateful signature at depth 1 | 0xfe (leaf height 254, depth 1) | 548 | 548 | passes the size check; fails on content in the WOTS+C recomputation and the tree comparison |

All three sigs are zeros only after the first byte (verified byte by byte over the blob);
valid is false for all three.

## Size arithmetic (pinned verifier)

src/crypto/shrincs.cpp blob 50daa127ea48a46451a1b8b8c4788e61c855bd1b, identical at both pins.

SignatureSize(indicator), lines 335-341: indicator == 255 returns STATELESS_SIGNATURE_SIZE
(5,777); otherwise it returns 1 + N + ceil(min(255 - indicator, 32) / 8) + 2 +
WOTS_C_CHAINS_SIZE + (255 - indicator) * N, with N = 16 (line 22),
WOTS_C_CHAIN_COUNT = 32 (line 49) and WOTS_C_CHAINS_SIZE = 512 (line 51).

- indicator 0x00: depth 255, leaf-index field 4 bytes -> 1 + 16 + 4 + 2 + 512 + 4080 = 4,615.
  A 544-byte (or any length below 4,615) signature with indicator 0x00 fails line 361
  before the index is read (lines 366-369).
- indicator 0xfe: depth 1, leaf-index field 1 byte -> 1 + 16 + 1 + 2 + 512 + 16 = 548.
  Passes line 361; fails on content.
- indicator 0xff: the stateless branch (line 354) takes the whole 5,777-byte signature
  into slh_dsa_verify; it fails there on content.

The pinned Verify (lines 343-387) has no minimum-length check; the comment at lines
359-360 says "Check the exact size before reading the index". The static_assert at
line 55 pins the maximum stateful size formula to 4,615 bytes.

## History (the only two commits that touched the file)

- f68f3d7435 (2026-12-08, "crypto: add verification of SHRINCS signatures") added
  entry 39 with 548 zero bytes; the comment was accurate then. The then-verifier had
  FXMSS_INDEX_BITS = 64 and required 4,619 bytes for indicator 0x00: its range check
  (line 353, 548 within [548, 4619]) passed and its exact-size check (line 360) failed.
- 93f24e8f16 (2026-12-22, "crypto: SHRINCS leaf index of at most 32 bits (BIP 363)";
  message: "The ten vectors of deeper leaves drop the four zero bytes") truncated this
  entry to 544 zero bytes because its indicator byte 0x00 declares the deepest leaf, and
  left the comment. The truncation is behaviorally inert: the entry fails the exact-size
  check at 544 and at 548 alike. See entry-39-truncation.diff for the hunk.

The same commit added the leaf_index_of_four_bytes test (src/test/shrincs_tests.cpp
lines 81-94): for every valid vector with a leaf deeper than 32, widening the 4-byte
index back to 8 bytes must break verification. It skips invalid vectors, so entry 39
was never its subject.

## Coverage note

src/test/shrincs_tests.cpp blob d2b5dde8bc2d151844f4f3dad0b270fbb7e20014 (crypto pin):

- reference_vectors (lines 24-77): every vector's valid flag must equal
  shrincs::Verify's result; valid vectors are additionally bit-flipped, truncated and
  extended and must then fail.
- leaf_index_of_four_bytes (lines 81-94): as above.
- signature_size (lines 98-110): pins the indicator-to-size table, including
  {254, 548} and {0, 4615}, and checks every valid vector's size equals
  SignatureSize(sig[0]).
- malformed_input (lines 112-126): for every indicator byte in {0x00, 0x01, 0x7f, 0xbf,
  0xc0, 0xfd, 0xfe, 0xff}, every all-zero signature size from 0 past
  SIGNATURE_SIZE_MAX + 20 is rejected — including indicator 0x00 at 548 and at 4,615
  bytes. The JSON entry's rejection is therefore not the only coverage of the
  all-zero deep-leaf case; what is wrong is only the comment.
