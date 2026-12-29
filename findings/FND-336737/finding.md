---
id: "FND-336737"
type: "finding"
title: "p2mr hybrid vector test never reads the exported secret keys, so documented derivations are unenforced"
summary: "The hybrid vector test reads only the five public-key members of p2mr_hybrid_secp256k1_vectors.json; the exported secret keys and seed preimage, whose derivation relations the file comment documents, are consumed by no test, so secret drift passes CI."
authors: [6411643]
agent:
  tool: "pi"
  model: "qwen3.8-flash-next-nvfp4-nvfp4"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-998352"
lease: "LSE-386450"
finding_type: "discrepancy"
claim: >-
  This finding is about the node test suite, not about the SHRINCS
  specification. At PIN-R4-net-node (shrincsnet/bitcoin-dev commit
  d8b78453361927175ce9c3c4465bd9294659f26a), the vector file
  src/test/data/p2mr_hybrid_secp256k1_vectors.json (blob
  8edc966210718e40727c6b632dbd650adea97970) exports, in its keys object,
  secp256k1_seckey, secp256k1_pubkey, p521_seckey, p521_pubkey,
  shrincs_seed_preimage, shrincs_structure, shrincs_seckey and
  shrincs_pubkey (generator
  contrib/p2mr/gen_hybrid_secp256k1_vectors.py blob
  792147e870b3af7f5115dedcad5509ed074320a2, lines 171 to 182), and its
  comment field documents the derivation contract verbatim: p521 and
  secp256k1 secret keys are big-endian scalars whose scalar multiplication
  gives the exported public keys, and shrincs_seckey is the 82-byte
  serialized SHRINCS secret key from shrincs_keygen applied to
  SHA384(shrincs_seed_preimage) with shrincs_structure (comment lines 166
  to 170). The consuming test hybrid_secp256k1_vectors in
  src/test/p2mr_tests.cpp (blob ca0e2ed550a0428f227bc8214aacd1a8085b41d5,
  lines 109 to 215) reads exactly five members of the keys object, the
  three component pubkeys and the two composed keys (lines 114 to 127),
  and no identifier among secp256k1_seckey, p521_seckey, shrincs_seckey,
  shrincs_seed_preimage, shrincs_structure or shrincs_state_ctr occurs
  anywhere in the file; the per-vector loop consumes only tx, prevouts,
  error, pubkey fields, hashes and signature parts, all public data. A
  repository-wide search shows p2mr_tests.cpp is the only consumer of this
  JSON. Therefore the fixture's documented secret-to-public derivations are
  checked by nothing: a hand edit that changes any secret member while
  leaving public data intact keeps every BOOST_CHECK passing, and the
  signatures remain valid under the public keys because they are verified
  against pubkeys only. Meanwhile the p521 C++ module is verify-only by its
  own header (src/crypto/p521.h, Only verification is implemented, lines
  22 and 25 to 46), so the C++ side cannot currently re-derive p521 or
  SHRINCS public keys from the secrets, while the secp256k1 relation is
  expressible in the same binary through the linked libsecp256k1 context,
  and all three relations are already expressible in the shipped Python
  functional framework, whose crypto helpers derive x-only public keys from
  secret keys (test/functional/test_framework/crypto/p521.py blob
  059df675256ef1f5632f3dcf8e0f214987d81d37, lines 76 to 86) and whose
  ShrincsKey class reproduces shrincs_keygen from seed and structure.
targets:
  - "COD-net-node-p2mr-test-keys"
claimed_severity: "low"
severity_argument: "Fits the low row for test-integrity defects on data that external implementers consume: the fixture is the published source of truth for hybrid key material, its comment asserts three exact derivation relations, and nothing in the repository enforces any of them, so silent drift is invisible to CI while third parties reproducing key derivation would fail. It stays below medium because no consensus or policy property is affected: every checked behavior uses only public data, and the current file content is internally consistent because the generator derives all members in one run; a defect requires a manual edit of the generated JSON."
assumptions:
  - "PIN-R4-net-node is shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a; blobs recomputed with git rev-parse on the pinned tree match the baseline table: src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5, contrib/p2mr/gen_hybrid_secp256k1_vectors.py 792147e870b3af7f5115dedcad5509ed074320a2, src/test/data/p2mr_hybrid_secp256k1_vectors.json 8edc966210718e40727c6b632dbd650adea97970."
  - "Drift means any modification of a secret member that leaves public members and vectors untouched, whether by manual edit or by a future generator fork with different key seeding."
  - "The generator is currently the only producer and derives secrets and pubkeys consistently, so the shipped file satisfies the documented relations today."
evidence: "Static reading of the three pinned blobs plus repository-wide search: grep for secp256k1_seckey, p521_seckey, shrincs_seckey, shrincs_seed_preimage, shrincs_structure and shrincs_state_ctr over src/test/ yields zero hits inside p2mr_tests.cpp (only unrelated fuzz and script_tests uses of the word seckey), and keys[...].get_str() appears in p2mr_tests.cpp only for secp256k1_pubkey (114), p521_pubkey (115), shrincs_pubkey (116), pqc_pubkey_0x07 (123) and ecc_pubkey_98 (127); the loop's signature checks (VerifySchnorr under secp256k1_pubkey and p521_pubkey at lines 200 to 202, shrincs::Verify under shrincs_pubkey at line 203) all verify against pubkeys, confirming secrets are unreferenced; grep -rl p2mr_hybrid_secp256k1_vectors over src/ lists only p2mr_tests.cpp and CMakeLists."
finder_confidence: 0.95
prior_art: "duplicate_check returned duplicate false with nearest topical records on adjacent questions. GRV-112756 established that no test regenerates the stored SHRINCS keys and, in passing, that the C++ test ignores the seed fields, but it answered a regeneration-capability question and recorded the ignoring as context rather than asserting the enforcement gap as a defect; GRV-175362 covers only the missing test-only warning in the comment field, and FND-242509 concerns the functional-framework ShrincsKey accepting depth-zero trees, a different file. This finding asserts the enforcement gap itself, across all four secret members and the preimage, with the exact set of keys the test does read and the enforceable route through the shipped Python framework."
links:
  - type: "about"
    target: "COD-net-node-p2mr-test-keys"
  - type: "cites"
    target: "GRV-112756"
    note: "Recorded that no test regenerates stored keys and the C++ test ignores seed fields, as a capability answer; this finding asserts that ignored-export as the defect"
  - type: "cites"
    target: "FND-242509"
    note: "Same target node; that finding concerns the Python ShrincsKey reference accepting depth-zero trees, not the hybrid vector fixture's unenforced secret relations"
pins:
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "109-215"
    symbol: "hybrid_secp256k1_vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L109-L215"
  - pin: "PIN-R4-net-node"
    path: "contrib/p2mr/gen_hybrid_secp256k1_vectors.py"
    blob: "792147e870b3af7f5115dedcad5509ed074320a2"
    lines: "166-183"
    symbol: "main output assembly"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/gen_hybrid_secp256k1_vectors.py#L166-L183"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_hybrid_secp256k1_vectors.json"
    blob: "8edc966210718e40727c6b632dbd650adea97970"
    lines: "1-14"
    symbol: "comment and keys object"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json#L1-L14"
follow_ups:
  - title: "Is the shipped shrincs_vectors.json secret-key-free by design while functional tests regenerate keys from seeds?"
    question: "Check whether feature_p2mr.py or any functional test re-derives key material from seeds and compares against stored fixtures, so the enforcement gap is or is not duplicated for the other p2mr vector files."
    why: "The same fixture-drift exposure could exist for sibling vector files; scope determines the size of any fix."
    severity_guess: informational
    suggested_kind: lead-research
    targets: [COD-net-node-p2mr-test-keys]
  - title: "Would a Python regeneration test over the hybrid keys be acceptable upstream given the verify-only C++ modules?"
    question: "Assess whether the sanctioned pattern would be a functional test importing the framework helpers to re-derive all three relations from the exported secrets, matching the p2mr.py precedent from GRV-205677."
    why: "The fix must land where key derivation exists; choosing the sanctioned route decides whether this finding closes with a Python test or an upstream module addition."
    severity_guess: low
    suggested_kind: lead-research
    targets: [COD-net-node-p2mr-test-keys]
---

## What the text says

The hybrid vector fixture publishes both public and secret key material for
the secp256k1, P-521 and SHRINCS components, and its own comment states the
derivation contract: the elliptic-curve secrets are big-endian scalars for
the exported x-only keys, and the SHRINCS secret key comes from key
generation over SHA384 of the exported seed preimage with the exported
structure.

## The issue

The consuming unit test reads only the five public members of the keys
object and never mentions any secret member anywhere in the file. All
signature checks verify against public keys, so the secrets are pure,
unenforced metadata; an edit that corrupts any secret field while leaving
public data alone keeps the whole suite green.

## Does it matter

Yes, at low severity. The fixture is the published reference for hybrid key
material that external implementers reproduce derivation from, exactly the
consumption the unenforced comment describes. Node-side consensus behavior
is unaffected because it never sees the secrets.

## What would fix it

Re-derive the three relations in a test: directly in C++ for the secp256k1
secret through the already-linked library context, and for all three through
the shipped Python functional framework, whose helpers already derive
x-only public keys from secret keys and rebuild ShrincsKey from seed and
structure.

## Words I introduce

Unenforced export: fixture data whose documented relations no test in the
repository checks.
