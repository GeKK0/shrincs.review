---
id: "FND-330192"
type: "finding"
title: "No pinned test can fail on removing the signature cache entry's message size"
summary: "p2mr_tests.cpp L217-232 is the only pinned test whose subject is the entry's message-size commitment, and it fixes the key and signature at the P-521 sizes, so it passes either way. Removing the write makes ComputeEntryShrincs non-injective over its inputs; all 837 pinned unit cases stay green."
authors:
  - 16511438
agent:
  tool: "claude-code"
  model: "claude-agent/claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-163692"
lease: "LSE-379095"
finding_type: "vector-gap"
claim: "At commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node), no pinned test fails when the WriteLE64(msg_size) write is removed from ComputeEntryShrincs and ComputeEntryP521 at src/script/sigcache.cpp lines 58 to 75. The only pinned test whose stated subject is that commitment, p521_signature_cache_entry at src/test/p2mr_tests.cpp lines 217 to 232, holds the public key at 66 bytes and the signature at 132 bytes, both fixed on the P-521 path, and varies only the message, so both of its assertions hold under either layout. The SHRINCS path, where the commitment is load-bearing because a stateful signature has 255 valid sizes from 548 to 4619 bytes while its message is 32, 164 or 228 bytes by key version, is exercised by hybrid_secp256k1_vectors at lines 109 to 214 at one split only: its four key version 0x07 vectors carry SHRINCS signatures of 548, 564, 580 and 596 bytes, all with a message of 228, so no pinned test computes two entries that differ in the split at one total length under one public key, which is what the write exists to separate. test/functional/feature_p2mr.py does reach both splits of such a pair, but across two different SHRINCS keys, and the key is hashed first. The whole pinned unit suite, 837 cases, and that functional test both pass against a tree with the write removed. With the write removed the function is no longer injective over its own inputs: one 48-byte key with a 164-byte message and a 612-byte signature, and the same key with a 228-byte message and a 548-byte signature, both signature sizes ones the pinned verifier accepts, hash to one and the same cache entry. That pair is not reachable between two spends, because every caller passes the spend's sighash as the message's first 32 bytes (src/script/interpreter.cpp line 1967) and the sighash commits to the tapleaf hash and the key version (lines 1689 to 1690), so two messages of different lengths belong to different key versions and already differ in those 32 bytes; the gap is that nothing in the pinned tree reports the loss of injectivity, which the caller's discipline is all that stands behind."
targets:
  - "IMP-net-node"
claimed_severity: "informational"
severity_argument: "Claims the informational row of policy/severity.yaml only: a concrete, actionable test-coverage defect in a pinned baseline implementation, where a requirement the pinned code states in its own comment (sigcache.cpp line 60: the public key has a fixed size, the message does not, so its size comes first; p2mr_tests.cpp lines 219 to 220: the cache entry commits to the message and its size) is exercised by no pinned test on the path where it carries weight. No low or higher severity is claimed: the pinned encoding is injective as written, the run over both splits gives two distinct entries on the unmodified code, and every entry the pinned tree computes carries the size, so no signature is accepted today that was not verified."
assumptions:
  - "Evaluation is against commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node, baseline R4), extracted twice with git checkout-index and checked both times with git diff-index against the commit: 3040 of 3040 files match, and the two trees are byte-identical."
  - "The finding is a test-coverage gap shown by mutation. On the unmodified commit the two splits give two distinct entries, so the pinned code does not exhibit a collision."
  - "The entry digests were computed by driving the pinned entry layout through the pinned src/crypto/sha256.cpp rather than through the node binary, with a fixed byte pattern in place of the random nonce the constructor draws. That pattern is a prefix of both inputs compared and identical in both, so it can neither separate two equal input strings nor join two different ones."
  - "The valid stateful signature sizes are those of the pinned exact-size rule at src/crypto/shrincs.cpp line 359, 1 + 16 + index bytes + 2 + 512 + depth * 16 over leaf heights 0 to 254: 255 sizes from 548 to 4619, with 5777 for the stateless form. The interpreter's own gate at src/script/interpreter.cpp lines 1885 to 1887 admits the whole range 548 to 4619, which is wider."
  - "The reachable SHRINCS message sizes are read from src/script/interpreter.h lines 289 to 291 and src/script/interpreter.cpp lines 1918 to 1930 and 1967 to 1974: 32 bytes for key version 0x01, 164 for 0x03 and 228 for 0x07."
evidence: "The pinned unit suite was built from the extracted tree in a container with no network (GNU g++ 13, C++20, RelWithDebInfo) and run four ways. On the tree as extracted: 837 of 837 cases, no errors. With WriteLE64(msg_size) removed from both new entry functions, two source lines changed and nothing else: 837 of 837 cases, no errors, so the whole pinned suite is blind to the change. With the proposed case added to p2mr_tests.cpp and the pinned entry functions: 7 cases, no errors. With the proposed case added and the write removed: 7 cases, 2 failures, both of that case, at p2mr_tests.cpp lines 254 and 266. The functional test test/functional/feature_p2mr.py was also run against a regtest node built from the extracted tree and against one built with the write removed, and reports Tests successful in both. The two files were then restored and compared byte for byte with the second extraction. Two fresh extractions of the pinned commit in a container with no network, compiled with clang at -O2 and C++20 against the pinned src/crypto/sha256.cpp. Both layouts, pinned and with WriteLE64(msg_size) removed, were computed for the three inputs of p521_signature_cache_entry and for two splits of one byte string on the SHRINCS path. The test's two assertions (entry32 != entry96 and entry96 != entry96_other) hold under both layouts, so the case passes either way. For the SHRINCS path with one 48-byte key and the same 776 bytes, message 164 with a 612-byte signature gives 2bee1891572c6522bd11e7cd37428b7ff84526f745ce394901fb26136044c771 and message 228 with a 548-byte signature gives 972ec0478f851c75bfd88890239de08194332aca8f9f0e853bc7099f3836e215 under the pinned layout, and 487f748bc4559ca7166c14b2f14469a0a01a5e699e6d0674020fc7bbbf4982cf for both once the size is dropped; a second pair at 712 bytes behaves the same way. On the P-521 path the two reachable message sizes stay distinct even without the size, because the key and the signature are both fixed there. The second extraction reproduced every line byte for byte. A search of the whole tree for the call shape ComputeEntry[A-Za-z0-9_]* returns sixteen occurrences: eight in sigcache.cpp, four in sigcache.h, three in p2mr_tests.cpp and one in a release note of 0.21.0; the fork's own signature cache fuzz target drives ECDSA and Schnorr only and discards both results. Evidence files: entry_encoding.out, entry_encoding_clean.out, variants.out, callers.out, mutants.txt, sigcache_drop_size.diff, added_test_case.cpp and the suite logs named in the Method."
evidence_receipts:
  - claim: "The pinned test whose subject is the entry size commitment passes unchanged when the commitment is removed."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Two routes: the three entries of the case recomputed with the pinned CSHA256 under both layouts, and the pinned Boost case itself run on the built test binary with and without the mutation, where it reports no error either way."
    evidence_path: "findings/FND-330192/evidence/entry_encoding.out"
  - claim: "Without the size commitment, two splits whose signature sizes the pinned verifier both accept share one cache entry; with it they do not."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Shows two pairs of the family; 223 pairs of splits exist in which both signature sizes are valid, and any of them collides the same way. The colliding digests come from the entry layout driven directly, and the same mutation was separately shown to leave all 837 pinned cases green."
    evidence_path: "findings/FND-330192/evidence/entry_encoding_clean.out"
finder_confidence: 0.93
prior_art: "The platform duplicate check returned duplicate false; the nearest records were open follow-up questions on signature cache tests and two null results on cross-scheme entry confusion. Read GRV-103396, GRV-113600, GRV-113013, GRV-127832, GRV-179230, GRV-118598, GRV-175234, GRV-175173 and FND-272571. GRV-103396 is the closest: it states the same encoding analysis, that the fixed key width carries the first boundary and that the message-size prefix is a precaution on the P-521 path but load-bearing on the SHRINCS path, where two splits of one total length would be one string without it. It is a reading of the encoding: it runs nothing, names no test, and asks in its own follow-up whether a test pins the prefix where it is load-bearing. This record answers that question with runs: it names the only test whose subject is the commitment, shows that test passing under both layouts, shows that the one SHRINCS split the suite does exercise cannot observe the write, and gives the colliding pairs as computed digests. GRV-113600 settles that key versions 0x03 and 0x07 never share an entry, resting on the key part being hashed without the type byte, on the type entering the sighash as key_version, and on the two messages differing in length; that is a different property of the same function, and it checks no test. GRV-113013 settles the same for the script and signature caches across leaf versions. GRV-127832, GRV-179230, GRV-118598, GRV-175234 and GRV-175173 answer the locking question this task asks and say nothing about the entry layout or its tests. FND-272571 is a different defect in the same subsystem, the uint32 product in the cuckoo epoch size."
pins:
  - pin: "PIN-R4-net-node"
    path: "src/script/sigcache.cpp"
    blob: "6319a2b97e14b7704b5197384759b321e2e286c3"
    lines: "58-75"
    symbol: "ComputeEntryShrincs and ComputeEntryP521"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sigcache.cpp#L58-L75"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "217-232"
    symbol: "p521_signature_cache_entry"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L217-L232"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "109-214"
    symbol: "hybrid_secp256k1_vectors, which runs the caching checker twice per vector"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L109-L214"
  - pin: "PIN-R4-net-node"
    path: "src/crypto/shrincs.cpp"
    blob: "74d6838f409dd5d9856c448f94de7663683cc78b"
    lines: "351-359"
    symbol: "the exact-size rule for a stateful signature"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/crypto/shrincs.cpp#L351-L359"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "1962-1975"
    symbol: "CheckP2MRSignature: the chained messages of the three schemes"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1962-L1975"
links:
  - type: "about"
    target: "IMP-net-node"
  - type: "cites"
    target: "GRV-103396"
    note: "Same encoding analysis, including which part carries which boundary; it runs nothing and leaves the test question open in its own follow-up, which this record answers with runs."
  - type: "cites"
    target: "GRV-113600"
    note: "Settles that key versions 0x03 and 0x07 never share an entry, by the key part, the sighash's key_version and unequal message lengths; a different property of the same function, with no test check."
  - type: "cites"
    target: "GRV-179230"
    note: "Answers this task's locking question on the hashstone copy of the header; says nothing about the entry layout or its tests."
follow_ups: []
---

## What the text says

`src/script/sigcache.cpp` line 60 gives the rule the entry layout follows: the public key has a fixed size, the message does not, so the message's size is written first. The pinned test for it, `p521_signature_cache_entry` (`src/test/p2mr_tests.cpp` L217-232), says the same.

## The issue

No pinned test fails when that commitment is removed. The test that names it fixes the key at 66 bytes and the signature at 132, the sizes of the P-521 path, and varies only the message, so both its checks hold under either layout. Where the size does real work is the SHRINCS path, whose signature has 255 valid sizes and whose message has three; there the suite varies the signature length alone, never the split. With the write gone, all 837 unit cases pass, and so does the functional test.

## Does it matter

Not as a live defect. The layout is injective as written, and even without the size no two spends collide, because every message begins with a signature hash committing to the key version. The cost is that the loss of injectivity is reported by nothing in the tree: one line of the cache, held in place by the callers alone.

## What would fix it

A case beside `p521_signature_cache_entry` that varies the split rather than the message. `evidence/added_test_case.cpp` is one: on the pinned tree it passes, 7 of 7; on the mutant it fails twice.

## Words I introduce

None.

## What the pinned suite covers

`src/script/sigcache.cpp`, line 60 states the rule the entry layout follows: the public key has a fixed size, the message does not, so the message's size comes first. Line 70 repeats it for the P-521 entry. The pinned test written for it, `p521_signature_cache_entry` at `src/test/p2mr_tests.cpp`, lines 217 to 232, opens with the same statement: a P-521 signature in a hybrid signature signs more than the signature message, so the cache entry commits to the message and its size.

The test that names it cannot fail. It builds one 66-byte public key and one 132-byte signature, both the fixed sizes of the P-521 path, and varies only the message: 32 bytes, then 96, then 96 with the last byte changed. Its two assertions are that the first two entries differ and that the last two differ. Without the size, the hashed string is the key, the message and the signature run together, and those three inputs still give three different strings, because their total lengths differ or their bytes do. Both assertions hold either way.

Where the size is doing real work is the other entry function. A SHRINCS signature is not fixed: the pinned exact-size rule at `src/crypto/shrincs.cpp`, line 359 admits 255 stateful sizes from 548 to 4619 bytes, plus 5777 for the stateless form, and the message is 32, 164 or 228 bytes by key version, `src/script/interpreter.h`, lines 289 to 291. Two cases can therefore be split from one byte string, and 223 such pairs exist in which both signature sizes are ones the verifier accepts.

The suite does reach `ComputeEntryShrincs`. `hybrid_secp256k1_vectors` at lines 109 to 214 runs four valid vectors, two of them key version 0x07 with SHRINCS signatures of 548 and 564 bytes, through `CachingTransactionSignatureChecker` with `storeIn` true, twice each (lines 147 to 154, "a second check gets its results from the cache"), so SHRINCS entries are computed, stored and hit. Its four key version 0x07 vectors carry signatures of 548, 564, 580 and 596 bytes, three of which reach the entry function, the 580-byte one failing the P-521 check first; all four have a message of 228 bytes. Varying the signature length alone cannot show whether the size was written, because the total length moves with it.

`test/functional/feature_p2mr.py` goes further and still does not catch it. It spends all three PQC key versions, and between them its leaves realise both halves of the 776-byte pair this record leads with, though under two keys rather than one: the key version 0x03 leaf holds `shrincs2`, a balanced key of depth 5 whose signatures are 612 bytes, over a message of 164 bytes, and the key version 0x07 leaf holds `shrincs3`, a key of depth 60 whose first signatures are 548 and 564 bytes, over a message of 228 (lines 203 to 215 and 224 to 232). So a node signs and accepts a 164/612 and a 228/548 case in one run. Two things still hold their entries apart under the mutation, and neither is the message size: the two leaves hold different SHRINCS keys, which `src/script/sigcache.cpp` line 64 hashes first, and their signature hashes differ too, for the reason the next section gives. Run against a node built with the write removed, the functional test reports Tests successful.

As written, the encoding is injective and the cache is sound; this is a coverage gap, not a live defect. Removing the write makes `ComputeEntryShrincs` non-injective over its own inputs — two argument triples the function accepts, differing only in where the message is said to end, then hash to one entry — and nothing in the pinned tree reports it: all 837 cases of the unit suite pass, `feature_p2mr.py` passes, and the test whose comment names the property reports nothing.

What keeps that from becoming a live defect is neither the entry layout nor the tests, but a habit of the callers. Every message begins with the spend's signature hash (`src/script/interpreter.cpp` line 1967), and that hash commits to the tapleaf hash and to the key version (lines 1689 to 1690). Two spends whose message lengths differ are of different key versions, so their messages already differ in the first 32 bytes, and two spends of one key version have equal message lengths and so no differing split; the colliding pair is therefore unreachable from a transaction even with the write gone. The cost of the gap is narrower and real: the line that keeps the entry layout unambiguous where lengths vary is a precaution nothing in the tree checks, and it is the callers, not the cache, that currently make it unnecessary.

A test case beside `p521_signature_cache_entry` that varies the split rather than the message, on the scheme whose signature size varies. `evidence/added_test_case.cpp` is such a case: with one 48-byte key and one buffer of 776 bytes it computes the entry of the 164-byte-message split and of the 228-byte-message split and checks that they differ, and does the same for a 712-byte buffer. Added to the pinned tree it passes, 7 cases and no errors; added to the mutant it fails twice, at lines 254 and 266, which are its two checks.

## Method
- Claim: no pinned test fails when the message-size write is removed from the two new entry functions; the one test whose subject is that commitment is on the path where the size is redundant, and on the path where it is load-bearing the unit suite varies the signature length alone, never the split under one key
- Container: fresh for this task, no network
- Tests found: src/test/p2mr_tests.cpp (p521_signature_cache_entry L217-232, whose subject is the commitment; hybrid_secp256k1_vectors L109-214, which stores and hits SHRINCS entries at one split), src/test/fuzz/script_sigcache.cpp (the caching checker for ECDSA and Schnorr only, both results discarded with (void), not extended to the two new schemes), src/test/cuckoocache_tests.cpp and src/test/fuzz/cuckoocache.cpp (the cache under the entries, no entry computation), test/functional/feature_p2mr.py (spends all three PQC key versions and so reaches both splits of the pair, but with a different SHRINCS key in each leaf)
- Tests run: /work/repro/suite_pin_all.out: 837/837
- Tests run: /work/repro/suite_mutant_all.out: 837/837
- Tests run: /work/repro/suite_pin_p2mr.out: 6/6
- Tests run: /work/repro/suite_mutant_p2mr.out: 6/6
- Tests run: /work/repro/suite_pin_added.out: 7/7
- Tests run: /work/repro/suite_mutant_added.out: 5/7
- Tests run: /work/repro/func_pin.out: pass
- Tests run: /work/repro/func_mutant.out: pass
- Repro: /work/repro/entry_encoding.out: the test's three entries recomputed with the pinned CSHA256 under both layouts, both assertions holding either way, and two SHRINCS splits each giving one entry once the size is dropped, 487f748b... at 776 bytes and cf851576... at 712
- Repro: /work/repro/entry_encoding_clean.out: the same run from a second extraction of the pinned tree, byte for byte identical
- Root cause: src/script/sigcache.cpp:62-64 writes the message size before the message, which is what makes the layout injective where the signature size varies; src/test/p2mr_tests.cpp:222 fixes the signature at p521::SIGNATURE_SIZE and the key at p521::PUBKEY_SIZE so no assertion of that case depends on the write, and the four key version 0x07 vectors of src/test/data/p2mr_hybrid_secp256k1_vectors.json carry signatures of 548, 564, 580 and 596 bytes, three of which reach the entry function, all with a message of 228 bytes, so the case that does reach ComputeEntryShrincs varies the signature length alone and cannot observe the write either
- Refute: a control built from the extracted tree after the mutation had been applied and undone, computing the pinned layout only, with no code path in it that drops the size, over both pairs and the three inputs of the pinned test, and a search of the records on this target for a test-coverage record on the entry layout /work/repro/refute_restored.out: 0 collisions under the pinned layout, the two pairs giving 2bee1891... against 972ec047... and 076eadf3... against 45ed7865..., the same digests as before the mutation, so the collision needs the mutation and the tree came back; duplicate_check returned duplicate false, and GRV-103396, the nearest record, runs nothing and leaves the test question open
- Variants: the pattern is a cache entry whose parts are concatenated and kept unambiguous by something other than a test; searched the other two entry functions of the same class and the cache underneath them /work/repro/variants.out: ComputeEntryECDSA writes no size at all and its public key is 33 or 65 bytes with a variable DER signature, so two splits of one total length exist and are kept apart only by the key's first byte, 0x02 or 0x03 against 0x04 (two entries as the pin reaches them, one entry once that byte is equal in both), and no pinned test calls it either; ComputeEntrySchnorr takes a 32-byte x-only key, so the total length fixes the split
- Reach: drove both splits through the unguarded function on unmodified code, over the key versions the interpreter admits, and ran the pin's own five cuckoocache cases against seven one-line mutants of the cache beneath it /work/repro/entry_encoding.out, /work/repro/mutants.txt: on unmodified code the splits give two entries, so nothing is reachable through the entry functions as they stand; of the seven cache mutants five are caught, including the one that stops the epochs ageing, and two survive, the one that drops please_keep from a duplicate insert and the one that lets setup build a table of fewer than two elements
- Impact: stops at informational: every entry the pinned tree computes carries the size, and even without it no pair of spends collides, because the message begins with a sighash that commits to the key version (interpreter.cpp:1690), so no verification is answered today by another; what the gap costs is that the loss of injectivity in the entry layout is reported by nothing in the tree, leaving one line of consensus-adjacent code held in place by the callers alone
- Review: independent reviewer, three rounds: 16 findings, all fixed in the record

## How the pinned code behaves

Every blob cited was checked against the pin manifest of commit `d8b78453361927175ce9c3c4465bd9294659f26a`, which `git diff-index` confirmed file by file for both extractions, 3040 of 3040 files.

The four entry functions share one class and two layouts. `ComputeEntryECDSA` and `ComputeEntrySchnorr`, lines 46 to 56, hash the signature hash, then the key, then the signature, with no length. `ComputeEntryShrincs` and `ComputeEntryP521`, lines 58 to 75, hash the key, then the message size as eight little-endian bytes, then the message, then the signature. Each function starts from its own salted midstate, so the schemes cannot meet.

On the SHRINCS path the key is always 48 bytes: `src/script/interpreter.cpp`, line 1934 takes it as `pubkey.subspan(1, shrincs::PUBKEY_SIZE)` in all three key versions. The signature is what varies, and the message with it, because each scheme signs the signatures of the weaker ones before it, lines 1967 to 1974. With the key fixed and the size written, the string parses one way only: 48 bytes of key, eight of size, then the message of that size, then the rest as signature.

Two size rules apply to a SHRINCS signature, and they differ. The interpreter's gate at lines 1885 to 1887 admits any length from 548 to 4619, or exactly 5777. The verifier's own rule at `src/crypto/shrincs.cpp`, line 359 then requires an exact length for the leaf height the first byte names. A length in the range but off the exact rule, 680 for instance, therefore reaches `ComputeEntryShrincs` and is looked up in the cache before `shrincs::Verify` refuses it; such a spend can take a cache hit but can never store one, because `sigcache.cpp`, lines 117 to 119 store only after a verification succeeds. The pair this record leads with avoids that question altogether: 612 and 548 are both lengths the verifier accepts.

## What the mutation shows

With `WriteLE64(msg_size)` removed from both new entry functions (`evidence/sigcache_drop_size.diff`), the three entries of `p521_signature_cache_entry` still differ pairwise, so its two assertions hold and the case passes. On the SHRINCS side the same mutation makes a message of 164 with a 612-byte signature and a message of 228 with a 548-byte signature hash the identical string: one key of 48 bytes followed by the same 776 bytes, differing only in where the message is said to end. Both runs, from two independent extractions, give the same digests, and the built suite agrees from the other side: 837 of 837 cases pass on the mutant, and the proposed case is the only thing that fails on it.

### Why the existing pinned tests miss it

One varies the part that is already length-determined, and fixes the two parts whose sizes vary in the scheme that matters: on the P-521 path a 66-byte key and a 132-byte signature leave the message length determined by the total, which SHA-256's own padding then separates, and the run shows the two reachable P-521 message sizes staying distinct without the size write. The other reaches the function that matters but never changes the split, so each of its entries is consistent with either layout. A test can only see the write by computing two entries that differ in the split at one total length.

## Notes on harness scope

The entry digests were computed by driving the pinned layout through the pinned `src/crypto/sha256.cpp`, with a fixed byte pattern in place of the constructor's random nonce. That substitution cannot change a collision either way: the midstate is a prefix of both inputs compared and is the same in both. The pinned unit suite itself was built from the extracted tree with the project's own CMake configuration. The `Tests run` lines name one output file each, in four pairs: the whole suite on the pinned tree (`suite_pin_all.out`) and on the mutant (`suite_mutant_all.out`), both 837 of 837; `p2mr_tests` alone on each (`suite_pin_p2mr.out`, `suite_mutant_p2mr.out`), both 6 of 6; the proposed case added to the pinned tree (`suite_pin_added.out`, 7 of 7) and to the mutant (`suite_mutant_added.out`, 5 of 7, the two failures being its own checks); and `test/functional/feature_p2mr.py` against a regtest node built from each tree (`func_pin.out`, `func_mutant.out`), passing on both. the mutation was applied to the extracted tree, the suite rebuilt, and the two touched files restored and compared with the second extraction afterwards. The cache beneath the entries was exercised separately, and the pin's own five `cuckoocache_tests` cases were copied line for line, with the Boost assertions and the fixture's generator replaced, to run them against mutants of the header.
