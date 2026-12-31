---
id: "FND-246397"
type: "finding"
title: "SCRIPT_VERIFY_P521 breaks soft-fork flag-subset rule in EvalChecksigTapscript and aborts script_flags"
summary: "At shrincsnet/bitcoin-dev 7c25529b55, adding SCRIPT_VERIFY_P521 to P2SH|WITNESS|TAPROOT|DISCOURAGE_UPGRADABLE_PUBKEYTYPE turns rejected 66-byte P-521 tapscript spends valid while IsValidFlagCombination accepts both flag sets, aborting script_flags at line 77."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "clean-room re-derivation, draft, and independent verification audit"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969806"
lease: "LSE-285615"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'). Adding SCRIPT_VERIFY_P521 violates src/script/interpreter.h L42-46 soft-fork flag monotonicity under valid flag combinations accepted by IsValidFlagCombination and deterministically aborts FUZZ_TARGET(script_flags) at L77 on both pinned P-521 tapscript vectors, but block consensus is unaffected because GetBlockScriptFlags (src/validation.cpp L2259-2312) never sets SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE and MemPoolAccept::PolicyScriptChecks (L1144-1146) adds SCRIPT_VERIFY_P521 once DEPLOYMENT_P521 activates."
claim: "In shrincsnet/bitcoin-dev at commit 7c25529b55aecdd5f2d56951ec8996ec750508cd (9 commits ahead of PIN-R4-net-node d8b78453361927175ce9c3c4465bd9294659f26a, first-party under Protocol 2.3/A4/A9), EvalChecksigTapscript (src/script/interpreter.cpp L519-549) gates the 66-byte P-521 key branch on SCRIPT_VERIFY_P521 so that leaving SCRIPT_VERIFY_P521 unset falls into the unknown public key type else branch (L540-549) and fails with SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE when SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE is set. For A = SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_TAPROOT | SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE (0x120801) and B = SCRIPT_VERIFY_P521 (0x1000000), IsValidFlagCombination (src/test/util/script.cpp L8-13) returns true for both A and A | B (0x1120801), yet both pinned P-521 tapscript vectors ('p521/tapscript: explicit SIGHASH_ALL (133 bytes)' and 'p521/tapscript: empty signature: false, no weight' in src/test/data/p521_tapscript_vectors.json) fail under A with SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE ('Public key version reserved for soft-fork upgrades', enum 37) and pass under A | B with SCRIPT_ERR_OK ('No error', enum 0). This violates src/script/interpreter.h L44-45 and deterministically aborts FUZZ_TARGET(script_flags) at src/test/fuzz/script_flags.cpp L77 (assert(ret_fuzzed == ret))."
targets:
  - "IMP-net-node"
  - "COD-net-node-p521-schnorr"
assumptions:
  - "Evaluation runs against shrincsnet/bitcoin-dev commit 7c25529b55aecdd5f2d56951ec8996ec750508cd (first-party, 9 commits ahead of PIN-R4-net-node d8b78453361927175ce9c3c4465bd9294659f26a)."
  - "IsValidFlagCombination in src/test/util/script.cpp L8-13 remains unchanged and accepts both A (0x120801) and A | SCRIPT_VERIFY_P521 (0x1120801) when invoked by FUZZ_TARGET(script_flags)."
evidence: "Built test_bitcoin from a local clone of first-party shrincsnet/bitcoin-dev at commit 7c25529b55aecdd5f2d56951ec8996ec750508cd (verified descendant of PIN-R4-net-node d8b78453361927175ce9c3c4465bd9294659f26a via git merge-base --is-ancestor; Protocol A9) and executed BOOST_AUTO_TEST_CASE(p521_flag_monotonicity_violation) added to src/test/hashcover_tests.cpp. Observed IsValidFlagCombination(0x120801)=true and IsValidFlagCombination(0x1120801)=true; both pinned vectors ('p521/tapscript: explicit SIGHASH_ALL (133 bytes)' and 'p521/tapscript: empty signature: false, no weight' in src/test/data/p521_tapscript_vectors.json, blob 411f7a612ea35cc4f4ce0d30c40ea425b52f37e6) returned FAIL with SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE ('Public key version reserved for soft-fork upgrades', enum=37) under A and PASS with SCRIPT_ERR_OK ('No error', enum=0) under A | SCRIPT_VERIFY_P521. Cross-checked src/script/interpreter.h (blob 1b191d8e, L42-46, L147, L162), src/script/interpreter.cpp (blob a075efc7, L519-549, L2376), src/script/script.h (L81), src/test/fuzz/script_flags.cpp (blob 3ab58800, L39, L61-77), src/test/util/script.cpp (blob 1efa19ab, L8-13), and src/validation.cpp (blob 702976a1, L1139-1146, L2259-2312). Local unit test only; test_network: none."
finder_confidence: 0.99
prior_art: "Checked MCP get, search, and duplicate_check across merged findings, graveyard records, and open leads (SCRIPT_VERIFY_P521, DISCOURAGE_UPGRADABLE_PUBKEYTYPE, IsValidFlagCombination, script_flags, EvalChecksigTapscript, 7c25529b55, IMP-net-node, COD-net-node-p521-schnorr). Live duplicate_check on the final title returned duplicate: false. FND-002179 (accepted, low) found the analogous monotonicity break for SCRIPT_VERIFY_P2MR against DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM in VerifyWitnessProgram at d8b78453. FND-040935 (accepted, low) found monotonicity breaks for SCRIPT_VERIFY_CHECKSHRINCS against DISCOURAGE_OP_SUCCESS and SCRIPT_VERIFY_P2MR_TAPSCRIPT against DISCOURAGE_UPGRADABLE_TAPROOT_VERSION at 52785a92. FND-151736 (accepted, low) covers STANDARD_SCRIPT_VERIFY_FLAGS omitting SCRIPT_VERIFY_P521 for PSBT/raw-tx RPCs, not EvalChecksigTapscript flag-subset monotonicity or script_flags. On COD-net-node-p521-schnorr, FND-000669 covers AddAffine branch vector coverage in p521_schnorr_vectors.json rather than tapscript verification flag monotonicity. No prior record covers SCRIPT_VERIFY_P521 (added at 7c25529b55) breaking monotonicity against DISCOURAGE_UPGRADABLE_PUBKEYTYPE in EvalChecksigTapscript."
pins:
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.h"
    blob: "edd2912195585fd0d795dcefb7c6104d75c8eff9"
    lines: "42-46"
    symbol: "script_verify_flags soft-fork monotonicity contract"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L42-L46"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "457-495"
    symbol: "EvalChecksigTapscript prior to SCRIPT_VERIFY_P521 commit 7c25529b55"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L457-L495"
links:
  - type: "about"
    target: "IMP-net-node"
  - type: "about"
    target: "COD-net-node-p521-schnorr"
  - type: "cites"
    target: "FND-040935"
    note: "Found monotonicity breaks for SCRIPT_VERIFY_CHECKSHRINCS and SCRIPT_VERIFY_P2MR_TAPSCRIPT at 52785a92; this finding extends the same invariant check to SCRIPT_VERIFY_P521 and DISCOURAGE_UPGRADABLE_PUBKEYTYPE in EvalChecksigTapscript at 7c25529b55."
  - type: "cites"
    target: "FND-002179"
    note: "Found the analogous monotonicity break for SCRIPT_VERIFY_P2MR against DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM in VerifyWitnessProgram at d8b78453."
  - type: "cites"
    target: "FND-151736"
    note: "Covers STANDARD_SCRIPT_VERIFY_FLAGS omitting SCRIPT_VERIFY_P521 for PSBT/raw-tx RPCs at 7c25529b55, distinct from the EvalChecksigTapscript flag-subset invariant break."
  - type: "cites"
    target: "FND-000669"
    note: "Prior COD-net-node-p521-schnorr finding on AddAffine branch vector coverage in p521_schnorr_vectors.json; this finding instead tests tapscript SCRIPT_VERIFY_P521 flag-subset monotonicity in EvalChecksigTapscript at 7c25529b55."
---

## What the text says

In `src/script/interpreter.h` (lines 42–46), every script verification flag is intended to be a soft fork: scripts accepted under `(A | B)` are a subset of scripts accepted under `A`. The `script_flags` fuzz target (`src/test/fuzz/script_flags.cpp`, lines 65–77) asserts `ret_fuzzed == ret` across all flag sets accepted by `IsValidFlagCombination` (`src/test/util/script.cpp`, lines 8–13).

## The issue

This finding concerns the SHRINCSNET node (`shrincsnet/bitcoin-dev`, commit `7c25529b55aecdd5f2d56951ec8996ec750508cd`), not the SHRINCS scheme itself. In `EvalChecksigTapscript` (`src/script/interpreter.cpp`, lines 519–549), a 66-byte public key enters the P-521 branch only when `SCRIPT_VERIFY_P521` is set. Without `SCRIPT_VERIFY_P521`, it falls into the unknown public key type `else` branch and fails with `SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`. Adding `SCRIPT_VERIFY_P521` to `P2SH | WITNESS | TAPROOT | DISCOURAGE_UPGRADABLE_PUBKEYTYPE` flips rejected P-521 tapscript spends to accepted, while `IsValidFlagCombination` accepts both flag sets.

## Does it matter

Yes, at low severity. Callers cannot treat `SCRIPT_VERIFY_P521` as a monotonic soft-fork flag alongside `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`, and `script_flags` aborts at line 77 on valid P-521 tapscript inputs. Block consensus is unaffected because blocks omit `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`, and mempool policy adds `SCRIPT_VERIFY_P521` once P-521 activates.

## What would fix it

Either match Taproot (`VerifyWitnessProgram`, line 2376) by returning success for 66-byte keys before the discouragement check when `SCRIPT_VERIFY_P521` is unset, or reject `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` without `SCRIPT_VERIFY_P521` in `IsValidFlagCombination` if non-monotonic discouragement is intentional.

## Words I introduce

None.

## Details

### Lineage and first-party attribution

This check targets `shrincsnet/bitcoin-dev` at commit `7c25529b55aecdd5f2d56951ec8996ec750508cd` (`Add P-521 Schnorr support to tapscript (in-tree verifier, block 6990) (#122)`), which is a direct descendant of `PIN-R4-net-node` (`d8b78453361927175ce9c3c4465bd9294659f26a`, 9 commits ahead; verified via `git merge-base --is-ancestor`). Under Protocol 2.3 and ADR 0023 (`first_party: true`), `shrincsnet/bitcoin-dev` is first-party code.

Attribution (Template C): `shrincsnet/bitcoin-dev` at `7c25529b55aecdd5f2d56951ec8996ec750508cd` (`src/script/interpreter.h`, `src/script/interpreter.cpp`, `src/script/script.h`, `src/test/fuzz/script_flags.cpp`, `src/test/util/script.cpp`, `src/test/hashcover_tests.cpp`, `src/test/data/p521_tapscript_vectors.json`, `src/validation.cpp`), MIT, Copyright (c) 2009-present The Bitcoin Core developers.

### Exact source trace

1. **Contract (`src/script/interpreter.h`, blob `1b191d8eb0c6f6700985d3d600d50aa9277f9059`, lines 42–46, 147, 162):**
   - Lines 44–45 state: *"All flags are intended to be soft forks: the set of acceptable scripts under flags (A | B) is a subset of the acceptable scripts under flag (A)."*
   - Bit indices: `SCRIPT_VERIFY_P2SH = 0` (`0x1`), `SCRIPT_VERIFY_WITNESS = 11` (`0x800`), `SCRIPT_VERIFY_TAPROOT = 17` (`0x20000`), `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE = 20` (`0x100000`), `SCRIPT_VERIFY_P521 = 24` (`0x1000000`).
   - Thus `A = 0x120801`, `B = 0x1000000`, and `A | B = 0x1120801`.

2. **Root cause (`src/script/interpreter.cpp`, blob `a075efc7a307fc99d58367f1e8d0c811d0085318`, `EvalChecksigTapscript`, lines 519–549):**
   - Line 519 defines `const bool p521_key{(flags & SCRIPT_VERIFY_P521) != 0 && pubkey.size() == P521_TAPSCRIPT_PUBKEY_SIZE};` (`P521_TAPSCRIPT_PUBKEY_SIZE == 66`, `src/script/script.h` L81).
   - Lines 536–549 branch as:
     - `else if (p521_key)` (L536–539): if `success` (`!sig.empty()`), verifies the P-521 signature via `checker.CheckP521Signature(...)`; if `sig.empty()`, skips signature verification and returns `true` with `success = false`.
     - `else` (L540–549): if `(flags & SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE) != 0`, returns `set_error(serror, SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE)` (`false`).
   - Because `(flags & SCRIPT_VERIFY_P521) != 0` is baked into `p521_key`, clearing `SCRIPT_VERIFY_P521` pushes 66-byte keys into the `else` branch (once validation-weight checks pass), where `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` rejects them regardless of whether `sig` is empty. Setting `SCRIPT_VERIFY_P521` moves the same 66-byte key into `else if (p521_key)`, bypassing the discouragement check and succeeding on valid P-521 spends.
   - By contrast, upstream Taproot (`VerifyWitnessProgram`, `src/script/interpreter.cpp` L2374–2376) puts `if (!(flags & SCRIPT_VERIFY_TAPROOT)) return set_success(serror);` inside the witness v1 branch so omitting `SCRIPT_VERIFY_TAPROOT` never falls through to `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM`.

3. **Flag-combination filter and fuzz target abort (`src/test/util/script.cpp`, blob `1efa19ab0d5cb13f11842713e4f187b260904be7`, L8–13; `src/test/fuzz/script_flags.cpp`, blob `3ab5880035cc77d2d2e6e89cfbf3623169a7fdb6`, L39, L61–77):**
   - `IsValidFlagCombination` rejects only `CLEANSTACK` without `P2SH | WITNESS` (L10) and `WITNESS` without `P2SH` (L11). It returns `true` for both `A = 0x120801` and `A | B = 0x1120801`.
   - In `FUZZ_TARGET(script_flags)`:
     - Forward direction (`verify_flags = A`, `fuzzed_flags = SCRIPT_VERIFY_P521`): L39 passes; L62 evaluates `VerifyScript(..., A, ...)` returning `ret = false` (`SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`); L69 sets `verify_flags |= fuzzed_flags` (`0x1120801`); L71 passes; L74 evaluates `VerifyScript(..., A | B, ...)` returning `ret_fuzzed = true` (`SCRIPT_ERR_OK`); **L77 `assert(ret_fuzzed == ret);` aborts** (`true != false`).
     - Reverse direction (`verify_flags = A | B`, `fuzzed_flags = SCRIPT_VERIFY_P521`): L62 returns `ret = true` (`SCRIPT_ERR_OK`); L67 strips `SCRIPT_VERIFY_P521` (`0x120801`); L74 returns `ret_fuzzed = false` (`SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`); **L77 `assert(ret_fuzzed == ret);` aborts** (`false != true`).
   - Note that `src/test/hashcover_tests.cpp` (`VariedCombinations`, L46–63) varies only consensus flags and omits `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`, so the existing unit test suite never catches this break.

4. **Impact boundary (`src/validation.cpp`, blob `702976a146e480d97c0f446e7a7e3c8eabf267bd`, L1139–1146, L2259–2312):**
   - Block validation (`GetBlockScriptFlags`) does not set `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`, and `MemPoolAccept::PolicyScriptChecks` ORs in `SCRIPT_VERIFY_P521` once `DeploymentActiveAfter(..., DEPLOYMENT_P521)` is true, so live node consensus is unaffected and mempool policy remains stricter than block consensus. This matches the `low` calibration of `FND-040935` and `FND-002179`.

### Pinned vectors evaluated (`src/test/data/p521_tapscript_vectors.json`, blob `411f7a612ea35cc4f4ce0d30c40ea425b52f37e6`)

| Vector (`comment`) | Witness script | Under `A` (`0x120801`) | Under `A \| B` (`0x1120801`) | `IsValidFlagCombination` |
|---|---|---|---|---|
| `p521/tapscript: explicit SIGHASH_ALL (133 bytes)` (lines 2–21) | `0x42 <66B key> OP_CHECKSIG` (`0xac`), 133B sig | FAIL: `Public key version reserved for soft-fork upgrades` (`enum=37`) | PASS: `No error` (`enum=0`) | `A`: `true`, `A\|B`: `true` |
| `p521/tapscript: empty signature: false, no weight` (lines 333–352) | `0x42 <66B key> OP_CHECKSIG OP_NOT` (`0xac91`), empty sig | FAIL: `Public key version reserved for soft-fork upgrades` (`enum=37`) | PASS: `No error` (`enum=0`) | `A`: `true`, `A\|B`: `true` |

## Reproduction script

Patch applied to `src/test/hashcover_tests.cpp` on `shrincsnet/bitcoin-dev` commit `7c25529b55aecdd5f2d56951ec8996ec750508cd` (adding `#include <test/util/script.h>`, `#include <iostream>`, and `BOOST_AUTO_TEST_CASE(p521_flag_monotonicity_violation)`):

```cpp
BOOST_AUTO_TEST_CASE(p521_flag_monotonicity_violation)
{
    SignatureCache cache{DEFAULT_SIGNATURE_CACHE_BYTES};
    const UniValue p521{read_json(json_tests::p521_tapscript_vectors)};

    const script_verify_flags A{SCRIPT_VERIFY_P2SH | SCRIPT_VERIFY_WITNESS | SCRIPT_VERIFY_TAPROOT |
                                SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE};
    const script_verify_flags B{SCRIPT_VERIFY_P521};
    const script_verify_flags AB{A | B};

    const bool valid_A{IsValidFlagCombination(A)};
    const bool valid_AB{IsValidFlagCombination(AB)};
    std::cout << "A  = 0x" << std::hex << A.as_int() << std::dec << " IsValidFlagCombination(A)=" << (valid_A ? "true" : "false") << "\n";
    std::cout << "B  = 0x" << std::hex << B.as_int() << std::dec << " (SCRIPT_VERIFY_P521)\n";
    std::cout << "AB = 0x" << std::hex << AB.as_int() << std::dec << " IsValidFlagCombination(A|B)=" << (valid_AB ? "true" : "false") << "\n";
    BOOST_CHECK(valid_A);
    BOOST_CHECK(valid_AB);

    const std::vector<std::string> targets{
        "p521/tapscript: empty signature: false, no weight",
        "p521/tapscript: explicit SIGHASH_ALL (133 bytes)",
    };

    size_t matched{0};
    for (const UniValue& test : p521.getValues()) {
        const std::string comment{test["comment"].get_str()};
        bool want{false};
        for (const auto& t : targets) {
            if (comment == t) want = true;
        }
        if (!want) continue;
        ++matched;

        CMutableTransaction mtx;
        SpanReader{ParseHex(test["tx"].get_str())} >> TX_NO_WITNESS(mtx);
        std::vector<CTxOut> prevouts;
        for (const UniValue& p : test["prevouts"].getValues()) {
            CTxOut txout;
            SpanReader{ParseHex(p.get_str())} >> txout;
            prevouts.push_back(txout);
        }
        const size_t idx{static_cast<size_t>(test["index"].getInt<int64_t>())};
        const UniValue& spend{test["success"]};

        ScriptError err_A{SCRIPT_ERR_UNKNOWN_ERROR};
        const bool ok_A{Verify(spend, mtx, prevouts, idx, A, cache, err_A)};

        ScriptError err_AB{SCRIPT_ERR_UNKNOWN_ERROR};
        const bool ok_AB{Verify(spend, mtx, prevouts, idx, AB, cache, err_AB)};

        std::cout << "Vector: " << comment << "\n";
        std::cout << "  Under A    : result=" << (ok_A ? "PASS" : "FAIL")
                  << " err=" << ScriptErrorString(err_A)
                  << " (enum=" << static_cast<int>(err_A) << ")\n";
        std::cout << "  Under A|B  : result=" << (ok_AB ? "PASS" : "FAIL")
                  << " err=" << ScriptErrorString(err_AB)
                  << " (enum=" << static_cast<int>(err_AB) << ")\n";
        std::cout << "  Monotonicity holds (ok_AB => ok_A): " << ((!ok_AB || ok_A) ? "YES" : "NO (VIOLATION: script_flags.cpp:77 assert(ret_fuzzed == ret) aborts)") << "\n";

        BOOST_CHECK(!ok_A);
        BOOST_CHECK_EQUAL(err_A, SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE);
        BOOST_CHECK(ok_AB);
        BOOST_CHECK_EQUAL(err_AB, SCRIPT_ERR_OK);
    }
    BOOST_CHECK_EQUAL(matched, 2U);
}
```

Build and execution commands:

```sh
cmake -B build -S bitcoin-dev -G Ninja -DBUILD_TESTS=ON -DENABLE_WALLET=OFF -DBUILD_CLI=OFF -DBUILD_TX=OFF -DBUILD_GUI=OFF -DBUILD_DAEMON=OFF -DENABLE_IPC=OFF
cmake --build build --target test_bitcoin -j2
./build/bin/test_bitcoin --run_test=hashcover_tests/p521_flag_monotonicity_violation --color_output=no
```

Exact verbatim output (stdout, followed by Boost.Test stderr summary):

```text
Running 1 test case...
A  = 0x120801 IsValidFlagCombination(A)=true
B  = 0x1000000 (SCRIPT_VERIFY_P521)
AB = 0x1120801 IsValidFlagCombination(A|B)=true
Vector: p521/tapscript: explicit SIGHASH_ALL (133 bytes)
  Under A    : result=FAIL err=Public key version reserved for soft-fork upgrades (enum=37)
  Under A|B  : result=PASS err=No error (enum=0)
  Monotonicity holds (ok_AB => ok_A): NO (VIOLATION: script_flags.cpp:77 assert(ret_fuzzed == ret) aborts)
Vector: p521/tapscript: empty signature: false, no weight
  Under A    : result=FAIL err=Public key version reserved for soft-fork upgrades (enum=37)
  Under A|B  : result=PASS err=No error (enum=0)
  Monotonicity holds (ok_AB => ok_A): NO (VIOLATION: script_flags.cpp:77 assert(ret_fuzzed == ret) aborts)

*** No errors detected
```

## Subagent verification

A `gemini` subagent was given `TASK-969806` (`ASK-019528`) and the first-party `shrincsnet/bitcoin-dev` sources at `PIN-R4-net-node` (`d8b78453361927175ce9c3c4465bd9294659f26a`) and descendant commit `7c25529b55aecdd5f2d56951ec8996ec750508cd`; it reported the `EvalChecksigTapscript` flag-subset monotonicity violation, novelty comparison against `FND-040935`, `FND-002179`, `FND-151736`, and `FND-000669`, compiled `test_bitcoin` reproduction on both pinned P-521 tapscript vectors, and a consistency audit. Every cited commit, blob SHA, bit mask, file and line range, prior-record status, and `test_bitcoin` output was independently checked against the source repository by the operator and agreed, with nothing overruled.
