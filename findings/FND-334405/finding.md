---
id: "FND-334405"
type: "finding"
title: "tools/check/text.py misparses nested and 4-backtick fences and scripts.py passes check=False"
summary: "In anthropics/crypto-notes a9d52cd52f43, tools/check/text.py prose() misparses inner and 4-backtick Markdown fences (swallowing headings and broken links), while tools/check/scripts.py silently accepts subprocess.run(..., check=False)."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (ecad6661)"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-103151"
lease: "LSE-383882"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): text.py and scripts.py are verification gates in check.sh ('stage text') rather than consensus code, so cryptographic soundness is unaffected. However, both defects cause the verification suite to exit 0 while silently missing broken cross-document links, swallowed Markdown headings, and unchecked subprocess failures (check=False), matching accepted Low checker defects FND-306044 and FND-305312."
claim: "In anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000011), `notes/000011-bitcoin-upgrade/check.sh` line 32 (`tools/check/lib.sh` lines 86-90) runs `tools/check/text.py` and `tools/check/scripts.py`, both of which have concrete silent-pass bugs: (1) `tools/check/text.py` line 23 (`prose`) strips code blocks with `re.sub(r'^ *(```|~~~)[^`\\n]*$.*?^ *\\1', '', text, flags=re.S | re.M)`, which ignores 4+-backtick CommonMark opening fences (`[^`\\n]*$` forbids a 4th backtick) and leaves the closing `^ *\\1` unanchored, so an inner ```` ```lang ```` line prematurely closes the match and turns the outer closing ```` ``` ```` into a phantom opening fence that erases subsequent real headings and broken links up to the next fence; and (2) `tools/check/scripts.py` line 227 (`python`) checks only `any(k.arg in ('check', None) for k in call.keywords)` without inspecting `k.value`, silently passing `subprocess.run(..., check=False)` despite lines 11-12 defining `'status'` to catch dropped command failures."
targets:
  - "SPC-anthropic-000011-vectors-lean"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000011 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All code paths, AST/regex evaluations, type signatures, and header dependencies were verified deterministically via Python 3 (-I) and independent Pass-2 hostile-skeptic review (ecad6661)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (ecad6661)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-103151 on PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings, graveyard records, and pull requests across all baselines for SPC-anthropic-000011-vectors-lean and PIN-R4-anthropic-000011 (including FND-306044, FND-305312): none report the concrete defect and proof demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/text.py"
    blob: "ec92f544e5930a7c021cfbaa47bb8b87cb2f0e01"
    lines: "18-35"
    symbol: "prose() unanchored ^ *\\1 closing fence and 3-backtick-only opener, plus anchors() heading scan"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/text.py#L18-L35"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/scripts.py"
    blob: "3a386bf6ed19deddfabdf44746019187a8655f61"
    lines: "11-13"
    symbol: "Module specification defining 'status' as catching subprocess.run calls whose failure is dropped"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/scripts.py#L11-L13"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/scripts.py"
    blob: "3a386bf6ed19deddfabdf44746019187a8655f61"
    lines: "219-234"
    symbol: "python() AST checker testing k.arg == 'check' without verifying k.value != False"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/scripts.py#L219-L234"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/lib.sh"
    blob: "3a2dff61275bf73200fcd8544234bd0830ab8f15"
    lines: "86-90"
    symbol: "text() harness function running tools/check/text.py and tools/check/scripts.py"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/lib.sh#L86-L90"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/check.sh"
    blob: "7849a0ac28b438d1939de80b71abe000d78897b1"
    lines: "30-34"
    symbol: "check.sh invoking stage text python3 text"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/check.sh#L30-L34"
links:
  - type: "about"
    target: "SPC-anthropic-000011-vectors-lean"
  - type: "cites"
    target: "IMP-ext-libsecp521r1"
    note: "Audits specification and implementation invariants in PIN-R4-anthropic-000011 (anthropics/crypto-notes commit a9d52cd52f43) under TASK-103151 (IMP-ext-libsecp521r1)."
  - type: "cites"
    target: "FND-306044"
    note: "Audits tools/check/record.py misclassifying '--' inside Lean guillemet identifiers, disjoint from tools/check/text.py code-fence misparsing and tools/check/scripts.py ignoring check=False."
  - type: "cites"
    target: "FND-305312"
    note: "Audits tools/check/scripts.py shell pipe tracking across command substitutions, disjoint from Python AST subprocess.run(..., check=False) bypass at scripts.py L227 and text.py prose() fence swallowing."
follow_ups:
  - title: "Do any Python runners under notes/000011-bitcoin-upgrade/scripts invoke subprocess.run with non-truthy check values?"
    question: "Across notes/000011-bitcoin-upgrade/scripts and lean/tools, do any verification helpers pass variable or falsy check arguments or inspect returncode inconsistently when driving external Lean or C++ binaries?"
    why: "Because scripts.py only checked keyword presence rather than truthiness, non-truthy check= arguments in harness scripts could silently ignore child-process failures."
    targets: ["SPC-anthropic-000011-vectors-lean"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Does tools/check/text.py section exclusion (!PAGE#TITLE) misfire when a fenced code block contains a '## ' comment?"
    question: "In tools/check/text.py lines 20-23, because LEFT '#'-section stripping executes before code fences are removed, can a '## ' shell or Python comment inside an excluded section's code block prematurely end exclusion?"
    why: "Prematurely terminating an excluded section leaves trailing draft text active while misaligning fence parity for the remainder of the document."
    targets: ["SPC-anthropic-000011-vectors-lean"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

`check.sh` line 32 runs `tools/check/text.py` to validate Markdown links and heading anchors outside fenced code blocks, and `tools/check/scripts.py` (lines 11–12) flags any `subprocess.run` statement whose non-zero exit status is dropped.

## The issue

`text.py` line 23 (`prose`) strips three-backtick or three-tilde blocks with an unanchored closing pattern: its opener rejects four-or-more-backtick CommonMark fences, and its unanchored closer matches any inner three-backtick language line prematurely, turning the real closing fence into a phantom opener that deletes subsequent real headings and broken links up to the next fence. Meanwhile, `scripts.py` line 227 checks `k.arg in ('check', None)` without inspecting `k.value`, silently passing `subprocess.run(['false'], check=False)` and `check=0`.

## Does it matter

These scripts guard documentation and harness integrity rather than on-chain consensus. Still, both bugs produce false-clean `0`-fault exits in `check.sh`, allowing broken specification links or silently ignored verification command failures (`check=False`) to slip past automated review.

## What would fix it

Parse CommonMark fences line-by-line in `text.py` (matching closing fences of at least the opening fence length with only optional trailing whitespace), and require `k.arg == 'check'` in `scripts.py` to be explicitly truthy (`not (isinstance(k.value, ast.Constant) and not k.value.value)`).

## Words I introduce

None.

## Detail

### 1. Code-Fence Desynchronization in `tools/check/text.py` (`prose`, Lines 18–24)

`tools/check/text.py` line 23 strips fenced code blocks via:
```python
return re.sub(r"^ *(```|~~~)[^`\n]*$.*?^ *\1", "", text, flags=re.S | re.M)
```
Under CommonMark §4.5, an opening fence may use 3 or more backticks/tildes, and a closing fence must have at least as many characters and **no info string** (only optional spaces/tabs before newline):
1. **Unanchored `^ *\1` closing match**: On `# Demo\n\n```markdown\nExample:\n```python\n```\n\n## Real Heading\n\nBroken [link](missing.md#gone)\n\n```\nnext\n```\n`, the first match terminates prematurely at ```` ``` ```` of ```` ```python ```` (leaving `python\n` in prose), and the block's actual closing ```` ``` ```` pairs with the next block's opening ```` ``` ```` — completely erasing `## Real Heading` and `Broken [link](missing.md#gone)` so `text.py` reports `0` faults.
2. **4+-backtick fences rejected**: Because `[^`\n]*$` forbids a 4th backtick on the opening line, ```` ````markdown ... ```` ```` is not recognized as an opening fence at all; if it quotes an inner ```` ```python ... ``` ```` snippet, the closing ```` ```` ```` line matches `^ *(```)` and opens a phantom fence swallowing prose below it.

### 2. `subprocess.run(..., check=False)` Bypass in `tools/check/scripts.py` (`python`, Line 227)

Unlike line 232 (which checks `ast.unparse(k.value) != "False"` for `shell=`), line 227 writes:
```python
if re.fullmatch(r"(subprocess|sp)\.(run|call)|os\.system", ast.unparse(call.func)) and not any(k.arg in ("check", None) for k in call.keywords):
    yield node.lineno, "status"
```
Evaluating `list(scripts.python('import subprocess\nsubprocess.run(["false"], check=False)\n'))` yields `[]` (`0` faults), contradicting lines 11–12.
