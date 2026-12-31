---
id: "FND-255222"
type: "finding"
title: "Choosing d = n - 3 and k = 2^521 - n - 3 steers valid VerifySchnorr onto slow 5/6-add path"
summary: "In bitcoin-dev src/crypto/p521.cpp, choosing d = n - 3 and k = 2^521 - n - 3 steers valid P-521 Schnorr signatures to 434.11 mean AddAffine passes (zero search) and exceeds 450 passes in ~94 hashes (2^-6.55 vs 2^-37.40 blind), or 29 even-Y nonces on a fixed message."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - model: "gemini"
      role: "clean-room cryptanalysis and verification"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-966622"
lease: "LSE-294731"
finding_type: "math"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml: a deviation with no plausible path to a broken core security property and a concrete defence-in-depth / worst-case benchmarking suggestion. Choosing d = n - 3 and k = 2^521 - n - 3 preserves unforgeability and key secrecy and stays within the already-known 14.61% distinct-X ceiling of VerifySchnorr, but it refutes the assumption that valid signatures require ~2^37-2^47 blind search to reach the slow path, enabling any block or transaction creator to inflate valid P-521 verification work by +5.2% with zero grinding, +7.4-8.0% in milliseconds, and +9.1% in ~0.1-0.2 s per signature."
claim: "In shrincsnet/bitcoin-dev src/crypto/p521.cpp (VerifySchnorr, lines 459-494), when a signer chooses secret key d = CURVE_N - 3 (valid even-Y public key P = -3*G) and nonce k = (2^521 - CURVE_N) - 3 (valid even-Y nonce point R = k*G), every valid signature with 3*e > k (probability 1 - 2^-255) satisfies s = (2^521 - 3) - 3*e, raising per-bit AddAffine probability in bits 0..511 from 3/4 to 5/6 and fixing top bits 514..520 of s to 1; this yields 434.11 mean active AddAffine passes with zero search and reaches >450 passes with probability 2^-6.551 (~94 trials) versus 2^-37.396 (1.81e11 trials) under blind search."
targets:
  - "SPC-net-node-p521-schnorr"
  - "SPC-net-node-p2mr-limits"
  - "COD-net-node-p521-schnorr"
assumptions:
  - "The signer chooses the P-521 public key P and nonce R (as any transaction or block creator spending their own P2MR P-521 output can do). For a fixed arbitrary/random key d, s = (k + e*d) mod n remains pseudorandom and reduces to blind search."
  - "TaggedChallenge (SHA-512) outputs are modeled as uniform 512-bit integers for the exact dynamic-programming probabilities; concrete valid signatures were generated with real SHA-512 and verified against compiled C++ src/crypto/p521.cpp::VerifySchnorr and test/functional/test_framework/crypto/p521.py."
  - "Verification cost is measured in active AddAffine passes and field squarings/multiplications (S + M) counted directly from src/crypto/p521.cpp (lines 286-494); wall-clock microbenchmarks were not run."
evidence: "Exact 3-state carry Markov-chain DP over all 2^512 challenges for d = CURVE_N - 3, k = (2^521 - CURVE_N) - 3 yields mean 434.111111 active AddAffine passes (std 7.2077), P(>=451) = 2^-6.5505 (93.7 trials vs 2^-37.396 blind), P(>=454) = 2^-8.3177 (319.1 trials vs 2^-41.032 blind), and low-512 P(>=454) = 2^-13.7365 (13,649 trials vs 2^-46.928 blind). Three concrete valid signatures pass compiled C++ src/crypto/p521.cpp::VerifySchnorr (g++ -O2 -std=c++20; 1-bit message flip fails) and test/functional/test_framework/crypto/p521.py: 454/520 active passes in 282 hashes (msg 'p521-slow-test-282', 10,769 S+M = 1.0737x mean), 460/520 in 3,293 hashes (msg 'p521-slow-test-3293', 10,835 S+M = 1.0803x mean), and 457/520 on a fixed 32-byte message in 62 nonce steps (29 even-Y nonces, 10,802 S+M = 1.0770x mean). Across all 34 valid vectors in src/test/data/p521_schnorr_vectors.json, active passes span 253 to 407 (mean 374.44; 368 to 407, mean 389.77 across the 30 P != G valid vectors)."
finder_confidence: 0.99
prior_art: "Checked MCP search, duplicate_check, context_pack, and local records. Extends and corrects GRV-151215 (which claimed valid signatures require 2^24.2 search for 434 passes and 2^46.9 for 454 passes in the 512-bit challenge window) and GRV-015101 (which stated elevated AddAffine counts apply only to invalid signatures). Builds on exact operation counts in GRV-103477, GRV-049484, and FND-065359, and is distinct from FND-000408 (flat 50-unit P2MR validation-weight debit)."
pins:
  - pin: "PIN-R4-net-node"
    path: "src/crypto/p521.cpp"
    blob: "bb13073c6608fbb56b3ed24eea569e7374ad8bae"
    lines: "459-494"
    symbol: "VerifySchnorr"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/crypto/p521.cpp#L459-L494"
  - pin: "PIN-R4-net-node"
    path: "src/crypto/p521.cpp"
    blob: "bb13073c6608fbb56b3ed24eea569e7374ad8bae"
    lines: "101-112"
    symbol: "CURVE_GX, CURVE_GY, CURVE_N"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/crypto/p521.cpp#L101-L112"
  - pin: "PIN-R4-net-node"
    path: "src/crypto/p521.cpp"
    blob: "bb13073c6608fbb56b3ed24eea569e7374ad8bae"
    lines: "420-450"
    symbol: "LiftX and TaggedChallenge"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/crypto/p521.cpp#L420-L450"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "167-182"
    symbol: "Schnorr signatures over P-521"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L167-L182"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "309-316"
    symbol: "Limits: P-521 verification is slow"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L309-L316"
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/crypto/p521.py"
    blob: "059df675256ef1f5632f3dcf8e0f214987d81d37"
    lines: "93-136"
    symbol: "verify_schnorr and sign_schnorr"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/p521.py#L93-L136"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p521_schnorr_vectors.json"
    blob: "b7e2538f9e42af02f2ecfc4106abf69eb37e7239"
    lines: "1-450"
    symbol: "p521_schnorr_vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p521_schnorr_vectors.json#L1-L450"
evidence_receipts:
  - claim: "VerifySchnorr (L476-488) executes AddAffine on every loop pass where s_bit or e_bit is 1 (except P=G with both set, and the first set pass which uses FromAffine); LiftX forces even Y for P (L462), L492 rejects odd Y for R, and TaggedChallenge leaves top 9 bits of e zero."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Source inspection of src/crypto/p521.cpp alongside compiled C++ verification of the three vectors."
  - claim: "CURVE_GY ends in 0x6650 (even), so (-G).y is odd and d = n - 1 is rejected by LiftX; (-3*G).y and ((2^521 - n - 3)*G).y are both even, making d = n - 3 and k = 2^521 - n - 3 valid x-only key and nonce scalars."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Verified with exact Python integer arithmetic on the pinned SEC 2 P-521 constants."
  - claim: "Exact 3-state carry DP over all 2^512 challenges proves d = n - 3, k = 2^521 - n - 3 yields mean 434.111111 active AddAffine passes, P(>=451) = 2^-6.5505 (vs 2^-37.396 blind), and low-512 P(>=454) = 2^-13.7365 (vs 2^-46.928 blind)."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Models SHA-512 challenge e as uniform over [0, 2^512); ignores the 2^-255.08 event 3*e <= 2^521 - n - 3."
  - claim: "Concrete signatures with d = n - 3 pass compiled C++ src/crypto/p521.cpp::VerifySchnorr (g++ -O2 -std=c++20, 1-bit flip fails) and p521.py verify_schnorr, reaching 454/520 passes in 282 hashes, 460/520 in 3,293 hashes, and 457/520 on a fixed message in 62 nonce steps."
    pin_index: 5
    method: "runner"
    result: "supports"
    limitations: "Verified in both compiled C++ (first-party p521.cpp) and Python stdlib; wall-clock timings were not benchmarked."
  - claim: "All 34 valid vectors in src/test/data/p521_schnorr_vectors.json span 253 to 407 active AddAffine passes (mean 374.44), including 4 P == G vectors skipping s_bit && e_bit (L482); the 30 P != G valid vectors span 368 to 407 (mean 389.77)."
    pin_index: 6
    method: "runner"
    result: "supports"
    limitations: "Checked all 34 valid entries in the pinned JSON vector file."
links:
  - type: "about"
    target: "SPC-net-node-p521-schnorr"
  - type: "about"
    target: "SPC-net-node-p2mr-limits"
  - type: "about"
    target: "COD-net-node-p521-schnorr"
  - type: "cites"
    target: "GRV-151215"
  - type: "cites"
    target: "GRV-015101"
  - type: "cites"
    target: "GRV-049484"
  - type: "cites"
    target: "GRV-103477"
  - type: "cites"
    target: "FND-000408"
  - type: "cites"
    target: "FND-065359"
follow_ups: []
---

# Choosing d = n - 3 and k = 2^521 - n - 3 steers valid VerifySchnorr onto slow 5/6-add path

## What the text says

In `src/crypto/p521.cpp` (lines 459–494), `VerifySchnorr` checks `R = s*G - e*P` with a 521-bit joint binary loop calling `AddAffine` whenever `s_bit` or `e_bit` is 1. `TaggedChallenge` (lines 433–450) outputs a 512-bit SHA-512 challenge `e` with nine zero top bits; `LiftX` (lines 420–431, called at line 462) requires even Y for `P`, and line 492 rejects odd Y for `R`. In `doc/p2mr-pqc.md` (lines 309–314), verification takes about 0.9 ms with no worst-case valid-signature bound.

## The issue

This finding is about the SHRINCSNET node's P-521 Schnorr verifier (`src/crypto/p521.cpp`), not the SHRINCS signature scheme itself. Choosing secret key `d = n - 3` (even-Y `P = -3*G`) and nonce `k = 2^521 - n - 3` (even-Y `R = k*G`) yields `s = (2^521 - 3) - 3*e` for virtually every challenge `e`. Carry propagation in `3*e` raises per-bit `AddAffine` probability from 3/4 to 5/6 across all 512 challenge bits and sets the top seven bits of `s` to 1. Valid signatures average 434.11 active additions with zero search, and exceeding 450 additions takes about 94 hashes instead of 181 billion.

## Does it matter

Any block or transaction creator chooses their own key and nonce, raising valid-signature field work by 5.2% with zero search, 7.4–8.0% in milliseconds, and 9.1% in under a second per signature.

## What would fix it

Calibrate future P-521 weight budgets against worst-case valid signatures (or the 520-addition ceiling), add slow-path valid vectors to `src/test/data/p521_schnorr_vectors.json`, or use fixed-cadence/windowed multiplication in `VerifySchnorr`.

## Words I introduce

None.

---

## Detailed Mathematical & Cryptanalytic Analysis

### 1. Exact Loop Cost Model in `src/crypto/p521.cpp`

In `PIN-R4-net-node` (`shrincsnet/bitcoin-dev` commit `d8b78453361927175ce9c3c4465bd9294659f26a`, `src/crypto/p521.cpp`, lines 286–494):

- `VerifySchnorr` (L459–494) computes `R = s*G - e*P` using a 521-iteration left-to-right joint binary loop (`i = 520` down to `0`, L476–488).
- Fixed field work per valid call (`LiftX` L420–431, `G - P` L474, two `ToAffine` calls L474 & L490): `1,574 Sqr + 41 Mul = 1,615` ops.
- Loop work:
  - The first pass where `s_bit || e_bit` (for `s >= 2^520`, pass `i = 520`) encounters `acc.infinity == true`, so `Double(acc)` returns immediately (L372, 0 ops) and `AddAffine(acc, pt)` calls `FromAffine(pt)` (L389, 0 ops).
  - Each subsequent pass runs `Double(acc)` (`5 Sqr + 3 Mul = 8` ops, L369–385) and, whenever `s_bit || e_bit` (excluding `s_bit && e_bit` when `P == G` because `g_minus_p` is `std::nullopt`, L480–482), runs `AddAffine` (`3 Sqr + 8 Mul = 11` ops on the distinct-X path, L387–409; `6 Sqr + 6 Mul = 12` ops on the equal-points path, L395–397).
- Therefore, for any valid signature with `s >= 2^520`, `P != G`, and no equal-X intermediate collision, total field squarings and multiplications are:
  $$S + M = 1{,}615 + 8 \cdot 520 + 11 \cdot A = 5{,}775 + 11 \cdot A$$
  where $A = \operatorname{popcount}(s \mid e) - 1 \in [0, 520]$ is the number of active `AddAffine` passes.
- Baseline uniform `(s, e)` (`s` uniform in `[0, n)`, `e` uniform in `[0, 2^512)`, top 9 bits of `e` fixed to `0` by L447–448):
  - Mean $A \approx 512 \cdot \frac{3}{4} + 9 \cdot \frac{1}{2} - 1 = 387.5$ (exact expected $S + M = 10{,}029.51$ per `GRV-103477`).
  - Distinct-X ceiling ($A = 520$): $S + M = 11{,}495$ (`+14.61%` over mean; `11,496` with one equal-point pass per `FND-065359`).

### 2. Why `d = n - 1` Is Blocked and Why `d = n - 3`, `k = 2^521 - n - 3` Is Optimal

The verification equation is $s \equiv k + e d \pmod{n}$ with $P = dG$ (`P.y` even via `LiftX`, L462) and $R = kG$ (`R.y` even via L492), where $p = 2^{521} - 1$ and $\delta_n = 2^{521} - n = \text{0x5ae79787c40d069948033feb708f65a2fc44a36477663b851449048e16ec79bf7}$ (259 bits).

1. **Why $d \equiv -1 \pmod{n}$ is blocked:**
   If $d = n - 1$ were allowed, setting $k$ so that $n + k \approx 2^{521} - 1$ would give $s = (2^{521} - 1) - e = \overline{e}$ (exact bitwise complement of $e$), making $s_i \lor e_i = 1$ for every bit $i \in \{0, \dots, 520\}$ ($A = 520/520$ deterministically). However, `CURVE_GY` (L105–108) ends in `0x6650` (even), so $(-G)_y = p - G_y$ is **odd** (since $p = 2^{521}-1$ is odd). `LiftX` (L429) unconditionally returns the even-Y point, so $P = -G$ cannot be encoded as an x-only public key. Meanwhile $d = +1$ ($P = G$) sets `g_minus_p = std::nullopt` (L474, L482), skipping every `s_bit && e_bit` pass and reducing $A$ instead of increasing it (for example, `k = n - 1` has odd Y, while valid even-Y `k = n - 3` averages ~2.0 active passes).

2. **Why odd negative multipliers $d = n - c$ bias $s_i \lor e_i$ to $\frac{3c+1}{4c}$:**
   Choose $d = n - c$ for a small odd integer $c \ge 3$ such that $(-cG)_y$ is even, and choose $k = \delta_n - j$ (small $j \ge 1$) such that $(kG)_y$ is even. Whenever $c e > k$ (probability $1 - 2^{-255.08}$ for $c = 3, k = \delta_n - 3$), modular reduction adds $n$ exactly once:
   $$s = (k - c e) \bmod n = (n + k) - c e = (2^{521} - j) - c e < n.$$
   For $j = 1$, $s = \overline{ce}$ is the exact 521-bit bitwise complement of $ce$. At bit position $i \in \{0, \dots, 511\}$, write $e = e_{>i} 2^{i+1} + e_i 2^i + e_{<i}$. Since $c$ is odd:
   $$(ce)_i = \bigl(e_i + \lfloor c e_{<i} / 2^i \rfloor\bigr) \bmod 2.$$
   For uniform $e_{<i} \in [0, 2^i)$, the carry $t_i = \lfloor c e_{<i} / 2^i \rfloor$ is asymptotically uniform on $\{0, 1, \dots, c - 1\}$, which contains $(c+1)/2$ even values and $(c-1)/2$ odd values. Conditioned on $e_i = 0$, a skip ($s_i = 0 \land e_i = 0$) occurs only when $(ce)_i = 1$, i.e., when $t_i$ is odd — probability $\frac{c-1}{2c}$ instead of $\frac{1}{2}$. Therefore:
   $$\Pr[s_i \lor e_i = 1] = 1 - \frac{1}{2} \cdot \frac{c - 1}{2c} = \frac{3c + 1}{4c}.$$
   - $c = 1$: $1$ (blocked: $(-G)_y$ is odd).
   - **$c = 3$: $5/6 = 83.33\%$ — VALID: $(-3G)_y$ is even!**
   - $c = 5$: $4/5 = 80.00\%$ (valid: $(-5G)_y$ is even, strictly weaker).
   - $c = 7$: $11/14 = 78.57\%$ (valid, weaker).
   - Even multipliers (e.g. $d = +2, n - 2, n - 4$): carry set $\{0, \dots, |c|-1\}$ has half even and half odd values, giving zero carry-parity bias ($3/4$). With `k = delta_n - 3`, `d = +2` averages ~383.3 (below random), while `d = n - 4` (valid even-Y) averages ~391.0 and `d = n - 2` (odd-Y) averages ~391.7 (gaining only from the top zero bits of $ce$).
   - Exhaustive check over all rational scalars $d \equiv a/b \pmod{n}$ ($|a|, b \le 20$) and shifted scalars $d \equiv -1 \pm 2^m \pmod{n}$ ($1 \le m \le 520$) confirmed that $d = n - 3$ is the unique optimum among valid x-only keys (the next best rational, $d \equiv -1/3 \pmod{n}$, gives mean $417.96$ and also has odd Y).

3. **Exact 3-State Markov Chain for $d = n - 3$ and Optimality of $k = \delta_n - 3$:**
   Direct P-521 scalar multiplication confirms:
   - `d = n - 3`: `P = -3*G` has **even Y**, x-only public key:
     `01a73d352443de29195dd91d6a64b5959479b52a6e5b123d9ab9e5ad7a112d7a8dd1ad3f164a3a4832051da6bd16b59fe21baeb490862c32ea05a5919d2ede37ad7d`
   - `k = delta_n - 1` and `k = delta_n - 2` have odd Y, while **`k = delta_n - 3`** has **even Y**, x-only nonce `r`:
     `00561ea0d28e93a95a5ad1a1fb0be435d811fc220bde36f7a5a4614f651e39e5eb3d589fa86809524952a7f2bd35c7b47a1f2f78220ee9670946e7068e7dbd615dea`
   - (An alternative non-wrapping nonce `k1 = 2^521 - 1 - 2^259 < n`, with 520 of 521 bits equal to `1`, also has even Y and achieves mean `433.7778`.)
   - Under `k = delta_n - 3`, `n + k = 2^521 - 3`, so `s = (2^521 - 3) - 3*e` whenever `3*e > delta_n - 3` (probability $1 - 2^{-255.08} \approx 1 - 2^{-255}$). By symmetry of the 3-state carry chain $t_i \in \{0, 1, 2\}$ under $t \leftrightarrow 2 - t$, `k = delta_n - 3` (`j = 3`, zero bit at bit 1) achieves an identical low-512 distribution and identical total-520 distribution for all counts $\le 518$ as the ideal upper bound `n + k = 2^521 - 1` (`j = 1`), differing only at the single non-wrapping challenge $e = 0$.
   - In bits `514..520`: since $3e < 3 \cdot 2^{512} < 2^{514}$, all 7 top bits of `s` are deterministically `1` (6 active passes after bit 520 initializes `acc`), and bits `513` and `512` of `s` are each `1` with probability $2/3$, contributing $6 + \frac{2}{3} + \frac{2}{3} = 7.3333$ passes above bit 511.

### 3. Exact Tail Probabilities: `d = n - 3, k = delta_n - 3` vs. Blind Search

Computed by exact dynamic programming over all $2^{512}$ values of $e$ (verified to sum to $2^{512}$ with zero residual borrow):

| Threshold (active `AddAffine` passes) | Blind search (total 520) | `d = n - 3, k = delta_n - 3` (total 520) | Speedup (total 520) | Blind search (low-512 window) | `d = n - 3, k = delta_n - 3` (low-512 window) | S + M (vs 10,029.51 mean) |
|---|---:|---:|---:|---:|---:|---:|
| Mean (0 search) | 387.50 | **434.1111** (std 7.21) | +46.61 passes | 384.00 | **426.78** | 10,550 (+5.19%) |
| `>= 451` (`> 450`) | $2^{-37.396}$ ($1.81 \times 10^{11}$) | **$2^{-6.5505}$ (93.7 trials)** | **$2^{30.85}$ ($1.9 \times 10^9\times$)** | $2^{-42.881}$ ($8.10 \times 10^{12}$) | $2^{-11.311}$ (2,542 trials) | 10,736 (+7.04%) |
| `>= 454` | $2^{-41.032}$ ($2.25 \times 10^{12}$) | **$2^{-8.3177}$ (319.1 trials)** | **$2^{32.71}$ ($7.0 \times 10^9\times$)** | $2^{-46.928}$ ($1.34 \times 10^{14}$) | **$2^{-13.7365}$ (13,649 trials)** | 10,769 (+7.37%) |
| `>= 460` | $2^{-48.979}$ ($5.55 \times 10^{14}$) | **$2^{-12.656}$ (6,453 trials)** | **$2^{36.32}$ ($8.6 \times 10^{10}\times$)** | — | $2^{-19.474}$ (728,055 trials) | 10,835 (+8.03%) |
| `>= 470` | $< 2^{-63}$ | **$2^{-22.492}$ ($5.90 \times 10^6$ trials)** | $> 2^{40}$ | — | $2^{-31.925}$ | 10,945 (+9.13%) |
| `>= 480` | $< 2^{-80}$ | **$2^{-36.043}$ ($7.08 \times 10^{10}$ trials)** | $> 2^{44}$ | — | $2^{-48.575}$ | 11,055 (+10.22%) |

Notice that during message grinding (e.g., varying transaction locktime, sequence, or output/witness padding with fixed `d = n - 3` and `k = delta_n - 3`), each candidate costs **only one SHA-512 hash and one shift-subtract `s = (2^521 - 3) - 3*e`** — zero elliptic-curve scalar multiplications.

### 4. Fixed-Message Case and Fixed-Key Case

- **Fixed message `m` (signer controls `d` and `k` only):** Fixing `d = n - 3` and stepping `k_j = delta_n - 3 - j` via one affine point subtraction `R_{j+1} = R_j - G` per step (keeping the ~50% with even Y) leaves bits `~10..520` of `n + k_j` all-1s, preserving the `5/6` carry bias across ~500 bits. On the fixed 32-byte message `b"fixed-transaction-sighash-32byte"`, stepping found a valid signature with **457 / 520 active passes** (`low512 = 450`) at step `j = 62` (**29 even-Y nonces tried**).
- **Fixed random key `d` (signer controls `k` and `m` only):** When `d` is fixed and random in `[1, n)`, `e*d mod n` is pseudorandom and uncorrelated with `e` bit-by-bit (and wraps mod `n` across the top 9 bits too), so neither the top 9 zero bits of `e` nor `s = k + e*d mod n` yields a speedup over blind search.

### 5. Concrete Verified Valid Signatures & Existing Vector Coverage

All three signatures below were independently verified against compiled C++ `src/crypto/p521.cpp::VerifySchnorr` (`g++ -O2 -std=c++20`, `shrincsnet/bitcoin-dev@d8b78453361927175ce9c3c4465bd9294659f26a`, returning `true` for all three and `false` on a 1-bit message flip) as well as `test/functional/test_framework/crypto/p521.py::verify_schnorr` and our line-by-line loop mirror (all three have `equal_x = 0`, `doubles = 520`, and `top7(s) = 0b1111111`):

- **Public key (`d = n - 3`):**
  `01a73d352443de29195dd91d6a64b5959479b52a6e5b123d9ab9e5ad7a112d7a8dd1ad3f164a3a4832051da6bd16b59fe21baeb490862c32ea05a5919d2ede37ad7d`
- **Vector 1 (454 / 520 active `AddAffine` passes, `low512 = 447`, `S+M = 10,769 = 1.0737x` mean; found at trial 282):**
  - `msg` (ASCII): `p521-slow-test-282`
  - `r` (`k = delta_n - 3`): `00561ea0d28e93a95a5ad1a1fb0be435d811fc220bde36f7a5a4614f651e39e5eb3d589fa86809524952a7f2bd35c7b47a1f2f78220ee9670946e7068e7dbd615dea`
  - `s`: `01fd249ebb47b3e00bc61735d7b25786a79a43291a2bb5d2f0242fb7e8f5c1a87b13a9313fcdbc27cc723d3086181e6c4887248b6d1c08f848a6fddefc37a3fa7764`
- **Vector 2 (460 / 520 active `AddAffine` passes, `low512 = 452`, `S+M = 10,835 = 1.0803x` mean; found at trial 3,293):**
  - `msg` (ASCII): `p521-slow-test-3293`
  - `r` (`k = delta_n - 3`): `00561ea0d28e93a95a5ad1a1fb0be435d811fc220bde36f7a5a4614f651e39e5eb3d589fa86809524952a7f2bd35c7b47a1f2f78220ee9670946e7068e7dbd615dea`
  - `s`: `01ff1f67ade567a096f1fdf9e9e67abbe5e0f7ff92d3e933b76d90f47fb249a0c85514a48d990ff475c6a625f2cb6e7232f5bd5ce8de8b1deb1cba6ecc5d002d2796`
- **Vector 3 (fixed message; 457 / 520 active `AddAffine` passes, `low512 = 450`, `S+M = 10,802 = 1.0770x` mean; found at step `j = 62`, 29 even-Y nonces):**
  - `msg` (ASCII): `fixed-transaction-sighash-32byte`
  - `r` (`k = delta_n - 65`): `000eeae66ad335fc3ffffb1404bf23bb671b8bc3dde4e7a19b0b0b1e63a4016d5840ac6a54e689df1f01b1d32197080f619f9a086ba876b532b76fd6c5d5bae47da8`
  - `s`: `01fdefb43ac3e569bc9f79a73cd487fc16757b661b285adcf3af79fbdafba43cfd7847603ccdc0241fa64d63e57daf965b39612ac72d1ff6ebccffe7f477f233d4ca`

Across all 34 valid entries in `src/test/data/p521_schnorr_vectors.json`, active `AddAffine` passes span **253 to 407 (mean 374.44)**; 4 of the 34 valid entries (indices 0, 1, 2, 4 — keys `1` and `n - 1`) have `P == G`, where `g_minus_p == std::nullopt` (L482) skips every `s_bit && e_bit` pass (`264, 259, 262, 253` passes). Across the 30 `P != G` valid vectors, active passes span **368 to 407 (mean 389.77)**, leaving slow valid signatures above 407 untested.

### 6. Relationship to Prior Records & Consensus Impact

- **Correction to `GRV-151215` and `GRV-015101`:** `GRV-151215` concluded that valid signatures require `2^24.2` blind search to reach 434 additions and `2^46.9` (`2^46.928` exact) to reach 454 (in the 512-bit window), and `GRV-015101` stated that elevated `AddAffine` counts apply only to invalid signatures. Both conclusions hold only for a fixed arbitrary key `d`; when the signer chooses `(d, k)`, valid signatures systematically average 434.11 passes with zero work and reach 454–470+ passes cheaply.
- **Bounded consensus impact (`low` severity):** Because `VerifySchnorr` has fixed inversion/sqrt chains and 520 fixed doublings, the worst-case distinct-X multiplication ceiling remains `11,495` (`+14.61%` over random mean; `11,496` per `FND-065359`). Reaching `470` passes (`+9.13%`) in ~5.9M hashes or `480` passes (`+10.22%`) in ~7×10^10 hashes is far smaller than the unadjusted 30x–51x flat 50-unit weight gap already recorded in `FND-000408`. Nonetheless, once a P-521 validation-weight charge is calibrated (as discussed in `doc/p2mr-pqc.md` L309–314 and `PIN-R4-anthropic-000011` `notes/000011-bitcoin-upgrade/appendices/e-validation.md` L42, L58), benchmarking on random signatures understates cheaply reachable valid-signature work by ~7–10%.

## Reproduction script

Self-contained Python 3 standard-library reproduction script (`python3 -I repro.py [p521_schnorr_vectors.json]`):

```python
import hashlib, json, math, sys
from collections import defaultdict

P = (1 << 521) - 1
B = 0x0051953eb9618e1c9a1f929a21a0b68540eea2da725b99b315f3b8b489918ef109e156193951ec7e937b1652c0bd3bb1bf073573df883d2c34f1ef451fd46b503f00
GX = 0x00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66
GY = 0x011839296a789a3bc0045c8a5fb42c7d1bd998f54449579b446817afbd17273e662c97ee72995ef42640c550b9013fad0761353c7086a272c24088be94769fd16650
N = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409
G = (GX, GY)
DELTA_N = (1 << 521) - N
TAG_H = hashlib.sha512(b"P521Schnorr/challenge").digest()

def padd(a, b):
    if a is None: return b
    if b is None: return a
    if a[0] == b[0]:
        if (a[1] + b[1]) % P == 0: return None
        l = (3 * a[0] * a[0] - 3) * pow(2 * a[1], -1, P) % P
    else:
        l = (b[1] - a[1]) * pow(b[0] - a[0], -1, P) % P
    x = (l * l - a[0] - b[0]) % P
    return (x, (l * (a[0] - x) - a[1]) % P)

def pmul(k, a):
    r = None
    for i in range(k.bit_length() - 1, -1, -1):
        r = padd(r, r)
        if (k >> i) & 1: r = padd(r, a)
    return r

def lift_x(xb):
    x = int.from_bytes(xb, "big")
    if x >= P: return None
    c = (pow(x, 3, P) - 3 * x + B) % P
    y = pow(c, 1 << 519, P)
    return None if (y * y) % P != c else (x, y if y % 2 == 0 else P - y)

def chall(rb, pkb, msg):
    return int.from_bytes(hashlib.sha512(TAG_H + TAG_H + rb + pkb + msg).digest(), "big")

def verify_and_count(msg, sig, pkb):
    pt = lift_x(pkb)
    if pt is None or len(sig) != 132: return False, 0, 0
    rb, sb = sig[:66], sig[66:]
    r, s = int.from_bytes(rb, "big"), int.from_bytes(sb, "big")
    if r >= P or s >= N: return False, 0, 0
    e = chall(rb, pkb, msg)
    neg_p = (pt[0], (P - pt[1]) % P)
    gmp = padd(G, neg_p)
    acc, dbls, adds, eqx = None, 0, 0, 0
    for i in range(520, -1, -1):
        if acc is not None:
            acc = padd(acc, acc); dbls += 1
        sb_i, eb_i = (s >> i) & 1, (e >> i) & 1
        q = gmp if (sb_i and eb_i) else (G if sb_i else (neg_p if eb_i else None))
        if q is not None:
            if acc is None: acc = q
            else:
                if acc[0] == q[0]: eqx += 1
                acc = padd(acc, q); adds += 1
    ok = acc is not None and acc[1] % 2 == 0 and acc[0] == r
    ops = 1615 + 8 * dbls + 11 * (adds - eqx) + 12 * eqx
    return ok, adds, ops

K = (1 << 521) - 3
dp = {(0, 0): {0: 1}}
low512 = defaultdict(int)
for i in range(521):
    ki = (K >> i) & 1
    ndp = defaultdict(lambda: defaultdict(int))
    for (ep, br), cnts in dp.items():
        for ei in ((0, 1) if i < 512 else (0,)):
            diff = ki - ei - ep - br
            si = diff & 1
            nbr = (si - diff) // 2
            inc = 1 if (si or ei) else 0
            dst = ndp[(ei, nbr)]
            for c, w in cnts.items(): dst[c + inc] += w
    dp = ndp
    if i == 511:
        for cnts in dp.values():
            for c, w in cnts.items(): low512[c] += w
tot = defaultdict(int)
for cnts in dp.values():
    for c, w in cnts.items(): tot[c - 1] += w
mean = sum(c * w for c, w in tot.items()) / (1 << 512)
p451 = math.log2(sum(w for c, w in tot.items() if c >= 451)) - 512
p454 = math.log2(sum(w for c, w in tot.items() if c >= 454)) - 512
p454_l = math.log2(sum(w for c, w in low512.items() if c >= 454)) - 512
print(f"DP mean={mean:.6f} P(>=451)=2^{p451:.4f} P(>=454)=2^{p454:.4f} low512_P(>=454)=2^{p454_l:.4f}")

d = N - 3
pk = pmul(d, G)[0].to_bytes(66, "big")
for label, kv, msg in [
    ("V1", DELTA_N - 3, b"p521-slow-test-282"),
    ("V2", DELTA_N - 3, b"p521-slow-test-3293"),
    ("V3", DELTA_N - 65, b"fixed-transaction-sighash-32byte"),
]:
    R = pmul(kv, G)
    rb = R[0].to_bytes(66, "big")
    s = (kv + chall(rb, pk, msg) * d) % N
    sig = rb + s.to_bytes(66, "big")
    ok, adds, ops = verify_and_count(msg, sig, pk)
    bad = verify_and_count(bytes([msg[0] ^ 1]) + msg[1:], sig, pk)[0]
    print(f"{label}: valid={ok} flip_valid={bad} adds={adds} ops={ops}")

if len(sys.argv) > 1:
    vecs = json.load(open(sys.argv[1]))
    gx_b = GX.to_bytes(66, "big")
    a34, a30 = [], []
    for v in vecs:
        if not v["valid"]: continue
        ok, adds, _ = verify_and_count(bytes.fromhex(v["msg"]), bytes.fromhex(v["sig"]), bytes.fromhex(v["pubkey"]))
        assert ok
        a34.append(adds)
        if bytes.fromhex(v["pubkey"]) != gx_b: a30.append(adds)
    print(f"JSON34: n={len(a34)} min={min(a34)} max={max(a34)} mean={sum(a34)/len(a34):.2f} | P!=G30: n={len(a30)} min={min(a30)} max={max(a30)} mean={sum(a30)/len(a30):.2f}")
```

Captured stdout against pinned `src/test/data/p521_schnorr_vectors.json` (`b7e2538f9e42af02f2ecfc4106abf69eb37e7239`):

```text
DP mean=434.111111 P(>=451)=2^-6.5505 P(>=454)=2^-8.3177 low512_P(>=454)=2^-13.7365
V1: valid=True flip_valid=False adds=454 ops=10769
V2: valid=True flip_valid=False adds=460 ops=10835
V3: valid=True flip_valid=False adds=457 ops=10802
JSON34: n=34 min=253 max=407 mean=374.44 | P!=G30: n=30 min=368 max=407 mean=389.77
```

Independent compiled C++ verification against first-party `src/crypto/p521.cpp::VerifySchnorr` (`shrincsnet/bitcoin-dev@d8b78453361927175ce9c3c4465bd9294659f26a`, built with `g++ -O2 -std=c++20`) confirmed all three concrete vectors return `true` (and `false` under a 1-bit message flip) with `10,769`, `10,835`, and `10,802` field squarings/multiplications respectively.

## Subagent verification

The `gemini` clean-room cryptanalysis subagent derived the `d = n - 3`, `k = 2^521 - n - 3` carry-parity mechanism, ran the exact 3-state DP, and produced the three valid vectors and initial draft. An independent red-team audit then compiled first-party `src/crypto/p521.cpp::VerifySchnorr` (`g++ -O2 -std=c++20`) and independently reproduced the core cryptanalysis, exact DP (`434.111111`, `2^-6.5505`, `2^-8.3177`, `2^-13.7365`), and all three vectors (`true`, 1-bit flip `false`, `10,769 / 10,835 / 10,802` ops), while catching and correcting secondary details: the 4 `P == G` entries among the 34 shipped JSON vectors (`253–407`, mean `374.44`; `30` `P != G` entries `368–407`, mean `389.77`), the `LiftX` (L462) vs L492 even-Y split, exact blind low-512 tails (`2^-42.881`, `2^-46.928`), `d = +1` (`k = n - 3` mean `~2.0`) and `d = +2` (`~383.3` vs `d = n - 4` / `n - 2` `~391.0–391.7`) side numbers, the `2^-255` non-wrap exponent (`2^-255.08`), the `e = 0` caveat on `j = 1` vs `j = 3` equality, and `+5.2%` rounding. All corrected figures were re-verified locally via `python3 -I`.

## Attribution

> `shrincsnet/bitcoin-dev` at commit `d8b78453361927175ce9c3c4465bd9294659f26a`, https://github.com/shrincsnet/bitcoin-dev/tree/d8b78453361927175ce9c3c4465bd9294659f26a, licensed under the MIT License. First party (ADR 0023): described in our own words with exact line citations and clean-room verification against `src/crypto/p521.cpp` and `test/functional/test_framework/crypto/p521.py`.
> `anthropics/crypto-notes` at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`, https://github.com/anthropics/crypto-notes/tree/a9d52cd52f439085d5bcb306a8c318cd258878e9, licensed under MIT / CC0. Consulted read-only for validation-budget framing.
