---
id: "FND-302473"
type: "finding"
task: "TASK-162502"
lease: "LSE-347916"
finding_type: "discrepancy"
title: "libshrincs-full theorems cover balanced depths 33..64 and 64-bit indices absent from BIP 363"
summary: "In libshrincs ssprove/shrincs-rom, shrincs_fxmss_correct_and_secure and shrincs_full_correct_and_secure cover balanced depths 1..64 and 64-bit leaf indices (4619 B max), whereas BIP 363 caps BXMSS_MAX_DEPTH and FXMSS_INDEX_BITS at 32 (4615 B max, returning InvalidFxmssStructure above 32)."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
targets:
  - "COD-libshrincs-full-theorems"
  - "COD-libshrincs-full-schemes"
  - "COD-libshrincs-full-spec"
  - "SPC-bip363-shrincs"
pins:
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/theorem.v"
    blob: "710bd04adfbd5458fadc72343a7237a306c852a5"
    lines: "105-230"
    symbol: "shrincs_fxmss_correct_and_secure; shrincs_full_correct_and_secure (stateful prefix)"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/theorem.v#L105-L230"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/schemes.v"
    blob: "aace82b5f5212531a8e1a7fa1ea01a98eb7cc055"
    lines: "270-278"
    symbol: "fxmss_sf_setup_valid; fxmss_sf_hash_valid"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/schemes.v#L270-L278"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/schemes.v"
    blob: "aace82b5f5212531a8e1a7fa1ea01a98eb7cc055"
    lines: "447-448"
    symbol: "shrincs_setup_valid"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/schemes.v#L447-L448"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/spec.v"
    blob: "720ac3c13c19e078a6d648536f3113fff2d744ad"
    lines: "153-156"
    symbol: "SHRINCS_SF_SIGNATURE_SIZE_MAX"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/spec.v#L153-L156"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/spec.v"
    blob: "720ac3c13c19e078a6d648536f3113fff2d744ad"
    lines: "789-847"
    symbol: "shrincs_sf_index_size; shrincs_sf_encode; shrincs_sf_parse"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/spec.v#L789-L847"
  - pin: "PIN-R4-libshrincs-full"
    path: "proof/games.v"
    blob: "d2114609fc00094a2eab11cf29e8e3a1cfc6be03"
    lines: "854-885"
    symbol: "gen_body; sign_body"
    permalink: "https://github.com/SHRINCS/libshrincs/blob/8d3798fe60f03e12ad71669e55e1e993d7737029/proof/games.v#L854-L885"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363.md"
    blob: "66d8e87fa73bf276adfb66582ab71f21ea414c38"
    lines: "362-435"
    symbol: "BXMSS_MAX_DEPTH; FXMSS_INDEX_BITS; FXMSS_MAX_LEAVES_LOG"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363.md#L362-L435"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363/impl/shrincs.py"
    blob: "f689306aeefdbe5c51a369e7f2bfc8ea143f0a76"
    lines: "108-140"
    symbol: "BXMSS_MAX_DEPTH; FXMSS_INDEX_BITS; SHRINCS_SF_SIGNATURE_SIZE_MAX"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363/impl/shrincs.py#L108-L140"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363/impl/shrincs.py"
    blob: "f689306aeefdbe5c51a369e7f2bfc8ea143f0a76"
    lines: "1715-1722"
    symbol: "shrincs_keygen"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363/impl/shrincs.py#L1715-L1722"
  - pin: "PIN-EXT-ext-bip363"
    path: "bip-0363/impl/shrincs.py"
    blob: "f689306aeefdbe5c51a369e7f2bfc8ea143f0a76"
    lines: "1845-1959"
    symbol: "shrincs_sign; shrincs_verify"
    permalink: "https://github.com/SHRINCS/bips/blob/19e39029f73ff8a1b096ec67798d8d9675955406/bip-0363/impl/shrincs.py#L1845-L1959"
claimed_severity: "low"
severity_argument: >-
  Matches policy/severity.yaml (severity-4) low ("A deviation with no plausible
  path to a broken property; defence-in-depth suggestions; edge-case
  non-interoperability with no security effect"), directly parallel to
  FND-037800 (low): PIN-R4-libshrincs-full explicitly transcribes the earlier
  SHRINCS/shrincs-bip commit 4fe68e3 (64-bit FXMSS indices and balanced depths
  up to 64), whereas BIP 363 (PIN-EXT-ext-bip363, commit 19e39029) narrows both
  BXMSS_MAX_DEPTH and FXMSS_INDEX_BITS to 32. No BIP 363 security property is
  broken—BIP 363 is strictly narrower on balanced depth—but the formal
  correctness, keygen-totality, and EU-CMA theorems in proof/theorem.v prove a
  different stateful wire format for all 223 leaf depths 33..255 (5..8 index
  bytes, max 4619 B, vs BIP 363's 4 index bytes, max 4615 B), admit balanced
  depths 33..64 that BIP 363 rejects with InvalidFxmssStructure, and hardcode
  2^64 leaf-capacity budgets across nine bound terms instead of BIP 363's
  32-bit-index regime.
assumptions:
  - "Static source inspection of SHRINCS/libshrincs commit 8d3798fe60f03e12ad71669e55e1e993d7737029 (branch ssprove/shrincs-rom) and SHRINCS/bips commit 19e39029f73ff8a1b096ec67798d8d9675955406 (branch shrincs-bip); no upstream code or Rocq proofs were executed."
  - "Exact signature-size and bound arithmetic was checked directly from the pinned definitions."
evidence: >-
  Verified verbatim at PIN-R4-libshrincs-full (8d3798fe): proof/theorem.v
  L105-147 (shrincs_fxmss_correct_and_secure) and L185-230 (stateful prefix of
  shrincs_full_correct_and_secure, full theorem L185-259), mirrored in
  proof/audit/statement.v L79-168, quantify keygen totality over balanced
  tree_depth in 1..64 and hardcode 2^64-scaled leaf capacities across nine
  bound terms; proof/schemes.v L270-278 (fxmss_sf_setup_valid,
  fxmss_sf_hash_valid) and L447-448 (shrincs_setup_valid), plus
  proof/internal/ssprove/fxmss/shape.v L23-24 and params.v L296, enforce 64-bit
  balanced depths and shrincs_fxmss_leaf_capacity = 2^64; proof/spec.v L523
  enforces a 64-bit node-index guard in fxmss_node_at, while L156 and L789-847
  encode/parse 5..8 leaf-index bytes at leaf depths 33..255 (max 4619 B); and
  proof/games.v L866-885 plus proof/internal/ssprove/fxmss/bound/reprogramming.v
  L30-53 produce (q_h + q_s + 1)/2^128 over unbounded q_s, q_h : nat. At
  PIN-EXT-ext-bip363 (19e39029): bip-0363.md L362-435, L464, L3099-3100,
  L3247-3248, L3389 and bip-0363/impl/shrincs.py L109-112, L139, L1720-1721,
  L1770, L1850-1851, L1881, L1947-1952 set BXMSS_MAX_DEPTH = 32 and
  FXMSS_INDEX_BITS = 32, reject balanced depths 33..64 with
  Err(InvalidFxmssStructure()), and encode/parse 4 leaf-index bytes at all leaf
  depths 33..255 (max 4615 B).
evidence_receipts:
  - pin_index: 0
    method: "source"
    result: "supports"
    claim: "shrincs_fxmss_correct_and_secure (L105-147) and the stateful prefix of shrincs_full_correct_and_secure (L185-230) quantify keygen totality over balanced depths 1..64 and scale nine stateful bound terms by 2^64."
    limitations: "Static inspection of the pinned source lines; no upstream code or Rocq proofs executed."
  - pin_index: 1
    method: "source"
    result: "supports"
    claim: "fxmss_sf_setup_valid (L270-271) accepts balanced depths up to 64 and fxmss_sf_hash_valid (L276-278) accepts 64-bit leaf indices."
    limitations: "Static inspection of the pinned source lines; no upstream code or Rocq proofs executed."
  - pin_index: 4
    method: "source"
    result: "supports"
    claim: "shrincs_sf_index_size (L789-790) and shrincs_sf_parse (L830-847) serialize and parse 5..8 leaf-index bytes at leaf depths 33..255 (up to 4619 bytes per L156)."
    limitations: "Static inspection of the pinned source lines; no upstream code or Rocq proofs executed."
  - pin_index: 7
    method: "source"
    result: "supports"
    claim: "BIP 363 shrincs.py sets BXMSS_MAX_DEPTH = 32, FXMSS_INDEX_BITS = 32 (L109-112), and SHRINCS_SF_SIGNATURE_SIZE_MAX = 4615 (L139)."
    limitations: "Static inspection of the pinned source lines; no upstream code or Rocq proofs executed."
  - pin_index: 9
    method: "source"
    result: "supports"
    claim: "BIP 363 shrincs_sign (L1850-1851, L1881) and shrincs_verify (L1947-1952) reject balanced depths above 32 with InvalidFxmssStructure and encode/parse 4 leaf-index bytes for all leaf depths 33..255."
    limitations: "Static inspection of the pinned source lines; no upstream code or Rocq proofs executed."
finder_confidence: 0.98
prior_art: >-
  Checked all merged findings and graveyard records on upstream/main and open
  PRs. FND-037800 (low) documented an orthogonal spec-window drift in
  PIN-R4-libshrincs-full (4-byte vs 8-byte H_grind padding against R4 BIP);
  FND-032487, FND-033480, FND-051234, FND-065196, and FND-065206 compared
  libshrincs-full against R4 BIP's older BXMSS_MAX_DEPTH = 64 cap (depths 0
  and 65..255); FND-065073 analyzed the arithmetic of (q_h + q_s + 1)/2^128 at
  q_s = 2^64 against GRV-033365; FND-192768 compared 64-bit vs 32-bit stateful
  signature lengths between shrincsnet/bitcoin-dev and bitcoin-hashstone; and
  GRV-097028 checked internal shape bounds within libshrincs-full alone. None
  of these compared PIN-R4-libshrincs-full's formal theorems, wire encoding,
  and 2^64 leaf-capacity bounds against BIP 363 (PIN-EXT-ext-bip363,
  BXMSS_MAX_DEPTH = 32 and FXMSS_INDEX_BITS = 32).
claim: >-
  At PIN-R4-libshrincs-full (8d3798fe), shrincs_fxmss_correct_and_secure
  (proof/theorem.v L105-147) and shrincs_full_correct_and_secure (L185-230
  stateful prefix), together with fxmss_sf_setup_valid and shrincs_setup_valid
  (proof/schemes.v L270-271, L447-448), quantify key generation and EU-CMA
  security over balanced FXMSS depths 1..64, while proof/spec.v (L156,
  L789-847) encodes and parses 64-bit leaf indices (5..8 bytes at leaf depths
  33..255; max stateful signature 4619 bytes). By contrast, BIP 363 at
  PIN-EXT-ext-bip363 (19e39029, bip-0363.md L363-434, L464;
  bip-0363/impl/shrincs.py L109-112, L139, L1720-1721, L1850-1851, L1881,
  L1947-1952) caps BXMSS_MAX_DEPTH = 32 and FXMSS_INDEX_BITS = 32 (max 4615
  bytes), returning Err(InvalidFxmssStructure()) from shrincs_keygen and
  shrincs_sign for every balanced depth in 33..64 and using a 4-byte leaf index
  for all leaf depths 33..255. Consequently, the pinned Rocq theorems cover
  out-of-spec balanced depths 33..64, prove a non-interoperable stateful wire
  format at all 223 leaf depths 33..255 (including valid BIP 363 unbalanced
  trees at counters 32..255), and hardcode a 2^64 leaf capacity across nine
  stateful bound terms (2^32x larger than BIP 363's balanced cap), while
  leaving q_s = 2^64 reachable as a live, non-exhausted balanced signing count
  in (q_h + q_s + 1)/2^128 (~2^-64 raw advantage at q_h = 0), whereas BIP 363
  balanced keys exhaust at 2^32 signatures (~2^-96 at q_h = 0).
links:
  - type: "about"
    target: "COD-libshrincs-full-theorems"
  - type: "about"
    target: "COD-libshrincs-full-schemes"
  - type: "about"
    target: "COD-libshrincs-full-spec"
  - type: "about"
    target: "IMP-libshrincs-full"
  - type: "about"
    target: "SPC-bip363-shrincs"
  - type: "cites"
    target: "FND-037800"
  - type: "cites"
    target: "FND-065073"
  - type: "cites"
    target: "FND-192768"
  - type: "cites"
    target: "GRV-097028"
---

## What the text says

BIP 363 caps balanced stateful Merkle trees at depth 32 and limits every stateful leaf index on the wire to 32 bits (at most 4 bytes, maximum stateful signature 4,615 bytes). Key generation and signing reject any balanced depth above 32 with an invalid-structure error, keeping the concrete stateful security bound tight by restricting indexable leaves.

## The issue

The formal proof repository for full SHRINCS transcribes an earlier draft using 64-bit leaf indices and balanced depths up to 64. Its headline theorems prove key-generation totality and unforgeability over balanced depths 33 to 64 that BIP 363 rejects. Its specification encodes 5 to 8 index bytes across leaf depths 33 to 255 (up to 4,619 bytes), whereas BIP 363 stays capped at 4 bytes for all leaf depths 33 to 255—splitting valid unbalanced signatures too. Nine security-bound terms also hardcode a 2^64 leaf capacity instead of BIP 363's 2^32 balanced cap.

## Does it matter

No BIP 363 security guarantee breaks, because BIP 363 is stricter. However, the formal theorems cover a non-interoperable stateful wire format at 223 of 255 leaf depths, prove key generation for 32 forbidden balanced depths, and hardcode 2^64-scaled leaf budgets.

## What would fix it

Update the formal specification, validators, and theorems to cap balanced depth and leaf-index width at 32 bits (4,615-byte maximum), and lower the leaf-capacity parameter in the security reductions to match BIP 363.

## Words I introduce

- **Balanced tree:** A full binary Merkle tree of fixed depth `d` whose `2^d` leaves all sit at depth `d` (`FXMSS_SHAPE_BALANCED`).
- **Unbalanced tree:** A left-leaning Merkle tree of depth `d` with `d + 1` leaves placed at successive depths `1` through `d` (`FXMSS_SHAPE_UNBALANCED`).
- **Leaf index:** The integer identifying a leaf within a Merkle tree layer, serialized in the signature header using `ceil(min(leaf_depth, index_bits) / 8)` bytes.
- **Reprogramming bound:** The probability upper bound on an adversary noticing that a simulated random oracle was overwritten on a fresh 128-bit randomizer during signing.
- **Multi-target budget:** The maximum number of distinct tweakable-hash targets reserved across a tree in a security-reduction game.

## Technical details

### 1. Exact discrepancy matrix (`PIN-R4-libshrincs-full` `8d3798fe` vs `PIN-EXT-ext-bip363` `19e39029`)

| Property | `PIN-R4-libshrincs-full` (`8d3798fe`, transcribing `4fe68e3`) | `PIN-EXT-ext-bip363` (`19e39029`, BIP 363) | Effect |
|---|---|---|---|
| Balanced depth limit (`BXMSS_MAX_DEPTH`) | `64` (`proof/theorem.v` L109, L189; `proof/schemes.v` L271, L448; `proof/audit/statement.v` L83, L127; `proof/internal/ssprove/fxmss/shape.v` L24) | `32` (`bip-0363.md` L363, L433; `bip-0363/impl/shrincs.py` L109) | Balanced depths `33..64` are proved total in `shrincs_sf_keygen`/`shrincs_keygen` and admitted by EU-CMA games, but return `Err(InvalidFxmssStructure())` in BIP 363 `shrincs_keygen` (`shrincs.py` L1720–1721) and `shrincs_sign` (L1850–1851) |
| Leaf-index wire width (`FXMSS_INDEX_BITS`) | `64` (`proof/spec.v` L156, L790, L842; `proof/schemes.v` L277; 64-bit node-index guard in `fxmss_node_at` at `proof/spec.v` L523) | `32` (`bip-0363.md` L393–394, L434; `bip-0363/impl/shrincs.py` L110, L1881, L1947–1952) | For all 223 leaf depths `d in [33, 255]` (`indicator in [0, 222]`), `spec.v` encodes `ceil(min(d, 64)/8) in {5, 6, 7, 8}` index bytes while BIP 363 stays capped at `4` bytes; exact-length verification fails bidirectionally |
| Max stateful signature size | `4619` bytes (`1 + 16 + 8 + 4594`, `proof/spec.v` L156) | `4615` bytes (`1 + 16 + 4 + 4594`, `bip-0363.md` L464; `shrincs.py` L139) | `+4` bytes at depth `255` (`indicator = 0`); `+1..+4` bytes across depths `33..255` |
| Hardcoded leaf-capacity constant | `2^64` (`proof/internal/ssprove/fxmss/params.v` L296, `shrincs_fxmss_leaf_capacity`) | `2^32` balanced (`bip-0363.md` L364); `~2^38.81` max indexable custom shape (`bip-0363.md` L365, L402) | `2^32x` larger balanced leaf capacity in the formal reductions |

### 2. Wire-format split affects valid BIP 363 unbalanced (`UXMSS`) signatures too

Because `proof/spec.v` L789–790 defines:

```coq
Definition shrincs_sf_index_size (leaf_height : UInt8) : nat :=
  ceildiv (minn (FXMSS_HEIGHT - Z.to_nat (wunsigned leaf_height)) 64) 8.
```

whereas `bip-0363/impl/shrincs.py` L1881 (`shrincs_sign`) and L1947 (`shrincs_verify`) compute `ceildiv(min(leaf_depth, FXMSS_INDEX_BITS), 8)` with `FXMSS_INDEX_BITS = 32`, the two definitions agree on signature length only for `leaf_depth in [1, 32]` (`indicator in [223, 254]`, where BIP 363 reaches 4 bytes at depth 25 and remains at 4 bytes through depth 255). At every depth `d in [33, 255]`, `spec.v` adds `1` byte (`d in 33..40`), `2` bytes (`41..48`), `3` bytes (`49..56`), or `4` bytes (`57..255`). Even for a BIP 363-valid unbalanced (`UXMSS`) key of depth `255` (which has 256 leaves for counters `0..255`, with `leaf_index = 1` at counters `0..254` and `leaf_index = 0` at counter `255` per `proof/spec.v` L766–770 and `bip-0363/impl/shrincs.py` L1776–1780), all 224 signatures issued at counters `32..255` sit at leaf depths `33..255` (both counters `254` and `255` sit at `leaf_depth = 255`), so `shrincs_sf_sign` and `shrincs_sf_verify` in `proof/spec.v` operate on a different byte encoding than BIP 363.

### 3. Quantitative security bound decomposition (`proof/theorem.v` L123–147 and L204–230)

Checking every term of `shrincs_fxmss_correct_and_secure` (and the stateful prefix L185–230 of `shrincs_full_correct_and_secure`, full theorem L185–259, mirrored in `proof/audit/statement.v` L79–168) isolates which terms are directly inflated by `2^64` versus how the reprogramming term behaves:

1. **Nine terms directly scaled by `shrincs_fxmss_leaf_capacity = 2^64` (`proof/internal/ssprove/fxmss/params.v` L296; `bound/post_prf.v` L49–99 plus the PRF term in `proof/theorem.v` L124 and L205–207):**
   - Explicit digest-filter collision term (`theorem.v` L128, L211): `2^64 * (q_h + 1) / 2^256 = (q_h + 1) / 2^192`, which is `2^32x` larger than under a `2^32` balanced leaf cap (`(q_h + 1) / 2^224`).
   - Eight multi-target primitive games (`theorem.v` L124, L130–147; L205–230): `PRF_game shrincs_khf_prf` (`2^64 * 32 + 1`, or `+ slh` terms in `shrincs_full_correct_and_secure`), `fxmss_grind_game` (`2^64`), `SMUD_game` (`2^64 * 32`, summed over 14 chain steps), `SMTCR_game` chain (`2^64 * 32 * 16`), `SMPRE_game` (`2^64 * 32`), `SMTCR_game` pk (`2^64`), `fxmss_tree_game` (`2^64 - 1`), and `fxmss_tcrx_game` (`2^65 - 1`). BIP 363 (`bip-0363.md` L400–402) explicitly cites tightening the stateful multi-target bound as the reason for narrowing `FXMSS_INDEX_BITS` and `BXMSS_MAX_DEPTH` to `32`.
2. **Reprogramming term `(q_h + q_s + 1) / 2^128` (`theorem.v` L129, L212; `proof/internal/ssprove/fxmss/bound/reprogramming.v` L30–53; `proof/games.v` L866–885):**
   - Proven via `repro_sep_sha256_bound` with `repro_query_budget Q = q_h + q_s + 1` (hash queries `q_h`, signing queries `q_s`, plus one terminal forge lookup) and a 16-byte (`128`-bit) randomizer `R` (`dBytes 16`). This formula does **not** multiply by `shrincs_fxmss_leaf_capacity = 2^64`, and `shrincs_fxmss_correct_and_secure` quantifies `forall (q_s q_h : nat)` without an upper bound on `q_s` (and `sign_body` in `proof/games.v` L871–879 increments `sf_scnt_loc` even on post-exhaustion `SIGN` calls that return `None`).
   - Admitting balanced depths `33..64` makes `q_s = 2^64` reachable as a live, non-exhausted stateful signing count for a single keypair, where `(q_h + q_s + 1) / 2^128` at `q_h = 0` evaluates to `(2^64 + 1) / 2^128 ≈ 2^-64` (~64 bits under `-log2(Adv)` as analyzed in `FND-065073`, while remaining ~128 bits under the work-normalized `T / Adv` ratio noted in `FND-065073`'s reviews). Under BIP 363's `BXMSS_MAX_DEPTH = 32`, a balanced keypair exhausts after `2^32` stateful signatures, where the same term at `q_h = 0, q_s = 2^32` is `(2^32 + 1) / 2^128 ≈ 2^-96` (32 bits tighter in raw advantage).

### 4. Relation to prior work

- `FND-037800` documented that `PIN-R4-libshrincs-full` (`4fe68e3`) pads `H_grind` with 4 zero bytes instead of R4 BIP's 8 zero bytes, so its grinding theorems cover a different hash; this finding documents the separate `BXMSS_MAX_DEPTH` (`64` vs `32`) and `FXMSS_INDEX_BITS` (`64` vs `32`) discrepancy between `PIN-R4-libshrincs-full` and BIP 363 (`PIN-EXT-ext-bip363`).
- `FND-032487`, `FND-033480`, `FND-051234`, `FND-065196`, and `FND-065206` examined `libshrincs-full` against the earlier `BXMSS_MAX_DEPTH = 64` R4 BIP (depth `0` and depths `65..255`).
- `FND-192768` compared 64-bit vs 32-bit stateful signature lengths across C++ verifiers (`shrincsnet/bitcoin-dev` vs `bitcoin-hashstone/bitcoin`), without covering `libshrincs-full`.
- `FND-065073` evaluated `(q_h + q_s + 1) / 2^128` at `q_s = 2^64` against `GRV-033365`, and `GRV-097028` verified internal shape restrictions inside `libshrincs-full`; neither compared `libshrincs-full` against BIP 363's 32-bit cap.
