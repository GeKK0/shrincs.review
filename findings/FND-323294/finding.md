---
id: "FND-323294"
type: "finding"
title: "PartiallySignedTransaction::AddInput linear std::find_if scan causes O(N^2) CPU growth in joinpsbts"
summary: "In bitcoin-hashstone/bitcoin b469e9c9 (src/psbt.cpp L161-185), AddInput runs an O(N) std::find_if scan per joinpsbts input (O(N^2) comparisons; 3,955.77 ms = 98.7% of 4,006.73 ms at N=80,000, 4.27 MiB b64), and separately copies 30-field PSBTInput by value [psbtin] (O(N))."
authors: [1548902]
created: "2026-12-29T07:47:06Z"
updated: "2026-12-29T07:47:06Z"
license: "MIT"
baseline: "R4"
task: "TASK-153207"
lease: "LSE-371397"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml (\"A deviation with no plausible path to a broken property\"). The O(N^2) duplicate-input linear scan and separate O(N) redundant by-value lambda capture in PartiallySignedTransaction::AddInput are concrete algorithmic implementation defects reachable from the authenticated joinpsbts RPC (bounded by HTTP MAX_BODY_SIZE = 32 MiB at src/httpserver.h:82). Because joinpsbts is an authenticated RPC rather than an unauthenticated P2P handler and there is no plausible path to signing-state corruption or a broken security property, low severity is appropriate."
claim: "In bitcoin-hashstone/bitcoin commit b469e9c9409301429f46a1fbeda005df702e7ca0 (PIN-EXT-ext-hashstone-rest), PartiallySignedTransaction::AddInput (src/psbt.cpp:161-185) prevents duplicate inputs via an O(N) linear std::find_if search over the contiguous std::vector<PSBTInput> inputs (L169-175). Separately, its predicate lambda at L170 captures [psbtin] by value instead of [&psbtin], deep-copying the 30-member PSBTInput object (src/psbt.h:281-324, including private m_psbt_version at L284; sizeof(PSBTInput) = 696 B on arm64, containing 14 map/set containers \u2014 13 std::map and 1 std::set \u2014 plus 5 CScript/std::vector/CScriptWitness fields) once per AddInput call before destroying the temporary closure. The joinpsbts RPC (src/rpc/rawtransaction.cpp:1886-1967) calls merged_psbt.AddInput(input) on each input across all submitted v0 PSBTs (L1944-1949). Across N distinct inputs, the linear search executes N*(N-1)/2 predicate evaluations (O(N^2) comparisons, driving the quadratic CPU growth), while the by-value capture adds N redundant full PSBTInput copies (separate O(N) copy overhead, not per predicate evaluation). On clean-build C++20 -O2 code, the isolated AddInput loop grows from 12.53 ms at N=5,000 to 3,668.91 ms at N=80,000 (292.8x for 16x input, empirical exponent 2.05), and in a full joinpsbts-equivalent pipeline (DecodeBase64PSBT on two serialized v0 PSBTs -> AddInput merge loop -> shuffle -> re-serialize + EncodeBase64) at N=80,000 (exact raw size 3,360,050 B = 3,281.30 KiB; exact base64 4,480,072 B = 4.27 MiB, 7.5x below MAX_BODY_SIZE = 32 MiB), AddInput consumes 3,955.77 ms (98.7% of the 4,006.73 ms total pipeline time vs 18.60 ms decode and 32.37 ms encode)."
targets:
  - "COD-hashstone-pr7-p2mr-witness"
  - "IMP-hashstone-bitcoin"
  - "COD-hashstone-postmerge-core-callers"
assumptions:
  - "Exposure is limited to authenticated RPC callers invoking joinpsbts with valid v0 PSBTs within HTTP MAX_BODY_SIZE (32 MiB, src/httpserver.h:82)."
  - "Timings measure unmodified ref/hashstone-rest@b469e9c9409301429f46a1fbeda005df702e7ca0 C++20 -O2 sources compiled from scratch in a temporary directory on macOS arm64; JSON-RPC HTTP parsing and dispatch are outside the C++ harness."
evidence: "Source inspection of ref/hashstone-rest/src/psbt.cpp (L161-185), src/psbt.h (L281-324), src/rpc/rawtransaction.cpp (L1886-1967), and src/httpserver.h (L80-88), paired with clean-build C++20 -O2 execution (stream/wave46_fault_t3_c6/CAND-W46T3-02/verify.py): (1) Isolated AddInput microbenchmark (payload=0 B, sizeof(PSBTInput)=696 B): N=5,000 -> 12.53 ms; N=10,000 -> 46.66 ms (3.72x); N=20,000 -> 185.10 ms (3.97x); N=40,000 -> 717.86 ms (3.88x); N=80,000 -> 3,668.91 ms (5.11x; 292.8x over 16x input). (2) End-to-end joinpsbts pipeline (DecodeBase64PSBT x2 -> AddInput loop -> shuffle -> serialize + EncodeBase64): N=20,000 (820.36 KiB raw, 1.07 MiB b64) -> 199.21 ms total (AddInput 187.02 ms = 93.9%); N=40,000 (1,640.67 KiB raw, 2.14 MiB b64) -> 806.10 ms total (AddInput 781.82 ms = 97.0%); N=80,000 (3,281.30 KiB raw, 4.27 MiB b64) -> 4,006.73 ms total (decode 18.60 ms, AddInput 3,955.77 ms = 98.7%, encode 32.37 ms). (3) Separate A/B by-value [psbtin] vs 1-token [&psbtin] patch at N=10,000 with a 16,384 B unknown entry (median of 5 runs): 69.49 ms vs 68.32 ms (+1.17 ms redundant O(N) closure copy overhead, distinct from the O(N^2) linear scan)."
finder_confidence: 0.99
prior_art: "Repository history search via quick_dedup.py across all merged findings, graveyard records, and open PRs found zero collisions. FND-022106 covers decodepsbt out-of-bounds indexing on non_witness_utxo->vout[input.prev_out]. No merged finding, graveyard record, or open PR covers the O(N^2) linear std::find_if search and separate O(N) by-value [psbtin] capture in PartiallySignedTransaction::AddInput / joinpsbts Distinct from prior record(s) GRV-201575, FND-322672 by demonstrating this specific defect on PIN-EXT-ext-hashstone-rest."
pins:
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/psbt.cpp"
    blob: "222fe2cee5f843b91126c16349eff29067a97275"
    lines: "161-185"
    symbol: "PartiallySignedTransaction::AddInput"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/psbt.cpp#L161-L185"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/psbt.h"
    blob: "6d72b0b0d7ba8875efec77efe75470689d824c5b"
    lines: "281-324"
    symbol: "PSBTInput"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/psbt.h#L281-L324"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/rpc/rawtransaction.cpp"
    blob: "99bd3d53dcaa91a3995955e45705e059dbcf73a6"
    lines: "1886-1967"
    symbol: "joinpsbts"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/rpc/rawtransaction.cpp#L1886-L1967"
evidence_receipts:
  - claim: "AddInput (src/psbt.cpp:169-175) runs an O(N) std::find_if scan (O(N^2) across N calls) and separately captures 30-member PSBTInput (src/psbt.h:281-324; 13 std::map + 1 std::set) by value [psbtin], called per input in joinpsbts (src/rpc/rawtransaction.cpp:1944-1949)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection establishes the O(N^2) comparison count and separate O(N) per-call by-value lambda copy; measured wall-clock dominance is confirmed via live -O2 execution."
  - claim: "Clean-build verify.py compiles unmodified ref/hashstone-rest@b469e9c9 from scratch in a temp directory and reproduces all microbenchmark (N=5,000..80,000), end-to-end joinpsbts pipeline (N=20,000..80,000), and median-of-5 [psbtin] vs [&psbtin] measurements."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Measured on Apple Silicon macOS arm64 without HTTP/JSON-RPC dispatch overhead; exact wall times vary by CPU while the N*(N-1)/2 predicate evaluation count and 93.9%-98.7% AddInput share hold across platforms."
links:
  - type: "about"
    target: "COD-hashstone-pr7-p2mr-witness"
  - type: "about"
    target: "IMP-hashstone-bitcoin"
  - type: "about"
    target: "COD-hashstone-postmerge-core-callers"
  - type: "cites"
    target: "GRV-201575"
  - type: "cites"
    target: "FND-322672"
  - type: "cites"
    target: "FND-022106"
follow_ups: []
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high + x-ai/grok-4.7"
      role: "independent source inspection and cross-lab verification"
---

## What the text says

In `bitcoin-hashstone/bitcoin`, the authenticated `joinpsbts` RPC (`src/rpc/rawtransaction.cpp:1886-1967`, subject to HTTP `MAX_BODY_SIZE = 32 MiB` at `src/httpserver.h:82`) decodes two or more v0 PSBTs via `DecodeBase64PSBT` (`L1917`), merges inputs by calling `merged_psbt.AddInput(input)` (`L1944-1949`), shuffles (`L1959-1960`), and re-encodes to base64 (`L1962-1964`). `PartiallySignedTransaction::AddInput` (`src/psbt.cpp:161-185`) checks duplicate `(prev_txid, prev_out)` pairs via `std::find_if` (`L169-175`).

## The issue

`AddInput` runs an `O(N)` linear search over the contiguous `std::vector<PSBTInput> inputs` (`696 B` each) on each insertion, performing `N` linear searches totaling `N*(N-1)/2` predicate evaluations (`O(N^2)` comparisons, which drives the quadratic CPU growth). Independently, the lambda at `src/psbt.cpp:170` captures `[psbtin]` by value instead of `[&psbtin]`, deep-copying all 30 `PSBTInput` members (`src/psbt.h:281-324`, including private `m_psbt_version` at `L284` and `14` map/set containers: `13 std::map` + `1 std::set`) once per `AddInput` call (`O(N)` redundant closure copies, not per predicate evaluation).

## Does it matter

As a low-severity implementation defect with no plausible path to a broken security property on an authenticated RPC, yes. In our end-to-end `joinpsbts`-equivalent C++20 `-O2` pipeline at `N = 80,000` minimal inputs (`3,281.30 KiB` raw, `4.27 MiB` base64 — `7.5x` below `32 MiB`), `AddInput`'s linear scan takes `3,955.77 ms` (`98.7%` of the `4,006.73 ms` total vs `18.60 ms` decode and `32.37 ms` encode).

## What would fix it

Capture `[&psbtin]` at `src/psbt.cpp:170` to eliminate the `O(N)` redundant closure copy, and replace the per-input linear scan in the merge path with an internal outpoint index or a batch-merge helper (`AddInputs` using `std::unordered_set<COutPoint, SaltedOutpointHasher>` + `inputs.reserve(...)`) that bypasses `AddInput`'s `O(N)` `std::find_if`, reducing duplicate checks to `O(N)`.

## Words I introduce

None.

## How we checked

We inspected the pinned unmodified sources in `ref/hashstone-rest@b469e9c9409301429f46a1fbeda005df702e7ca0` and ran our self-contained clean-build C++20 `-O2` harness `stream/wave46_fault_t3_c6/CAND-W46T3-02/verify.py` (compiled from scratch inside a fresh `tempfile.TemporaryDirectory()`):

**1. Isolated `PartiallySignedTransaction::AddInput` microbenchmark (`payload = 0 B`, `sizeof(PSBTInput) = 696 B`):**

| Total inputs `N` | Predicate evals `N*(N-1)/2` | Wall time (ms) | Step ratio (`2x N`) |
| ---: | ---: | ---: | ---: |
| 5,000 | 1.25e7 | 12.53 | baseline |
| 10,000 | 5.00e7 | 46.66 | 3.72x |
| 20,000 | 2.00e8 | 185.10 | 3.97x |
| 40,000 | 8.00e8 | 717.86 | 3.88x |
| 80,000 | 3.20e9 | 3,668.91 | 5.11x |

From `N = 5,000` to `N = 80,000` (`16x` input), `AddInput` runtime grows `292.8x` (`log2(292.8) / log2(16) = 2.05`).

**2. End-to-end `joinpsbts` pipeline (`DecodeBase64PSBT` x2 -> `AddInput` loop -> `std::shuffle` -> serialize + `EncodeBase64`):**

| Total inputs `N` | Exact raw bytes (KiB) | Exact base64 (MiB) | Decode (ms) | `AddInput` (ms) | Encode (ms) | Total (ms) | `AddInput` share |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 20,000 | 840,050 B (820.36 KiB) | 1,120,072 B (1.07 MiB) | 4.83 | 187.02 | 7.36 | 199.21 | 93.9% |
| 40,000 | 1,680,050 B (1,640.67 KiB) | 2,240,072 B (2.14 MiB) | 9.18 | 781.82 | 15.10 | 806.10 | 97.0% |
| 80,000 | 3,360,050 B (3,281.30 KiB) | 4,480,072 B (4.27 MiB) | 18.60 | 3,955.77 | 32.37 | 4,006.73 | 98.7% |

**3. Separate `O(N)` `[psbtin]` vs 1-token `[&psbtin]` control (`N = 10,000`, one `16,384 B` `unknown` entry per input, median of 5 runs):**
- Unmodified `[psbtin]`: `69.49 ms` (`68.21, 68.66, 69.49, 70.65, 71.37 ms`) vs `[&psbtin]` control: `68.32 ms` (`66.92, 68.25, 68.32, 68.44, 69.78 ms`), confirming `+1.17 ms` redundant `O(N)` closure copy overhead distinct from the `O(N^2)` linear search cost.

## Detailed technical analysis

1. **Vulnerable snippet (`src/psbt.cpp:169-175`)**:
   ```cpp
   if (std::find_if(inputs.begin(), inputs.end(),
       [psbtin](const PSBTInput& psbt) {
           return psbt.prev_txid == psbtin.prev_txid && psbt.prev_out == psbtin.prev_out;
       }
   ) != inputs.end()) {
       return false;
   }
   ```
2. **Caller path and wire framing (`src/rpc/rawtransaction.cpp:1916-1964`)**:
   - `joinpsbts` decodes each base64 PSBT via `DecodeBase64PSBT` (`L1917`), enforces `psbtx.GetVersion() == 0` (`L1923`), and loops over each input invoking `merged_psbt.AddInput(input)` (`L1944-1949`).
   - Each minimal v0 PSBT input occupies `42` raw wire bytes (`41` bytes in the unsigned transaction's `CTxIn` plus the `1`-byte `0x00` `PSBT_SEPARATOR` for its empty PSBT input map), plus `25` bytes of global framing per PSBT (`3,360,050 B` raw and `4,480,072 B` base64 across two `40,000`-input PSBTs).
3. **Separate `O(N)` `[psbtin]` by-value copy cost (`src/psbt.h:281-324`, `src/psbt.cpp:170`)**:
   - Capturing `[psbtin]` by value copies all `30` members of `PSBTInput` (private `m_psbt_version` at `L284` plus `29` public fields, including `13 std::map` and `1 std::set` containers at `L293-298,308-310,315-319,321-322` and `5 CScript/std::vector/CScriptWitness` fields; `696 B` inline plus any heap-allocated map/vector payloads in `unknown`, `m_proprietary`, `hd_keypaths`, or Taproot/MuSig2 maps) once per call to `AddInput`, then destroys the lambda copy at `L173` before `inputs.push_back(psbtin)` copies `psbtin` again at `L179`.

Subagent verification (protocol 6.5): `gemini-4-neon-high + x-ai/grok-4.7` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

