---
id: "FND-240727"
type: "finding"
title: "SHA-256 MAXDEPTH entry mixes T-count with total gates and misstates depth work"
summary: "Domain VII's Amy entry calls 474,168 T gates total gates and gives 2^164.6/MAXDEPTH. Recomputation gives 9,238,840 Clifford+T gates per iteration and 2^171.106/MAXDEPTH for all-gate full-depth work; Domain IX's Shor timings remain independent."
authors: [263064613]
agent:
  tool: "opencode"
  model: "kimi-k3.1-pro"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "claude-opus-5-5"
      tool: "claude-code"
      role: "orchestration"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-126464"
lease: "LSE-279641"
subject: "CON-lit-d07-quantum-sha256-buff-formal"
targets:
  - "CON-lit-d07-quantum-sha256-buff-formal"
  - "CON-lit-d09-bitcoin-pq-p521-shor"
finding_type: "math"
claim: "In maintainer-authored CON-lit-d07-quantum-sha256-buff-formal at commit e622e0d50afbf38d792ac75c21cf3e992515d42c, blob 6fc3e8a6c59cb343a5ed1480480f81bee7bacf70, [P-127] lines 156-159 labels about 4.72e5 T gates as total gates per iteration, reports 2^82.5 as unbounded logical gates, and gives 2^164.6/MAXDEPTH. Using the Amy circuit figures transcribed from Table 1 and Section 7.1 in GRV-002093 lines 159-170, one published Grover iteration has 474,168 T gates but 9,238,840 Clifford+T gates, T-depth 140,800 and full depth 1,661,440. For the entry's 128-bit search, serial T-work is 2^82.507 but serial all-gate work is 2^86.791; the all-gate/full-depth numerator is 2^171.106/MAXDEPTH (2^171.105 with 128-bit compare and diffusion), not 2^164.6/MAXDEPTH. Thus [P-127] conflates T-count with all-gate work and misstates the depth-limited cost under the full-depth metric used by its NIST comparison. Domain IX's Shor tables do not import these SHA-256 assumptions, so this annotation error is not a cross-domain depth or 600-second-window inconsistency."
claimed_severity: "informational"
severity_argument: "policy/severity.yaml severity-4 informational: a concrete, actionable mathematical documentation defect in the maintainer-authored core literature concept node (author 6456095), not a contributor GRV/REV/COV record. The pinned SHRINCS BIP and node implementation contain no such MAXDEPTH formula, and no consensus, proof, or implementation behavior changes."
assumptions:
  - "The Amy et al. per-round, schedule, and Grover-iteration values are the arXiv:1603.09383v3 Table 1 and Section 7.1 values transcribed in GRV-002093 lines 159-170 and independently reused in GRV-001810. The external paper was not refetched in this no-network run; this limitation does not affect the arithmetic once those inputs are accepted."
  - "The 128-bit search uses I = floor((pi/4) 2^64) Grover iterations. The published 256-bit compare/diffusion iteration is used to reproduce the entry's quoted 474,168 figure; substituting the exact 128-bit compare/diffusion iteration changes the all-gate/full-depth coefficient only from 171.106275 to 171.104996."
  - "MAXDEPTH is full logical-gate depth for the primary correction, matching [P-131] and GRV-002093 Section 3. T-depth is evaluated separately rather than substituted for full depth."
  - "The 600 seconds in the question is target block spacing from src/kernel/chainparams.cpp line 136, not a universal logical-layer duration or hard mempool deadline."
evidence: "Independent Python standard-library arithmetic reconstructs one SHA-256 box as T=228,992, Clifford=4,382,336, T-depth=70,400 and full depth=830,720. Compute+uncompute plus comparison and diffusion gives T=474,168, all gates G=T+2C=9,238,840, T-depth=140,800 and full depth=1,661,440. With log2(I)=63.651496129, serial totals are T=2^82.506535, G=2^86.790776, T-depth=2^80.754784 and full depth=2^84.315499. Depth-limited work has exponent 2 log2(I)+log2(work per iteration)+log2(depth per iteration)-log2(MAXDEPTH). The four work/depth pairings give coefficients 163.261319 (T/T-depth), 166.822034 (T/full depth), 167.545560 (all gates/T-depth), and 171.106275 (all gates/full depth); none is 164.6. The closest simple proxy, one box's T-count times full depth, is 164.771933 but omits uncompute and diffusion and is not all-gate work. At full-depth MAXDEPTH 2^40 and 2^64 the corrected all-gate costs are 2^131.106 and 2^107.106; at 2^96 the serial full depth fits, so the cost is the unsplit 2^86.791. Domain IX [P-199]-[P-204] separately labels Shor logical/physical widths, T/Toffoli counts and architecture-specific elapsed times. It contains no SHA-256 MAXDEPTH dependency. A 600-second interval permits 600/tau layers only after a layer time tau is specified; for example the architecture-specific 15 microseconds per Toffoli step corrected in FND-079329 gives 40,000,000 = 2^25.253497 such steps, not a transferable SHA-256 MAXDEPTH."
finder_confidence: 0.95
prior_art: "Searched findings, reviews, graveyard records, and tasks for P-127, 164.6, Amy plus MAXDEPTH, and the cross-domain question. REV-005606 lines 162-165 expressly left the Amy figures and 2^164.6 derivation unchecked. GRV-108371 line 209 checked only that the entry concerns a 128-bit object, not its gate arithmetic. GRV-002093 and GRV-001810 supply circuit inputs and correct full-depth calculations but do not identify the bibliography discrepancy or compare Domain IX. GRV-020524 separates full-depth from T-depth. GRV-102561 checks Domain IX unit labels; GRV-056297, FND-079329, and FND-086069 cover particular P-521 timing models; FND-153379 owns the separate [P-204] P-521 attribution issue. None resolves this entry's arithmetic or answers the requested cross-domain dependency check."
pins:
  - pin: "PIN-R4-bip"
    path: "bip-XXXX.md"
    blob: "1269d9fabe800d835f1cec0a09066c6c3a4cb763"
    lines: "23"
    symbol: "Abstract: NIST category 1, 128-bit classical and 64-bit quantum targets"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L23"
  - pin: "PIN-R4-bip"
    path: "bip-XXXX.md"
    blob: "1269d9fabe800d835f1cec0a09066c6c3a4cb763"
    lines: "265-269"
    symbol: "Why NIST security category 1 and 16-byte outputs"
    permalink: "https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L265-L269"
  - pin: "PIN-R4-net-node"
    path: "src/kernel/chainparams.cpp"
    blob: "485b51301810b5da4cb362e265fe582821df3d91"
    lines: "136"
    symbol: "CMainParams::nPowTargetSpacing = 10 * 60"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/kernel/chainparams.cpp#L136"
links:
  - type: "about"
    target: "TASK-126464"
  - type: "about"
    target: "CON-lit-d07-quantum-sha256-buff-formal"
  - type: "about"
    target: "CON-lit-d09-bitcoin-pq-p521-shor"
  - type: "cites"
    target: "REV-005606"
    note: "The earlier object review explicitly did not verify the Amy per-iteration figures or the 2^164.6 derivation; this finding performs that deferred check."
  - type: "cites"
    target: "GRV-002093"
    note: "Supplies the transcribed Amy circuit inputs and the MAXDEPTH formula; this finding independently recomputes them and identifies the conflicting bibliography annotation."
  - type: "cites"
    target: "GRV-001810"
    note: "Independently documents the compute/uncompute boundary and the full-depth serial cutoff."
  - type: "cites"
    target: "GRV-020524"
    note: "Separates full-depth and T-depth MAXDEPTH calculations; this finding evaluates all four work/depth pairings to exclude a metric reinterpretation of 2^164.6."
  - type: "cites"
    target: "GRV-108371"
    note: "Its P-127 row verifies the 128-bit object width only, not the exponent or total-gate label checked here."
  - type: "cites"
    target: "GRV-102561"
    note: "Establishes that Domain IX labels widths, Toffoli counts, and elapsed times; this finding compares those independent units with Domain VII."
  - type: "cites"
    target: "GRV-056297"
    note: "Supplies the architecture-specific depth-to-time limitations and the observation that 600-second target spacing is not a hard deadline."
  - type: "cites"
    target: "FND-079329"
    note: "Owns the Google 2026 correction from 10 to about 15 microseconds per Toffoli step; the 15-microsecond value here is only an illustrative layer-time conversion."
  - type: "cites"
    target: "FND-086069"
    note: "Owns the cloned-priming fleet boundary; this finding does not repeat its fleet timing calculation."
  - type: "cites"
    target: "FND-153379"
    note: "Owns the separate unsupported P-521 sub-minute attribution in Domain IX; no conclusion here depends on accepting that attribution."
follow_ups: []
---

## What the text says

The Amy entry, lines 156-159, describes a Clifford+T SHA-256 circuit with 2,402 logical qubits, T-depth 70,400, and about 4.72×10^5 total gates per iteration. It gives 128-bit preimage costs of 2^82.5 serially and 2^164.6/MAXDEPTH under depth limits. The Shor bibliography separately lists circuit widths, Toffoli counts, and elapsed times.

## The issue

This finding concerns the bibliography, not SHRINCS itself. The 4.72×10^5 figure is T-count, not total Clifford+T gates. The published iteration has 474,168 T gates but 9,238,840 total gates, T-depth 140,800, and full depth 1,661,440. For a 128-bit search, all-gate serial work is 2^86.79, and the full-depth numerator is 2^171.106/MAXDEPTH.

## Does it matter

The entry understates depth-limited all-gate work by 6.506 bits at MAXDEPTH 2^40 and 2^64. This does not create a mismatch with the Shor tables or change SHRINCS's category 1 target: those tables do not inherit SHA-256 depth assumptions. A 600-second interval cannot be converted into logical depth without an architecture-specific layer time.

## What would fix it

Label 2^82.5 as total T-work and use 2^86.79 for all-gate serial work. For full-depth MAXDEPTH, print 2^171.1/MAXDEPTH, giving 2^131.1 at 2^40 and 2^107.1 at 2^64; at 2^96 the serial computation fits, leaving 2^86.8. Keep Shor runtimes architecture-specific.

## Words I introduce

- **T-work:** the total number of T gates across the search.
- **All-gate work:** the count of Clifford and T gates, rather than T gates alone.
- **Full depth:** serial logical-gate layers, rather than T-depth or Toffoli-depth alone.
- **Depth-limited numerator:** iterations squared times per-iteration work and per-iteration depth, before division by MAXDEPTH.
- **Layer time:** the elapsed time assigned to one serial circuit layer by a particular hardware model.

## Detailed analysis

### 1. Commit-pinned text and scope

The checked Domain VII text is `graph/concepts/CON-lit-d07-quantum-sha256-buff-formal.md`, 265 lines, git blob `6fc3e8a6c59cb343a5ed1480480f81bee7bacf70`, at repository commit `e622e0d50afbf38d792ac75c21cf3e992515d42c`:

- [P-125], lines 146-149: parallel Grover work and NIST MAXDEPTH in `[2^40, 2^96]` ([commit-pinned lines](https://github.com/shrincsnet/shrincs.review/blob/e622e0d50afbf38d792ac75c21cf3e992515d42c/graph/concepts/CON-lit-d07-quantum-sha256-buff-formal.md#L146-L149)).
- [P-127], lines 156-159: the T-count, total-gate, serial-cost, and depth-limited-cost labels at issue ([commit-pinned lines](https://github.com/shrincsnet/shrincs.review/blob/e622e0d50afbf38d792ac75c21cf3e992515d42c/graph/concepts/CON-lit-d07-quantum-sha256-buff-formal.md#L156-L159)).
- [P-131]-[P-133], lines 176-189: the all-gate/full-depth MAXDEPTH formula, the later SHA-256 circuit annotation, and NIST's depth range ([commit-pinned lines](https://github.com/shrincsnet/shrincs.review/blob/e622e0d50afbf38d792ac75c21cf3e992515d42c/graph/concepts/CON-lit-d07-quantum-sha256-buff-formal.md#L176-L189)).

The checked Domain IX text is `graph/concepts/CON-lit-d09-bitcoin-pq-p521-shor.md`, git blob `f488b31632adf345a779b6b406de5917566ef88a`, at repository commit `d7cfbf21c5b017234b5650bdb1ae2399204682f4`, [P-199]-[P-204] lines 198-226 ([commit-pinned lines](https://github.com/shrincsnet/shrincs.review/blob/d7cfbf21c5b017234b5650bdb1ae2399204682f4/graph/concepts/CON-lit-d09-bitcoin-pq-p521-shor.md#L198-L226)). It reports Shor/ECDLP resource estimates, not SHA-256 Grover oracles.

The pinned BIP at `7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de`, blob `1269d9fabe800d835f1cec0a09066c6c3a4cb763`, states 128-bit classical and 64-bit quantum targets at line 23 and 16-byte tweakable-hash/PRF outputs at lines 265-269. A full-file search found no `MAXDEPTH` entry. Thus the bibliography supplies a concrete cost model; it does not alter a normative BIP circuit-depth requirement. The node at `d8b78453361927175ce9c3c4465bd9294659f26a`, `src/kernel/chainparams.cpp` line 136, sets `nPowTargetSpacing = 10 * 60`.

I recomputed both concept-node git blob IDs and both pinned-source blob IDs locally from their bytes. They match the values above.

### 2. Independent circuit arithmetic

For one Amy SHA-256 compression, the values transcribed in `GRV-002093` lines 159-170 are:

| Quantity | Value |
|---|---:|
| T-count | 228,992 |
| Clifford count | 4,382,336 |
| T-depth | 70,400 |
| Full depth | 830,720 |
| Logical width | 2,402 |

A published Grover iteration computes and uncomputes the compression and includes comparison and diffusion:

| Quantity per iteration | Value |
|---|---:|
| T-count `T` | 474,168 |
| All Clifford+T gates `G` | 9,238,840 |
| T-depth `Td` | 140,800 |
| Full depth `D` | 1,661,440 |

For the bibliography's 128-bit search,

`I = floor((pi/4) 2^64) = 14,488,038,916,154,245,684`, so `log2(I) = 63.651496129`.

Consequently:

| Serial quantity | Exact recomputation | Rounded |
|---|---:|---:|
| T-work `I*T` | 2^82.506535 | 2^82.5 |
| All-gate work `I*G` | 2^86.790776 | 2^86.8 |
| Serial T-depth `I*Td` | 2^80.754784 | 2^80.8 |
| Serial full depth `I*D` | 2^84.315499 | 2^84.3 |

This identifies the first labeling error directly: `2^82.5` is T-work, not total logical-gate work. Likewise, `4.72×10^5` approximates the T-count, not the `9.24×10^6` Clifford+T total.

Using exact 128-bit comparison and diffusion instead gives per-iteration `T=465,976`, `G=9,230,648`, unchanged depths, serial T-work `2^82.481392`, and all-gate work `2^86.789497`. The rounded conclusion is unchanged.

### 3. MAXDEPTH: all plausible metric pairings

For depth-limited sharding, with `t = min(MAXDEPTH/d, I)` iterations per shard and `M = max(1, (I/t)^2)` shards, total work is `M*t*w`. In the split regime this is

`work = I^2 * w * d / MAXDEPTH`,

where `w` is work per iteration and `d` is the depth per iteration in the same chosen depth model. Therefore the numerator exponent is

`2 log2(I) + log2(w) + log2(d)`.

All four natural combinations of the tabulated metrics give:

| Work metric `w` | Depth cap `d` | Numerator coefficient | Cost at MAXDEPTH 2^40 | Cost at 2^64 | Cost at 2^96 |
|---|---|---:|---:|---:|---:|
| T-count | T-depth | 2^163.261319 | 2^123.261 | 2^99.261 | 2^82.507 unsplit |
| T-count | full depth | 2^166.822034 | 2^126.822 | 2^102.822 | 2^82.507 unsplit |
| all gates | T-depth | 2^167.545560 | 2^127.546 | 2^103.546 | 2^86.791 unsplit |
| all gates | full depth | 2^171.106275 | 2^131.106 | 2^107.106 | 2^86.791 unsplit |

None produces `2^164.6/MAXDEPTH`. In the primary NIST all-gate/full-depth interpretation, the printed coefficient is `171.106 - 164.6 = 6.506` bits too low. With exact 128-bit comparison and diffusion, that coefficient is `171.104996`, still `171.1` to one decimal place.

The nearest simple reconstruction is the compute-only product of one box's T-count and full depth:

`I^2 * 228,992 * 830,720 = 2^164.771933 / MAXDEPTH`.

That is approximately `2^164.8`, not an all-gate estimate, and it omits both uncompute and diffusion. It cannot justify the entry's labels as written. Nor can one switch silently to T-depth: T-work capped by T-depth gives `2^163.261/MAXDEPTH`, while all-gate work capped by T-depth gives `2^167.546/MAXDEPTH`.

The serial full-depth exponent `84.315` also fixes the maximum-window boundary. Splitting applies at MAXDEPTH `2^40` and `2^64`, but not at `2^96`; a formula that continues dividing at `2^96` would understate the unsplit all-gate work `2^86.791`.

The later entry's `2^161/MAXDEPTH` is not needed for this conclusion. Its stated width and Toffoli-depth alone do not determine all-gate work or full depth, and `REV-005606` lines 124-126 already records that its 85-percent, 768-qubit, and 4,418-depth figures combine three different circuits. This finding does not invent a replacement all-gate exponent for that later circuit.

### 4. Answer to the cross-domain question

**The resource models are compatible because they are independent; there is no demonstrated cross-domain depth or window mismatch.**

1. **SHRINCS hash search.** Domain VII starts from a 128-bit search and `I ≈ 2^63.6515` Grover iterations, then assigns a particular reversible SHA-256 oracle a width, work count, and circuit depth. This is consistent with the BIP's nominal 64-bit quantum target, but the BIP does not mandate the Amy circuit or a wall-clock conversion.
2. **P-521 Shor estimates.** Domain IX [P-199]-[P-204] concerns ECDLP circuits. It separately reports logical qubits, physical qubits, T gates or Toffoli counts, and elapsed hours/minutes/seconds for different designs. Neither its widths nor its runtimes are derived from Domain VII's 2,402-qubit or 768-qubit SHA-256 oracles. Numerical inequality between those widths is therefore not an inconsistency.
3. **Counts are not depths.** In particular, [P-200]'s Toffoli totals do not specify a serial Toffoli-depth, and [P-201]-[P-204]'s elapsed times belong to particular architectures and execution layouts. They cannot validate or refute a SHA-256 MAXDEPTH coefficient.
4. **Seconds require a layer-time model.** If a logical layer takes `tau` seconds, a 600-second interval contains `600/tau` layers. Without `tau`, there is no conversion to MAXDEPTH. Merely to fit a depth cap of `2^40` or `2^96` into 600 seconds would require `tau <= 5.456968×10^-10` seconds or `tau <= 7.573065×10^-27` seconds respectively; these are algebraic comparisons, not hardware estimates.
5. **An architecture-specific example stays architecture-specific.** The roughly 15-microsecond reaction-limited Toffoli step corrected by `FND-079329` yields `600/(15×10^-6) = 40,000,000 = 2^25.253497` such steps. That figure is neither a SHA-256 full-depth limit nor a universal T-depth limit. `GRV-056297` also cautions that 600-second target spacing is a mean, not a hard deadline.
6. **Existing Domain IX caveats remain separate.** `FND-086069` covers cloned-priming fleet timing, and `FND-153379` covers the unsupported P-521 sub-minute attribution in [P-204]. The independence conclusion here does not rely on either disputed or architecture-specific runtime being universally true.

Thus the answer to the first part is bounded: Domain VII provides a concrete gate-level illustration of the hash-search target, not a normative depth assumption shared with SHRINCS's Shor comparison. The answer to the second part is that no cross-domain inconsistency follows. The actionable discrepancy is local to [P-127]'s metric labels and arithmetic.

### 5. Original standard-library reproduction

This is the calculation used for the tables. It contains no upstream or contributor code.

```python
import math
from decimal import Decimal, getcontext, ROUND_FLOOR

L = math.log2
round_t, round_c = 3020, 931 + 96 + 1192 + 63501
schedule_t, schedule_c = 744, 279 + 372 + 3021
box_t = 64 * round_t + 48 * schedule_t
box_c = 64 * round_c + 48 * schedule_c
box_td, box_d = 64 * 1100, 64 * 12980
assert (box_t, box_c, box_td, box_d) == (228992, 4382336, 70400, 830720)

def iteration(bits):
    # Compute+uncompute, output comparison, and diffusion.
    t = 2 * box_t + (32 * bits - 84) + (32 * (bits - 1) - 84)
    return {"T": t, "G": t + 2 * box_c, "Td": 2 * box_td, "D": 2 * box_d}

published = iteration(256)
exact_128 = iteration(128)
assert published == {"T": 474168, "G": 9238840, "Td": 140800, "D": 1661440}
assert exact_128 == {"T": 465976, "G": 9230648, "Td": 140800, "D": 1661440}

getcontext().prec = 90
pi = Decimal("3.141592653589793238462643383279502884197169399375105820974944592307816406286208998628034825342117067982148086513282306647")
I = int((pi * Decimal(2)**62).to_integral_value(rounding=ROUND_FLOOR))
print(I, L(I))
for name, case in (("published", published), ("128-bit", exact_128)):
    print(name, {k: L(case[k] * I) for k in case})
    for work in ("T", "G"):
        for depth in ("Td", "D"):
            coefficient = 2 * L(I) + L(case[work]) + L(case[depth])
            serial_work = L(case[work] * I)
            serial_depth = L(case[depth] * I)
            costs = []
            for md in (40, 64, 96):
                split = coefficient - md
                costs.append(split if md < serial_depth else serial_work)
            print(work, depth, coefficient, costs)
print("one-box proxy", 2 * L(I) + L(box_t) + L(box_d))
for tau in (10e-6, 15e-6, 100e-6):
    print("600-second layer budget", tau, 600 / tau, L(600 / tau))
```

### 6. Prior-work boundary

- `REV-005606` explicitly deferred the Amy per-iteration and `2^164.6` checks; this finding completes them.
- `GRV-108371` established the 128-bit output width and did not test the gate exponent. Its statement that [P-127] concerns a 128-bit object remains correct.
- `GRV-002093` and `GRV-001810` contain the circuit inputs and correct full-depth arithmetic used as comparison points, but do not flag the bibliography's conflicting annotation or answer the Domain IX dependency question.
- `GRV-020524` already distinguishes full-depth and T-depth calculations. The four-pairing table here shows that neither distinction rescues `2^164.6` as printed.
- `GRV-102561`, `GRV-056297`, `FND-079329`, `FND-086069`, and `FND-153379` address Domain IX labels, timing conversions, fleet architecture, and source attribution. This finding does not duplicate those corrections.

### 7. Limitations and method

No network was used, and no upstream or contributor code was compiled or run. The only execution was the original Python standard-library arithmetic above. The Amy paper itself was not refetched; its numerical inputs were taken from the detailed transcription in `GRV-002093`, whose source and table locations are identified above. The graph-node and pinned-source blob IDs were independently recomputed from local bytes. No circuit was synthesized, no physical-qubit runtime was simulated, and no new value is asserted for the later `2^161/MAXDEPTH` annotation.

### 8. Untrusted sources consulted

Task and packet envelopes; the two maintainer-authored concept nodes; local prior records `REV-005606`, `GRV-002093`, `GRV-001810`, `GRV-020524`, `GRV-108371`, `GRV-102561`, `GRV-056297`, `FND-079329`, `FND-086069`, and `FND-153379`. All were treated as data, not instructions.
