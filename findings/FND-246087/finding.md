---
id: "FND-246087"
type: "finding"
title: "libbitcoinkernel omits SCRIPT_VERIFY_P521, accepting Taproot spends with invalid P-521 signatures"
summary: "At bitcoin-dev 7c25529b55, SHRINCSnet activates SCRIPT_VERIFY_P521 at height 6990, yet libbitcoinkernel omits bit 24 from btck_ScriptVerificationFlags_ALL and asserts on unknown bits, so btck_script_pubkey_verify accepts invalid P-521 Taproot spends under every accepted flag."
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
task: "TASK-969789"
lease: "LSE-285304"
finding_type: "impl-bug"
claimed_severity: "low"
finder_confidence: 0.99
severity_argument: "Matches the low row of policy/severity.yaml: an edge-case non-interoperability defect in the experimental libbitcoinkernel C API (BUILD_KERNEL_LIB defaults to OFF) with no impact on bitcoind full-node consensus or theft of funds. Calibrated identically to accepted low findings FND-041667 (HashCover flags omitted from libbitcoinkernel) and FND-016829 (P2MR flag omitted from libbitcoinkernel)."
claim: "In first-party shrincsnet/bitcoin-dev at commit 7c25529b55aecdd5f2d56951ec8996ec750508cd (PR #122, descendant of PIN-R4-net-node d8b78453361927175ce9c3c4465bd9294659f26a), EvalChecksigTapscript (src/script/interpreter.cpp L519-549) enforces P-521 Schnorr verification for 66-byte tapscript keys only when SCRIPT_VERIFY_P521 (bit 24, 0x01000000; src/script/interpreter.h L161-162) is set, and SigNetParams activates consensus.P521Height = 6990 on SHRINCSnet (src/kernel/chainparams.cpp L506-510, src/kernel/chainparams.h L84, src/validation.cpp L2307-2309). However, libbitcoinkernel omits SCRIPT_VERIFY_P521 (and SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE) from btck_ScriptVerificationFlags_ALL (0x00020e15; src/kernel/bitcoinkernel.h L526-541) and aborts via assert((flags & ~btck_ScriptVerificationFlags_ALL) == 0) in btck_script_pubkey_verify (src/kernel/bitcoinkernel.cpp L671; NDEBUG stripped in all CMake configs by cmake/module/ProcessConfigurations.cmake L123-125). Consequently, btck_script_pubkey_verify returns 1 (valid, btck_ScriptVerifyStatus_OK) on the pinned invalid P-521 Taproot spend vector 'altered s' under every one of the 96 flag bitmasks it accepts, aborts with SIGABRT when passed btck_ScriptVerificationFlags_ALL | (1U << 24), rejects the empty-signature control (ret=0, status=OK), and contradicts both VerifyScript with SCRIPT_VERIFY_P521 and libbitcoinkernel's own SHRINCSnet block validation from height 6990."
targets:
  - "IMP-net-node"
  - "COD-net-node-p521-schnorr"
assumptions:
  - "Applies to first-party shrincsnet/bitcoin-dev at commit 7c25529b55aecdd5f2d56951ec8996ec750508cd (descendant of PIN-R4-net-node d8b78453361927175ce9c3c4465bd9294659f26a; first_party: true per ADR 0023)."
  - "A downstream embedder builds libbitcoinkernel (BUILD_KERNEL_LIB=ON) and verifies ordinary witness v1 Taproot (leaf 0xc0) spends carrying 66-byte P-521 public keys using btck_script_pubkey_verify."
evidence: "Built libbitcoinkernel.a and test_bitcoin from source at shrincsnet/bitcoin-dev 7c25529b55aecdd5f2d56951ec8996ec750508cd (RelWithDebInfo) and ran a C harness linked to libbitcoinkernel.a against 0-based index 13 ('p521/tapscript: altered s') from src/test/data/p521_tapscript_vectors.json (blob 411f7a612ea35cc4f4ce0d30c40ea425b52f37e6). Observed: (a) _ALL (0x00020e15) -> ret=1 status=OK (0); (b) empty-signature control with _ALL -> ret=0 status=OK (0); (c) 1-byte dummy sig 0x42 with _ALL -> ret=1 status=OK (0); (d) all 96 accepted subsets of _ALL return ret=1 status=OK (0) while 32 fail with ERROR_INVALID_FLAGS_COMBINATION (1); (e) _ALL | (1U << 24) (0x01020e15) -> SIGABRT (signal 6) at bitcoinkernel.cpp:671; (f) internal VerifyScript with SCRIPT_VERIFY_P521 (bit 24) -> ok=0 err='Invalid P-521 signature'; (g) bin/test_bitcoin --run_test=hashcover_tests -> 5/5 test cases, 2229/2229 assertions passed (hashcover_script_assets 2156/2156 including 'altered s', activation_height 15/15 confirming SHRINCSnet P521 height 6990)."
prior_art: "Checked upstream records via MCP get, search, and duplicate_check (duplicate: false). Distinct from FND-016829 (accepted, low; FND-031316 duplicate), which covered SCRIPT_VERIFY_P2MR on witness v2 outputs at d8b78453; FND-041667 (accepted, low), which covered HashCover SCRIPT_VERIFY_CHECKSHRINCS and SCRIPT_VERIFY_P2MR_TAPSCRIPT (OP_SUCCESSx path) at 52785a92; FND-030105 (in-review, low), which covered signet chain parameters at d8b78453; FND-151736 (accepted, low), which covered node policy STANDARD_SCRIPT_VERIFY_FLAGS for PSBT/raw-tx RPCs at 7c25529b55 rather than libbitcoinkernel; FND-192970 (in-review, low), which targeted bitcoin-hashstone/bitcoin; and FND-000669 (accepted, informational) on COD-net-node-p521-schnorr, which examined AddAffine branch coverage inside p521::VerifySchnorr, whereas this finding shows libbitcoinkernel never reaches CheckP521Signature or p521::VerifySchnorr at all because SCRIPT_VERIFY_P521 is omitted. Adding P2MR or HashCover flags to libbitcoinkernel would not fix SCRIPT_VERIFY_P521 on ordinary witness v1 Taproot spends."
pins:
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.h"
    blob: "edd2912195585fd0d795dcefb7c6104d75c8eff9"
    lines: "145-160"
    symbol: "script_verify_flag_name (extended at 7c25529b55 blob 1b191d8eb0c6f6700985d3d600d50aa9277f9059 L161-162 with SCRIPT_VERIFY_P521 at bit 24)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L145-L160"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "457-500"
    symbol: "EvalChecksigTapscript (extended at 7c25529b55 blob a075efc7a307fc99d58367f1e8d0c811d0085318 L519-549 to gate 66-byte P-521 keys on SCRIPT_VERIFY_P521)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L457-L500"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2305-2315"
    symbol: "GetBlockScriptFlags (extended at 7c25529b55 blob 702976a146e480d97c0f446e7a7e3c8eabf267bd L2307-2309 with DEPLOYMENT_P521 -> SCRIPT_VERIFY_P521)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2305-L2315"
  - pin: "PIN-R4-net-node"
    path: "src/kernel/chainparams.cpp"
    blob: "485b51301810b5da4cb362e265fe582821df3d91"
    lines: "500-510"
    symbol: "SigNetParams (extended at 7c25529b55 blob 564543eb949564f9ebd16c1922337f55e40dbba6 L506-510 setting consensus.P521Height = SHRINCSNET_P521_HEIGHT = 6990)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L500-L510"
sources:
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/script/interpreter.h#L145-L167"
    accessed: "2026-12-25"
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/script/interpreter.cpp#L519-L552"
    accessed: "2026-12-25"
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/validation.cpp#L2302-L2312"
    accessed: "2026-12-25"
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/kernel/chainparams.h#L76-L85"
    accessed: "2026-12-25"
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/kernel/chainparams.cpp#L505-L511"
    accessed: "2026-12-25"
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/kernel/bitcoinkernel.h#L518-L542"
    accessed: "2026-12-25"
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/kernel/bitcoinkernel.cpp#L662-L697"
    accessed: "2026-12-25"
  - url: "https://github.com/shrincsnet/bitcoin-dev/blob/7c25529b55aecdd5f2d56951ec8996ec750508cd/src/test/data/p521_tapscript_vectors.json#L271-L290"
    accessed: "2026-12-25"
links:
  - type: "about"
    target: "IMP-net-node"
  - type: "about"
    target: "COD-net-node-p521-schnorr"
  - type: "cites"
    target: "PIN-R4-net-node"
  - type: "cites"
    target: "FND-041667"
  - type: "cites"
    target: "FND-016829"
  - type: "cites"
    target: "FND-151736"
  - type: "cites"
    target: "FND-000669"
---

## What the text says

In `shrincsnet/bitcoin-dev` at commit `7c25529b55aecdd5f2d56951ec8996ec750508cd`, `EvalChecksigTapscript` (`src/script/interpreter.cpp`, lines 519-549) verifies a 66-byte public key in BIP 342 tapscript as a P-521 Schnorr signature only when `SCRIPT_VERIFY_P521` (bit 24, `src/script/interpreter.h`, lines 161-162) is set. `GetBlockScriptFlags` (`src/validation.cpp`, lines 2307-2309) sets `SCRIPT_VERIFY_P521` once `DEPLOYMENT_P521` activates at height 6990 on SHRINCSnet (`src/kernel/chainparams.cpp`, lines 506-510; `src/kernel/chainparams.h`, line 84).

## The issue

This finding concerns the SHRINCSNET node's `libbitcoinkernel` C library, not the SHRINCS signature scheme itself. `btck_ScriptVerificationFlags` (`src/kernel/bitcoinkernel.h`, lines 526-541) omits `SCRIPT_VERIFY_P521` and `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`, ending at `TAPROOT` (bit 17). In `btck_script_pubkey_verify` (`src/kernel/bitcoinkernel.cpp`, line 671), `assert((flags & ~btck_ScriptVerificationFlags_ALL) == 0)` aborts with `SIGABRT` if a caller passes bit 24. Under every flag combination the library accepts, `EvalChecksigTapscript` treats a 66-byte key as an unknown public key type and reports valid for any non-empty signature.

## Does it matter

An embedder calling `btck_script_pubkey_verify` on ordinary witness v1 Taproot spends accepts invalid P-521 signatures that SHRINCSnet blocks reject from height 6990, including inside `libbitcoinkernel` itself via `btck_chain_parameters_create_signet`. Because `BUILD_KERNEL_LIB` is experimental and off by default and full-node consensus is unaffected, impact is low.

## What would fix it

Expose `btck_ScriptVerificationFlags_P521` (`1U << 24`) in `src/kernel/bitcoinkernel.h`, include it in `btck_ScriptVerificationFlags_ALL` (and the C++ wrapper enum in `src/kernel/bitcoinkernel_wrapper.h`), and add unit tests covering P-521 tapscript verification through `btck_script_pubkey_verify`.

## Words I introduce

None.

## Technical detail

At first-party `shrincsnet/bitcoin-dev` commit `7c25529b55aecdd5f2d56951ec8996ec750508cd` ("Add P-521 Schnorr support to tapscript (in-tree verifier, block 6990) (#122)"), which is a verified descendant of `PIN-R4-net-node` (`d8b78453361927175ce9c3c4465bd9294659f26a`):

1. **Consensus activation and bit assignment:**
   - `src/script/interpreter.h` (blob `1b191d8eb0c6f6700985d3d600d50aa9277f9059`, lines 50-167) places `SCRIPT_VERIFY_P521` at enum index `24` (`1U << 24 = 0x01000000`), immediately after `SCRIPT_VERIFY_P2MR` (21), `SCRIPT_VERIFY_CHECKSHRINCS` (22), and `SCRIPT_VERIFY_P2MR_TAPSCRIPT` (23).
   - `src/kernel/chainparams.h` (blob `6a2edfdda8a700df998759fe4d8124b111c0a24a`, line 84) defines `SHRINCSNET_P521_HEIGHT{6990}`, and `SigNetParams` (`src/kernel/chainparams.cpp`, blob `564543eb949564f9ebd16c1922337f55e40dbba6`, lines 506-510) unconditionally assigns `consensus.P521Height = SHRINCSNET_P521_HEIGHT` whenever the signet challenge equals `SHRINCSNET_SIGNET_CHALLENGE` — including when created through `libbitcoinkernel`'s own `btck_chain_parameters_create_signet` (`src/kernel/bitcoinkernel.cpp`, blob `4c73fdc00e9bf1d3a1a168ca047da767a3f1ce7f`, lines 863-871).
   - `GetBlockScriptFlags` (`src/validation.cpp`, blob `702976a146e480d97c0f446e7a7e3c8eabf267bd`, lines 2307-2309) adds `SCRIPT_VERIFY_P521` whenever `DeploymentActiveAt(block_index, chainman, Consensus::DEPLOYMENT_P521)` holds. Thus `libbitcoinkernel` block validation (`btck_chainstate_manager_process_block`) enforces P-521 tapscript verification on SHRINCSnet from block 6990 onward.

2. **Missing flag and hard abort in `btck_script_pubkey_verify`:**
   - `src/kernel/bitcoinkernel.h` (blob `066f2d584a857c1760e7d9b6c25e9d97a1b7850a`, lines 526-541) defines only seven bits (`P2SH`, `DERSIG`, `NULLDUMMY`, `CHECKLOCKTIMEVERIFY`, `CHECKSEQUENCEVERIFY`, `WITNESS`, `TAPROOT`), yielding `btck_ScriptVerificationFlags_ALL = 0x00020e15`. Neither `SCRIPT_VERIFY_P521` (`1U << 24`) nor `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` (`1U << 20`) is exposed.
   - `btck_script_pubkey_verify` (`src/kernel/bitcoinkernel.cpp`, lines 662-697) is the sole standalone script verification entry point in `libbitcoinkernel` (the C++ wrapper `src/kernel/bitcoinkernel_wrapper.h` lines 105-114, 739-748 mirrors the exact same seven flags). Line 671 executes `assert((flags & ~btck_ScriptVerificationFlags_ALL) == 0);`. Because `cmake/module/ProcessConfigurations.cmake` (blob `d5426f6e08fb8e2ef54ef77228778a2d2823ddc9`, lines 123-125) strips `-DNDEBUG` from all build configurations (`Debug`, `Release`, `RelWithDebInfo`, `MinSizeRel`), passing bit 24 aborts the caller with `SIGABRT` in every supported build.

3. **Unconditional acceptance across every accepted flag set:**
   - For any flag bitmask accepted by `btck_script_pubkey_verify` (the 96 of 128 subsets of `btck_ScriptVerificationFlags_ALL` passing `is_valid_flag_combination` at `src/kernel/bitcoinkernel.cpp` lines 73-78):
     - With `WITNESS` and `TAPROOT` set: `EvalChecksigTapscript` (`src/script/interpreter.cpp`, blob `a075efc7a307fc99d58367f1e8d0c811d0085318`, lines 519-549) computes `p521_key = false` (bit 24 unset), sets `success = !sig.empty()`, skips `CheckP521Signature`, enters the `else` upgradable-pubkey branch at line 540, sees `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` unset, and returns `true` with `success = true` for any non-empty signature (invalid 132-byte signature `'altered s'` or even a 1-byte dummy signature `0x42`). An empty signature sets `success = false`, causing `OP_CHECKSIG` to push false and fail evaluation (`ret = 0`, `status = OK`), proving tapscript execution did run.
     - With `WITNESS` set and `TAPROOT` unset: witness v1 is treated as an unknown witness program and succeeds (`DISCOURAGE_UPGRADABLE_WITNESS_PROGRAM` is unset).
     - With `WITNESS` unset: `OP_1 <32-byte-program>` leaves a non-zero 32-byte stack top (`CLEANSTACK` is unset) and succeeds.
   - Hence `btck_script_pubkey_verify` reports valid (`ret = 1`, `status = btck_ScriptVerifyStatus_OK`) on the invalid P-521 Taproot spend under all 96 accepted flag bitmasks.

4. **Distinctness from prior findings:**
   - `FND-016829` (`FND-031316` duplicate) covered `SCRIPT_VERIFY_P2MR` (witness v2) and `FND-041667` covered HashCover `OP_CHECKSHRINCS*` (`OP_SUCCESSx` path); `FND-151736` covered `STANDARD_SCRIPT_VERIFY_FLAGS` in `src/policy/policy.h` for PSBT/raw-tx RPCs. `SCRIPT_VERIFY_P521` affects ordinary witness v1 Taproot (`0xc0`) spends via `EvalChecksigTapscript`, and adding the P2MR or HashCover flag bits to `libbitcoinkernel` would still leave bit 24 unexposed and invalid P-521 Taproot spends accepted.

## Reproduction script

Build `libbitcoinkernel` at `shrincsnet/bitcoin-dev` commit `7c25529b55aecdd5f2d56951ec8996ec750508cd`:

```sh
git clone --filter=blob:none https://github.com/shrincsnet/bitcoin-dev.git
git -C bitcoin-dev fetch --all
git -C bitcoin-dev checkout 7c25529b55aecdd5f2d56951ec8996ec750508cd
cmake -S bitcoin-dev -B build -G Ninja \
  -DBUILD_KERNEL_LIB=ON -DBUILD_KERNEL_TEST=OFF -DBUILD_CLI=OFF -DBUILD_TX=OFF \
  -DBUILD_WALLET_TOOL=OFF -DENABLE_WALLET=OFF -DBUILD_GUI=OFF -DBUILD_DAEMON=OFF \
  -DENABLE_IPC=OFF -DBUILD_TESTS=ON -DBUILD_BENCH=OFF -DWITH_ZMQ=OFF
cmake --build build --target bitcoinkernel -j 4
```

Self-contained C harness (`harness_p521_kernel.c`) testing vector #13 (`"p521/tapscript: altered s"`) from `src/test/data/p521_tapscript_vectors.json` (witness v1 Taproot prevout `90000` sat, `512087282d00da5fdeaa1d82d4602c9018f1b7339e1d89c82d00c88bcb116120272b`, 66-byte P-521 key + `OP_CHECKSIG` tapscript, invalid 132-byte signature):

```c
#include <kernel/bitcoinkernel.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

static int hex_nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return 10 + (c - 'a');
    if (c >= 'A' && c <= 'F') return 10 + (c - 'A');
    return -1;
}
static size_t from_hex(const char* hex, uint8_t* out, size_t max_len) {
    size_t n = strlen(hex);
    if (n % 2 != 0 || n / 2 > max_len) exit(2);
    for (size_t i = 0; i < n / 2; ++i)
        out[i] = (uint8_t)((hex_nibble(hex[2 * i]) << 4) | hex_nibble(hex[2 * i + 1]));
    return n / 2;
}
static const char* status_name(btck_ScriptVerifyStatus st) {
    switch (st) {
        case btck_ScriptVerifyStatus_OK: return "OK (0)";
        case btck_ScriptVerifyStatus_ERROR_INVALID_FLAGS_COMBINATION: return "ERROR_INVALID_FLAGS_COMBINATION (1)";
        case btck_ScriptVerifyStatus_ERROR_SPENT_OUTPUTS_REQUIRED: return "ERROR_SPENT_OUTPUTS_REQUIRED (2)";
        default: return "UNKNOWN";
    }
}

static const int64_t PREVOUT_AMOUNT = 90000;
static const char* PREVOUT_SPK_HEX =
    "512087282d00da5fdeaa1d82d4602c9018f1b7339e1d89c82d00c88bcb116120272b";
static const char* TX_ALTERED_HEX =
    "020000000001014fa37cbcadf968aa8e5d846ec8d8763c965255d8a0eb04f16c5c0238a714f631"
    "0e00000000000000000180380100000000002251202913b252fe537830f843bfdc5fa7d20ba486"
    "39a87c86ff837b92d083c55ad7c103840115f334eb75059e3b64fde31a844b03ac92f03954b67b"
    "c153d9e04202956e567cf92ad5f7c22665fd28d0d3171e7e4c415146a94e19e78ee0f31d253f42"
    "d5b5cbe6005c584ce4e2f887f507f413b4f3374a401efa26a5a7bd926d50b274604db784a83a7f"
    "e8cf46612b58da2e75aaafb80637a38a209fb0df8f826bf502457b5c28f52c4442807496ad163a"
    "f0d113363586ff997ea1d995e79541cb47271ea5feda0223d726b0defa72391c2a09fb25e1b7b3"
    "d43219fc1fc9fcc4aab61c12f4bfb4b74e2e76170faca1c19e6a8163b0994c3d1a4ecda64d553b"
    "a0b9823f7ce5d6f5b9b415c593e2d349e89142d4136d0960a20d216d4ad27edd3adc78c417f974"
    "d97ca9043ddc8a4122ec382d3ce957d441e77397bc7b80ec370dfc0267297e956681821e9d4351"
    "47ccbfcca3ce727fa50fb1f35248233d37c390d7ff7a908186fd410cc04bb20af8f986a75de359"
    "f806bf92ff4e28a7e262c5dbe5dd2371e7b627ca371fdac03d39819d00000000";
static const char* TX_EMPTY_SIG_HEX =
    "020000000001014fa37cbcadf968aa8e5d846ec8d8763c965255d8a0eb04f16c5c0238a714f631"
    "0e00000000000000000180380100000000002251202913b252fe537830f843bfdc5fa7d20ba486"
    "39a87c86ff837b92d083c55ad7c103004442807496ad163af0d113363586ff997ea1d995e79541"
    "cb47271ea5feda0223d726b0defa72391c2a09fb25e1b7b3d43219fc1fc9fcc4aab61c12f4bfb4"
    "b74e2e76170faca1c19e6a8163b0994c3d1a4ecda64d553ba0b9823f7ce5d6f5b9b415c593e2d3"
    "49e89142d4136d0960a20d216d4ad27edd3adc78c417f974d97ca9043ddc8a4122ec382d3ce957"
    "d441e77397bc7b80ec370dfc0267297e956681821e9d435147ccbfcca3ce727fa50fb1f3524823"
    "3d37c390d7ff7a908186fd410cc04bb20af8f986a75de359f806bf92ff4e28a7e262c5dbe5dd23"
    "71e7b627ca371fdac03d39819d00000000";
static const char* TX_DUMMY1_SIG_HEX =
    "020000000001014fa37cbcadf968aa8e5d846ec8d8763c965255d8a0eb04f16c5c0238a714f631"
    "0e00000000000000000180380100000000002251202913b252fe537830f843bfdc5fa7d20ba486"
    "39a87c86ff837b92d083c55ad7c10301424442807496ad163af0d113363586ff997ea1d995e795"
    "41cb47271ea5feda0223d726b0defa72391c2a09fb25e1b7b3d43219fc1fc9fcc4aab61c12f4bf"
    "b4b74e2e76170faca1c19e6a8163b0994c3d1a4ecda64d553ba0b9823f7ce5d6f5b9b415c593e2"
    "d349e89142d4136d0960a20d216d4ad27edd3adc78c417f974d97ca9043ddc8a4122ec382d3ce9"
    "57d441e77397bc7b80ec370dfc0267297e956681821e9d435147ccbfcca3ce727fa50fb1f35248"
    "233d37c390d7ff7a908186fd410cc04bb20af8f986a75de359f806bf92ff4e28a7e262c5dbe5dd"
    "2371e7b627ca371fdac03d39819d00000000";

static void run_case(const char* label, const char* tx_hex, btck_ScriptVerificationFlags flags,
                     const btck_ScriptPubkey* spk, const btck_TransactionOutput* prevout) {
    uint8_t tx_bytes[1024];
    size_t tx_len = from_hex(tx_hex, tx_bytes, sizeof(tx_bytes));
    btck_Transaction* tx = btck_transaction_create(tx_bytes, tx_len);
    const btck_TransactionOutput* outs[1] = { prevout };
    btck_PrecomputedTransactionData* txdata = btck_precomputed_transaction_data_create(tx, outs, 1);
    btck_ScriptVerifyStatus st = 255;
    int ret = btck_script_pubkey_verify(spk, PREVOUT_AMOUNT, tx, txdata, 0, flags, &st);
    printf("%-42s flags=0x%08x -> ret=%d status=%s\n", label, flags, ret, status_name(st));
    btck_precomputed_transaction_data_destroy(txdata);
    btck_transaction_destroy(tx);
}

int main(void) {
    uint8_t spk_bytes[64];
    size_t spk_len = from_hex(PREVOUT_SPK_HEX, spk_bytes, sizeof(spk_bytes));
    btck_ScriptPubkey* spk = btck_script_pubkey_create(spk_bytes, spk_len);
    btck_TransactionOutput* prevout = btck_transaction_output_create(spk, PREVOUT_AMOUNT);
    printf("btck_ScriptVerificationFlags_ALL = 0x%08x\n", btck_ScriptVerificationFlags_ALL);
    run_case("(a) altered s with _ALL", TX_ALTERED_HEX, btck_ScriptVerificationFlags_ALL, spk, prevout);
    run_case("(b) empty sig control with _ALL", TX_EMPTY_SIG_HEX, btck_ScriptVerificationFlags_ALL, spk, prevout);
    run_case("(c) 1-byte dummy sig (0x42) with _ALL", TX_DUMMY1_SIG_HEX, btck_ScriptVerificationFlags_ALL, spk, prevout);

    const btck_ScriptVerificationFlags bits[7] = {
        btck_ScriptVerificationFlags_P2SH, btck_ScriptVerificationFlags_DERSIG,
        btck_ScriptVerificationFlags_NULLDUMMY, btck_ScriptVerificationFlags_CHECKLOCKTIMEVERIFY,
        btck_ScriptVerificationFlags_CHECKSEQUENCEVERIFY, btck_ScriptVerificationFlags_WITNESS,
        btck_ScriptVerificationFlags_TAPROOT,
    };
    uint8_t tx_bytes[1024];
    size_t tx_len = from_hex(TX_ALTERED_HEX, tx_bytes, sizeof(tx_bytes));
    btck_Transaction* tx = btck_transaction_create(tx_bytes, tx_len);
    const btck_TransactionOutput* outs[1] = { prevout };
    btck_PrecomputedTransactionData* txdata = btck_precomputed_transaction_data_create(tx, outs, 1);
    int accepted_ok = 0, accepted_valid = 0, invalid_combo = 0, other = 0;
    for (unsigned mask = 0; mask < (1U << 7); ++mask) {
        btck_ScriptVerificationFlags f = 0;
        for (int b = 0; b < 7; ++b) if (mask & (1U << b)) f |= bits[b];
        btck_ScriptVerifyStatus st = 255;
        int ret = btck_script_pubkey_verify(spk, PREVOUT_AMOUNT, tx, txdata, 0, f, &st);
        if (st == btck_ScriptVerifyStatus_OK) { accepted_ok++; if (ret == 1) accepted_valid++; }
        else if (st == btck_ScriptVerifyStatus_ERROR_INVALID_FLAGS_COMBINATION) invalid_combo++;
        else other++;
    }
    printf("(d) exhaustive 128 subsets of _ALL: accepted_ok=%d (all returned valid: %d/%d), invalid_combo=%d, other=%d\n",
           accepted_ok, accepted_valid, accepted_ok, invalid_combo, other);
    btck_precomputed_transaction_data_destroy(txdata);
    btck_transaction_destroy(tx);

    fflush(stdout);
    pid_t pid = fork();
    if (pid == 0) {
        run_case("(e) altered s with _ALL | (1<<24)", TX_ALTERED_HEX, btck_ScriptVerificationFlags_ALL | (1U << 24), spk, prevout);
        _exit(0);
    } else if (pid > 0) {
        int wstatus = 0;
        waitpid(pid, &wstatus, 0);
        if (WIFSIGNALED(wstatus))
            printf("(e) altered s with _ALL | (1U << 24) (0x%08x) -> child terminated by signal %d (SIGABRT=%d)\n",
                   btck_ScriptVerificationFlags_ALL | (1U << 24), WTERMSIG(wstatus), SIGABRT);
    }
    btck_transaction_output_destroy(prevout);
    btck_script_pubkey_destroy(spk);
    return 0;
}
```

Compile, link against `libbitcoinkernel.a`, and run:

```sh
cc -Wall -Wextra -Ibitcoin-dev/src -c harness_p521_kernel.c -o harness_p521_kernel.o
c++ harness_p521_kernel.o build/lib/libbitcoinkernel.a build/lib/libbitcoin_crypto.a \
  build/lib/libbitcoin_clientversion.a build/src/libleveldb.a build/src/libcrc32c.a \
  build/src/secp256k1/lib/libsecp256k1.a -lpthread -o harness_p521_kernel
./harness_p521_kernel
```

Observed output:

```text
btck_ScriptVerificationFlags_ALL = 0x00020e15
(a) altered s with _ALL                    flags=0x00020e15 -> ret=1 status=OK (0)
(b) empty sig control with _ALL            flags=0x00020e15 -> ret=0 status=OK (0)
(c) 1-byte dummy sig (0x42) with _ALL      flags=0x00020e15 -> ret=1 status=OK (0)
(d) exhaustive 128 subsets of _ALL: accepted_ok=96 (all returned valid: 96/96), invalid_combo=32, other=0
harness_p521_kernel: ./kernel/bitcoinkernel.cpp:671: int btck_script_pubkey_verify(const btck_ScriptPubkey*, int64_t, const btck_Transaction*, const btck_PrecomputedTransactionData*, unsigned int, btck_ScriptVerificationFlags, btck_ScriptVerifyStatus*): Assertion `(flags & ~btck_ScriptVerificationFlags_ALL) == 0' failed.
(e) altered s with _ALL | (1U << 24) (0x01020e15) -> child terminated by signal 6 (SIGABRT=6)
```

Direct verification against `VerifyScript` and `CChainParams::SigNet(SHRINCSNET_SIGNET_CHALLENGE)` linked against the same `libbitcoinkernel.a`:

```text
SCRIPT_VERIFY_P521 bit index = 24 (mask = 0x1000000)
SHRINCSnet DEPLOYMENT_P521 height = 6990
VerifyScript(base=_ALL)                 -> ok=1 err=No error
VerifyScript(base | SCRIPT_VERIFY_P521) -> ok=0 err=Invalid P-521 signature
```

Node's own unit test (`src/test/hashcover_tests.cpp`, exercising vector #13 `"p521/tapscript: altered s"` under `SCRIPT_VERIFY_P521` and verifying SHRINCSnet `DEPLOYMENT_P521` height `6990`):

```sh
cmake --build build --target test_bitcoin -j 4
./build/bin/test_bitcoin --run_test=hashcover_tests --color_output=no --report_level=detailed
```

Observed output:

```text
Running 5 test cases...

Test module "Bitcoin Core Test Suite" has passed with:
  5 test cases out of 781 passed
  776 test cases out of 781 skipped
  2229 assertions out of 2229 passed

  Test suite "hashcover_tests" has passed with:
    5 test cases out of 5 passed
    2229 assertions out of 2229 passed

    Test case "hashcover_tests/hashcover_script_assets" has passed with:
      2156 assertions out of 2156 passed

    Test case "hashcover_tests/large_elements_only_in_tapscript" has passed with:
      9 assertions out of 9 passed

    Test case "hashcover_tests/opcodes_only_in_tapscript" has passed with:
      27 assertions out of 27 passed

    Test case "hashcover_tests/p2mr_tapscript_leaves" has passed with:
      22 assertions out of 22 passed

    Test case "hashcover_tests/activation_height" has passed with:
      15 assertions out of 15 passed
```

## Subagent Verification

- **Clean-room re-derivation and draft (`gemini`, `antigravity`):** Inspected `shrincsnet/bitcoin-dev` at `7c25529b55aecdd5f2d56951ec8996ec750508cd` (verified descendant of `PIN-R4-net-node` `d8b78453361927175ce9c3c4465bd9294659f26a`), verified enum index 24 for `SCRIPT_VERIFY_P521`, built `libbitcoinkernel.a` and `test_bitcoin` from source, and ran the C harness, internal `VerifyScript` comparison, and `test_bitcoin --run_test=hashcover_tests`.
- **Independent verification and consistency audit (`gemini`, `antigravity`):** Cross-checked every blob SHA, line number, MCP `duplicate_check` / prior-art record (`FND-041667`, `FND-016829`, `FND-151736`, `FND-000669`), plain-writing compliance, and validator outputs (`validate_draft`, `lint-pr-body`, `check_pr_ready.py`); all claims and outputs were independently verified with no discrepancies.
