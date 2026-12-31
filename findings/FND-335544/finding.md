---
id: "FND-335544"
type: "finding"
title: "Nothing pins the Silent Payments byte-0 masks: five of six one-bit changes pass every shipped test"
summary: "All three Silent Payments scalar hashes mask the top 7 bits of a 66-byte SHAKE256 output, as the module's own documentation requires, but no shipped check commits those outputs to a value. Five of the six one-bit changes to the three masks pass the whole suite."
authors: [16511438]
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
task: "TASK-103534"
lease: "LSE-385117"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml (severity-4): a concrete, actionable test-coverage defect in a pinned baseline implementation, where the untested requirement is written in the artifact's own documentation. The pinned code is correct: this hunt put 202,393 values through the pinned wide reduction and 506 more through the pinned strict decoder, comparing every one against a reduction written for the hunt, with no disagreement, over all 128 values the seven excess bits can take, on three further processors, in thirteen build configurations that ran, and under four sanitizers and Valgrind. What is untested is the cut itself. Of the six one-bit changes to the three masks, five pass all seven test binaries, the standalone fuzzer and the header, export and upstream-sync checks; four of those five also pass the constant-time tests under Valgrind and the whole of the Makefile's check target. A regression that stopped masking bit 520, or that kept one bit too many, would therefore ship green at three sites that derive a scalar every sender and every recipient depends on. This is not the non_actionable_trivial row: the module has no committed vector at all, the fix is one vector of the test's own existing fixed-key send, and a mutant demonstrates the consequence rather than arguing it."
claim: "In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258, the three Silent Payments scalar derivations each squeeze 66 bytes and then clear the top 7 bits of byte 0 (p521/src/modules/silentpayments/main_impl.h:61 sp/inputs, :101 sp/sharedsecret, :363 sp/label), which is exactly what p521/doc/silentpayments.md:9-11 requires of them, and no shipped check can tell that mask from five of its six one-bit neighbours. Measured over the whole suite with a recording copy of the pinned tree, those three lines run 12 times in all, every one of them inside test_verify and its checked twin, over four distinct hash values: 3 calls at sp/inputs with byte 0 = 0x61, 8 at sp/sharedsecret with 0x2f and 0xb3, 1 at sp/label with 0x35; the other five test binaries and the standalone fuzzer never reach them. Changing input_hash[0] &= 0x01 at :61 to &= 0x00 or to &= 0x03, hash_ser[0] &= 0x01 at :101 to &= 0x00, and label_tweak66[0] &= 0x01 at :363 to &= 0x00 or to &= 0x03 each leaves test_core, test_core_verify, test_verify, test_verify_verify, test_exhaustive, test_exhaustive_verify, test_link, make check-fuzz and tools/check_headers.py and tools/check_upstream_sync.py all passing; four of the five also pass make check-ctime under Valgrind, make check-exhaustive-orders and the whole of make check, while the fifth, &= 0x03 at :61, aborts the constant-time tests at ctime_tests.c:395 on a check of the function's return value rather than on any comparison of its output. Only the sixth, &= 0x03 at :101, is caught by the ordinary suite, and not by a comparison either: the wider value is at or above the group order about half the time, so the function returns 0 and a CHECK of its return value fails at test_verify.c:522. The reason is that the module has no committed vector: p521/vectors/roasbeef_packed66 holds vectors for the adaptor, the HD chain, the preprocessing, the session, the hash itself and tweaked keys, and none for silent payments, so the module's test is a round-trip in which the sender and the recipient derive the same tweak with the same code, which cannot see a change both sides make alike. Adding one committed vector for the two output public keys of the test's existing fixed-key send catches three of the five; the two that keep an extra bit need an input whose hash has bit 521 set, which no call in the suite provides. Every one of the seven call sites that instead folds all 528 bits is pinned: masking at any one of them alone is caught by a committed vector in test_verify."
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-shake256-hash-sizing"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "55-110"
    symbol: "p521_sp_calculate_input_hash_scalar and p521_sp_create_output_tweak: the 66-byte squeezes at L60 and L100 and the masks at L61 and L101"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L55-L110"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "355-370"
    symbol: "secp521r1_silentpayments_recipient_create_label: the 66-byte squeeze at L362 and the mask at L363"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L355-L370"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "478-546"
    symbol: "test_silentpayments: the fixed keys at L497-L501, the send at L522, the scan at L530 and the round-trip checks at L540-L545, with no comparison against a committed value"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L478-L546"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/doc/silentpayments.md"
    blob: "28fca25dbfb66ed748d91e17e01faf407d6100d3"
    lines: "7-15"
    symbol: "the documented rule: D(66, tag, ...) with the top 7 bits masked and strict rejection of 0 or a value at or above the order"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/doc/silentpayments.md#L7-L15"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/shake256_impl.h"
    blob: "c83552060c21676b6322ce9bc6d93e13d68b273c"
    lines: "131-147"
    symbol: "p521_shake256_v4_init and p521_shake256_v4_finish: the declared output length at L139-L140 and the squeeze that applies no mask and no reduction at L143-L147"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/shake256_impl.h#L131-L147"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "176-224"
    symbol: "p521_scalar_set_b66_wide, which folds the 7 excess bits at L184-L201, and p521_scalar_set_b66, which reports them as an overflow at L217-L218"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L176-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/fuzz/fuzz_p521.c"
    blob: "6c75db8d26b8f794849b686633cebd1f22950f40"
    lines: "1-315"
    symbol: "the standalone fuzzer: no input of 4,000 reached a masked site, a measured zero rather than a structural one, since its scan harness does call the recipient scan and a random prevouts summary does not validate"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/fuzz/fuzz_p521.c"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-shake256-hash-sizing"
  - type: "cites"
    target: "GRV-080872"
  - type: "cites"
    target: "GRV-101018"
  - type: "cites"
    target: "GRV-091294"
  - type: "cites"
    target: "GRV-076102"
  - type: "cites"
    target: "GRV-073039"
assumptions:
  - "The property at issue is the one the module's own documentation states: that each of the three scalar hashes takes 66 bytes of SHAKE256 output and clears exactly the top 7 bits of byte 0, keeping bit 520. A shipped check counts as covering that property only if it can fail when one of those two halves of the rule is changed by a single bit."
  - "The pinned tree was taken from the library's own commit 5576d1da62415864b2046e0e208ad63f89d95258 and verified against a 314-path blob manifest by recomputing every blob hash, 314 of 314 matching, with no file in the tree outside the manifest; the run at the end of the work is shipped as baseline_verify.out and the one before it is quoted there. The pinned tree itself was never edited: every mutant and every recording copy is a copy."
  - "All building and running was done inside a container with no network access (protocol F2). The compiler is clang 23.1.8; the cross builds are static and run under qemu user emulation for s390x, powerpc and riscv64."
  - "The recording copies add counters and one report and remove no line of the pinned files. They are measurement builds and are not constant-time: the one that counts the fold's conditional subtraction branches on it. The constant-time target is run instead against the pinned tree and against each mutant, unmodified."
  - "Two of the fifteen build configurations produced nothing to check here and are reported as such rather than as agreement: the 32-bit build targets an instruction set this machine has no loader for, and the integer sanitizer in trapping mode stops on the first defined unsigned negation in the scalar code, which this tree relies on."
evidence: "Executed against rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 with no network access. Every file named here is shipped under findings/FND-335544/evidence/. spbits.out is the measurement the claim rests on: a recording copy, differing only by one report at each of the three masked sites, built into every shipped test, which shows 12 masked calls in all, every one in test_verify and its twin, over four distinct hash values, with bit 521 set in none of the calls at two of the three sites. coverage.out is the wider census from a second recording copy: the wide reduction runs 1,123 times in test_core and 3,924 in test_verify, its conditional subtraction fires 41 and 89 times, and the standalone fuzzer reaches the masked sites 0 times. census.out is the static side: the ten 66-byte call sites, what each does with the bytes, and all nineteen pairs of a declared length and a squeezed one. move4_mutation.out is the first pass of twelve mutants with the unchanged tree as control; move4b_survivors.out and move4c_rest.out run the five survivors against every target the Makefile offers. refute.out is the control: one committed vector for the outputs of the test's existing send, under which the pinned code passes and three of the five mutants fail. variants.out is the same one-bit experiment at all ten sites. move9_bounded.out, move6_fuzz.out, move1_cross.out, move7_san.out and move2_settings.out attack the pinned code itself: all 128 values of the 7 excess bits with the low bits at both ends, the order's own boundaries, 220,000 fuzzed values against a reduction written for this hunt, three other processors, four sanitizers and Valgrind, and fifteen build configurations. move3_doc.out is the specification side and move8_versions.out the file history; both are quotations rather than runs, each stating at its head how it was produced. impact.out shows the consequence: with the mask at line 101 clearing bit 520 as well, the same fixed-key send produces two different output public keys and make check still passes. move4d_targets.out runs all six mask changes and the pinned tree against make check, make check-ctime and make check-exhaustive-orders, with what the constant-time run printed quoted in full. bits_probe.c, check_bits.py, fuzz_bits.c and heap_probe.c are the drivers, and every shell script that produced an artifact is shipped beside them so each run can be repeated. baseline.md is the 314-path blob manifest and baseline_verify.out the run that checks the tree against it."
evidence_receipts:
  - pin_index: 0
    method: "runner"
    claim: "The two masks at lines 61 and 101 are reached 11 times in the whole suite, all inside one test, and five of the six one-bit changes to the three masks pass every shipped target."
    result: "supports"
    limitations: "Measured with a recording copy over every shipped test and the standalone fuzzer (spbits.out) and confirmed by running each mutant against all seven binaries, the fuzzer, the constant-time tests and the header, export and upstream-sync checks (move4b_survivors.out, move4c_rest.out)."
  - pin_index: 2
    method: "runner"
    claim: "The module's test commits nothing to a value: it checks return codes and that the sender and the recipient agree, which any change both sides make alike still satisfies."
    result: "supports"
    limitations: "Shown by one committed vector for the two outputs of the test's own send: the pinned code passes it and three of the five mutants fail it (refute.out); the two that keep an extra bit still pass, the tested inputs having bit 521 clear there."
  - pin_index: 5
    method: "runner"
    claim: "The pinned handling of the 7 excess bits is itself correct, on both the folding and the masking paths."
    result: "supports"
    limitations: "202,393 values reduced by the pinned code and by a reduction written for this hunt, no disagreement, over all 128 values of those bits, the order's boundaries, three processors, four sanitizers, Valgrind and thirteen build configurations. That reduction takes the order from the library."
follow_ups:
  - title: "Does any shipped test drive the wide reduction's conditional subtraction with the excess bits set?"
    question: "p521_scalar_set_b66_wide folds the 7 excess bits into the low 521 bits and then subtracts the order at most once (p521/src/scalar_impl.h:189-204); that single subtraction is the one step whose bound could be wrong, and it can only be wrong when the fold has actually added something. A recording copy of the pinned tree measured here shows the subtraction firing 41 times in test_core and 89 times in test_verify, and the excess bits non-zero in 4 and 145 calls, but not whether any one call had both. Build a recording copy that reports the two conditions jointly for every call over the whole shipped suite, and if no call has both, construct the inputs that do -- the fold's sum reaches the order only in a band of width 128 times (2^521 - n) below 2^521 -- and check whether any shipped test rejects a tree whose conditional subtraction is removed."
    why: "Every hash-to-scalar in the library ends in this one subtraction, so a wrong bound there is a wrong scalar in a signature, a nonce or a tweak rather than a local error. The band in which it fires is about 2^-255 of the input space, so no random or fuzzed input will ever enter it, and the question of whether the project's deliberate boundary inputs enter it with the excess bits set is decided by two lines of its own test file."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-shake256-hash-sizing"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Is the 8-byte output length the hash frames pinned by any vector at a length other than 66 or 130?"
    question: "p521_shake256_v4_init writes the requested output length as 8 big-endian bytes into the hash state (p521/src/shake256_impl.h:139-140) and p521_shake256_v4_finish takes the length again as its own argument (:143-145), so the declared and the squeezed length are two separate numbers; they agree at all twenty pairs this census could match, and six further init calls went unmatched, four of them the second branch of a choice whose squeeze the branches share. The committed vectors cover only the lengths the library uses: 16, 32, 64, 66 and 130. Enumerate which of those the hash vectors in p521/vectors/roasbeef_packed66/shake256.txt pin, pair every init with the squeeze it feeds including the six, then mutate the declared and the squeezed length apart at each site and at the public entry point secp521r1_tagged_shake256, and measure which mutations any shipped test or p521/tools/reference.py rejects. Leave the MuSig sites out, as scope does."
    why: "The declared length is part of the domain separation, so two callers that declare different lengths for the same tag get different streams; a site whose declared length drifted from what it squeezes would keep passing its own round-trip while diverging from every other implementation of the same specification. A mutant that changes the declared length at the Schnorr challenge is caught here by a committed signature vector, which shows the check exists for the lengths the vectors cover and leaves open what happens at the lengths they do not."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-shake256-hash-sizing"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
finder_confidence: 0.93
prior_art: "Ran the platform's own duplicate check on the title and its search on this target, this pin and these lines, and read every record they returned. The question this lease asks about the code is answered by merged records, and this finding confirms them by execution rather than disputing them: GRV-080872 is the static census of all ten 66-byte call sites, splitting the seven that fold all 528 bits from the three that mask byte 0 and reject strictly, and says in its own words that no upstream C code was compiled or executed; GRV-101018 is the same census of the three masked sites alone; GRV-091294 establishes against the compiled library that out[0] is the most significant byte at every consumer and derives the fold's single-subtraction bound; GRV-073263 aligns byte 0's bits with the packed encoding; GRV-073039 gives the wide reduction's distance from uniform as about 2^-262.49. None of the five measures what the project's own tests can see, which is what this finding is about. The open follow-up lead the platform returns as LEAD-auto-GRV-076102-1, which is the inline follow-up of GRV-076102 and carries no identifier inside that record itself, asks exactly that question for a mask of 0x00 at these three lines; this record answers it with the suite run, and extends it to 0x03, to the full set of shipped targets and to the control that closes part of it. Its parent GRV-076102 states that no test can reach the three hash gates' reject arms; this finding is about the accept path, where the mask runs and nothing compares its result. FND-165005 and FND-163853 are the nearest structural cousins, both merged findings that this same module's tests cannot see something, and both informational, which is where this one sits too. Distinct from GRV-072868, GRV-101764 and GRV-106155, which concern the sp/sharedsecret absorption layout, the label candidate's canonicality and the domain separation between two of the tags, and from FND-170009, the missing 66-byte encoding vector in the x-only ECDH test, which the work packet cites as a prior break on this pin and which was not present in the clone read here, so its distinctness rests on its title and the packet's summary rather than on its text. GRV-091294 counts eleven 66-byte consumers where this census counts ten: the eleventh is the public entry point secp521r1_tagged_shake256, whose output length is its caller's own and which this census lists separately rather than among the fixed 66-byte sites. Checked this target's open leads and questions before writing the two follow-ups, and ran the duplicate check on each."
---

## What the text says

A hash is asked for sixty-six bytes and returns them unchanged, so a value of five hundred
and twenty-one bits has seven bits too many. Three places in this module cut
those seven bits away and then refuse the result if it is zero or too large, which is what
the module's own documentation says they must do. Seven other places keep all the bits and
fold the excess into the value instead.

## The issue

Nothing the project runs can tell the cut it makes from a cut one bit wider or one bit
narrower: of the six single-bit neighbours of the three cuts, five leave every test binary
and every check passing. The three places are reached twelve times in all, inside one test
that compares nothing against a committed number. It checks that nothing failed and that
the two sides agree, and both derive the value with the same code, so a change made to both
at once cancels.

## Does it matter

The value cut here is one that every sender and recipient of this payment scheme derives
separately and must agree on. The code is right today, confirmed here by reducing two
hundred thousand values through it against a separate implementation. Missing is the check
that would notice if it stopped being right.

## What would fix it

Commit the outputs of the send the test already performs to the bytes they must have. That
catches three of the five; the other two need one further input whose hash has the disputed
bit set.

## Words I introduce

"The cut" means taking a value of the required bit length out of a longer hash output,
whether by clearing the surplus high bits or by folding them into the value. "Pinned" means
that some shipped check compares a result against a number committed in the repository, so
that changing how the result is computed makes a test fail.

## Method

- Claim: four of the six one-bit changes to the three byte-0 masks of the Silent Payments scalar hashes pass every target the project ships, and a fifth passes everything but a return-value check in the constant-time tests, because the module has no committed vector and its test is a round-trip both sides of which derive the same value with the same code.
- Tests found: the project's own suite, `make check` over test_core, test_core_verify, test_verify, test_verify_verify, test_exhaustive, test_exhaustive_verify and test_link plus the header and export checks, with `make check-fuzz`, `make check-ctime` and `make check-exhaustive-orders` beside it; the silent payments part of it is test_verify.c:478-618, a single fixed-key send and scan whose checks are return codes and the agreement of the two sides: 11/11 of the project's own targets were built and run here, the seven test binaries, check-fuzz, check-ctime, check-exhaustive-orders and check
- Tests run: test_core and test_verify against the unchanged pinned tree as the mutation control, /work/repro/move4_mutation.out: pass
- Tests run: the unchanged pinned tree against make check, make check-ctime under Valgrind and make check-exhaustive-orders, /work/repro/move4d_targets.out: pass
- Tests run: the unchanged pinned tree against all seven binaries and the standalone fuzzer, by way of the two recording builds that measure them, /work/repro/coverage.out and /work/repro/spbits.out: pass
- Tests run: the same two targets against twelve mutants, four of them at the three masks (two one-bit and two whole-byte) and eight at the fold, the word offsets and the declared length, /work/repro/move4_mutation.out: 10/12
- Tests run: the five survivors against all seven binaries, the standalone fuzzer and the header, export and upstream-sync checks, /work/repro/move4b_survivors.out and /work/repro/move4c_rest.out: pass
- Tests run: the same five against make check, make check-ctime under Valgrind and make check-exhaustive-orders, four of them passing all three and the mask of 0x03 at line 61 aborting the constant-time tests at ctime_tests.c:395 on a check of the function's return value, /work/repro/move4d_targets.out: 4/5
- Tests run: the same against 200,000 fuzzed values and 20,000 more under the address and undefined-behaviour sanitizers, /work/repro/move6_fuzz.out: pass
- Tests run: the project's own tests and this hunt's drivers under the address, undefined-behaviour and memory sanitizers and under Valgrind, every one of them silent, /work/repro/move7_san.out: pass
- Tests run: the same under the integer sanitizer, which checks defined wraparound rather than undefined behaviour and so is not a clean-run target for this tree: it reports 13 times, in the scalar code and in the byte-writing helpers, every one a defined unsigned negation or conversion, and the run still agreed with the independent reduction on every case, /work/repro/move7_san.out: pass
- Tests run: the drivers and the project's scalar tests on s390x, powerpc and riscv64 under emulation, /work/repro/move1_cross.out: pass
- Tests run: fifteen build configurations of five settings, of which thirteen ran and two produced nothing to check here, /work/repro/move2_settings.out: 13/15
- Repro: /work/repro/spbits.out: a recording copy of the pinned tree, one report added at each of the three masked sites and no line removed, built into all seven shipped binaries and the standalone fuzzer. It shows the three sites reached 12 times in the whole suite, every one inside test_verify and its checked twin, over four distinct hash values: 3 calls at sp/inputs with byte 0 = 0x61, 5 at sp/sharedsecret with 0x2f, 3 more with 0xb3, 1 at sp/label with 0x35. Bit 521 is clear in every call at sp/inputs and at sp/label, and bit 520 is set in all 12. The other five binaries and the fuzzer reach the sites 0 times.
- Repro: /work/repro/move4b_survivors.out: the mask at line 61 changed to 0x03 and the mask at line 101 changed to 0x00, each built and run against every target the Makefile offers. Both pass all seven test binaries, the standalone fuzzer over 4,000 inputs and both header and export checks; the one at line 101 also passes the constant-time tests under Valgrind, check-exhaustive-orders and the whole of make check, while the one at line 61 aborts the constant-time tests at ctime_tests.c:395 on a check of the function's return value rather than on any comparison of its output.
- Repro: /work/repro/move4c_rest.out: the three remaining changes, 0x00 at line 61 and 0x03 and 0x00 at line 363, against the same set. All three pass everything, including the constant-time tests.
- Root cause: /work/repro/census.out, with the per-site experiment on the Variants line below: the module has no committed vector, as census.out shows at p521/vectors/roasbeef_packed66 and in the compiled vector header. p521/vectors/roasbeef_packed66 holds adaptor.txt, hd.txt, preprocess.txt, session.txt, shake256.txt and tweaked.txt, and the compiled vector header names no silent payments symbol, and p521/tools/reference.py, the project's own normative side, has no silent payments at all, so the only shipped coverage of these three lines is test_verify.c:478-618, whose checks are return codes and the agreement of a sender and a recipient that derive the tweak with the same code. Every other 66-byte site is pinned: masking the excess bits at the challenge, the signing nonce, the adaptor nonce, the exclusive-or mask of schnorr/aux or any of the three MuSig sites is caught by test_verify, as is the same change at the three 130-byte HD squeezes, at test_verify.c:178, :197 and :215.
- Review: independent reviewer with fresh context: 17 findings, all addressed. It upheld the bottom line by building all six mask changes itself and reproducing every outcome, confirmed the documented rule and all six pin blob hashes and line citations, and agreed with the level; the seventeen were in the supporting figures and in how runs were described. It caught a verdict of "pinned" covering a site whose mutant never built (schnorr/aux), which has now been built and measured; a count of seven folding sites where six fold and a seventh uses the bytes as an exclusive-or mask; a variants table that had silently swapped three MuSig 66-byte sites for three 130-byte HD ones, all six of which are now run; a title, a summary and a Tests run line that said five changes pass every shipped test where one of the five aborts the constant-time target; a Method line citing a mutation count no artifact supports and another crediting a two-target control with every target; a check-exhaustive-orders and make check result generalised from one mutant with no script behind it, now run for all six with a driver; a pair count of nineteen where the census says twenty and six init calls go unmatched; a list of declared lengths missing 64; a severity argument importing the reduction's evidence to cover the masks, which the reduction cannot speak to; a fuzzer pin claiming a structural zero where the measurement is input-dependent and one harness does reach a masked site; a manifest comparison with no artifact, now shipped as baseline_verify.out; an evidence count of sixteen for twenty named files with the producing scripts unshipped, now thirty-six with every script; an abort line quoted but not captured, now captured in full; a test range of 478-612 for 478-618; a vectors directory described without its wycheproof contents; a bare 12/12; and two merged findings on this same module's tests, FND-165005 and FND-163853, missing from the prior art. It also noted that a self-recorded vector cannot catch a tree already wrong at the pin, which the fix now says, and that the reference implementation has no silent payments at all, which is why it must be self-recorded today.
- Refute: the control is one committed vector for the two output public keys of the fixed-key send the test already performs, recorded from the pinned library and written back into a copy of the project's own test as two comparisons, with the pinned tree and each of the five survivors run against it; the prior-record searches of this target stand in this record's prior_art, where the platform's duplicate check returned no duplicate and the five merged records that answer the lease's question about the code are confirmed rather than disputed /work/repro/refute.out: the pinned tree passes the control and the three changes that clear bit 520 fail it at the first or second of the two comparisons, so the gap closes for them as soon as the suite commits an output to a value; the two that keep an extra bit still pass it, because the hashes the test's single input produces have bit 521 clear at those two sites, which is the measurement of spbits.out and the reason the fix needs a second input as well as a vector.
- Variants: the pattern is a 66-byte hash output cut down to a 521-bit value whose cut no committed number pins, searched for at every one of the ten 66-byte call sites in this pin, and at the three 130-byte sites for comparison, by changing the cut at that one site in a copy of the tree and running the project's own tests /work/repro/variants.out: at the six sites that fold all 528 bits and at the one that uses the bytes as an exclusive-or mask, inserting a mask of the excess bits at that site alone is caught by test_verify every time, three of the six being MuSig sites this task puts out of scope and measured only to complete the table; at the three that mask, five of the six one-bit changes are caught by neither test_verify nor test_core, and the sixth only by a check of a return value. The three 130-byte HD squeezes are caught too. The three masked sites are therefore the whole of the pattern in this pin, and they are carried in this record rather than in its follow-ups; the sibling pins of this campaign were not searched, since the pattern is specific to this module's absent vectors.
- Reach: before the gap was filed the pinned code itself was attacked with real inputs, to see whether it misbehaves rather than merely going unpinned, over all 128 values the seven excess bits can take with the low 521 bits all zero, all one and at a fixed pattern, the order's own boundaries (0, 1, n-1, n, n+1, 2^521, 2^521+1, 2^521-1 and 2^528-1), the masked path at the same boundaries, and a random run, every case judged against a reduction written for this hunt by shift-and-subtract long division /work/repro/move9_bounded.out: 2,393 reductions and 506 masked decodes, not one disagreement, and the fold's own internal check ran on every case in the checked build. The same held over 200,000 fuzzed values and 20,000 more under two sanitizers (see /work/repro/move6_fuzz.out), on s390x, powerpc and riscv64 (see /work/repro/move1_cross.out), under four sanitizers and Valgrind with every buffer a 66-byte allocation of its own (see /work/repro/move7_san.out), and in thirteen build configurations that ran (see /work/repro/move2_settings.out). No off-by-one appeared either: 64 squeezes into a guarded window left every byte outside it untouched and never left the last byte inside it unwritten, the twenty init-and-squeeze pairs the census could match all agree on their length, the six unmatched init calls being branch alternatives that share a squeeze or the ElligatorSquared encoder that declares 0 and streams, and of the 67 calls that pass a literal length the 21 that name a local array all fit inside it, the rest taking a pointer argument and being covered instead by those two runs. The code never misbehaved, so this is filed as a gap in what the tests can see.
- Impact: stops at informational: the pinned code computes the documented cut correctly on every input this hunt could reach, so nothing is wrong in the artifact today; what the gap costs is the warning a one-bit regression at three scalar-deriving lines would otherwise raise, and the fix is one vector of a send the test already performs /work/repro/impact.out: with the mask at line 101 clearing bit 520 as well, the same fixed-key send produces two different output public keys -- a sender on that tree pays to addresses a sender on the pinned tree would not, and a recipient scanning with one does not find the other's output -- and make check still passes, which is the whole of the demonstrated consequence.

## The detailed write-up

### What the question asks, and what the answer is

The lease asks how the callers that take 66 bytes from this hash handle the seven bits of
`out[0]` that a 521-bit value has no room for: whether those bits are masked, reduced or
checked, and whether any 66-byte buffer suffers an off-by-one.

The answer, measured rather than read, is that all three happen, at different sites, and
that none of them is wrong:

- **Reduced.** Six call sites pass the 66 bytes straight to
  `p521_scalar_set_b66_wide` (`p521/src/scalar_impl.h:176-207`), which lifts the seven bits
  out at line 184, clears them at line 185, folds them back as `hi * (2^521 - n)` at lines
  189-201 and subtracts the order at most once at lines 203-204. Over 202,393 values this
  hunt reduced through it and compared against long division written for this run, it never
  disagreed, and it folded rather than masked in 200,813 of them.
- **Masked and checked.** Three call sites clear the seven bits with `&= 0x01` and then
  reject a value that is zero or at or above the order, exactly as
  `p521/doc/silentpayments.md:9-11` requires.
- **Neither.** One call site, `schnorr/aux` at `p521/src/modules/schnorrsig/main_impl.h:21`,
  uses all 66 bytes as an exclusive-or mask over the secret key and reduces nothing, so the
  seven bits are neither cut nor folded there; they are absorbed again as part of the masked
  secret. Together with the three masked and the six folding sites that is the whole of the
  ten calls that ask for 66 bytes. The eleventh consumer `GRV-091294` counts is the public
  entry point `secp521r1_tagged_shake256`, whose length is its caller's, which this census
  lists separately for that reason.
- **No off-by-one.** All nineteen pairs of a declared output length and a squeezed one
  agree; of the 67 calls that pass a literal length, the 21 that name a local array all fit
  inside it, the rest taking a pointer argument; 64 squeezes into a guarded window touched no
  byte outside it and never left its last byte unwritten; and mutants that move a read or a
  write by one byte die in the project's own tests.

Five merged records already say the first two of those from reading the code, and this
record cites and confirms them. What this record adds is the third question nobody had put:
what can the project's own tests see?

### The measurement

A recording copy of the pinned tree -- one report added at each of the three masked sites,
no line removed -- built into every shipped binary and into the standalone fuzzer, gives the
whole of the suite's contact with those three lines:

```
target                     masked hashes
test_core                  0
test_core_verify           0
test_verify                12
test_verify_verify         12
test_exhaustive            0
test_exhaustive_verify     0
test_link                  0
fuzz_p521 (4,000 inputs)   0
```

and inside the one test that reaches them, four distinct values in all:

```
 3  site=sp/inputs        byte0=0x61  bit521=0  bit520=1
 5  site=sp/sharedsecret  byte0=0x2f  bit521=1  bit520=1
 3  site=sp/sharedsecret  byte0=0xb3  bit521=1  bit520=1
 1  site=sp/label         byte0=0x35  bit521=0  bit520=1
```

Those four values are the entire evidence the project has about a rule its documentation
states for three functions. They come from one send, with one outpoint and four small fixed
keys (`test_verify.c:497-501`).

### What the suite cannot see

Each of the six one-bit neighbours of the three masks was built into a copy of the tree and
run against every target the Makefile offers:

```
change                                   seven binaries  fuzzer  check-ctime  header/export
silentpayments:61  mask 0x03 (keep 2 bits)   all pass      pass    ABORTS        pass
silentpayments:61  mask 0x00 (clear bit 520) all pass      pass    pass          pass
silentpayments:101 mask 0x03                 FAILS :522    --      --            --
silentpayments:101 mask 0x00                 all pass      pass    pass          pass
silentpayments:363 mask 0x03                 all pass      pass    pass          pass
silentpayments:363 mask 0x00                 all pass      pass    pass          pass
```

The one failure that the ordinary suite produces is not a comparison of anything: with two
bits kept at line 101 the value is at or above the order about half the time, the strict
decoder reports the overflow, the function returns 0, and `test_verify.c:522` fails on its
return value. The abort in the constant-time tests at line 61 is the same kind of accident:
`ctime_tests.c:395` checks that the function returned 1, and with the wider mask the one
input that test uses happens to overflow.

So no shipped check in the tree compares a value derived through these three lines against
anything. That is why four of the five survivors also pass `make check-ctime` and the whole
of `make check`.

### Why, and not by luck

The module has no committed vector. `p521/vectors/roasbeef_packed66` holds `adaptor.txt`,
`hd.txt`, `preprocess.txt`, `session.txt`, `shake256.txt` and `tweaked.txt`; `p521/vectors`
also holds a `wycheproof` directory of ECDH and ECDSA JSON and a `SOURCE` file, and neither
covers this module. The compiled vector header names no silent payments symbol. The module's test is therefore a
round-trip: the sender derives a tweak, the recipient derives the same tweak from its own
side, and the test (`test_verify.c:478-618`) checks that the two agree at `:540-545` and
that nothing returned failure. Both sides call the same function, so any change to the cut moves both
and cancels.

That is a structural blindness rather than an unlucky input. At `sp/sharedsecret`, bit 520
is set in all eight calls the suite makes, so clearing it changes the tweak on every one of
them -- and the suite still passes.

The contrast is sharp with the seven sites that fold instead of masking. Inserting a mask
at any one of those alone is caught immediately, each time by a committed vector:

```
66-byte site                              what it does   masking it is caught by
p521_impl.h:851      schnorr/challenge    folds          a committed signature vector
schnorrsig:55        schnorr/nonce        folds          a committed signature vector
schnorrsig:158       adaptor/nonce        folds          a committed adaptor vector
musig/session:401    musig nonce          folds          test_verify (out of task scope)
musig/session:554    musig/binding        folds          test_verify (out of task scope)
musig/keyagg:68      musig/weight         folds          test_verify (out of task scope)
schnorrsig:21        schnorr/aux          xors           a committed signature vector
silentpayments:61    sp/inputs            masks          nothing, either way by one bit
silentpayments:101   sp/sharedsecret      masks          a return-value check, 0x03 only
silentpayments:363   sp/label             masks          nothing, either way by one bit
```

The three sites that squeeze 130 bytes rather than 66 -- `hd:63`, `hd:179` and `hd:234` --
are not sites of this question, and were run for comparison only: masking at any one of them
is caught by a committed HD vector, at `test_verify.c:178`, `:197` and `:215`.

### The control

If the diagnosis is right, the gap closes the moment the suite commits one of these outputs
to a number. The pinned library was asked to print the two output public keys its existing
fixed-key send produces; those 67 bytes each were written back into a copy of the project's
own test as two comparisons; and the pinned tree and all five survivors were run against it:

```
pinned   PASSED
:61 0x03 PASSED        (bit 521 is clear in the tested hashes at this site)
:101 0x00 failed at the first comparison
:61 0x00 failed at the first comparison
:363 0x03 PASSED       (bit 521 is clear in the tested hash at this site)
:363 0x00 failed at the second comparison
```

One vector therefore catches the three changes that clear bit 520, and the two that keep an
extra bit need a second input as well: one whose hash has bit 521 set at `sp/inputs` and at
`sp/label`. The measurement above says why -- the suite's single input gives those two sites
a hash with that bit clear, so nothing downstream of them can differ.

### The fix

Two lines of test data, in the test that already exists:

1. Commit the two output public keys of the existing send. This is the vector the control
   used, and it can only be self-recorded today: the project's own reference implementation,
   `p521/tools/reference.py`, implements the Schnorr, HD, MuSig and ElligatorSquared sides
   of the specification and has no silent payments at all, so there is nothing in the tree
   to derive an independent expectation from. A self-recorded vector catches a regression
   from this pin; it cannot catch a tree that was already wrong here, which is why the
   stronger fix is to extend the reference implementation and commit a derived vector, as
   the adaptor, the HD chain and the signature already have.
2. Add one further send with a different outpoint or scan key, chosen so that the `sp/inputs`
   and `sp/label` hashes have bit 521 set, and commit its outputs too. With the tested hash
   having a set bit where the mask must clear one, a mask one bit too wide stops being
   invisible.

Neither changes the library. The documented rule is the one the code already follows; what
is missing is a number the test can compare against, and the test's own send already produces
one.
