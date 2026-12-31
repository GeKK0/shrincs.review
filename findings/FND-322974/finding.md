---
id: "FND-322974"
type: "finding"
title: "Appendix K omits QuickSilver constraint evaluation order, breaking interop on identical witness bytes"
summary: "Appendix K (k-naest.md:123) lists the NAEST variant's QuickSilver constraints without an evaluation order, while relations.h and voleith.h fold VOLE polynomials via order-sensitive Horner hashing into published a[1..6] and H2+3, causing conforming builds with identical witnesses to reject."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "independent source verification and reproduction"
      guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995451"
lease: "LSE-371066"
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/appendices/k-naest.md"
    blob: "332259f0b063f0c693ada5eacaa6a8ca6e6ff220"
    lines: "123"
    symbol: "variant constraints unordered set"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/k-naest.md#L123"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/relations.h"
    blob: "0d822a69e7c9020917d54cc9aea1d7c51fd8a6b2"
    lines: "56-62"
    symbol: "require_zero and raise_degree"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/relations.h#L56-L62"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/relations.h"
    blob: "0d822a69e7c9020917d54cc9aea1d7c51fd8a6b2"
    lines: "286-300"
    symbol: "check_variant"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/relations.h#L286-L300"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "293-303"
    symbol: "evaluate"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L293-L303"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "358-371"
    symbol: "Lagrange interpolation and H2+3 signing"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L358-L371"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/voleith.h"
    blob: "7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3"
    lines: "421-430"
    symbol: "recompute_challenge and verify"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/voleith.h#L421-L430"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/faest/primitives.h"
    blob: "5fb313f2e9142ff26a90a57210de43436227460f"
    lines: "19-36"
    symbol: "GF(2^128) field modulus"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/faest/primitives.h#L19-L36"
links:
  - type: "about"
    target: "SPC-anthropic-000011-faest-naest"
  - type: "about"
    target: "CON-anthropic-000011-bitcoin-upgrade"
  - type: "cites"
    target: "FND-234598"
  - type: "cites"
    target: "FND-203655"
  - type: "cites"
    target: "GRV-152971"
  - type: "cites"
    target: "GRV-157982"
  - type: "cites"
    target: "GRV-164982"
targets: ["SPC-anthropic-000011-faest-naest", "CON-anthropic-000011-bitcoin-upgrade"]
finding_type: "ambiguity"
claim: "In anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, notes/000011-bitcoin-upgrade/appendices/k-naest.md:123 specifies the NAEST variant's QuickSilver constraints as an unordered set without stating an evaluation order. In scripts/faest/relations.h:56-62, 286-300 and scripts/faest/voleith.h:17, 293-303, 358-371, 421-430, however, require_zero folds VOLE linear polynomials Q_i(delta) = V_i + w_i * delta via order-sensitive Horner accumulation into masked lower-degree polynomial coefficients a[1..6] published at sig + s->a_at and hashed into SHAKE128 H2+3. Because valid constraints vanish only at delta^7 while lower-degree VOLE MAC terms (delta^0..delta^6) remain non-zero, two Appendix K implementations sharing identical keys, messages, and witness byte layouts that reorder constraints—such as grouping relations.h:290's four bit-clearing constraints by key (k0, k1, J0, J1) instead of interleaving (k0, J0, k1, J1), or evaluating the two J calls before the k call after raise_degree—shift published a[1..6] and verifier-reconstructed a[0] (by Delta_a6 * delta^6 != 0 for the L290 swap across 400 variant-aes or 320 variant-em suffix constraints), causing H2+3 verification to reject deterministically. This directly refutes graveyard record GRV-152971, which erroneously assumed honest witnesses vanish under any constraint order."
claimed_severity: "medium"
severity_argument: "Matches policy/severity.yaml medium: 'a spec ambiguity or discrepancy that can plausibly make independent implementations disagree on validity'. Two independent Appendix K implementations that agree on identical keys, messages, and witness byte layouts still reject each other's honest signatures whenever they evaluate the unordered constraints of appendices/k-naest.md:123 in different orders. Directly parallels medium precedents on the exact same pin and spec node: FND-234598 and FND-203655."
assumptions:
  - "Two independent implementations are built from notes/000011-bitcoin-upgrade/appendices/k-naest.md and expected to interoperate on NAEST variant signatures (variant-aes or variant-em)."
  - "QuickSilver evaluation uses the pinned VOLE-in-the-Head protocol in scripts/faest/voleith.h where require_zero folds constraints into a Horner hash over VOLE MAC polynomials Q_i(delta) = V_i + w_i * delta and publishes masked lower-degree coefficients a[1..6] in the signature."
  - "SOUNDNESS.md:166 notes that interoperation is untested for NAEST; however, FND-234598 and FND-203655 were both held at medium under the same caveat, and no pinned prose warns that QuickSilver constraint order decides honest signature validity."
evidence: "Standalone Python 3 stdlib GF(2^128) verification script (evidence/repro.py) reproducing voleith.h Lagrange interpolation, Horner accumulation, VOLE masking, verifier a[0] reconstruction, and SHAKE128 H2+3 (domain 11) comparison on a clean control (same order -> verify=1) and three positive witnesses on identical valid witness bytes: swapped relations.h:290 bit-clearing constraints across 400 variant-aes and 320 variant-em suffix constraints (exact Delta_a6 * delta^6 mismatch -> verify=0) and post-raise J-calls-before-k-call block reordering (a_sign[0] != a_verif[0] -> verify=0)."
evidence_receipts:
  - claim: "In GF(2^128) mod x^128+x^7+x^2+x+1, swapping J[0].b[0] and k[0].b[1] at relations.h:290 shifts a[6] by (c0*r0^K*(r0^2+r0) + c1*r1^K*(r1^2+r1))*(V_J0+V_k1) and shifts verifier a[0] by Delta_a6 * delta^6 != 0 for K=400 (variant-aes) or K=320 (variant-em)."
    pin_index: 2
    method: "proof"
    result: "supports"
    limitations: "Algebraic identity over GF(2^128) derived directly from relations.h:56-62, 286-300 and voleith.h:293-303, 358-371, 421-430; vanishes only with negligible probability 2^-128."
  - claim: "Python GF(2^128) model of voleith.h Lagrange interpolation, Horner folding, VOLE masking, and SHAKE128 H2+3 (domain 11) confirms verify=1 control and verify=0 on L290 swap (400/320 suffix) and post-raise J/k block swap on identical valid witness bytes."
    pin_index: 4
    method: "derivation"
    result: "supports"
    evidence_path: "findings/FND-322974/evidence/repro.py"
    limitations: "Pure Python stdlib model of voleith.h/relations.h with synthetic valid degree-2/7 suffix polynomials; no pinned C code was compiled or executed."
  - claim: "appendices/k-naest.md:123 specifies the NAEST variant's QuickSilver constraints as an unordered set without an evaluation order, whereas relations.h:56-62, 286-300 and voleith.h:293-303, 358-371, 421-430 bind constraint order into published a[1..6] and H2+3."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Direct source comparison of pinned Appendix K prose against scripts/faest/{relations.h, voleith.h, primitives.h} at commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
finder_confidence: 0.96
prior_art: "Distinct from FND-234598 (medium; covers only the Appendix K variant's post-k witness tape byte order in run_variant/check_variant) and FND-203655 (medium; covers only the variant's relation-name bytes in the message digest). Directly refutes GRV-152971 (null-result), which erroneously claimed reordering constraints with fixed hidden-value consumption preserves honest signature acceptance because 'an honest witness makes every constraint zero'; in QuickSilver, honest constraints vanish only at delta^7 while lower-degree VOLE MAC terms remain non-zero and enter published a[1..6] and H2+3. Also distinct from GRV-157982 (checked only online Horner folding in require_zero for off-by-one constraint drops) and GRV-164982 (checked only the leading delta^7 soundness weight of the four mul(bit, delta) low-bit rows in check_variant, not lower-degree honest-signature interoperability under constraint reordering)."
---

## What the text says
In `anthropics/crypto-notes`, `notes/000011-bitcoin-upgrade/appendices/k-naest.md` (line 123) specifies the NAEST variant's QuickSilver proof constraints as an unordered set: bit constraints, four linear constraints lifted by 6 clearing the first two bits of `k` and `J`, key-schedule constraints, and three AES call constraints. It states no constraint evaluation order.

## The issue
This finding is about the NAEST variant in `notes/000011-bitcoin-upgrade`, not SHRINCS itself. In `scripts/faest/relations.h` (lines 56-62, 286-300) and `scripts/faest/voleith.h` (lines 293-303, 358-371, 421-430), `require_zero` folds VOLE-authenticated polynomials sequentially via order-sensitive Horner accumulation. On an honest witness, each constraint vanishes only at `delta^7`; its lower-degree VOLE MAC coefficients remain non-zero and enter the published signature polynomial `a[1..6]` and challenge hash. Two conforming builds with identical witness bytes that evaluate constraints in different orders disagree on `a[0]` and reject each other's signatures.

## Does it matter
Even after agreeing on keys, messages, and witness byte layout, independent Appendix K implementations silently reject valid signatures whenever they order constraints differently, breaking verifier interoperability.

## What would fix it
Specify the canonical QuickSilver constraint evaluation order in Appendix K for both AES and Even-Mansour variant forms and publish known-answer signature test vectors per form.

## Words I introduce
None.

## Detailed Analysis

### 1. Verified Pinned Artifacts (`PIN-R4-anthropic-000011`, commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`)

| File Path | Verified Blob SHA-1 | Relevant Lines | Role |
|---|---|---|---|
| `notes/000011-bitcoin-upgrade/appendices/k-naest.md` | `332259f0b063f0c693ada5eacaa6a8ca6e6ff220` | L123 | Describes the NAEST variant's QuickSilver constraints as an unordered set (up to 2,560 witness bits, 2,964 constraints) |
| `notes/000011-bitcoin-upgrade/scripts/faest/relations.h` | `0d822a69e7c9020917d54cc9aea1d7c51fd8a6b2` | L56-62 | Order-sensitive Horner accumulator `require_zero` and degree-5 lift `raise_degree` |
| `notes/000011-bitcoin-upgrade/scripts/faest/relations.h` | `0d822a69e7c9020917d54cc9aea1d7c51fd8a6b2` | L286-300 | `check_variant`: interleaved bit-clearing constraints (L290), schedules (L291-292), `raise_degree` + `finish_f` (L294), and two `J` calls (L295-299) |
| `notes/000011-bitcoin-upgrade/scripts/faest/voleith.h` | `7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3` | L17, L52-59, L293-303 | Hash domain `H2 = 8` (`H2 + 3 = 11`); Lagrange basis; `evaluate` folds VOLE polynomials `Q_i(delta) = rows[i] + w_i * delta` via `require_zero` |
| `notes/000011-bitcoin-upgrade/scripts/faest/voleith.h` | `7601d66d9428bf0a7c5dc2229914ef18ba1e5ba3` | L358-371, L421-430 | Signer interpolates degree-6 polynomial `a[0..6]`, masks and publishes `a[1..6]`, hashes `H2+3`; verifier reconstructs `a[0]` and checks `H2+3` |
| `notes/000011-bitcoin-upgrade/scripts/faest/primitives.h` | `5fb313f2e9142ff26a90a57210de43436227460f` | L19-36, L228-249 | Field $\mathrm{GF}(2)[x]/(x^{128} + x^7 + x^2 + x + 1)$ (`0x87`); `HASH` macro is SHAKE128 (`RATE = 168`) |
| `notes/000011-bitcoin-upgrade/SOUNDNESS.md` | `60871da30204dc67b833796c51d3edaa14077cb8` | L166 | Notes NAEST interoperation is untested |

### 2. Why QuickSilver Constraint Order Decides Honest Signature Validity (Refuting `GRV-152971`)

In `appendices/k-naest.md` L123, the variant's constraints are listed without any evaluation order: *"The bit constraints force a solution into bits, and four linear constraints, lifted by 6, clear the first two bits of $k$ and $J$. Lemma 5.4 applies to the key schedules of $k$ and, in the AES form, of $J$. Lemma 5.5 holds for any bit lists as input, output and round keys. We apply it under $k$ with input $\mathrm{salt}(X)$ and output $X$, and under $J$ with input $r_b$ and output $y_b + h_b \cdot X$."*

In `scripts/faest/relations.h` L56-62 and `scripts/faest/voleith.h` L293-303, however, constraints are **not** evaluated on bare witness bits $w_i \in \{0,1\}$. They are evaluated on the **VOLE linear polynomials** $Q_i(\Delta) = V_i + w_i \Delta$ (`s->q[i] = add(s->rows[i], when(bit(bits, i), delta))`) and folded sequentially via **order-sensitive Horner accumulation**:

```c
INLINE void require_zero(checker *c, block x) {
  c->h0 = add(scale(c->key, c->h0), x), c->h1 = add(scale(c->key + 1, c->h1), x), c->count++;
}
static void raise_degree(checker *c) {
  block d2 = mul(c->delta, c->delta), d5 = mul(mul(d2, d2), c->delta);
  c->h0 = mul(c->h0, d5), c->h1 = mul(c->h1, d5), c->delta6 = mul(d5, c->delta);
}
```

On an **honest** witness, a homogeneous degree-7 constraint vanishes only in its **leading** ($\Delta^7$) coefficient. Its **lower-degree coefficients ($\Delta^0 \dots \Delta^6$) depend on the random VOLE MACs $V_i$ and do NOT vanish**. Two concrete orderings illustrate this while keeping the **exact same witness byte layout** (`take_hidden` sequence unchanged):

1. **Reordering the four bit-clearing constraints at `relations.h:290`:**
   ```c
   FOR(i, 2) require_zero(c, mul(k[0].b[i], c->delta)), require_zero(c, mul(J[0].b[i], c->delta));
   ```
   For an honest witness ($k_0 = k_1 = J_0 = J_1 = 0$), each term is $(V_i + 0\cdot \Delta)\cdot \Delta = V_i \Delta$, which `raise_degree` (`relations.h:294`) lifts by $\Delta^5$ to $V_i \Delta^6 \neq 0$. If a second conforming implementation groups the four bit-clearing constraints by key (`k0, k1, J0, J1`) instead of interleaving them (`k0, J0, k1, J1`):
   - Immediately after L290, swapping $J_0$ and $k_1$ shifts $h_0$ by $(r_0^2 + r_0)(V_{J_0} + V_{k_1})\Delta$ and $h_1$ by $(r_1^2 + r_1)(V_{J_0} + V_{k_1})\Delta$.
   - Subsequent calls to `require_zero` (`80 + 80 = 160` before `raise_degree` + `80 + 160 = 240` after `raise_degree` = `400` in `variant-aes`; `80 + 240 = 320` in `variant-em`) merely scale the discrepancy by $r_0^K$ and $r_1^K$ without cancelling it, while `raise_degree` multiplies by $\Delta^5$.
   - Thus the raw degree-6 polynomial coefficient $P_{\text{raw}}[6]$ (and hence published `a[6]` at `sig + s->a_at`, `voleith.h:364`) changes by:
     $$\Delta a[6] = \Big(c_0 \, r_0^K (r_0^2 + r_0) + c_1 \, r_1^K (r_1^2 + r_1)\Big)\cdot(V_{J_0} + V_{k_1}) \neq 0 \quad (\text{w.p. } 1 - 2^{-128}).$$
   - During verification (`voleith.h:421-430`), the verifier copies the signer's published `a[1..6]` from `sig + s->a_at`, computes `rest` using the VOLE mask shares $Q_{\text{mask}}[j] = V_{\text{mask}}[j] + \text{mask}[j]\cdot\Delta$, and reconstructs `a_verif[0] = evaluate_verif(delta) ^ rest`. When signer and verifier use the same constraint order, all $\Delta^1 \dots \Delta^6$ terms cancel in characteristic 2 and `a_verif[0] == a_sign[0]`. When the verifier uses the reordered L290 sequence, the uncancelled difference is:
     $$a_{\text{verif}}[0] \oplus a_{\text{sign}}[0] = \Delta a[6] \cdot \Delta^6 \neq 0.$$
     Therefore the `H2+3` SHAKE128 challenge (`voleith.h:17, 424`; `primitives.h:228-249`, domain `8 + 3 = 11`) mismatches `sig + s->chall_at`, and `verify()` deterministically returns `0`.

2. **Reordering post-`raise_degree` AES call blocks (`relations.h:294-299`):**
   Even if a verifier preserves L290 and reads the exact same witness tape offsets (keeping `f.states` fixed), evaluating the two `J` AES calls (160 degree-7 constraints) before `finish_f` under `k` (80 degree-7 constraints) permutes non-zero lower-degree VOLE MAC polynomials inside Horner accumulation, shifting `a_verif[0]` away from `a_sign[0]` and again forcing `verify() == 0`.

This directly refutes `GRV-152971`, whose central premise (*"an honest witness makes every constraint zero, so any weighted aggregation of them is zero whatever order the coefficients are assigned in"*) conflated bare witness satisfaction with VOLE-authenticated QuickSilver polynomials whose non-zero lower-degree MAC coefficients are published in `a[1..6]` and committed in `H2+3`.

### 3. Deterministic Reproduction (`evidence/repro.py`)

Running `python3 -I evidence/repro.py` (pure Python 3 stdlib, exit 0) produces:

```text
=== Appendix K QuickSilver Constraint-Order Verification (Identical Valid Witness Bytes) ===
  Isolated 4-constraint a_pinned[6]  = 4f4853dd23bfb34b82c231d5b26f23c0
  Isolated 4-constraint a_grouped[6] = 1caef40c0d1eaec8762b4fcc8503a796
  Difference (matches closed form)   = 53e6a7d12ea11d83f4e97e19376c8456
  [CONTROL] variant-aes same order (A vs A): a_sign[0] == a_verif[0] (cb6380b0d0da181f14a679957d1c1f0a) -> verify=1 (ACCEPT)
  [POSITIVE 1] variant-aes swapped L290 (A vs B, +400 suffix constraints):
    a_sign[0]  = cb6380b0d0da181f14a679957d1c1f0a
    a_verif[0] = 80295ba79c0bb39d9d75da942894cc7b
    diff == Delta_a6 * delta^6 (exact match) -> verify=0 (REJECT)
  [POSITIVE 2] variant-em  swapped L290 (A vs B, +320 suffix constraints):
    a_sign[0]  = cb6380b0d0da181f14a679957d1c1f0a
    a_verif[0] = fc8598d85f8df44a37509e7a5850b513
    diff == Delta_a6 * delta^6 (exact match) -> verify=0 (REJECT)
  [POSITIVE 3] variant-aes post-raise J-calls before k-call (identical L290 & witness bytes):
    a_sign[0]  = cb6380b0d0da181f14a679957d1c1f0a
    a_verif[0] = 113422e940b16b8be71ae19e061230a6
    diff       = da57a259906b7394f3bc980b7b0e2fac (!= 0) -> verify=0 (REJECT)

ALL CHECKS PASSED.
```

### 4. Honest Caveats & Prior-Art Distinction

- **Caveats:** No security property (unforgeability or unlinkability) breaks; this is a specification-ambiguity and interoperability defect. `SOUNDNESS.md` L166 notes NAEST interoperation is untested. That same caveat applied to `FND-234598` and `FND-203655`, both filed at `medium`, and no pinned prose warns that QuickSilver constraint order alters honest signature validity.
- **Prior Art:**
  - `FND-234598` (`medium`): covers only the Appendix K variant's post-`k` witness byte order (`run_variant`/`check_variant`). Even if a second build adopts the exact witness tape layout of `relations.h`, reordering QuickSilver constraints alone still breaks verification.
  - `FND-203655` (`medium`): covers only the variant's relation-name bytes hashed into the message digest.
  - `GRV-152971` (graveyard null-result): **directly refuted** — claimed reordering constraints without moving `take_hidden` preserves honest signature acceptance, overlooking non-zero lower-degree VOLE MAC coefficients entering published `a[1..6]` and `H2+3`.
  - `GRV-157982` (graveyard null-result): verified only that `relations.h` folds constraints online via Horner `require_zero` with no `num_constraints` loop or off-by-one constraint drop; did not test honest-signature interoperability under constraint reordering.
  - `GRV-164982` (graveyard null-result): verified only that the four `mul(bit, delta)` low-bit rows in `check_variant` reach `delta^7` with standard ZKHash soundness weights; did not analyze whether reordering constraints alters lower-degree `a[1..6]` and causes honest verification to reject.

## Subagent Verification
An independent `gemini` subagent independently fetched every cited file at `PIN-R4-anthropic-000011` (`a9d52cd52f439085d5bcb306a8c318cd258878e9`), verified every blob SHA-1 with `git hash-object`, checked every line range, symbol, and constraint count (`2,560 + 4 + 160 + 240 = 2,964` for `variant-aes` and `2,240 + 4 + 80 + 240 = 2,564` for `variant-em`), caught and fixed the hash-primitive discrepancy in the initial draft (`primitives.h` L228, L242-249 uses SHAKE128 with `RATE = 168` and `voleith.h` L17 sets `H2 = 8` so `H2 + 3 = 11`), verified `GRV-152971`/`GRV-157982`/`GRV-164982` prior-art citations locally, and executed `python3 -I evidence/repro.py` (exit 0) confirming the clean control and all three positive witnesses. The declaring agent verified and accepted these corrections.
