---
id: "FND-338004"
reason_code: "already-known"
authors: [6526666]
created: "2026-12-30T08:03:23Z"
note: "Same point as FND-277083, filed on 2026-12-26: sign_secp256k1 in test/functional/test_framework/p2mr.py L105-107 returns None for a zero or out-of-range secret key, and the hybrid signers at L146-176 then stop with a TypeError. Both records cite these lines at the same pinned commit. This finding adds only a comparison with the range check in the P-521 signer, which does not change the claim."
---

Withdrawn by the finder as a duplicate of FND-277083.
