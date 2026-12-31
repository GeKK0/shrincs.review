---
id: "FND-246194"
type: "finding"
title: "Stateless signer helpers in impl/shrincs.py omit runtime sk_seed length checks"
summary: "All nine stateless signer helpers in impl/shrincs.py and bip-XXXX.md annotate sk_seed: Bytes[16] without runtime length checks. Direct calls with 0-, 15-, 17-, or 100-byte seeds return verifying keys and signatures without raising; b'' hashes public inputs only."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "clean-room re-derivation and draft"
    - model: "gemini"
      tool: "antigravity"
      role: "independent verification and consistency audit"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969795"
lease: "LSE-285411"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml (a deviation with no plausible path to a broken
  property; defence-in-depth suggestions; edge-case non-interoperability with no security effect).
  bip-XXXX.md L512-518 (and impl/shrincs.py L177-181) assigns annotated-type preconditions to
  callers and notes that implementations need not check them at runtime when top-level
  shrincs_keygen, shrincs_sign, and shrincs_verify receive valid inputs, so full SHRINCS
  unforgeability holds for compliant top-level callers. This is therefore a defence-in-depth
  hardening gap on standalone component helpers—most notably slh_dsa_sign, which bip-XXXX.md L95
  identifies with FIPS 205 Algorithm 22 (slh_sign)—where a direct caller passing an empty or
  wrong-length sk_seed silently receives a self-consistent keypair and verifying 5,776-byte
  signature rather than failing closed, directly paralleling low-severity companion findings
  FND-157195, FND-152874, FND-156126, FND-156369, and FND-164288.
claim: >-
  In SHRINCS/shrincs-bip impl/shrincs.py at commit aba7b302fbd97059a52f06c3feb2acde9d3f56e0 (blob
  414ed01cf03ab909cc4c3e1e248b890a33d9b04b; byte-identical to bip-XXXX/impl/shrincs.py at
  SHRINCS/bips 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de) and bip-XXXX.md (blob
  1269d9fabe800d835f1cec0a09066c6c3a4cb763), all nine stateless signer helpers—wots_tw_pubkey_gen
  (L721-752), wots_tw_sign (L754-787), xmss_node (L1002-1042), xmss_sign (L1044-1082),
  hypertree_sign (L1130-1164), fors_sk_gen (L1374-1404), fors_node (L1406-1460), fors_sign
  (L1462-1500), and slh_dsa_sign (L1592-1641)—annotate sk_seed: Bytes[16] with the docstring "a
  16-byte secret" yet perform zero runtime len(sk_seed) == 16 assertions, forwarding sk_seed
  unchanged to PRF (L497-513), which hashes pk_seed || zeros(48) || ADRS.serialize() || sk_seed
  without length framing. In direct full-parameter calls across sk_seed lengths 0, 15, 16, 17,
  and 100 bytes (and 0, 16, 17 bytes for hypertree_sign and slh_dsa_sign), zero helpers raise;
  every wrong-length seed produces a distinct output (16 B keys/nodes; 560 B WOTS-TW, 704 B XMSS,
  2,240 B FORS, 3,520 B hypertree, and 5,776 B SLH-DSA signatures) that verifies True under
  wots_tw_pubkey_from_sig, xmss_pubkey_from_sig, fors_pubkey_from_sig, hypertree_verify, and
  slh_dsa_verify against the key or root derived from the same seed (while failing against the
  16-byte control root). For sk_seed = b"", every WOTS-TW and FORS secret preimage equals SHA-256
  over public inputs alone (pk_seed, 48 zero bytes, and ADRS).
targets:
  - "IMP-bip-impl"
  - "COD-bip-impl-r1-wots-tw"
  - "COD-bip-impl-r1-xmss"
  - "COD-bip-impl-r1-hypertree"
  - "COD-bip-impl-fors-sk-gen"
  - "COD-bip-impl-fors-sign"
  - "COD-bip-impl-slh-dsa"
assumptions:
  - "A caller invokes one or more of the nine stateless signer helpers directly (e.g., as a standalone SLH-DSA/FIPS 205 component, wrapper, or test harness) without first checking len(sk_seed) == 16."
  - "Python does not enforce Annotated Bytes[16] type hints at runtime."
evidence: >-
  Static audit of SHRINCS/shrincs-bip impl/shrincs.py (blob
  414ed01cf03ab909cc4c3e1e248b890a33d9b04b, L171-181, L497-513, L721-787, L1002-1082, L1130-1164,
  L1374-1500, L1592-1641) and SHRINCS/bips bip-XXXX.md (blob
  1269d9fabe800d835f1cec0a09066c6c3a4cb763, L95, L512-518, L1066-1069, L1498-1553, L1944-2012,
  L2104-2122, L2578-2694, L2851-2874), confirming 10/10 body equality between spec and impl, plus
  clean-room python3 -I execution against the unmodified pinned impl/shrincs.py testing all 9
  helpers across sk_seed lengths 0, 15, 16, 17, and 100 B (0, 16, 17 B for hypertree_sign and
  slh_dsa_sign): 41/41 calls returned without raising, all wrong-length signatures verified True
  against their same-seed keys/roots and differed from the 16 B control, and b"" matched
  public-only SHA-256 preimages (WOTS-TW b58ea0ee006b, FORS 309a5cd34bab).
finder_confidence: 0.96
prior_art: >-
  Checked MCP duplicate_check (duplicate: false; max similarity 0.333 against FND-164288, 0.308
  against FND-157195) and audited all related records. FND-164288 (in-review, low; reviews
  REV-027233 and REV-027240 valid, REV-027238 and REV-027305 valid-narrower at low) covers sk_seed length checks
  only in stateful wots_c_pubkey_gen and wots_c_sign. FND-157195 (accepted, low) covers the six
  low-level hash primitives (T_sl, T_sf, T_k, F, H, PRF), not these nine stateless signer helpers
  (where slh_dsa_sign executes PRF_msg_sl and slh_dsa_digest_message and xmss_node/fors_node
  recurse before reaching PRF). FND-152874, FND-156126, FND-156369, and FND-152495 (all accepted,
  low) cover message, digest, and signature lengths rather than sk_seed. FND-164041 (in-review,
  low) covers Bytes[16] checks in H_msg_sl/H_msg_sf/PRF_msg_sl/PRF_msg_sf/slh_dsa_digest_message,
  FND-012992 (accepted, low) covers opt_rand, FND-002294 (accepted, low) covers top-level seed
  slicing, and GRV-018104 targeted AppliedPQC shrincs-rs rather than impl/shrincs.py.
pins:
  - pin: "PIN-R4-bip-impl"
    path: "impl/shrincs.py"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    lines: "497-513"
    symbol: "PRF"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L497-L513"
  - pin: "PIN-R4-bip-impl"
    path: "impl/shrincs.py"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    lines: "721-787"
    symbol: "wots_tw_pubkey_gen, wots_tw_sign"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L721-L787"
  - pin: "PIN-R4-bip-impl"
    path: "impl/shrincs.py"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    lines: "1002-1164"
    symbol: "xmss_node, xmss_sign, hypertree_sign"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L1002-L1164"
  - pin: "PIN-R4-bip-impl"
    path: "impl/shrincs.py"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    lines: "1374-1500"
    symbol: "fors_sk_gen, fors_node, fors_sign"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L1374-L1500"
  - pin: "PIN-R4-bip-impl"
    path: "impl/shrincs.py"
    blob: "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
    lines: "1592-1641"
    symbol: "slh_dsa_sign"
    permalink: "https://github.com/SHRINCS/shrincs-bip/blob/aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py#L1592-L1641"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX.md"
    blob: "1269d9fabe800d835f1cec0a09066c6c3a4cb763"
    lines: "512-518"
    symbol: "Normative input preconditions and runtime-check note"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L512-L518"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX.md"
    blob: "1269d9fabe800d835f1cec0a09066c6c3a4cb763"
    lines: "2851-2874"
    symbol: "slh_dsa_sign"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L2851-L2874"
evidence_receipts:
  - pin_index: 0
    method: "source"
    claim: "None of the nine stateless signer helpers in impl/shrincs.py (L721-787, L1002-1164, L1374-1500, L1592-1641) or PRF (L497-513) checks len(sk_seed) == 16, even where xmss_node, xmss_sign, hypertree_sign, and fors_node assert index/height bounds."
    result: "supports"
    limitations: "Direct static audit of pinned impl/shrincs.py (blob 414ed01cf03ab909cc4c3e1e248b890a33d9b04b)."
  - pin_index: 5
    method: "source"
    claim: "bip-XXXX.md matches all nine function bodies and PRF verbatim, identifies slh_dsa_sign with FIPS 205 Algorithm 22 (L95), and assigns annotated-type preconditions to callers (L512-518)."
    result: "supports"
    limitations: "Direct static audit of pinned bip-XXXX.md (blob 1269d9fabe800d835f1cec0a09066c6c3a4cb763)."
  - pin_index: 4
    method: "runner"
    claim: "Clean-room python3 -I execution on unmodified impl/shrincs.py confirms 41/41 calls across lengths 0, 15, 16, 17, and 100 B (0, 16, 17 B for hypertree_sign and slh_dsa_sign) return without raising and verify True against same-seed keys/roots."
    result: "supports"
    limitations: "Exercises direct component calls; top-level shrincs_keygen and shrincs_sign slice 16 bytes from compliant 48-byte seeds and 82-byte secret keys."
links:
  - type: "about"
    target: "IMP-bip-impl"
  - type: "about"
    target: "COD-bip-impl-r1-wots-tw"
  - type: "about"
    target: "COD-bip-impl-r1-xmss"
  - type: "about"
    target: "COD-bip-impl-r1-hypertree"
  - type: "about"
    target: "COD-bip-impl-fors-sk-gen"
  - type: "about"
    target: "COD-bip-impl-fors-sign"
  - type: "about"
    target: "COD-bip-impl-slh-dsa"
  - type: "cites"
    target: "FND-164288"
    note: "Covers omitted sk_seed length checks in stateful wots_c_pubkey_gen and wots_c_sign only; this finding covers the nine stateless signer helpers."
  - type: "cites"
    target: "FND-157195"
    note: "Covers omitted length checks in low-level PRF and tweaked hashes; this finding covers the nine stateless signer helper entry points."
  - type: "cites"
    target: "FND-152874"
    note: "Covers message and signature length checks in wots_tw_sign and wots_tw_pubkey_from_sig; this finding covers sk_seed."
  - type: "cites"
    target: "FND-156126"
    note: "Covers message and signature length checks in xmss_sign, xmss_pubkey_from_sig, and hypertree_sign; this finding covers sk_seed."
  - type: "cites"
    target: "FND-156369"
    note: "Covers digest and signature length checks in fors_sign and fors_pubkey_from_sig; this finding covers sk_seed."
  - type: "cites"
    target: "FND-002294"
    note: "Covers top-level shrincs_keygen, shrincs_sign, and shrincs_pubkey_from_seckey seed slicing; this finding covers the nine stateless signer helpers."
follow_ups: []
---

## What the text says

In `impl/shrincs.py` and `bip-XXXX.md`, nine stateless signer helpers (`wots_tw_pubkey_gen`, `wots_tw_sign`, `xmss_node`, `xmss_sign`, `hypertree_sign`, `fors_sk_gen`, `fors_node`, `fors_sign`, and `slh_dsa_sign`) annotate `sk_seed: Bytes[16]` ("a 16-byte secret") and pass it to `PRF`, which hashes `pk_seed`, 48 zero bytes, the address, and `sk_seed`. In `bip-XXXX.md` (lines 512-518), annotated types are caller preconditions that implementations need not check at run time when top-level inputs match their annotations.

## The issue

In `impl/shrincs.py` and `bip-XXXX.md`, none of these nine stateless helpers checks `len(sk_seed) == 16` at run time, though four assert index or height bounds. Python ignores type annotations at run time and `PRF` hashes `sk_seed` without length framing, so direct calls with 0-, 15-, 17-, or 100-byte seeds never raise. Every wrong-length seed silently returns distinct 16-byte keys/nodes and standard-sized signatures (560 to 5,776 bytes) that verify against the same-seed key or root.

## Does it matter

Top-level `shrincs_keygen` and `shrincs_sign` slice 16-byte seeds from compliant inputs, so full SHRINCS unforgeability holds for top-level callers. Still, `slh_dsa_sign` matches FIPS 205 Algorithm 22 (`bip-XXXX.md`, line 95); a wrapper passing `b""` gets a verifying root and signatures whose every secret preimage depends on public inputs alone.

## What would fix it

Add `assert len(sk_seed) == 16` at entry to `PRF` and all nine stateless signer helpers in `impl/shrincs.py` and `bip-XXXX.md` as defence-in-depth hardening.

## Words I introduce

None.

---

## Detailed Analysis

### 1. Static Source Audit (`impl/shrincs.py` and `bip-XXXX.md`)

Pinned files verified by Git blob SHA-1:

- `PIN-R4-bip-impl` (`SHRINCS/shrincs-bip` at `aba7b302fbd97059a52f06c3feb2acde9d3f56e0`): `impl/shrincs.py`, blob `414ed01cf03ab909cc4c3e1e248b890a33d9b04b` (byte-identical to `bip-XXXX/impl/shrincs.py` at `PIN-R4-bip`).
- `PIN-R4-bip` (`SHRINCS/bips` at `7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de`): `bip-XXXX.md`, blob `1269d9fabe800d835f1cec0a09066c6c3a4cb763`.

Every code body across `PRF` and all nine stateless signer helpers in `bip-XXXX.md` matches `impl/shrincs.py` line for line (excluding docstrings):

| Function | FIPS 205 Alg. | `impl/shrincs.py` | `bip-XXXX.md` | `len(sk_seed)` check | Existing runtime `assert`s |
|---|---|---|---|---|---|
| `PRF` | — | L497-513 | L1066-1069 | None | None |
| `wots_tw_pubkey_gen` | Alg. 6 | L721-752 | L1498-1512 | None | None |
| `wots_tw_sign` | Alg. 7 | L754-787 | L1538-1553 | None | None |
| `xmss_node` | Alg. 9 | L1002-1042 | L1944-1966 | None | `node_height <= 9`, `node_index < 2**(9 - node_height)` (L1028-1029) |
| `xmss_sign` | Alg. 10 | L1044-1082 | L1993-2012 | None | `keypair_index < 2**9` (L1071) |
| `hypertree_sign` | Alg. 12 | L1130-1164 | L2104-2122 | None | `tree_index < 2**36`, `leaf_index < 2**9` (L1153-1154) |
| `fors_sk_gen` | Alg. 14 | L1374-1404 | L2578-2586 | None | None |
| `fors_node` | Alg. 15 | L1406-1460 | L2619-2648 | None | `node_height <= 13`, `node_index < 10 * 2**(13 - node_height)` (L1440-1441) |
| `fors_sign` | Alg. 16 | L1462-1500 | L2674-2694 | None | None |
| `slh_dsa_sign` | Alg. 22 | L1592-1641 | L2851-2874 | None | None |

Key structural observations:

1. **Caller-precondition context (`bip-XXXX.md` L512-518; `impl/shrincs.py` L177-181):** The specification frames annotated parameter sizes and entry assertions as caller obligations and explains that runtime validation is unnecessary for compliant top-level invocations of `shrincs_keygen`, `shrincs_sign`, and `shrincs_verify`. Accordingly, this finding is calibrated as a `low`-severity defence-in-depth gap for standalone component callers rather than a top-level protocol failure.
2. **Entry-point ordering beyond `PRF` (`FND-157195`):** In `slh_dsa_sign` (L1627-1641), `PRF_msg_sl` (L1632) and `slh_dsa_digest_message` (L1633) execute before `sk_seed` is passed to `fors_sign` (L1635) and `hypertree_sign` (L1639). Similarly, `xmss_node` (L1035-1038) and `fors_node` (L1450-1457) recurse down to height 0 before invoking `wots_tw_pubkey_gen` or `fors_sk_gen` -> `PRF`. Entry-level `len(sk_seed) == 16` checks on these helpers fail immediately before doing work and make the standalone contract explicit for callers substituting `slh_dsa_sign` under FIPS 205 (`bip-XXXX.md` L95).
3. **Empty-seed degeneration:** `PRF` (L513) computes the first 16 bytes of SHA-256 over `pk_seed || zeros(48) || ADRS.serialize() || sk_seed`. When `sk_seed = b""`, the preimage input contains only public data (`pk_seed`, 48 zero bytes, and the public `ADRS`), so every WOTS-TW and FORS secret leaf value, the resulting `sl_root`, and every signature under that root can be recomputed by any party who knows `pk_seed`.

### 2. Dynamic Verification Results

Running our clean-room Python 3 (`python3 -I`) script against the unmodified pinned `impl/shrincs.py` (full parameters: `SPHX_XMSS_HEIGHT = 9`, `SPHX_LAYER_COUNT = 5`, `SPHX_FORS_HEIGHT = 13`, `SPHX_FORS_COUNT = 10`) tested `sk_seed` lengths `0, 15, 16, 17, 100` bytes on all seven component helpers and `0, 16, 17` bytes on `hypertree_sign` and `slh_dsa_sign` (`41/41` calls returned; `0` raised):

| Helper | `len(sk_seed)` | Status | Output Size | Verifies (same seed) | Differs from 16 B control | Output Prefix (6 B) |
|---|---|---|---|---|---|---|
| `wots_tw_pubkey_gen` | 0 / 15 / 16 / 17 / 100 | returned (all 5) | 16 B | n/a | True / True / False / True / True | `b86bae88cece`, `d4b9187263fc`, `54529a2e5eea`, `0670f49e688f`, `3ef5bf4bfafa` |
| `wots_tw_sign` | 0 / 15 / 16 / 17 / 100 | returned (all 5) | 560 B | True (all 5) | True / True / False / True / True | `7210ed35bf5c`, `c013c998b596`, `771564f4c9e5`, `d1ee5b9e7361`, `fdff648d93e1` |
| `xmss_node` (h=9) | 0 / 15 / 16 / 17 / 100 | returned (all 5) | 16 B | n/a | True / True / False / True / True | `ed0fca38d5a8`, `625e0d003571`, `9453ad6e6b6f`, `a46c54752aaa`, `1b5c1d464606` |
| `xmss_sign` | 0 / 15 / 16 / 17 / 100 | returned (all 5) | 704 B | True (all 5) | True / True / False / True / True | `7210ed35bf5c`, `c013c998b596`, `771564f4c9e5`, `d1ee5b9e7361`, `fdff648d93e1` |
| `fors_sk_gen` | 0 / 15 / 16 / 17 / 100 | returned (all 5) | 16 B | n/a | True / True / False / True / True | `309a5cd34bab`, `73305c170486`, `faac8c69c5d0`, `de66645d3f27`, `7218daaaf468` |
| `fors_node` (h=13, t=0) | 0 / 15 / 16 / 17 / 100 | returned (all 5) | 16 B | n/a | True / True / False / True / True | `436f21e3bc4a`, `bed60b4ea35c`, `b496eb0a76d5`, `0d2650ea9ed8`, `eeafda50adc1` |
| `fors_sign` | 0 / 15 / 16 / 17 / 100 | returned (all 5) | 2,240 B | True (all 5) | True / True / False / True / True | `e6f9e02706a0`, `7599931e64e7`, `1db6d2d6e8c7`, `57bf33fae4cc`, `877c2aeb1637` |
| `hypertree_sign` | 0 / 16 / 17 | returned (all 3) | 3,520 B | True (all 3) | True / False / True | `7210ed35bf5c`, `771564f4c9e5`, `d1ee5b9e7361` |
| `slh_dsa_sign` | 0 / 16 / 17 | returned (all 3) | 5,776 B | True (all 3) | True / False / True | `6afe31b54dd2` (shared `R`; FORS+HT bodies differ) |

Additional verified properties:

- **Empty-seed public-only derivation:** `PRF(PK_SEED, b"", WotsTwPrf(0, 0, 0, 0))` matches `sha256(PK_SEED + bytes(48) + WotsTwPrf(0, 0, 0, 0).serialize())[:16]` (`b58ea0ee006b`, `True`), and `fors_sk_gen(b"", PK_SEED, 0, 0, 0, 0)` matches `sha256(PK_SEED + bytes(48) + ForsPrf(0, 0, 0, 0).serialize())[:16]` (`309a5cd34bab`, `True`).
- **Distinct keys per wrong length:** Derived top-layer roots (`sl_root`) differ across lengths (`len=0`: `645eb4304445`, `len=16`: `6d610d948aeb`, `len=17`: `1f9f22e4b42d`), and cross-verification of `len=0` and `len=17` `slh_dsa_sign` outputs against the 16-byte control `sl_root` returns `False`.
- **Shared randomizer prefix in `slh_dsa_sign`:** The leading 16 bytes (`6afe31b54dd2...`) are `R = PRF_msg_sl(sk_prf, opt_rand, contextualized_msg)`, independent of `sk_seed`; the remaining 5,760 bytes (FORS + hypertree signatures) differ completely across seed lengths.

### 3. Relationship to Prior Work

- `FND-164288` (in-review, `low`; reviewed by `REV-027233` and `REV-027240` `valid`, `REV-027238` and `REV-027305` `valid-narrower` at `low`) covers `sk_seed` length omissions exclusively in stateful `wots_c_pubkey_gen` and `wots_c_sign`. This finding covers the nine stateless signer helpers and explicitly incorporates the `bip-XXXX.md` L512-518 caller-precondition context and `FND-157195` relationship noted in those reviews.
- `FND-157195` (accepted, `low`) covers low-level `T_sl`, `T_sf`, `T_k`, `F`, `H`, and `PRF`, not these nine stateless signer helpers.
- `FND-152874`, `FND-156126`, `FND-156369`, and `FND-152495` (all accepted, `low`) cover message, digest, and signature length checks in WOTS-TW, XMSS, hypertree, and FORS, not `sk_seed`.
- `FND-164041` (in-review, `low`) covers `Bytes[16]` checks in `H_msg_sl`, `H_msg_sf`, `PRF_msg_sl`, `PRF_msg_sf`, and `slh_dsa_digest_message`; `FND-012992` (accepted, `low`) covers `opt_rand`; `FND-002294` (accepted, `low`) covers top-level `shrincs_keygen`, `shrincs_sign`, and `shrincs_pubkey_from_seckey` slicing; and `GRV-018104` targeted AppliedPQC `shrincs-rs` (`src/stateless.rs`), not `impl/shrincs.py`.

## Reproduction script

Clean-room Python 3 stdlib script (imports the pinned `impl/shrincs.py` by path or commit-pinned GitHub URL and verifies its Git blob SHA-1; contains zero copied upstream code):

```python
#!/usr/bin/env python3
"""Clean-room verification of sk_seed length handling across shrincs.py stateless signer helpers."""
import concurrent.futures
import hashlib
import importlib.util
import sys
import tempfile
import urllib.request
from pathlib import Path

EXPECTED_BLOB = "414ed01cf03ab909cc4c3e1e248b890a33d9b04b"
PINNED_RAW_URL = (
    "https://github.com/SHRINCS/shrincs-bip/blob/"
    "aba7b302fbd97059a52f06c3feb2acde9d3f56e0/impl/shrincs.py?raw=1"
)

PK_SEED = bytes(range(0x10, 0x20))
SK_PRF = bytes(range(0x20, 0x30))
MSG16 = bytes(range(0x30, 0x40))
FDIG17 = bytes(range(0x40, 0x51))
MSG_SL = b"shrincs-stateless-sk-seed-check"
CTX = b"ctx"
OPT_RAND = bytes(range(0x60, 0x70))

COMP_LENGTHS = [0, 15, 16, 17, 100]
FULL_LENGTHS = [0, 16, 17]


def make_seed(n: int) -> bytes:
    return bytes((0xA5 + i) & 0xFF for i in range(n))


def load_shrincs(path_str: str):
    data = Path(path_str).read_bytes()
    blob = hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest()
    assert blob == EXPECTED_BLOB, f"blob mismatch: {blob} != {EXPECTED_BLOB}"
    spec = importlib.util.spec_from_file_location("shrincs_pinned", path_str)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod, blob


def run_component_for_len(args):
    path_str, n = args
    m, _ = load_shrincs(path_str)
    s = make_seed(n)
    out = {}

    try:
        wpk = m.wots_tw_pubkey_gen(s, PK_SEED, 0, 0, 0)
        out["wots_tw_pubkey_gen"] = ("returned", len(wpk), wpk, "n/a")
    except Exception as e:
        out["wots_tw_pubkey_gen"] = (f"raised:{type(e).__name__}", 0, b"", "n/a")
        wpk = None

    try:
        wsig = m.wots_tw_sign(MSG16, s, PK_SEED, 0, 0, 0)
        wrec = m.wots_tw_pubkey_from_sig(wsig, MSG16, PK_SEED, 0, 0, 0)
        out["wots_tw_sign"] = ("returned", len(wsig), wsig, str(wpk is not None and wrec == wpk))
    except Exception as e:
        out["wots_tw_sign"] = (f"raised:{type(e).__name__}", 0, b"", "False")

    try:
        xroot = m.xmss_node(s, 0, m.SPHX_XMSS_HEIGHT, PK_SEED, 0, 0)
        out["xmss_node"] = ("returned", len(xroot), xroot, "n/a")
    except Exception as e:
        out["xmss_node"] = (f"raised:{type(e).__name__}", 0, b"", "n/a")
        xroot = None

    try:
        xsig = m.xmss_sign(MSG16, s, 0, PK_SEED, 0, 0)
        xrec = m.xmss_pubkey_from_sig(0, xsig, MSG16, PK_SEED, 0, 0)
        out["xmss_sign"] = ("returned", len(xsig), xsig, str(xroot is not None and xrec == xroot))
    except Exception as e:
        out["xmss_sign"] = (f"raised:{type(e).__name__}", 0, b"", "False")

    try:
        fsk = m.fors_sk_gen(s, PK_SEED, 0, 0, 0, 0)
        out["fors_sk_gen"] = ("returned", len(fsk), fsk, "n/a")
    except Exception as e:
        out["fors_sk_gen"] = (f"raised:{type(e).__name__}", 0, b"", "n/a")

    try:
        froots = [
            m.fors_node(s, i, m.SPHX_FORS_HEIGHT, PK_SEED, 0, 0, 0)
            for i in range(m.SPHX_FORS_COUNT)
        ]
        fpk = m.T_k(PK_SEED, m.ForsRoots(0, 0, 0), b"".join(froots))
        out["fors_node"] = ("returned", len(froots[0]), froots[0], "n/a")
    except Exception as e:
        out["fors_node"] = (f"raised:{type(e).__name__}", 0, b"", "n/a")
        fpk = None

    try:
        fsig = m.fors_sign(FDIG17, s, PK_SEED, 0, 0, 0)
        frec = m.fors_pubkey_from_sig(fsig, FDIG17, PK_SEED, 0, 0, 0)
        out["fors_sign"] = ("returned", len(fsig), fsig, str(fpk is not None and frec == fpk))
    except Exception as e:
        out["fors_sign"] = (f"raised:{type(e).__name__}", 0, b"", "False")

    return n, out


def run_full_for_len(args):
    path_str, n = args
    m, _ = load_shrincs(path_str)
    s = make_seed(n)
    out = {}

    sl_root = m.xmss_node(s, 0, m.SPHX_XMSS_HEIGHT, PK_SEED, m.SPHX_LAYER_COUNT - 1, 0)

    try:
        htsig = m.hypertree_sign(MSG16, s, PK_SEED, 0, 0)
        htok = m.hypertree_verify(MSG16, htsig, PK_SEED, 0, 0, sl_root)
        out["hypertree_sign"] = ("returned", len(htsig), htsig, str(htok))
    except Exception as e:
        out["hypertree_sign"] = (f"raised:{type(e).__name__}", 0, b"", "False")

    try:
        slsig = m.slh_dsa_sign(MSG_SL, CTX, s, SK_PRF, PK_SEED, sl_root, OPT_RAND)
        slok = m.slh_dsa_verify(MSG_SL, slsig, CTX, PK_SEED, sl_root)
        out["slh_dsa_sign"] = ("returned", len(slsig), slsig, str(slok))
    except Exception as e:
        out["slh_dsa_sign"] = (f"raised:{type(e).__name__}", 0, b"", "False")

    return n, sl_root, out


def main():
    tmp_path = None
    if len(sys.argv) > 1:
        shrincs_path = sys.argv[1]
    else:
        req = urllib.request.Request(PINNED_RAW_URL, headers={"User-Agent": "shrincs-verify"})
        raw = urllib.request.urlopen(req, timeout=30).read()
        tf = tempfile.NamedTemporaryFile(suffix=".py", delete=False)
        tf.write(raw)
        tf.close()
        tmp_path = tf.name
        shrincs_path = tmp_path

    m, blob = load_shrincs(shrincs_path)
    print(f"blob={blob}")

    wots_empty_prf = m.PRF(PK_SEED, b"", m.WotsTwPrf(0, 0, 0, 0))
    wots_pub_only = hashlib.sha256(
        PK_SEED + bytes(48) + m.WotsTwPrf(0, 0, 0, 0).serialize()
    ).digest()[:16]
    fors_empty_sk = m.fors_sk_gen(b"", PK_SEED, 0, 0, 0, 0)
    fors_pub_only = hashlib.sha256(
        PK_SEED + bytes(48) + m.ForsPrf(0, 0, 0, 0).serialize()
    ).digest()[:16]
    print(
        f"empty_seed_public_only: wots_tw={wots_empty_prf == wots_pub_only} "
        f"({wots_empty_prf.hex()[:12]}), fors={fors_empty_sk == fors_pub_only} "
        f"({fors_empty_sk.hex()[:12]})"
    )

    comp_results = {}
    full_results = {}
    sl_roots = {}

    with concurrent.futures.ProcessPoolExecutor(max_workers=4) as ex:
        futs_comp = [ex.submit(run_component_for_len, (shrincs_path, n)) for n in COMP_LENGTHS]
        futs_full = [ex.submit(run_full_for_len, (shrincs_path, n)) for n in FULL_LENGTHS]
        for f in futs_comp:
            n, d = f.result()
            comp_results[n] = d
        for f in futs_full:
            n, sl_root, d = f.result()
            full_results[n] = d
            sl_roots[n] = sl_root

    print("\nhelper | len | status | out_bytes | verify | differs_from_16B | prefix_hex")
    for h in [
        "wots_tw_pubkey_gen",
        "wots_tw_sign",
        "xmss_node",
        "xmss_sign",
        "fors_sk_gen",
        "fors_node",
        "fors_sign",
    ]:
        ctrl = comp_results[16][h][2]
        for n in COMP_LENGTHS:
            status, sz, val, ver = comp_results[n][h]
            print(f"{h} | {n} | {status} | {sz} | {ver} | {val != ctrl} | {val.hex()[:12]}")

    for h in ["hypertree_sign", "slh_dsa_sign"]:
        ctrl = full_results[16][h][2]
        for n in FULL_LENGTHS:
            status, sz, val, ver = full_results[n][h]
            print(f"{h} | {n} | {status} | {sz} | {ver} | {val != ctrl} | {val.hex()[:12]}")

    cross_sl_0_on_16 = m.slh_dsa_verify(
        MSG_SL, full_results[0]["slh_dsa_sign"][2], CTX, PK_SEED, sl_roots[16]
    )
    cross_sl_17_on_16 = m.slh_dsa_verify(
        MSG_SL, full_results[17]["slh_dsa_sign"][2], CTX, PK_SEED, sl_roots[16]
    )
    print(
        f"\nsl_roots: len0={sl_roots[0].hex()[:12]} len16={sl_roots[16].hex()[:12]} "
        f"len17={sl_roots[17].hex()[:12]}"
    )
    print(f"cross_verify_against_16B_root: len0={cross_sl_0_on_16}, len17={cross_sl_17_on_16}")

    if tmp_path:
        Path(tmp_path).unlink(missing_ok=True)


if __name__ == "__main__":
    main()
```

Exact recorded stdout (`python3 -I verify_stateless_sk_seed_len.py <path-to-pinned-shrincs.py>`):

```text
blob=414ed01cf03ab909cc4c3e1e248b890a33d9b04b
empty_seed_public_only: wots_tw=True (b58ea0ee006b), fors=True (309a5cd34bab)

helper | len | status | out_bytes | verify | differs_from_16B | prefix_hex
wots_tw_pubkey_gen | 0 | returned | 16 | n/a | True | b86bae88cece
wots_tw_pubkey_gen | 15 | returned | 16 | n/a | True | d4b9187263fc
wots_tw_pubkey_gen | 16 | returned | 16 | n/a | False | 54529a2e5eea
wots_tw_pubkey_gen | 17 | returned | 16 | n/a | True | 0670f49e688f
wots_tw_pubkey_gen | 100 | returned | 16 | n/a | True | 3ef5bf4bfafa
wots_tw_sign | 0 | returned | 560 | True | True | 7210ed35bf5c
wots_tw_sign | 15 | returned | 560 | True | True | c013c998b596
wots_tw_sign | 16 | returned | 560 | True | False | 771564f4c9e5
wots_tw_sign | 17 | returned | 560 | True | True | d1ee5b9e7361
wots_tw_sign | 100 | returned | 560 | True | True | fdff648d93e1
xmss_node | 0 | returned | 16 | n/a | True | ed0fca38d5a8
xmss_node | 15 | returned | 16 | n/a | True | 625e0d003571
xmss_node | 16 | returned | 16 | n/a | False | 9453ad6e6b6f
xmss_node | 17 | returned | 16 | n/a | True | a46c54752aaa
xmss_node | 100 | returned | 16 | n/a | True | 1b5c1d464606
xmss_sign | 0 | returned | 704 | True | True | 7210ed35bf5c
xmss_sign | 15 | returned | 704 | True | True | c013c998b596
xmss_sign | 16 | returned | 704 | True | False | 771564f4c9e5
xmss_sign | 17 | returned | 704 | True | True | d1ee5b9e7361
xmss_sign | 100 | returned | 704 | True | True | fdff648d93e1
fors_sk_gen | 0 | returned | 16 | n/a | True | 309a5cd34bab
fors_sk_gen | 15 | returned | 16 | n/a | True | 73305c170486
fors_sk_gen | 16 | returned | 16 | n/a | False | faac8c69c5d0
fors_sk_gen | 17 | returned | 16 | n/a | True | de66645d3f27
fors_sk_gen | 100 | returned | 16 | n/a | True | 7218daaaf468
fors_node | 0 | returned | 16 | n/a | True | 436f21e3bc4a
fors_node | 15 | returned | 16 | n/a | True | bed60b4ea35c
fors_node | 16 | returned | 16 | n/a | False | b496eb0a76d5
fors_node | 17 | returned | 16 | n/a | True | 0d2650ea9ed8
fors_node | 100 | returned | 16 | n/a | True | eeafda50adc1
fors_sign | 0 | returned | 2240 | True | True | e6f9e02706a0
fors_sign | 15 | returned | 2240 | True | True | 7599931e64e7
fors_sign | 16 | returned | 2240 | True | False | 1db6d2d6e8c7
fors_sign | 17 | returned | 2240 | True | True | 57bf33fae4cc
fors_sign | 100 | returned | 2240 | True | True | 877c2aeb1637
hypertree_sign | 0 | returned | 3520 | True | True | 7210ed35bf5c
hypertree_sign | 16 | returned | 3520 | True | False | 771564f4c9e5
hypertree_sign | 17 | returned | 3520 | True | True | d1ee5b9e7361
slh_dsa_sign | 0 | returned | 5776 | True | True | 6afe31b54dd2
slh_dsa_sign | 16 | returned | 5776 | True | False | 6afe31b54dd2
slh_dsa_sign | 17 | returned | 5776 | True | True | 6afe31b54dd2

sl_roots: len0=645eb4304445 len16=6d610d948aeb len17=1f9f22e4b42d
cross_verify_against_16B_root: len0=False, len17=False
```

## Subagent Verification

- **Clean-room re-derivation and draft (`gemini`):** Audited all nine stateless signer helpers and `PRF` in `impl/shrincs.py` and `bip-XXXX.md`, verified Git blob SHAs and 10/10 spec-to-implementation body equality, executed the full-parameter `python3 -I` reproduction script across all 41 test cases, and drafted the finding with prior-art differentiation.
- **Independent verification and consistency audit (`gemini`):** Re-verified all cited line ranges, existing assertions, `bip-XXXX.md` L512-518 caller-precondition framing, plain-writing constraints, protocol hygiene (F4/F5/F6), and validator checks; every factual claim, byte length, hex prefix, and citation was independently verified with no overrulings required.
