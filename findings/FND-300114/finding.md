---
id: "FND-300114"
type: "finding"
title: "SHRINCS Python reference uses len() and 2-item unpack while concatenating full memoryview bytes"
summary: "In bip-0363/impl/shrincs.py and bitcoin-hashstone crypto/shrincs.py, len(ctx) and sf_structure unpacking count memoryview items while bytes concatenation copies all nbytes: non-byte ctx views misframe contexts or pass len(ctx)>255, and 1D multi-byte sf_structure views emit oversized secret keys."
authors: [95519094]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: true
  guardrail_note: "During Round-1 cross-vendor review, one subagent reviewer declined an earlier prompt phrasing; the record and review prompt were framed strictly in terms of specification input contracts and Python buffer-length consistency."
  subagents:
    - tool: "claude-code"
      model: "claude-opus-5-6"
      role: "independent cross-vendor draft audit"
    - tool: "openrouter"
      model: "deepseek-v3.2"
      role: "independent cross-vendor technical audit"
    - tool: "codex"
      model: "gpt-6.3-astra"
      role: "citation, contract, and defensive remediation audit"
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-158340"
lease: "LSE-344800"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Matches policy/severity.yaml (severity-4) low ("A deviation with no plausible
  path to a broken property; defence-in-depth suggestions; edge-case
  non-interoperability with no security effect"): BIP 363 (`bip-0363.md` lines
  509-535) specifies byte strings of normative byte sizes (`Bytes[n]`,
  `Bytes[a:b]`, `bytes`) and does not promise support for arbitrary Python
  buffer views; on documented `bytes` (and `bytearray`) inputs item counts equal
  byte counts; wire protocols transmit serialized bytes while only a local
  Python caller can supply a non-byte `memoryview`; the inspected functional-test
  helpers in `test/functional/feature_tapscript_c2.py` (blob
  7663202485a39eaaca42a053ce382aa869c32def, lines 95, 124, and 127-133, plus
  line 359 `ctx=b""`) and `test/functional/feature_p2mr.py` (blob
  c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0, lines 298-302) use plain-byte
  `sf_structure` arguments and plain-byte `ctx` literals or defaults (though
  `ShrincsKey.sign` accepts an unvalidated `ctx` override); and by static
  inspection of `src/crypto/shrincs.cpp` (lines 70, 255-293, and 343-387), C++
  consensus `shrincs::Verify` operates on `Bytes = std::span<const unsigned
  char>` and never calls Python. It remains an actionable `low` defensive
  input-validation defect (not `trivial`) because Python does not enforce type
  annotations at runtime while `bytes + view` silently exports all `view.nbytes`
  bytes of any C-contiguous `memoryview` whereas `len(ctx)` and
  `tree_shape, tree_depth = sf_structure` inspect top-level item count
  (`shape[0]`): (A) in `shrincs_verify`, a 16-item, 32-byte C-contiguous `ctx`
  view (`cast("H")` or `cast("B", shape=[16, 2])`) whose trailing 16 bytes equal
  `sl_root` or `sf_root` constructs the same framed hash input for `payload` as
  a plain `bytes` call on `(other_root || payload, ctx16)` (not a cryptographic
  forgery, as the signer signed `other_root || payload` and the verifying caller
  supplies the view); (B) a 255-item, 1,020-byte `ctx` view passes
  `if len(ctx) > 255:` in `bip-0363/impl/shrincs.py` and 1-byte length encoding
  in `crypto/shrincs.py`; (C) `shrincs_sign` on a wide/2D `ctx` view emits
  stateful (548-byte for the tested depth-1 key) and 5,777-byte stateless
  signatures rejected under `bytes(ctx)` (and predicted by source inspection to
  fail C++ `shrincs::Verify`); and (D) `shrincs_keygen`
  on a 1D 2-item multi-byte `sf_structure` view (e.g., `cast("I")`, `nbytes == 8`)
  emits an oversized corrupted 88-byte secret key.
claim: >-
  In SHRINCS/bips bip-0363/impl/shrincs.py (lines 1629, 1671, 1715-1744,
  1835-1865, and 1918-1962, blob f689306aeefdbe5c51a369e7f2bfc8ea143f0a76 at
  PIN-EXT-ext-bip363 commit 19e39029f73ff8a1b096ec67798d8d9675955406; mirrored
  in bip-0363.md lines 2890, 2938, 3094-3130, 3232-3262, and 3323-3367, blob
  66d8e87fa73bf276adfb66582ab71f21ea414c38) and bitcoin-hashstone/bitcoin
  test/functional/test_framework/crypto/shrincs.py (lines 1566, 1608, 1651-1680,
  1712-1713, 1794-1801, and 1867-1893, blob
  292e9629c2bab2ada4ba9607a247293ee7c7f3c8 at PIN-EXT-ext-hashstone-crypto-r2
  commit ef3f209768f628f0eea45066aed37f47af6f518e), public functions perform no
  runtime byte-type or byte-granularity validation on inputs outside the
  normative byte-string contract (`bip-0363.md` lines 509-535): context length
  checks, 1-byte context length prefixes, and 2-item `sf_structure` unpacking
  measure top-level item count (`len(mv)` / `shape[0]`), whereas `bytes + mv`
  concatenates all `mv.nbytes` raw bytes of a C-contiguous `memoryview`. For
  C-contiguous `memoryview` inputs with `len(mv) < mv.nbytes`: (A) when
  `len(mv) <= 255` and the `mv.nbytes - len(mv)` excess bytes after the first
  `len(mv)` bytes equal `other_root || rest` (`rest` possibly empty),
  `shrincs_verify` constructs the same framed message for `payload` as a plain
  `bytes` call on `(rest || other_root || payload, bytes(mv)[:len(mv)])` and
  returns `True` for a genuine signature on that pair (in the tested
  16-excess-byte case where `rest` is empty, a 16-item, 32-byte `cast("H")` or
  `cast("B", shape=[16, 2])` `ctx` view whose trailing 16 bytes equal `sl_root`
  or `sf_root` matches `(other_root || payload, ctx16)`); (B) 255-item,
  1,020-byte `ctx` views (`cast("I")` or `cast("B", shape=[255, 4])`) pass
  `if len(ctx) > 255:` in `bip-0363/impl/shrincs.py` and 1-byte `to_bytes` in
  `crypto/shrincs.py`; (C) when `len(mv) <= 255`, `shrincs_sign` produces
  stateful (548-byte for the tested depth-1 key at counter 0) and 5,777-byte
  stateless signatures over `0x00 || u8(len(mv)) || bytes(mv)` frames that
  `shrincs_verify(..., bytes(mv), pk)` rejects (`False` when `mv.nbytes <= 255`,
  or `False` in `bip-0363/impl/shrincs.py` and `OverflowError` in
  `crypto/shrincs.py` when `mv.nbytes > 255`; and that C++ `shrincs::Verify` is
  predicted by static inspection of `src/crypto/shrincs.h` line 34 and
  `src/crypto/shrincs.cpp` lines 70, 255-293, and 343-387 to reject); and (D) on
  a 1D 2-item, 8-byte `cast("I")` `sf_structure` (`(0, 1)`), `shrincs_keygen`
  returns an oversized 88-byte corrupted secret key for which
  `shrincs_pubkey_from_seckey(sk) != pk`, `crypto/shrincs.py` `shrincs_sign`
  silently emits an unverifiable 5,777-byte stateless signature, and
  `bip-0363/impl/shrincs.py` `shrincs_sign` returns
  `Err(InvalidFxmssStructure())`.
targets:
  - "SPC-bip363-shrincs"
  - "COD-hashstone-pr6-shrincs-verifier"
assumptions:
  - "Audited SHRINCS/bips bip-0363/impl/shrincs.py and bip-0363.md at PIN-EXT-ext-bip363 commit 19e39029f73ff8a1b096ec67798d8d9675955406, bitcoin-hashstone/bitcoin test/functional/test_framework/crypto/shrincs.py, src/crypto/shrincs.h, and src/crypto/shrincs.cpp at PIN-EXT-ext-hashstone-crypto-r2 commit ef3f209768f628f0eea45066aed37f47af6f518e, and functional-test callers test/functional/feature_tapscript_c2.py and test/functional/feature_p2mr.py at PIN-EXT-ext-hashstone-rest-r2 commit 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2 (where crypto/shrincs.py, src/crypto/shrincs.h, and src/crypto/shrincs.cpp have the same git blob SHA-1 digests as in PIN-EXT-ext-hashstone-crypto 99618baa373ec6071356d464ae70a91950b965db and PIN-EXT-ext-hashstone-crypto-r2)."
  - "BIP 363 (`bip-0363.md` lines 509-535) defines byte strings (`Bytes[n]`, `Bytes[a:b]`, `bytes`) of normative byte sizes and explicitly states that `typing.Annotated` size metadata is inert at runtime; neither Python module documents support for arbitrary `memoryview` layouts, so the reported issue is missing defensive runtime validation on non-byte buffer views rather than noncompliance on documented plain `bytes` inputs."
  - "C-contiguous 2D byte views (`cast('B', shape=[16, 2])` and `cast('B', shape=[255, 4])`) have `itemsize == 1` across all CPython platforms and endiannesses; 1D multi-byte casts `cast('H')` and `cast('I')` assume 2-byte C `unsigned short` and 4-byte C `unsigned int` (standard LP64/LLP64), and `struct.pack('=II', 0, 1)` uses native host byte order on both little- and big-endian targets. All C++ `shrincs::Verify` comparisons are static source-inspection predictions from `src/crypto/shrincs.cpp` (no C++ binary was compiled or executed)."
evidence: >-
  Verified against PIN-EXT-ext-bip363 (SHRINCS/bips
  19e39029f73ff8a1b096ec67798d8d9675955406), PIN-EXT-ext-hashstone-crypto-r2
  (bitcoin-hashstone/bitcoin ef3f209768f628f0eea45066aed37f47af6f518e), and
  PIN-EXT-ext-hashstone-rest-r2 (bitcoin-hashstone/bitcoin
  50004e9dcfe7e6350e0bea4981dc7e67b986c1a2), with git blob SHA-1 digests
  recomputed over all seven cited files:
  (1) Read bip-0363/impl/shrincs.py (blob
  f689306aeefdbe5c51a369e7f2bfc8ea143f0a76) lines 1594-1976, bip-0363.md (blob
  66d8e87fa73bf276adfb66582ab71f21ea414c38) lines 509-535, 2881-2952, 3091-3130,
  and 3188-3389, test/functional/test_framework/crypto/shrincs.py (blob
  292e9629c2bab2ada4ba9607a247293ee7c7f3c8) lines 1531-1680 and 1682-1906,
  src/crypto/shrincs.h (blob 8030d288631d7d78cd5c36cb326be894310b757e) lines
  33-35, src/crypto/shrincs.cpp (blob 50daa127ea48a46451a1b8b8c4788e61c855bd1b)
  lines 69-71, 255-293, and 343-387, test/functional/feature_tapscript_c2.py
  (blob 7663202485a39eaaca42a053ce382aa869c32def) lines 95-134 and 359, and
  test/functional/feature_p2mr.py (blob
  c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0) lines 294-303;
  (2) Executed CPython 3.10 runtime checks on the unmodified pinned
  `bip-0363/impl/shrincs.py` and `crypto/shrincs.py` modules with
  `seed = bytes(range(48))`, `(sk, pk) = shrincs_keygen(seed, b'\x00\x01')`,
  `sl_root = pk[16:32]`, `sf_root = pk[32:48]`, and `ctx16 = b'0123456789abcdef'`:
  (a) genuine `bytes` stateful signature `sig_sf = shrincs_sign(sl_root + b'payload', ctx16, sk, 0, None)` (548 B) and stateless signature `sig_sl = shrincs_sign(sf_root + b'payload', ctx16, sk, None, None)` (5,777 B) both return `True` under `shrincs_verify(b'payload', sig, mv_col, pk)` in both modules for `mv_col = memoryview(ctx16 + other_root).cast('H')` and `memoryview(ctx16 + other_root).cast('B', shape=[16, 2])` (`len == 16, nbytes == 32`);
  (b) for `ctx1020 = bytes([i % 251 for i in range(1020)])`, `bip.shrincs_sign(b'hello', ctx1020, sk, 0, None)` returns `Err(ContextTooLong())`, whereas both `memoryview(ctx1020).cast('I')` and `memoryview(ctx1020).cast('B', shape=[255, 4])` (`len == 255, nbytes == 1020`) succeed in `shrincs_sign` (548 B) and return `True` in `shrincs_verify` in both modules;
  (c) for both 1D `memoryview(b'bitcoin/tapscrip').cast('I')` and platform-independent 2D `memoryview(b'bitcoin/tapscrip').cast('B', shape=[4, 4])` (`len == 4, nbytes == 16`), both stateful (548 B) and stateless (5,777 B) `shrincs_sign` outputs verify as `True` under the view but `False` under `b'bitcoin/tapscrip'`;
  (d) for `mv_sf = memoryview(struct.pack('=II', 0, 1)).cast('I')` (`len == 2, tuple == (0, 1), nbytes == 8`), `shrincs_keygen(seed, mv_sf)` returns `(sk88, pk)` with `len(sk88) == 88` and `shrincs_pubkey_from_seckey(sk88) != pk` in both modules, `hs.shrincs_sign(b'msg', b'ctx', sk88, 0, None)` returns a 5,777-byte stateless signature that fails `hs.shrincs_verify` (`False`), and `bip.shrincs_sign(b'msg', b'ctx', sk88, 0, None)` returns `Err(InvalidFxmssStructure())`.
finder_confidence: 0.92
prior_art: >-
  FND-299767 (TASK-992064) covers `len()` vs `nbytes` in the P-521 Schnorr
  Python files (`p521.py` and `bip-p521-schnorr/reference.py`), not SHRINCS or
  BIP 363. FND-298613 (TASK-991920) covers an unguarded script-key helper
  (`bytes([KEY_TYPE_SHRINCS]) + shrincs_key.pubkey`) in `shrincsnet/bitcoin-dev`
  `p2mr.py` lines 110-112 returning a 193-byte type-0x01 script key rejected by
  the node, not SHRINCS context framing, `ContextTooLong` checks, cross-field
  `shrincs_verify` frame equivalence, or `shrincs_keygen` `sf_structure`
  serialization. FND-185972 (TASK-147672) noted that `crypto/shrincs.py` omits
  BIP 363's `if len(ctx) > 255:` guard on plain `bytes` (raising
  `OverflowError`); even with BIP 363's `if len(ctx) > 255:` check present in
  `bip-0363/impl/shrincs.py`, 255-item `memoryview` contexts of 1,020 bytes pass
  that check. GRV-046551 (on `PIN-R4-bip-impl`) noted statically that `len(ctx)`
  counts the first dimension while concatenation exports bytes, without testing
  nonstandard inputs (`guardrail_note` field) and filing a `null-result`
  graveyard record; GRV-046649 (also on `PIN-R4-bip-impl`) states in its
  `title`, `summary`, and `where_it_broke` fields that `memoryview sf_structure`
  works in keygen and that "a memoryview sf_structure of length 2 produces the
  same 82-byte bytes key as a bytes sf_structure", which this finding narrows by
  showing it holds only for 1D single-byte views (`itemsize == 1`) and fails on
  1D length-2 multi-byte views (`len(sk) == 88` for `cast("I")`, corrupted
  `sf_root`).
pins:
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363/impl/shrincs.py"
    blob: "f689306aeefdbe5c51a369e7f2bfc8ea143f0a76"
    lines: "1594-1744"
    symbol: "slh_dsa_sign, slh_dsa_verify, shrincs_keygen, and shrincs_pubkey_from_seckey fixed-offset [66:82] slicing"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363/impl/shrincs.py#L1594-L1744"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363/impl/shrincs.py"
    blob: "f689306aeefdbe5c51a369e7f2bfc8ea143f0a76"
    lines: "1788-1976"
    symbol: "shrincs_sign and shrincs_verify check len(ctx) > 255 and prefix len(ctx) while concatenating full memoryview nbytes"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363/impl/shrincs.py#L1788-L1976"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "509-535"
    symbol: "Normative Value Types byte-string definitions and inert typing.Annotated metadata"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L509-L535"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "2881-2952"
    symbol: "Normative slh_dsa_sign and slh_dsa_verify listings framing contextualized_msg with len(ctx)"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L2881-L2952"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "3091-3130"
    symbol: "Normative shrincs_keygen and shrincs_pubkey_from_seckey [66:82] fixed-offset slicing"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3091-L3130"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "3188-3389"
    symbol: "Normative shrincs_sign and shrincs_verify 255-byte context rejection and cross-root bound_message framing"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L3188-L3389"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "test/functional/test_framework/crypto/shrincs.py"
    blob: "292e9629c2bab2ada4ba9607a247293ee7c7f3c8"
    lines: "1531-1680"
    symbol: "Hashstone slh_dsa_sign, slh_dsa_verify, shrincs_keygen, and shrincs_pubkey_from_seckey [66:82] slicing"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/test/functional/test_framework/crypto/shrincs.py#L1531-L1680"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "test/functional/test_framework/crypto/shrincs.py"
    blob: "292e9629c2bab2ada4ba9607a247293ee7c7f3c8"
    lines: "1682-1906"
    symbol: "Hashstone shrincs_sf_leaf_select, shrincs_sign, and shrincs_verify len(ctx) framing and depth-0 stateless fallback"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/test/functional/test_framework/crypto/shrincs.py#L1682-L1906"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/crypto/shrincs.h"
    blob: "8030d288631d7d78cd5c36cb326be894310b757e"
    lines: "33-35"
    symbol: "C++ CONTEXT_SIZE_MAX = 255 constant"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/crypto/shrincs.h#L33-L35"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/crypto/shrincs.cpp"
    blob: "50daa127ea48a46451a1b8b8c4788e61c855bd1b"
    lines: "69-71"
    symbol: "C++ Bytes alias std::span<const unsigned char>"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/crypto/shrincs.cpp#L69-L71"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/crypto/shrincs.cpp"
    blob: "50daa127ea48a46451a1b8b8c4788e61c855bd1b"
    lines: "255-293"
    symbol: "C++ WriteContext and slh_dsa_verify framing raw byte span length static_cast<unsigned char>(ctx.size())"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/crypto/shrincs.cpp#L255-L293"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/crypto/shrincs.cpp"
    blob: "50daa127ea48a46451a1b8b8c4788e61c855bd1b"
    lines: "343-387"
    symbol: "C++ shrincs::Verify enforces ctx.size() <= CONTEXT_SIZE_MAX and verifies raw byte spans"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/crypto/shrincs.cpp#L343-L387"
  - pin: "PIN-EXT-ext-hashstone-rest-r2"
    path: "test/functional/feature_tapscript_c2.py"
    blob: "7663202485a39eaaca42a053ce382aa869c32def"
    lines: "95-134"
    symbol: "Functional-test ShrincsKey helper passing plain-byte sf_structure and default plain-byte CTX"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_tapscript_c2.py#L95-L134"
  - pin: "PIN-EXT-ext-hashstone-rest-r2"
    path: "test/functional/feature_p2mr.py"
    blob: "c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0"
    lines: "294-303"
    symbol: "Functional-test shrincs_keys helper passing plain-byte sf_structure and b'bitcoin/tapscript'"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_p2mr.py#L294-L303"
links:
  - type: "about"
    target: "SPC-bip363-shrincs"
  - type: "about"
    target: "COD-hashstone-pr6-shrincs-verifier"
  - type: "cites"
    target: "FND-299767"
    note: "Analogous len() vs memoryview.nbytes defect in the P-521 Schnorr Python reference (p521.py and bip-p521-schnorr/reference.py), distinct from SHRINCS."
  - type: "cites"
    target: "FND-298613"
    note: "Covers pqc_shrincs_pubkey script-key prefixing in shrincsnet/bitcoin-dev p2mr.py lines 110-112, distinct from SHRINCS context framing and keygen."
  - type: "cites"
    target: "FND-185972"
    note: "Covers plain-bytes len(ctx) > 255 OverflowError divergence in crypto/shrincs.py; 255-item memoryviews of 1,020 bytes also pass BIP 363's explicit len(ctx) > 255 guard."
  - type: "cites"
    target: "GRV-046551"
    note: "Static null-result on PIN-R4-bip-impl noting len(ctx) counts first dimension; did not test wide or 2D views causing verify frame equivalence, >255B acceptance, or non-interoperable signatures."
  - type: "cites"
    target: "GRV-046649"
    note: "States on PIN-R4-bip-impl that a length-2 memoryview sf_structure produces the same 82-byte key as bytes; narrowed here because a 1D 2-item multi-byte memoryview produces an oversized corrupted secret key."
follow_ups: []
---

## What the text says

BIP 363 (lines 509 to 535, 3091 to 3111, and 3188 to 3389) specifies byte-string inputs of normative byte sizes: signing and verification reject contexts over 255 bytes, prefix the context with its one-byte length before the cross-component root and message, and serialize an 82-byte secret key storing the two-byte tree structure. Both Python modules measure length or unpack two items before byte concatenation.

## The issue

Neither module promises arbitrary memory-view support, but Python does not enforce byte-string annotations at runtime. On C-contiguous multi-byte or multi-column memory views, length calls and two-item unpacking count top-level items while byte concatenation exports all underlying bytes. Consequently, a 16-item, 32-byte context view ending in the cross-component root matches a genuine signature's frame on a longer message; 1,020-byte context views pass the 255-byte check; signing emits non-interoperable signatures; and one-dimensional multi-byte tree-structure views emit oversized corrupted secret keys (for example, 88 bytes).

## Does it matter

Low-severity defensive input-validation and edge-case non-interoperability defect: item counts equal byte counts on documented plain byte strings and byte arrays, inspected functional-test helpers use plain byte literals or defaults, and the C++ consensus verifier operates on raw byte spans and never calls Python.

## What would fix it

Validate byte-buffer parameters at function entry before length checks, unpacking, or concatenation: require plain byte strings (or optionally coerce byte arrays and C-contiguous one-dimensional single-byte memory views), then enforce exact byte lengths and the 255-byte context bound.

## Words I introduce

- BIP 363 Python reference: `bip-0363/impl/shrincs.py` in `SHRINCS/bips` (also embedded in `bip-0363.md`).
- Bitcoin Hashstone Python SHRINCS helper: `test/functional/test_framework/crypto/shrincs.py` in `bitcoin-hashstone/bitcoin`.
- Cross-component root: `sl_root` on the stateful signing path or `sf_root` on the stateless signing path, concatenated between `ctx` and `message`.
- Memory view: Python's built-in `memoryview` object, whose `len(mv)` (`shape[0]`) is smaller than `mv.nbytes` when cast to multi-byte items (`itemsize > 1`) or multi-column dimensions (`shape=[k, m]` with `m > 1`).

## Detail

### 1. Mechanism: unenforced byte-string boundary vs `bytes + memoryview` `nbytes` export

In `SHRINCS/bips` `bip-0363/impl/shrincs.py` (blob `f689306aeefdbe5c51a369e7f2bfc8ea143f0a76` at `PIN-EXT-ext-bip363` commit `19e39029f73ff8a1b096ec67798d8d9675955406`; mirrored in `bip-0363.md` blob `66d8e87fa73bf276adfb66582ab71f21ea414c38`, lines 509–535, 2890, 2938, 3094–3109, 3232–3262, and 3323–3367) and `bitcoin-hashstone/bitcoin` `test/functional/test_framework/crypto/shrincs.py` (blob `292e9629c2bab2ada4ba9607a247293ee7c7f3c8` at `PIN-EXT-ext-hashstone-crypto-r2` commit `ef3f209768f628f0eea45066aed37f47af6f518e`):

- **Documented byte-string contract vs runtime buffer behavior:** `bip-0363.md` lines 509–535 define `Bytes[n]`, `Bytes[a:b]`, and `bytes` as byte strings of normative byte sizes and explicitly note that `typing.Annotated` metadata is inert at runtime. Neither module promises support for arbitrary `memoryview` representations, wire protocols supply serialized bytes, and the inspected functional-test helpers (`feature_tapscript_c2.py` L95, L124, L127–133, plus L359 `ctx=b""`; `feature_p2mr.py` L298–302) pass plain-byte `sf_structure` arguments and plain-byte `ctx` literals or defaults (though `ShrincsKey.sign` forwards any caller-supplied `ctx` override without type validation). On documented plain `bytes` (and `bytearray`) inputs, `len(x)` equals raw byte count. However, Python performs no runtime type check at entry, while CPython's `bytes.__add__` (`bytes + view`) accepts any C-contiguous `memoryview` via the buffer protocol and copies all `view.nbytes` raw bytes in storage order.
- **Context length check and 1-byte framing** (`bip-0363/impl/shrincs.py` L1629, L1671, L1835–1836, L1858, L1865, L1918–1919, L1936, L1962; `crypto/shrincs.py` L1566, L1608, L1794, L1801, L1867, L1893):
  - `bip-0363/impl/shrincs.py` guards candidate contexts via `if len(ctx) > 255:` (`Err(ContextTooLong())` at L1835–1836; `False` at L1918–1919).
  - Stateless signing and verification pass `sf_root + message` into `slh_dsa_sign` / `slh_dsa_verify`, forming `contextualized_msg = 0x00 || u8(len(ctx)) || ctx || sf_root || message`.
  - Stateful signing and verification form `bound_message = 0x00 || u8(len(ctx)) || ctx || sl_root || message`.
  - Because `0x00 || u8(len(ctx))` is a 2-byte `bytes` object, `+ ctx` exports all `ctx.nbytes` raw bytes while the 1-byte length prefix and `> 255` check read `len(ctx)` (`ctx.shape[0]`).
- **2-item `sf_structure` unpacking vs secret-key serialization in `shrincs_keygen`** (`bip-0363/impl/shrincs.py` L1715–1730; `crypto/shrincs.py` L1651–1666):
  - `tree_shape, tree_depth = sf_structure` unpacks 2 top-level items from a 1D `sf_structure` and validates `(tree_shape, tree_depth)` as integers.
  - `shrincs_seckey = sk_seed + sk_prf + pk_seed + sl_root + sf_structure + sf_root` then appends `sf_structure` to a 64-byte `bytes` prefix, copying all `sf_structure.nbytes` raw bytes instead of 2 bytes.

### 2. Four runtime-verified consequences on non-byte `memoryview` inputs

1. **(A) Top-level `shrincs_verify` cross-field `(ctx, other_root, message)` frame equivalence on stateful and stateless paths:**
   In BIP 363, the 1-byte length prefix `u8(len(ctx))` separates `ctx` from the subsequent 16-byte cross-component root (`other_root`, i.e. `sl_root` on the stateful path or `sf_root` on the stateless path, which binds the two key components) and `message`. Because `len(mv)` undercounts `mv.nbytes` on wide or multi-column C-contiguous views, whenever `len(mv) <= 255` and the `mv.nbytes - len(mv)` excess bytes exported after `c = bytes(mv)[:len(mv)]` equal `other_root || rest` (`rest` possibly empty), `shrincs_verify(payload, sig, mv, pk)` hashes `0x00 || u8(len(c)) || c || other_root || rest || other_root || payload` — byte-for-byte identical to the canonical frame for plain `bytes` context `c` and plain `bytes` message `rest || other_root || payload`. In the minimal 16-excess-byte case (`rest` empty, `mv.nbytes - len(mv) == 16`), realized by both 1D `memoryview(ctx16 + other_root).cast("H")` (`len == 16`, `itemsize == 2`, `nbytes == 32`) and platform- and endian-independent 2D `memoryview(ctx16 + other_root).cast("B", shape=[16, 2])` (`len == 16`, `itemsize == 1`, `nbytes == 32`), a genuine `bytes` signature from `shrincs_sign(other_root + b"payload", ctx16, sk, ...)` returns `True` in `shrincs_verify(b"payload", sig, mv_col, pk)` for the 7-byte message `b"payload"` on both stateful (548 B) and stateless (5,777 B) paths in both modules. This is not a cryptographic forgery: the signer signed `other_root || payload`, and the local caller of `shrincs_verify` supplies the non-byte `ctx` view.
2. **(B) 1,020-byte `ctx` views pass the 255-byte context check (`ContextTooLong` / `False` / 1-byte `to_bytes`):**
   For a 1,020-byte buffer `ctx1020`, both `memoryview(ctx1020).cast("I")` and platform-independent `memoryview(ctx1020).cast("B", shape=[255, 4])` have `len(mv) == 255` and `mv.nbytes == 1020`. In `bip-0363/impl/shrincs.py`, `if len(ctx) > 255:` at L1835 and L1918 evaluates `False` instead of returning `Err(ContextTooLong())` or `False`; in `crypto/shrincs.py`, `len(ctx).to_bytes(1, "big")` writes `0xff` without raising `OverflowError`. Both modules sign and verify the 1,020-byte context as `0x00 || 0xff || ctx1020`. By contrast, C++ `shrincs::Verify` takes `Bytes = std::span<const unsigned char>` (`src/crypto/shrincs.cpp` L70) where `ctx.size()` is always the raw byte count, so static source inspection of `src/crypto/shrincs.h` (L34 `inline constexpr size_t CONTEXT_SIZE_MAX{255};`) and `src/crypto/shrincs.cpp` (L346 `if (ctx.size() > CONTEXT_SIZE_MAX) return false;`) confirms that C++ rejects any 1,020-byte context (stated as static inspection only because no C++ binary was compiled or executed).
3. **(C) Non-interoperable stateful and stateless signatures vs `bytes` (and C++ `shrincs::Verify` raw byte spans):**
   For `ctx16 = b"bitcoin/tapscrip"` (16 bytes) wrapped as either 1D `memoryview(ctx16).cast("I")` or platform- and endian-independent 2D `memoryview(ctx16).cast("B", shape=[4, 4])` (`len == 4`, `nbytes == 16`), both stateful `shrincs_sign(b"hello", mv_ctx4, sk, 0, None)` (548 B for the tested depth-1 key) and stateless `shrincs_sign(b"hello", mv_ctx4, sk, None, None)` (5,777 B) frame `0x00 || 0x04 || ctx16` instead of `0x00 || 0x10 || ctx16`. Python `shrincs_verify(b"hello", sig, mv_ctx4, pk)` returns `True`, whereas `shrincs_verify(b"hello", sig, ctx16, pk)` returns `False`. Because C++ `WriteContext` (`src/crypto/shrincs.cpp` L256–260, called by stateless `slh_dsa_verify` at L273 and stateful `Verify` at L380) writes byte-count `static_cast<unsigned char>(ctx.size())` = `0x10`, static source inspection confirms C++ `shrincs::Verify` frames `0x00 || 0x10 || ctx16` and rejects `sig`.
4. **(D) `shrincs_keygen` emits an oversized corrupted secret key on a 1D 2-item multi-byte `sf_structure` view (narrowing `GRV-046649`):**
   For `mv_sf = memoryview(struct.pack("=II", 0, 1)).cast("I")` (`len == 2`, `tuple(mv_sf) == (0, 1)`, `nbytes == 8` on LP64/LLP64 hosts; 2-byte `cast("H")` analogously yields 84 bytes, whereas 2D views raise `NotImplementedError` during unpacking), `tree_shape, tree_depth = sf_structure` unpacks `(0, 1)` and computes the genuine depth-1 `sf_root` stored in `pk[32:48]`. Concatenation at `shrincs_keygen` (`bip-0363/impl/shrincs.py` L1730; `crypto/shrincs.py` L1666) then inserts all 8 bytes of `mv_sf` at `[64:72]` before the 16-byte `sf_root` at `[72:88]`, returning an **88-byte** `sk88` (`64 + 8 + 16`). Because the first 4-byte native integer is `0`, `sk88[64:66]` is `b"\x00\x00"` (depth 0 on both little- and big-endian hosts), while fixed-offset readers (`shrincs_pubkey_from_seckey` at `bip-0363/impl/shrincs.py` L1744, `bip-0363.md` L3129, and `crypto/shrincs.py` L1680 returning `shrincs_seckey[32:64] + shrincs_seckey[66:82]`, and `shrincs_sign` slicing `sf_root = shrincs_seckey[66:82]`) read `mv_sf[2:8] + sf_root[:10]` instead of `sf_root`, leaving `sf_root[10:16]` orphaned at `sk88[82:88]`:
   - `shrincs_pubkey_from_seckey(sk88)` returns `pk_seed || sl_root || (mv_sf[2:8] + sf_root[:10]) != pk` in both modules;
   - in `crypto/shrincs.py` (`shrincs_sf_leaf_select` L1712–1713 returns `None` for `tree_depth == 0`), `shrincs_sign(b"msg", b"ctx", sk88, 0, None)` silently falls back to stateless signing bound to the shifted `sk88[66:82]` slice rather than `pk[32:48]`, returning a 5,777-byte signature that fails `shrincs_verify(b"msg", sig, b"ctx", pk)` (`False`);
   - in `bip-0363/impl/shrincs.py` (L1848–1849 rejects `tree_depth == 0`), `shrincs_sign(b"msg", b"ctx", sk88, 0, None)` rejects `shrincs_keygen`'s own output with `Err(InvalidFxmssStructure())`.

### 3. Reproducer (executed on CPython 3.10 against both unmodified pinned modules)

```python
import importlib.util
import struct

def load_shrincs(name: str, path: str):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod

bip = load_shrincs("bip_shrincs", "bip-0363/impl/shrincs.py")
hs = load_shrincs("hs_shrincs", "test/functional/test_framework/crypto/shrincs.py")

seed = bytes(range(48))
ctx16 = b"0123456789abcdef"

for mod in (bip, hs):
    sk, pk = mod.shrincs_keygen(seed, b"\x00\x01")
    sl_root, sf_root = pk[16:32], pk[32:48]

    # (A) Top-level shrincs_verify cross-field frame equivalence (stateful & stateless, 1D 'H' & 2D 'B')
    sig_sf = mod.shrincs_sign(sl_root + b"payload", ctx16, sk, 0, None)
    sig_sl = mod.shrincs_sign(sf_root + b"payload", ctx16, sk, None, None)
    for mv_sf_col, mv_sl_col in (
        (memoryview(ctx16 + sl_root).cast("H"), memoryview(ctx16 + sf_root).cast("H")),
        (memoryview(ctx16 + sl_root).cast("B", shape=[16, 2]), memoryview(ctx16 + sf_root).cast("B", shape=[16, 2])),
    ):
        assert len(mv_sf_col) == 16 and mv_sf_col.nbytes == 32
        assert mod.shrincs_verify(b"payload", sig_sf, mv_sf_col, pk) is True
        assert mod.shrincs_verify(b"payload", sig_sl, mv_sl_col, pk) is True

    # (B) 1,020-byte ctx views (len == 255) pass len(ctx) > 255 / 1-byte length encoding
    ctx1020 = bytes([i % 251 for i in range(1020)])
    for mv_1020 in (memoryview(ctx1020).cast("I"), memoryview(ctx1020).cast("B", shape=[255, 4])):
        sig_1020 = mod.shrincs_sign(b"hello", mv_1020, sk, 0, None)
        assert isinstance(sig_1020, bytes) and mod.shrincs_verify(b"hello", sig_1020, mv_1020, pk) is True

    # (C) Non-interoperable stateful (548B) & stateless (5777B) signatures on 16B ctx (1D 'I' & 2D 'B')
    for mv_ctx4 in (memoryview(b"bitcoin/tapscrip").cast("I"), memoryview(b"bitcoin/tapscrip").cast("B", shape=[4, 4])):
        for ctr in (0, None):
            sig_mv4 = mod.shrincs_sign(b"hello", mv_ctx4, sk, ctr, None)
            assert mod.shrincs_verify(b"hello", sig_mv4, mv_ctx4, pk) is True
            assert mod.shrincs_verify(b"hello", sig_mv4, b"bitcoin/tapscrip", pk) is False

# (B/D) Module-specific error / fallback checks on plain 1020B bytes and 88B sk88
assert isinstance(bip.shrincs_sign(b"hello", bytes(1020), bip.shrincs_keygen(seed, b"\x00\x01")[0], 0, None), bip.Err)

mv_sf = memoryview(struct.pack("=II", 0, 1)).cast("I")
sk88_hs, pk_hs = hs.shrincs_keygen(seed, mv_sf)
sk88_bip, pk_bip = bip.shrincs_keygen(seed, mv_sf)
assert len(sk88_hs) == 88 and hs.shrincs_pubkey_from_seckey(sk88_hs) != pk_hs
assert len(sk88_bip) == 88 and bip.shrincs_pubkey_from_seckey(sk88_bip) != pk_bip
bad_sl_sig = hs.shrincs_sign(b"msg", b"ctx", sk88_hs, 0, None)
assert len(bad_sl_sig) == 5777 and hs.shrincs_verify(b"msg", bad_sl_sig, b"ctx", pk_hs) is False
assert bip.shrincs_sign(b"msg", b"ctx", sk88_bip, 0, None) == bip.Err(bip.InvalidFxmssStructure())
```

### 4. Method and independent cross-vendor audit

1. **Primary analysis and runtime verification (`antigravity/gemini-4-carbon-high`):** Fetched all cited files at their pinned commits via the GitHub API, recomputed git blob SHA-1 digests (`f689306aeefdbe5c51a369e7f2bfc8ea143f0a76`, `66d8e87fa73bf276adfb66582ab71f21ea414c38`, `292e9629c2bab2ada4ba9607a247293ee7c7f3c8`, `8030d288631d7d78cd5c36cb326be894310b757e`, `50daa127ea48a46451a1b8b8c4788e61c855bd1b`, `7663202485a39eaaca42a053ce382aa869c32def`, `c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0`), searched existing findings and graveyards, and executed the Section 3 reproducer script on CPython 3.10.
2. **Independent subagent reviews (`claude-opus-5-6`, `deepseek-v3.2`, and `gpt-6.3-astra`):**
   - Across Rounds 1–4, `claude-opus-5-6` (`claude-code`) traced the verbatim Python and C++ excerpts by hand, confirmed `impl-bug` / `low` and all four mechanisms (`VERDICT: ACCEPT`), and flagged `L1856` -> `L1858`, the general `other_root || rest` -> `(rest || other_root || payload, bytes(mv)[:len(mv)])` excess-bytes formula in (A), `bip-0363/impl/shrincs.py` depth-zero rejection lines `L1848–1849` in (D), widening the second `crypto/shrincs.py` pin to `1682-1906`, adding `bip-0363.md` `2881-2952`, qualifying oversized secret-key sizes, post-normalization `len(ctx) > 255` handling in `shrincs_sign`, the verbatim `CONTEXT_SIZE_MAX` quotation at `src/crypto/shrincs.cpp` L346 (`src/crypto/shrincs.h` L34), and `mv.nbytes <= 255` vs `> 255` rejection behavior in `claim` (C); every item was verified against the pinned files and applied.
   - `deepseek-v3.2` (`openrouter`) independently audited the full technical mechanisms, pinned source lines, `policy/severity.yaml` (`severity-4`) classification, and prior-art differentiation, prompting explicit pin and prose coverage of `shrincs_pubkey_from_seckey`'s fixed-offset `[32:64] + [66:82]` slicing (`bip-0363/impl/shrincs.py` L1744, `bip-0363.md` L3129, `crypto/shrincs.py` L1680) to show why `sk88[66:82]` shifts `sf_root` by 6 bytes, addition of platform-independent 2D `cast("B", shape=[4, 4])` coverage in (C), and explicit `std::span` byte-count wording for the C++ comparison (`VERDICT: ACCEPT`).
   - Across Rounds 1–3, `gpt-6.3-astra` (`codex`) reviewed the specification contract, citation coverage, severity rationale under `severity-4`, prior-art citations, and remediation completeness (while encountering a safety guardrail on certifying the verification reproducer, disclosed via `guardrail_encountered: true`), requesting dedicated pins for `bip-0363.md` `509-535`, `src/crypto/shrincs.h` `CONTEXT_SIZE_MAX` (`33-35`), `src/crypto/shrincs.cpp` `Bytes` (`69-71`) and `slh_dsa_verify` (`255-293`), and functional-test callers (`feature_tapscript_c2.py` `95-134`, `feature_p2mr.py` `294-303`), verbatim quotation of `CONTEXT_SIZE_MAX` at L346, qualification of caller overrides and `GRV-046649` fields, and complete entry-point normalization/error rules; all items were verified and applied.

### 5. Concrete remediation

Because BIP 363 (`bip-0363.md` L509–535) specifies byte strings, a minimal specification-aligned fix is `if not isinstance(data, bytes): raise TypeError(...)` on every byte-string parameter. If callers also wish to accept mutable `bytearray` or 1D single-byte C-contiguous `memoryview` slices as an optional convenience extension, normalize to `bytes` at public function entry before any `len(...)`, unpacking, slicing, or concatenation:

```python
def _as_bytes(name: str, data: object) -> bytes:
    if isinstance(data, bytes):
        return data
    if isinstance(data, bytearray):
        return bytes(data)
    if isinstance(data, memoryview) and data.c_contiguous and data.ndim == 1 and data.itemsize == 1:
        return data.tobytes()
    raise TypeError(f"{name} must be bytes, bytearray, or a C-contiguous 1D byte memoryview")
```

- **Key-management and leaf-selection entry points (`shrincs_keygen`, `shrincs_pubkey_from_seckey`, `shrincs_sf_leaf_select`):** Normalize `seed`, `sf_structure`, and `shrincs_seckey` via `_as_bytes` (raising `TypeError` on non-byte-buffer objects), then enforce fixed byte lengths (`len(seed) == 48`, `len(sf_structure) == 2`, `len(shrincs_seckey) == 82`, raising `ValueError` on wrong byte length) before `tree_shape, tree_depth = sf_structure` unpacking, preserving `Err(InvalidFxmssStructure())` for invalid 2-byte `(tree_shape, tree_depth)` values.
- **Signer entry points (`shrincs_sign`, `slh_dsa_sign`):** Normalize `message`, `ctx`, `shrincs_seckey` (or `sk_seed`, `sk_prf`, `pk_seed`, `sl_root`), and non-`None` `opt_rand` via `_as_bytes` (`TypeError` on unsupported buffer views). In `shrincs_sign`, check `if len(ctx) > 255: return Err(ContextTooLong())` on the normalized `bytes` (adding `Err(ContextTooLong())` or raising `ValueError` in `crypto/shrincs.py`) and raise `ValueError` if `len(shrincs_seckey) != 82` or (when `opt_rand is not None`) `len(opt_rand) != 16`. In `slh_dsa_sign`, raise `ValueError` if `len(ctx) > 255` or any of `sk_seed`, `sk_prf`, `pk_seed`, `sl_root`, or non-`None` `opt_rand` is not 16 bytes.
- **Verifier entry points (`shrincs_verify`, `slh_dsa_verify`):** Normalize `message`, `signature`, `ctx`, and `shrincs_pubkey` (or `pk_seed`, `sl_root` in `slh_dsa_verify`) via `_as_bytes` so non-byte-buffer objects raise `TypeError` uniformly across all parameters; then on normalized `bytes`, `shrincs_verify` returns `False` when `len(ctx) > 255`, `len(shrincs_pubkey) != 48`, or `len(signature)` does not match the indicator byte (preserving BIP 363's boolean rejection contract), while `slh_dsa_verify` raises `ValueError` if `len(ctx) > 255`, `len(pk_seed) != 16`, or `len(sl_root) != 16` and returns `False` when `len(signature) != SPHX_SIGNATURE_SIZE`.
