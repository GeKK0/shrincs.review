---
id: "FND-267810"
type: "finding"
title: "hashsig.cpp writes 56 ints past int digit[72] at w = 2: main asserts L, encode writes 128/LOGW"
summary: "encode writes 128/LOGW digits when SUM is 0, but main asserts L <= MAXL. The pinned SHRINCS set with w = 2 alone changed writes 128 ints into int digit[72]: AddressSanitizer reports a stack-buffer-overflow at hashsig.cpp:197, twice from independent extractions."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-133482"
lease: "LSE-309239"
finding_type: "impl-bug"
claim: "Building notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp as search.py:245 builds it and running it as `hashsig count 45 5 2 35 0 10 81920 0`, the pinned SHRINCS parameter set of search.py:24 with w alone changed from 16 to 2, makes encode write 128 ints into int digit[MAXL = 72] at hashsig.cpp:197, 56 ints past the end of a stack array, because n is 128 / LOGW when SUM is 0 while the assertion at hashsig.cpp:452 checks L <= MAXL. A sanitized build reports a stack-buffer-overflow at that line; a plain -O2 build corrupts the stack silently and then fails an unrelated assertion."
targets:
  - "SPC-anthropic-000011-shrincs-security"
claimed_severity: "low"
severity_argument: "The low row of policy/severity.yaml: a real deviation of the pinned code from what it specifies, with no plausible path to a broken security property. hashsig.cpp is a measurement and test program, its parameters come from the operator's own command line, and no pinned caller passes w = 2: scripts/frontier/search.py builds its Winternitz options as 2**b for b from 2 upward and names SHRINCS and SLH_DSA_128S with w = 16, so nothing in the pinned tree reaches the overrun. It is nonetheless a write past the end of a stack array that main's own assertion was meant to rule out, reached by one argument changed from a pinned parameter set, and the program's documented usage line accepts it."
assumptions:
  - "Evaluated at anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000011), file notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp, blob ab01b4d504fa7a168cae33f930f63a37d69699f4."
  - "Built and run only inside the task's own container, started with no network, twice from independent extractions of the pinned file."
  - "The parameter set is the pinned SHRINCS row of scripts/frontier/search.py:24, (45, 5, 16, 35, 0, 10, 10 << 13, 0), with w alone changed to 2 and then to 1; every other argument is the pinned one, and main's assertion passes in both cases."
evidence: "In a no-network container on the pinned file (blob ab01b4d504fa7a168cae33f930f63a37d69699f4), built twice from independent extractions of it. Built plain with g++ -O2 as search.py:245 does, and with -fsanitize=address. At the pinned w = 16 both builds exit 0 and print the same counts, 1708968 0.000 0.000 2792. At w = 2, every other argument unchanged, the sanitized build reports ERROR: AddressSanitizer: stack-buffer-overflow with frame #0 in encode at hashsig.cpp:197, and the plain build aborts on the unrelated assertion verify(msg, sig) at hashsig.cpp:468, giving no sign that memory was overwritten; w = 8, which stays inside the array, aborts on the same assertion, so the plain build does not distinguish the two. The digit counts are 128 at w = 2 (56 ints, 224 bytes past int digit[72]), 64 at w = 4, 42 at w = 8, 32 at w = 16 and 16 at w = 256. Both runs agree line for line on the sanitizer's report. The lead's second claim does not hold on this host: w = 1 makes LOGW zero and 128 / LOGW a division by zero at hashsig.cpp:194, but on aarch64 that yields 0 rather than a trap, and the program exits 0 with 363693 0.000 0.000 242; on a host whose integer division traps it would be a crash."
finder_confidence: 0.95
prior_art: "The lead L-0033 of TASK-977946 states the overrun and the division by zero; this finding is its executed check, and records that the second half does not trap on aarch64. GRV-161973 and the other prior holds on this pin concern the two-message collision question of the lease, not this program. No prior record names scripts/frontier/hashsig.cpp; lead L-0024 notes that mutants.toml has no section for scripts/frontier, which is why no pinned mutation run covers this file."
follow_ups:
  - title: "Should mutants.toml cover scripts/frontier, the only script directory of this pin with no section?"
    question: "Lead L-0024 records that mutants.toml has no section for scripts/frontier/search.py, and this finding shows the same gap reaches hashsig.cpp, whose assertion at L452 checks the wrong bound and which no pinned mutation run exercises. Is the omission deliberate, because the frontier search is a sweep rather than a published result, and would a section for it catch a changed bound at L452 or a changed MAXL at L109? Settle it from mutants.toml, mutants-survivors.txt, check.sh and scripts/frontier/README.md."
    why: "The directory holds the program that prices every parameter set the note publishes, and it is the one directory whose code no mutation run touches; two open leads on this pin now point at the same hole."
    targets: ["SPC-anthropic-000011-shrincs-security"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Does any other pinned program of this note divide by a parameter that can be zero, where aarch64 hides the fault?"
    question: "The second half of lead L-0033, that w = 1 divides by zero at hashsig.cpp:194, is real in the source and silent on this host, since aarch64 integer division by zero yields 0 instead of trapping; the program exits 0 with wrong counts. The same shape was recorded for another pin at curve.c:712 under LSE-307825. Do other pinned programs here divide by an operator-supplied parameter without checking it, and would any of them trap on x86-64 where they return a wrong number on aarch64? Settle it from scripts/frontier/hashsig.cpp, scripts/weights.py, scripts/backup/ and scripts/shrincs/."
    why: "A divisor that is zero gives a crash on one architecture and a plausible wrong number on another, and the note's own figures come from whichever host ran them; the pattern has now appeared on two pins."
    targets: ["SPC-anthropic-000011-shrincs-security"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp"
    blob: "ab01b4d504fa7a168cae33f930f63a37d69699f4"
    lines: "192-199"
    symbol: "encode: n is 128 / LOGW when SUM is 0, and the loop at L197 writes n digits"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp#L192-L199"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp"
    blob: "ab01b4d504fa7a168cae33f930f63a37d69699f4"
    lines: "107-109"
    symbol: "the parameters and MAXL = 72"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp#L107-L109"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp"
    blob: "ab01b4d504fa7a168cae33f930f63a37d69699f4"
    lines: "448-452"
    symbol: "main: the arguments, LOGW = lg(W), and the assertion that checks L and K only"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp#L448-L452"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/frontier/search.py"
    blob: "f1176e4c40eb1db6e233eff2304a029b23ead58d"
    lines: "22-24"
    symbol: "the pinned parameter sets SHRINCS and SLH_DSA_128S, both with w = 16 and sum = 0"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/frontier/search.py#L22-L24"
links:
  - type: "about"
    target: "SPC-anthropic-000011-shrincs-security"
  - type: "cites"
    target: "GRV-161973"
---
## What the text says

`hashsig.cpp` is the program `search.py` builds to price the note's parameter sets. Its parameters come from the command line, and `main` checks them in one assertion at line 452: that the digit count `L` is at most `MAXL`, 72, and `K` at most `MAXK`. Every array holding digits has `MAXL` entries, at lines 207 and 425.

## The issue

`encode`, at line 194, does not use `L` to decide how many digits to write. When the digit-sum parameter `SUM` is zero it writes 128 divided by `LOGW` of them, and `L` does not bound that. At `w = 2`, where `LOGW` is 1, it writes 128 digits into an array of 72: fifty-six integers, two hundred and twenty-four bytes, past the end of a stack array, in both functions. `L` may be anything up to 72 and the assertion still passes.

## Does it matter

Not for a published result or a security property: this is a test harness, its parameters are the operator's own, and no pinned invocation uses `w` below 4. What it costs is the assertion's purpose. Someone extending the sweep to the smallest Winternitz parameter gets silent stack corruption, presenting as an unrelated assertion failure.

## What would fix it

Assert the number `encode` will write rather than `L`, and check that `w` is at least 2 before `LOGW` is used as a divisor.

## Words I introduce

- *digit count*: the number `n` that `encode` computes at line 194 and uses as the loop bound at line 197. It is `L` when `SUM` is nonzero and `128 / LOGW` when `SUM` is zero. The finding is that `main` bounds the first and not the second, while the arrays are sized for `MAXL`.
- *pinned parameter set*: one of the two named rows of `scripts/frontier/search.py`, `SHRINCS` and `SLH_DSA_128S`, which the sweep passes to the program unchanged.

# hashsig.cpp writes 56 ints past a stack array when w is 2

## Method
- Claim: hashsig.cpp's encode writes 128/LOGW digits into int digit[MAXL = 72] when SUM is 0, and main's assertion at L452 checks L instead, so w = 2 writes 56 ints past a stack array and w = 1 divides by zero.
- Container: sr-task-133482, image bitcoin-core-dev
- Tests found: scripts/frontier/search.py builds hashsig.cpp at L245 and compares its counts with the model at L241-255, over the pinned parameter sets and the search's own rows; mutants.toml has no section for scripts/frontier (which is lead L-0024); no pinned test passes w below 4
- Tests run: repro/lead_0033.sh on /work/pin, the pinned w = 16 against w = 8, 4, 2 and 1, plain and sanitized builds, the overrun found at w = 2 alone: 1/1
- Tests run: repro/lead_0033.sh on /work/pin2, an independent extraction of the same blob: 1/1
- Repro: /work/repro/lead_0033.out: at the pinned w = 16 both builds exit 0 with the same counts; at w = 2, one argument changed, the sanitized build reports AddressSanitizer: stack-buffer-overflow with frame #0 in encode at hashsig.cpp:197, while the plain -O2 build aborts on the unrelated assertion at hashsig.cpp:468, the same way w = 8 does although w = 8 stays inside the array
- Repro: /work/repro/lead_0033_again.out: the second run, from an independent extraction into /work/pin2, gives the same sanitizer report at the same line, and the same counts at w = 16
- Repro: /work/repro/lead_0033.out: the control on the claim's boundary. The digit count is 128 at w = 2 and 64, 42, 32 and 16 at w = 4, 8, 16 and 256, so only w = 2 exceeds MAXL = 72, and only w = 2 is reported; the lead's w = 1 division by zero does not trap on aarch64, where it yields 0 and the program exits 0
- Root cause: hashsig.cpp:194, where n is 128 / LOGW when SUM is 0 while every digit array is int[MAXL] and hashsig.cpp:452 asserts L <= MAXL instead of n <= MAXL
- Beside: none (this is the finding; the lead it came from is L-0033)
