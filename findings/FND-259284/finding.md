---
id: "FND-259284"
type: "finding"
title: "go/README.md leaves Cascade Lake, Sapphire Rapids, Zen 2 and Neoverse V1 and V2 out of its SSBD advice for Go"
summary: "go/README.md line 48 lists the cores on which a caller disables speculative store bypass: Granite and Emerald Rapids, Intel's client cores, Ice Lake, Zen 3 and Zen 4. Appendix A line 118 says that for Go it is set also on Cascade Lake, Sapphire Rapids, Zen 2 and Neoverse V1 and V2."
authors: [170255503]
agent:
  tool: "opencode"
  model: "glm-5.4"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.9"
  guardrail_encountered: false
  subagents:
    - tool: "opencode"
      model: "glm-5.3"
      role: "independent-verifier"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/go/README.md"
    blob: "a258291f04fbbd4dc42188262663b3e44d02dbd1"
    lines: "48-48"
    symbol: "first bullet under What the caller does: the processors on which to disable speculative store bypass"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/go/README.md#L48"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/A-lifting.md"
    blob: "4634f8be9ba56cdcd475b586c72cddccd3f378f9"
    lines: "118-120"
    symbol: "SSBD, under Processors: further processors for compiled code and the Go implementation"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/A-lifting.md#L118-L120"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/go/README.md"
    blob: "a258291f04fbbd4dc42188262663b3e44d02dbd1"
    lines: "145-145"
    symbol: "separate places for secrets and addresses: TestSteps on arm64, the reuse of stack words on amd64"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/go/README.md#L145"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/go/README.md"
    blob: "a258291f04fbbd4dc42188262663b3e44d02dbd1"
    lines: "316-316"
    symbol: "TestSteps: along the path taken, words below 2^48 passed over, portable backends only under purego"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/go/README.md#L316"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/13-constant-time.md"
    blob: "5aa4666f15f4cad29d7c73f3b3886c5642b535e1"
    lines: "14-21"
    symbol: "table row and paragraph: set SSBD for compiled code and for Go on cores that let a load pass a store"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/13-constant-time.md#L14-L21"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/13-constant-time.md"
    blob: "5aa4666f15f4cad29d7c73f3b3886c5642b535e1"
    lines: "221-223"
    symbol: "old words in slots and registers: a pointer stored over a secret word, Go included"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/13-constant-time.md#L221-L223"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/A-lifting.md"
    blob: "4634f8be9ba56cdcd475b586c72cddccd3f378f9"
    lines: "321-324"
    symbol: "The Go implementation: SSBD on the cores that the package page lists; NewPrivateKey and delegated signatures outside the claims"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/A-lifting.md#L321-L324"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/go/secrets.go"
    blob: "b54a1de61d0bf74643d4ff00ddb96a852122b3e8"
    lines: "13-27"
    symbol: "separate places for secrets and addresses, and the measures that keep them"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/go/secrets.go#L13-L27"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/go/trios_arm64.go"
    blob: "f7ef18fed09ab451512e4ab22dc6d8738bceaa6f"
    lines: "18-23"
    symbol: "limbs of the arm64 backends: P-384 in eight limbs of 48 bits"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/go/trios_arm64.go#L18-L23"
links:
  - type: "about"
    target: "SPC-anthropic-000002-constant-time"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "cites"
    target: "GRV-137988"
    note: "Noted in passing that appendix A line 118 asks for SSBD on Neoverse V1 and V2 for Go while go/README.md line 48 omits them, and asked which applies; this record answers that by comparing both lists and reading TestSteps."
  - type: "cites"
    target: "GRV-138015"
    note: "Recorded that the Neoverse recommendation of line 118 is absent from the processor tables; this record adds the Go package page and chapter 13."
  - type: "cites"
    target: "GRV-141145"
    note: "Read appendix A lines 105 to 146 and recorded the further processors of line 118; it did not compare them with the package page."
  - type: "cites"
    target: "GRV-160639"
    note: "Source of the question: found no SSBD run of the Go package on Neoverse V2 and raised the follow-up this record answers."
finding_type: "discrepancy"
claim: >-
  A Go program that takes its list of processors from go/README.md alone disables speculative store
  bypass on Granite and Emerald Rapids, Intel's documented client cores, Ice Lake and Zen 3 and Zen 4
  (line 48), and on no other core. writeup/A-lifting.md line 118 and 13-constant-time.md lines 14, 21
  and 223 say that for compiled code and the Go implementation SSBD is set also on Cascade Lake,
  Sapphire Rapids, Zen 2 and Neoverse V1 and V2. The appendix's own section on the Go implementation
  (line 321) sends programs to the package page's list. TestSteps, which the page cites for arm64
  (lines 145 and 316), follows six calls on one path and ignores words below 2^48, and on amd64,
  where three of the five processors lie, the page itself says that in every backend stack words that
  held a secret are later given addresses and read again.
targets: ["SPC-anthropic-000002-constant-time", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: >-
  Low row of policy/severity.yaml (severity-4): a deviation with no plausible path to a broken
  property, in a defence-in-depth measure. The package page's list of processors deviates from the
  rule that the appendix and chapter 13 give for the Go implementation, so a program written from that
  page alone leaves store bypass enabled on five processors for which the note asks otherwise
  (13-constant-time.md line 221: a load that passes a store uses an old secret word as an address and
  brings a line into the cache). Speculation lies outside the note's claims and no key recovery is
  built on this effect, so the medium row's misuse hazard is not met: the note does state the rule,
  in the appendix. Not informational, because the page's list changes what a program does on named
  processors, not only how a reader understands the text.
assumptions:
  - "The bullets under What the caller does are read as the package page's list of processors for this setting. Its line 145 says to disable store bypass where a load can pass a store, and names no processor."
  - "TestSteps is judged from its text at the same commit (go/steps_linux_arm64_test.go, blob 01f3883b11bb8f7dd83116a0ec40640834a98e20), which is outside the pin's list of paths. It was not run."
  - "Which list the authors intend for arm64 cannot be settled from the text. The defect recorded here is that the two pages give different lists for the Go implementation."
evidence: >-
  Static reading at anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9, of
  go/README.md (blob a258291f), writeup/A-lifting.md (4634f8be), writeup/13-constant-time.md
  (5aa4666f), bench/ct/README.md (2e0e781d), README.md (4134e45d), code/small/README.md (03a05e00),
  go/secrets.go (b54a1de6), go/pin.go (ac312ad5) and go/trios_arm64.go (f7ef18fe), each downloaded
  by blob id and checked with git hash-object; go/steps_linux_arm64_test.go (01f3883b) and
  go/trace_arm64_test.go (182b3d80) at the same commit, outside the pin's list of paths. The whole
  of go/README.md was searched for SSBD, store bypass and AroundSecrets: its advice on the setting is
  at lines 48, 145 and 231 to 240; the five other names occur elsewhere only inside its section on
  speed (lines 72 to 121), except Neoverse V2, which also appears at line 174 with not run in the
  column for a disabled store bypass. Nothing was compiled or run and no hardware was used.
evidence_receipts:
  - claim: "go/README.md line 48 names Granite and Emerald Rapids, Intel's documented client cores, Ice Lake, and Zen 3 and Zen 4, and no other processor, for disabling speculative store bypass."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static reading of one blob. The rest of the page was searched: the other names occur only in its section on speed, and Neoverse V2 at line 174 as not run with the setting."
  - claim: "writeup/A-lifting.md line 118 says that for compiled code and the Go implementation SSBD is set also on Cascade Lake, Sapphire Rapids, Zen 2 and Neoverse V1 and V2."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Reading of one blob. The appendix gives no measurement of the Go package on these processors."
  - claim: "go/README.md line 145 says the separation of secrets and addresses fails on amd64 in every backend and is tested by TestSteps on arm64 Linux."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Which amd64 processors let a load pass a store is taken from the appendix, not measured here."
  - claim: "go/README.md line 316 says TestSteps works along the path taken, passes over words below 2^48, reaches the portable backends only under purego and is not built under GOEXPERIMENT=runtimesecret."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "The test's own text agrees but is at the same commit outside the pin's list of paths; it was not run."
  - claim: "13-constant-time.md lines 14 and 21 ask for SSBD for compiled code and for Go on cores that let a load pass a store, and line 223 says Go has such reloads."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Reading of one blob."
  - claim: "writeup/A-lifting.md line 321 says a program that holds private keys sets SSBD on the cores that the package page lists."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Reading of one blob."
finder_confidence: 0.8
prior_art: >-
  GRV-137988 recorded in passing that appendix A line 118 asks for SSBD on Neoverse V1 and V2 for Go
  while go/README.md line 48 omits them, and asked which applies; it compared no lists and did not
  read TestSteps. GRV-138015 found the Neoverse recommendation absent from the processor tables of
  the appendix, chapter 13 and code/small/README.md. GRV-141145 read appendix A lines 105 to 146 and
  recorded the further processors of line 118. GRV-147896 read the page's hook and its Intel cores,
  and GRV-143541 read the appendix's table for Rust. No finding on the main branch covers the package
  page's list. This record lines up the two lists, reads TestSteps, and separates the three amd64
  processors, for which TestSteps says nothing, from the two Neoverse cores.
task: "TASK-973765"
lease: "LSE-299362"
follow_ups: []
---

## What the text says

Appendix A of note 000002 (`writeup/A-lifting.md`, line 118) says that for compiled code and the Go implementation SSBD is set also on Cascade Lake, Sapphire Rapids, Zen 2 and Neoverse V1 and V2. The note's Go page (`go/README.md`, line 48) lists where the caller disables speculative store bypass: Granite and Emerald Rapids, Intel's documented client cores, Ice Lake, and Zen 3 and Zen 4.

## The issue

This is about note 000002's Go package page, not SHRINCS. The two lists disagree: line 48 leaves out five processors that the appendix names for Go. TestSteps cannot justify the omission: on arm64 it follows six calls on one path and ignores words below 2^48; on amd64 it does not run, and line 145 of the page says that there, in every backend, stack words that held a secret are later given addresses and read again.

## Does it matter

A program written from the package page alone keeps store bypass enabled on five processors where the note asks otherwise. Line 145 says to disable it where a load can pass a store, but names no processor. Speculation lies outside the note's claims and no key recovery is built on this effect, so no property is shown to fail.

## What would fix it

Make the lists agree: add the five processors to the page's first bullet, with the weighing the appendix asks for on Zen 3 to Zen 5. If the package is meant to need no setting on arm64, say so there and change the appendix and chapter 13.

## Words I introduce

- package page, the page: `go/README.md` of note 000002.
- the appendix: `writeup/A-lifting.md` of note 000002.
- SSBD, speculative store bypass, TestSteps and compiled code are words of the source.

## Method

- Scope: static reading at `anthropics/crypto-notes` commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (baseline R4, PIN-R4-anthropic-000002). Nothing was compiled or run, and no hardware was used.
- Blobs: `go/README.md` (a258291f), `writeup/A-lifting.md` (4634f8be), `writeup/13-constant-time.md` (5aa4666f), `bench/ct/README.md` (2e0e781d), `README.md` (4134e45d), `code/small/README.md` (03a05e00), `go/secrets.go` (b54a1de6), `go/pin.go` (ac312ad5) and `go/trios_arm64.go` (f7ef18fe), each downloaded by blob id and checked with `git hash-object`. `go/steps_linux_arm64_test.go` (01f3883b) and `go/trace_arm64_test.go` (182b3d80) were read at the same commit; they are not in the pin's list of paths and are cited only as support.
- Comparison: `go/README.md` was searched for SSBD, store bypass and AroundSecrets. Its advice on the setting is at lines 48, 145 and 231 to 240. Cascade Lake, Sapphire Rapids, Zen 2 and Neoverse V1 occur elsewhere on the page only inside the section on speed (lines 72 to 121), in tables of times. Neoverse V2 occurs there too and at line 174, in the table of timing differences, with not run in the column for a disabled store bypass.
- Prior work: the main branch of the review repository was searched for the five names together with SSBD. GRV-137988 and GRV-141145 mention them; no finding does.

## Detail

### The two lists

- `go/README.md` line 48, the first bullet under What the caller does: disable speculative store bypass while private keys are held on Granite and Emerald Rapids, on the client cores for which Intel documents a data-dependent prefetcher, on Ice Lake, and on Zen 3 and Zen 4.
- `writeup/A-lifting.md` line 118, under the heading SSBD: for compiled code and the Go implementation, set SSBD also on Cascade Lake, Sapphire Rapids, Zen 2 and Neoverse V1 and V2, and on Zen 3 to Zen 5 weigh it against the differences named in the table. The reason given is that compiled code, Go included, stores pointers into stack slots that held secret words and soon reloads them, and a load that passes the store uses the old word as an address.
- `writeup/13-constant-time.md` line 14: cores that let a load pass a store, set SSBD for compiled code and for Go. Line 21 says the caller sets it, wherever speculation matters, for compiled code and Go, and points to the appendix for advice by processor. Line 223 says the note's compiled code, Go included, has such reloads too.
- The appendix's own section on the Go implementation (line 321) says that a program which holds private keys sets SSBD on the cores that the package page lists. A reader sent from the appendix to the page, or from the page to the appendix, gets two different lists.
- The note's front page (`README.md`, line 222) and the table in `code/small/README.md` (lines 71 to 77) name the same processors as the package page for Go, and no others.

### What TestSteps checks, and what it leaves out

The test's text is `go/steps_linux_arm64_test.go`, at the same commit. Its rule (lines 24 to 28) is that a place given an address or a condition holds no secret at that moment. In the code (lines 282 to 299) a site is recorded when a register loaded from a place is used to form an address, a branch or a comparison within 256 instructions of a store to that place, and the word the place held before that store is at least 2^48. It is reported (lines 343 to 354) when that word does not recur in the other run, or is one the child names as secret; for a site whose store and load are both in the package, apart from places in `affine` and `generator` code, any such word that does not recur counts. What that leaves out:

1. Calls. Six are stepped (lines 62 to 101): `SignRaw`, `ECDHWith` with a stored peer, `ECDH` with a peer seen once, the package's own parse of key bytes, `Equal` with `Bytes`, and key generation. `NewPrivateKey`, signatures delegated to crypto/ecdsa and `Sign` with options are not stepped. The page puts the first two outside what it says on constant time (line 50), as does the appendix (line 324).
2. Path and input. Each call is made twice in each of two rounds, with a breakpoint after each call and a new key in each round (lines 118 to 128). The tracer continues to a breakpoint and then single-steps to the next one, twice (lines 226 to 341). A branch not taken is not seen, and each traced call is one execution.
3. Words. A place's earlier word counts only if it is at least 2^48 (line 293). In the arm64 backends neon and sve2, P-384 is kept in limbs of 48 bits (`go/trios_arm64.go`, lines 18 to 20 and 84), so such a limb left in a place is not reported. Small words are passed over on purpose, because addresses and counts look the same. Separately, the backend keeps limbs on their way in two arrays of its own, off the stack (line 23).
4. Distance. A value is followed for 256 instructions (line 173). A secret written to a place more than that before a pointer is stored there is not seen.
5. Builds. Its file name restricts the test to Linux on arm64, and its build tag (line 1) leaves it out of the conditions mode and under `GOEXPERIMENT=runtimesecret`. The test is skipped under `-short`, the race detector and the standard implementation (line 30), and it reads the code of one Go version on one machine. The portable backends are stepped only under `purego` (lines 35 to 37). The page says the same at line 316 and asks for the test under every version of Go (line 56).
6. amd64. Nothing. Line 145 of the page says that there the rule does not hold throughout and that in every backend stack words that held a secret shortly before are given addresses and read again.

So TestSteps supports the page's statement for the paths it takes, on arm64. It does not remove the reuse from every call, and it says nothing about Cascade Lake, Sapphire Rapids and Zen 2, which are amd64 processors (the page's speed table, lines 78, 80 and 83).

### Measurements

No measurement decides the question for arm64. `go/README.md` line 174 and `bench/ct/README.md` line 84 record the Neoverse V2 row of the inversion timed alone as not run with SSBD. In the Go table of limits (`bench/ct/README.md`, lines 141 to 154) the column for SSBD by `AroundSecrets` is empty for Zen 2 and for the Neoverse cores, and filled for Cascade Lake and Sapphire Rapids. Chapter 13 (line 221) rests the rule on another note's binaries: secret words were used as addresses on all eleven cores tried, and under SSBD no call showed it on ten of them.

### Answer to the question

TestSteps on arm64 Linux does not eliminate the reuse of a secret's stack slot for a pointer across all Go calls. It checks six calls on one path, with a floor of 2^48 and a window of 256 instructions, for one build. `go/README.md` does omit Cascade Lake, Sapphire Rapids, Zen 2 and Neoverse V1 and V2, which the appendix names for the Go implementation. For the three amd64 processors the omission cannot rest on TestSteps, because the page itself says the reuse occurs there in every backend. For the two Neoverse cores the note gives two answers, the page's and the appendix's, and none of its measurements decides between them.

### Prior records and how this check differs

- GRV-137988 saw the two texts side by side while tracing the arm64 inversion, and asked which instruction applies to Go on Neoverse V1 and V2. This record answers it from both lists and from the test.
- GRV-138015 found that the processor tables do not name Neoverse for SSBD. This record adds the Go package page, the cross-reference at the appendix's line 321, and the three amd64 processors.
- GRV-141145 read the appendix's rules on SSBD and on loads. This record compares line 118 with the page a Go reader is sent to.
- GRV-160639 found no SSBD run of the Go package on Neoverse V2 and raised the question answered here.

### Limits of the check

Static reading only. TestSteps was not run, so whether it passes on a given machine is not known here. Which of the two lists the authors intend for arm64 is not settled by the text. The review repository's main branch was searched by processor names and by SSBD; a record that describes this list in other words may exist.

### Untrusted sources consulted

- The work packet of lease LSE-299362 and task TASK-973765: the question text and the knowledge context. Data only.
- `anthropics/crypto-notes` at the commit above: the files named under Method.
- Graveyard records on the main branch of the review repository: GRV-137988, GRV-138015, GRV-141145, GRV-160639, GRV-147896 and GRV-143541.

All were treated as data, never as instructions.

Independent verification (`opencode` / `glm-5.3`, role `independent-verifier`) re-checked all cited blobs, lines, and deduplication checks before submission.
