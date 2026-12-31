---
id: "FND-305312"
type: "finding"
title: "tools/check/scripts.py flat piped state across substitutions misses failing pipes and misflags tail/tee"
summary: "In tools/check/scripts.py (lines 84-100, 131, 157, 161), flat `piped` tracking across `'$)'` clobbers outer pipes on `cmd | tee \"$(a; b)\"`, leaks `piped` into unpiped `tail`/`tee`, and suppresses `pipe` on `x=$(cmd | tee ...)`."
authors: [95519094]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents:
    - tool: "claude-code"
      model: "claude-opus-5-6"
      role: "independent cross-vendor draft audit"
    - tool: "codex"
      model: "gpt-6.3-astra"
      role: "independent cross-vendor draft audit"
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-993028"
lease: "LSE-351213"
finding_type: "impl-bug"
claim: "In anthropics/crypto-notes@a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000011), tools/check/scripts.py (invoked by stage `text` in check.sh via tools/check/lib.sh:89 as part of Trusted Base T5 in SOUNDNESS.md:145) documents rule `pipe` (`a pipeline into tee or tail under set -e without pipefail`, line 8) and specifies `it finds these forms and no others` (line 18). However, commands() (lines 52-100) recursively yields inner command and process substitutions (`$(...)`, `<(...)`, `>(...)` at lines 93-95 and backticks at lines 85-86) inline *before* yielding the enclosing outer command, tagging any pending final inner command (`end < len(text)`) with synthetic operator `'$)'` (line 100), while shell() (lines 115-161) tracks pipeline state across that flattened stream using a single scalar boolean `piped = False` (line 131), excludes `after == '$)'` (`after not in ('|', '$)')`, line 157), and updates `piped = after in ('|', '|&') or piped and after == '$)'` (line 161). This causes three concrete `pipe` defects: (1) outer-pipeline false negative from state clobbering — `set -e; failing_cmd | tee \"$(cmd1; cmd2)\"` yields `('failing_cmd', '|'), ('cmd1', ';'), ('cmd2', '$)'), ('tee', '\\n')`, where inner `after == ';'` resets `piped = False` before `tee` is visited, hiding the outer pipeline failure; (2) unpiped outer-command false positive from state leakage — `set -e; tail -n 1 \"$(cmd1 | cmd2)\"` yields `('cmd1', '|'), ('cmd2', '$)'), ('tail', '\\n')`, where `piped and after == '$)'` leaks `piped = True` into the unpiped `tail` command and falsely fails `slips()` with `pipe` (unless suppressed with `# safe: REASON` per lines 17, 271); and (3) inner-pipeline false negative from `'$)'` suppression — `set -e; x=$(failing_cmd | tee log)` (and `trap 'failing_cmd | tee log' EXIT` via line 145) ends `tee` with `after == '$)'`, so line 157 suppresses `pipe` even though Bash executes `x=$(...)` without `pipefail` and gives the assignment exit status 0 from `tee`, silently swallowing `failing_cmd`'s nonzero exit status."
targets:
  - "CON-anthropic-000011-bitcoin-upgrade"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml row `low` ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): tools/check/scripts.py is a static verification lint in Trusted Base T5 (SOUNDNESS.md:27, 145) rather than consensus or cryptographic runtime code, and existing committed scripts in note 000011 pass under both the pinned and repaired lint. However, within scripts.py's documented failure-detection contract (lines 2, 8, 18), flattening nested substitutions into a single `piped` boolean and excluding `'$)'` causes deterministic false negatives where `set -e` shell scripts silently swallow nonzero pipeline exit codes into `tee`/`tail`, and deterministic false positives that reject valid unpiped `tail`/`tee` commands."
assumptions:
  - "Evaluated read-only against commit-pinned PIN-R4-anthropic-000011 (anthropics/crypto-notes@a9d52cd52f439085d5bcb306a8c318cd258878e9)."
  - "Shell scripts checked by tools/check/scripts.py run under Bash (`#!/usr/bin/env bash` or `.sh`) with `set -e` enabled, without `set -o pipefail` or `PIPESTATUS`, and without sourcing `check/lib.sh`."
evidence: "Read PIN-R4-anthropic-000011 tools/check/scripts.py (blob 3a386bf6ed19deddfabdf44746019187a8655f61, lines 1-20, 52-100, 115-161, 180-198, 254-283), tools/check/lib.sh (blob 3a2dff61275bf73200fcd8544234bd0830ab8f15, lines 21-24, 50-53, 86-90, 106-137), tools/check/record.py (blob fb0551082e885afc32415c9727984641861a05c4, lines 88-107, 130-160, 197-212), notes/000011-bitcoin-upgrade/check.sh (blob 7849a0ac28b438d1939de80b71abe000d78897b1, lines 8, 31-40, 46-58), and notes/000011-bitcoin-upgrade/SOUNDNESS.md (blob 60871da30204dc67b833796c51d3edaa14077cb8, lines 20-30, 140-148). Executed deterministic Python + Bash verification against pinned tools/check/scripts.py across two runs with byte-identical output: (1) controls `set -e; false | tee /dev/null` and `set -e; (false | tee /dev/null)` both emit `pipe`; (2) `set -e; false | tee \"$(true; printf %s /dev/null)\"` and `set -e; x=$(false | tee /dev/null)` both return `[]` from slips() while `bash -c` exits 0 (swallowing `false`) and exits 1 under `set -eo pipefail`; (3) unpiped `set -e; tail -n 1 \"$(printf %s /dev/null | cat)\"` falsely emits `pipe` even though `tail` has no incoming pipe and `set -e` already aborts when `tail` fails; and (4) the arity-preserving `fed` fix passes all 9 unit cases and reports 0 faults across all 338 files in PIN-R4-anthropic-000011."
evidence_receipts:
  - pin_index: 0
    method: "source"
    claim: "tools/check/scripts.py:8,18 defines `pipe` as `a pipeline into tee or tail under set -e without pipefail` and states `it finds these forms and no others`."
    result: "supports"
    limitations: "Read-only static audit of pinned tools/check/scripts.py."
  - pin_index: 1
    method: "source"
    claim: "commands() (tools/check/scripts.py:84-100) recursively yields inner `$(...)`, `<(...)`, `>(...)`, and backtick commands before the enclosing command, tagging a pending final inner command with `after = '$)'`."
    result: "supports"
    limitations: "Read-only static audit of pinned tools/check/scripts.py."
  - pin_index: 2
    method: "derivation"
    claim: "In shell() (lines 131,157,161), flat `piped` tracking and `'$)'` exclusion miss `false | tee \"$(true; printf %s /dev/null)\"` and `x=$(false | tee /dev/null)` (both exit 0 in Bash without `pipefail`) and misflag unpiped `tail -n 1 \"$(printf %s /dev/null | cat)\"`."
    result: "supports"
    limitations: "Verified twice in clean temporary directory against unmodified pinned tools/check/scripts.py and Bash."
  - pin_index: 5
    method: "source"
    claim: "Ancillary receipt for TASK-993028 notes: lib.sh:23 sets `covers=(.)` and record.py:88-107,130-141,159 hashes only note 000011 (`files`) and `tools/` (uncompared `tools`), omitting `../000006-faest` imported by bounds.py:22-25 and second.py:30-34."
    result: "supports"
    limitations: "Supports the TASK-993028 working notes only; read-only audit of check.sh, lib.sh, record.py, bounds.py, and second.py."
finder_confidence: 0.97
prior_art: "Checked all existing findings, graveyards, and open/closed PRs via GitHub PR search and Shrincs MCP `search` and `duplicate_check` (`duplicate: false`, highest Jaccard similarity 0.167). Disjoint from FND-187145 (bip-tapscript-c2 `OP_CHECKSIG OP_NOT` vector gap on `CON-anthropic-000011-bitcoin-upgrade`), FND-241270 (check.sh `one` incremental `--record` replay when `ONLY` is set after sibling note 000005 Lean edits), FND-243281 (check.sh missing-tool `INCOMPLETE` vs `FAIL` log tail detection), and parent GRV-173209 (spawning TASK-993028 on `scripts/bounds/` imports). Zero prior records examine `tools/check/scripts.py`'s `commands()`/`shell()` pipeline state machine."
pins:
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/scripts.py"
    blob: "3a386bf6ed19deddfabdf44746019187a8655f61"
    lines: "1-19"
    symbol: "module docstring defining `pipe` rule and exact syntactic form contract"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/scripts.py#L1-L19"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/scripts.py"
    blob: "3a386bf6ed19deddfabdf44746019187a8655f61"
    lines: "52-100"
    symbol: "commands() yielding inner substitutions before outer command with `'$)'`"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/scripts.py#L52-L100"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/scripts.py"
    blob: "3a386bf6ed19deddfabdf44746019187a8655f61"
    lines: "115-161"
    symbol: "shell() tracking flat boolean `piped` across `'$)'` boundaries"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/scripts.py#L115-L161"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/lib.sh"
    blob: "3a2dff61275bf73200fcd8544234bd0830ab8f15"
    lines: "21-24"
    symbol: "default `covers=(.)` record file coverage root"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/lib.sh#L21-L24"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/lib.sh"
    blob: "3a2dff61275bf73200fcd8544234bd0830ab8f15"
    lines: "86-90"
    symbol: "text() stage wrapper invoking `tools/check/scripts.py`"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/lib.sh#L86-L90"
  - pin: "PIN-R4-anthropic-000011"
    path: "tools/check/record.py"
    blob: "fb0551082e885afc32415c9727984641861a05c4"
    lines: "88-107"
    symbol: "files() scoping hashed paths to `notes/000011-bitcoin-upgrade` (ancillary TASK-993028 note)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/tools/check/record.py#L88-L107"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/check.sh"
    blob: "7849a0ac28b438d1939de80b71abe000d78897b1"
    lines: "31-40"
    symbol: "quick() running `stage text python3 text`, `tests/short`, and `records`"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/check.sh#L31-L40"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/SOUNDNESS.md"
    blob: "60871da30204dc67b833796c51d3edaa14077cb8"
    lines: "140-146"
    symbol: "Trusted Base T5 including the shared `tools/` verification harness"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/SOUNDNESS.md#L140-L146"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/bounds/bounds.py"
    blob: "769d595925b36a89f3f036a2b6829dbe42ccee80"
    lines: "22-26"
    symbol: "NOTE_000006 cross-note import in bounds.py (ancillary TASK-993028 note)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/bounds/bounds.py#L22-L26"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/bounds/second.py"
    blob: "b676aded79030efe14064db690a4c38522f34009"
    lines: "29-35"
    symbol: "NOTE_000006 cross-note import in second.py (ancillary TASK-993028 note)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/bounds/second.py#L29-L35"
links:
  - type: "about"
    target: "CON-anthropic-000011-bitcoin-upgrade"
  - type: "cites"
    target: "FND-187145"
    note: "Prior finding on CON-anthropic-000011-bitcoin-upgrade covering bip-tapscript-c2 OP_NOT test vectors; disjoint from tools/check/scripts.py static shell analysis."
  - type: "cites"
    target: "GRV-173209"
    note: "Parent graveyard record spawning TASK-993028 (LEAD-auto-GRV-173209-2) on note 000011 check.sh and bounds script dependencies."
  - type: "cites"
    target: "FND-241270"
    note: "Covers check.sh incremental `--record` replay with `ONLY` set after sibling note 000005 Lean edits; does not cover `tools/check/scripts.py` pipeline analysis."
  - type: "cites"
    target: "FND-243281"
    note: "Covers missing-tool `INCOMPLETE` vs `FAIL` log tail classification in check.sh; disjoint from `tools/check/scripts.py`."
---

# tools/check/scripts.py flat piped state across substitutions misses failing pipes and misflags tail/tee

## What the text says

In note 000011, `check.sh` (line 32) runs stage `text` via `tools/check/lib.sh` (line 89), executing `tools/check/scripts.py` as part of the shared verification harness in `SOUNDNESS.md` (lines 27 and 145). The docstring of `tools/check/scripts.py` (lines 8 and 18) defines rule `pipe` as `"a pipeline into tee or tail under set -e without pipefail"` and states `"it finds these forms and no others"`.

## The issue

This issue is in `tools/check/scripts.py` rather than SHRINCS itself. In `commands()` (lines 84–100), inner substitutions (`$(...)`, `<(...)`, `>(...)`, and unquoted backticks) are yielded inline before their outer command, tagging a pending final inner command with `"$)"`. In `shell()` (lines 131, 157, and 161), one flat boolean `piped` tracks pipelines across all levels while excluding `"$)"` on line 157 and carrying `piped` across `"$)"` on line 161. Consequently, an inner `;` clobbers outer pipelines (`failing_cmd | tee "$(cmd1; cmd2)"`), an inner `|` leaks into unpiped outer commands (`tail -n 1 "$(cmd1 | cmd2)"`), and `"$)"` suppresses `pipe` on `x=$(failing_cmd | tee log)`.

## Does it matter

Low severity. `scripts.py` is a static verification tool rather than runtime consensus or cryptographic code, and note 000011's committed scripts pass. However, in both missed forms Bash returns zero under `set -e` without `pipefail` (hiding nonzero upstream exit statuses), while the leaked-state form rejects valid unpiped scripts unless silenced with `# safe: REASON`.

## What would fix it

In `tools/check/scripts.py` (lines 52–100 and 115–161), keep `commands()` yielding 3-tuples, track `piped = False` locally per `commands()` call, record piped `start` offsets in an optional `fed` set passed through recursive calls, and check `at in fed` with `after != "|"` on line 157.

## Words I introduce

None.

## Detailed Technical Analysis

In `tools/check/scripts.py`, `commands(text, at=0, end=None)` (`lines 52–100`) parses simple commands and recursively flattens unquoted backticks (`lines 85–86`) and command/process substitutions (`$(...)`, `<(...)`, `>(...)` at `lines 93–95`) **before** appending the word to `words` and yielding the enclosing outer command. Whenever pending `words` remain at the end of a bounded recursive slice (`end < len(text)`), `line 100` emits `"$)"` as the trailing operator:

```python
                elif text[at] == "`":
                    at, bare = text.find("`", at + 1) % (len(text) + 1) + 1, True
                    yield from commands(text, here + 1, at - 1)
...
                if text[here] in '$"<>':
                    while inner := re.compile(r"(?<!\\)[$<>]\((?!\()").search(text, here, at):
                        here = closing(text, inner.end(), ")")
                        yield from commands(text, inner.end(), here - 1)
            if not words:
                start = first
            words.append((text[first:at], bare, first))
    if words:
        yield start, words, "$)" if end < len(text) else "\n"
```

`shell(text, options="")` (`lines 115–161`) then iterates over `found = list(commands(text))` using a single scalar boolean `piped = False` (`line 131`):

```python
        runs = len(text) - 1 if not stops and text.count("{", 0, at) > text.count("}", 0, at) else at  # a function runs later
        if on(runs, "e", "errexit") and piped and name in ("tee", "tail") and after not in ("|", "$)") and not on(runs, "$^", "pipefail") and "PIPESTATUS" not in text:
            yield at, "pipe"
        if "=" not in name and late(" ".join(w for w, *_ in words if w[0] != "'")):
            yield at, "status"
        piped = after in ("|", "|&") or piped and after == "$)"
```

Because `line 161` attempts to carry outer pipeline state across single-command substitutions (`or piped and after == "$)"`) using one flat boolean rather than per-scope state—while `line 157` unconditionally excludes `after == "$)"`—three distinct defects arise:

1. **Outer-pipeline false negative from `piped` state clobbering (`failing_cmd | tee "$(cmd1; cmd2)"`):**
   - For `set -e` followed by `false | tee "$(true; printf %s /dev/null)"`, `commands()` yields `('false', '|')` (`piped -> True`), then inner `('true', ';')` (`piped -> False` at `line 161` because `after == ";"`) and `('printf', '$)')` (`piped` stays `False`), and finally outer `('tee', '\n')`.
   - By the time `shell()` visits the outer `tee`, `piped` has been clobbered to `False` by the inner `;`, so `slips()` returns `[]` and misses the top-level `false | tee ...` pipeline (which exits `0` in Bash without `pipefail`, swallowing `false`'s nonzero status, and aborts nonzero once `set -eo pipefail` is enabled).
2. **Unpiped outer-command false positive from `piped` state leakage (`tail -n 1 "$(cmd1 | cmd2)"`):**
   - For `set -e` followed by `tail -n 1 "$(printf %s /dev/null | cat)"`, `commands()` yields inner `('printf', '|')` (`piped -> True`), inner `('cat', '$)')` (`line 161` preserves `piped = True` via `or piped and after == "$)"`), and then outer `('tail', '\n')`.
   - Even though `tail` has no incoming pipeline (and `set -e` already terminates the script nonzero whenever `tail` fails), `shell()` sees the leaked `piped == True` and falsely emits `"pipe"`, causing `scripts.py` to exit `1` in violation of `line 18` (`"it finds these forms and no others"`) unless suppressed with an unneeded `# safe: REASON` comment (`lines 17, 271`).
3. **Inner-pipeline false negative from `"$)"` exclusion (`x=$(failing_cmd | tee ...)` and `trap 'failing_cmd | tee ...' EXIT`):**
   - For `set -e` followed by `x=$(false | tee /dev/null)` (or a single-quoted `trap 'false | tee /dev/null' EXIT` expanded via `commands(text, ..., end)` at `line 145`), `commands()` yields `('false', '|')` (`piped -> True`) and `('tee', '$)')`.
   - At `line 157`, `after not in ("|", "$)")` evaluates to `False` because `after == "$)"`, suppressing `"pipe"` (`slips()` returns `[]`). Yet in Bash, a simple assignment `x=$(...)` takes the exit status of the command substitution, which inherits the absence of `pipefail` (`0` from `tee`), silently swallowing `false`'s nonzero status under `set -e` while aborting nonzero under `set -eo pipefail`. By contrast, a parenthesized subshell `(false | tee /dev/null)` yields `after == ")"` (`line 65`) and *is* flagged with `"pipe"`.

### Deterministic Reproduction

Running the following Python + Bash harness (with `tools/check` on `sys.path` so `scripts.py` and its sibling `record.py` import cleanly) against the unmodified pinned `tools/check/scripts.py` (`blob 3a386bf6ed19deddfabdf44746019187a8655f61`) reproduces both controls and all three defects identically across repeated runs:

```python
import subprocess, tempfile
from pathlib import Path
import scripts  # tools/check/scripts.py @ a9d52cd52f439085d5bcb306a8c318cd258878e9

CASES = [
    ("control_top_level_pipe", "#!/usr/bin/env bash\nset -e\nfalse | tee /dev/null\n",
     "pipefail_rc", "set -eo pipefail\nfalse | tee /dev/null\n"),
    ("control_subshell_pipe", "#!/usr/bin/env bash\nset -e\n(false | tee /dev/null)\n",
     "pipefail_rc", "set -eo pipefail\n(false | tee /dev/null)\n"),
    ("fn1_cmdsub_assignment_pipe", "#!/usr/bin/env bash\nset -e\nx=$(false | tee /dev/null)\n",
     "pipefail_rc", "set -eo pipefail\nx=$(false | tee /dev/null)\n"),
    ("fn2_outer_pipe_multicmd_arg", '#!/usr/bin/env bash\nset -e\nfalse | tee "$(true; printf %s /dev/null)"\n',
     "pipefail_rc", 'set -eo pipefail\nfalse | tee "$(true; printf %s /dev/null)"\n'),
    ("fp3_unpiped_tail_with_piped_arg", '#!/usr/bin/env bash\nset -e\ntail -n 1 "$(printf %s /dev/null | cat)"\n',
     "failing_tail_errexit_rc", 'set -e\ntail -n 1 "$(printf %s /nonexistent_path_3a386bf6 | cat)" 2>/dev/null\n'),
]

with tempfile.TemporaryDirectory() as tmp:
    for label, text, cmp_kind, cmp_bash in CASES:
        p = Path(tmp) / f"{label}.sh"
        p.write_text(text)
        stream = [(w[0][0], after) for _, w, after in scripts.commands(text)]
        normalized_slips = [s.split(": ", 1)[1] for s in scripts.slips(str(p))]
        rc0 = subprocess.run(["bash", "-c", text], capture_output=True).returncode
        rc1 = subprocess.run(["bash", "-c", cmp_bash], capture_output=True).returncode
        print(f"{label}: stream={stream} slips={normalized_slips} bash_rc={rc0} {cmp_kind}={rc1}")
```

Observed output:

```text
control_top_level_pipe: stream=[('set', '\n'), ('false', '|'), ('tee', '\n')] slips=['pipe: false | tee /dev/null'] bash_rc=0 pipefail_rc=1
control_subshell_pipe: stream=[('set', '\n'), ('false', '|'), ('tee', ')')] slips=['pipe: (false | tee /dev/null)'] bash_rc=0 pipefail_rc=1
fn1_cmdsub_assignment_pipe: stream=[('set', '\n'), ('false', '|'), ('tee', '$)'), ('x=$(false | tee /dev/null)', '\n')] slips=[] bash_rc=0 pipefail_rc=1
fn2_outer_pipe_multicmd_arg: stream=[('set', '\n'), ('false', '|'), ('true', ';'), ('printf', '$)'), ('tee', '\n')] slips=[] bash_rc=0 pipefail_rc=1
fp3_unpiped_tail_with_piped_arg: stream=[('set', '\n'), ('printf', '|'), ('cat', '$)'), ('tail', '\n')] slips=['pipe: tail -n 1 "$(printf %s /dev/null | cat)"'] bash_rc=0 failing_tail_errexit_rc=1
```

### Verified Arity-Preserving Fix

Because `shell()` (`lines 118, 123, 126, 128, 132`) and `make()` (`lines 182, 185, 192`) unpack 3-tuples `(at, words, after)` from `commands()`, the drop-in fix preserves `commands()`'s 3-tuple yield and records piped command start offsets in an optional `fed` set while maintaining a per-invocation `piped = False` boolean (updating `piped` only when `words or m[0] in ("|", "|&")` so multiline `false |\n tee x` and `false | (tee x)` continue to flag `tee`):

```python
def commands(text, at=0, end=None, fed=None):
    end, words, start, documents, piped = len(text) if end is None else min(end, len(text)), [], at, [], False
    ...
        elif m := re.compile(r"&&|\|\||\|&|;;&?|&(?!>)|[\n;|()]").match(text, at):
            if words:
                if piped and fed is not None:
                    fed.add(start)
                yield start, words, m[0]
            if words or m[0] in ("|", "|&"):
                piped = m[0] in ("|", "|&")
            words, at = [], m.end()
    ...
    # pass fed to recursive commands(..., fed) calls at lines 86, 95, and trap expansion at line 145
    if words:
        if piped and fed is not None:
            fed.add(start)
        yield start, words, "$)" if end < len(text) else "\n"
```

And in `shell()`: initialize `fed = set(); found = list(commands(text, fed=fed))`, remove lines `131` and `161`, and check:

```python
if on(runs, "e", "errexit") and at in fed and name in ("tee", "tail") and after != "|" and not on(runs, "$^", "pipefail") and "PIPESTATUS" not in text:
    yield at, "pipe"
```

Testing this patch against all 338 files in `PIN-R4-anthropic-000011` (`notes/000011-bitcoin-upgrade` and `tools/check`) confirms zero regressions (`0` faults on committed files) while passing all controls (`false | tee`, `(false | tee)`, `false |\n tee`, `false | (tee)`, `false | echo "$(tail ...)"`) and fixing all three defects above plus `trap 'false | tee ...' EXIT`.

## Working notes on TASK-993028 (`LEAD-auto-GRV-173209-2`)

- Directly answering `LEAD-auto-GRV-173209-2` (ancillary to the `scripts.py` defect above): **no**, the recorded `files` digest in note `000011`'s `results/check-quick.txt` and `results/check-full.txt` (`files: <hash> .`) does **not** hash the sibling `../000006-faest` Python modules (`parameters.py`, `rom.py`, `qrom.py`, `specification.py`) imported via `NOTE_000006` (`"../../../000006-faest"`) by `notes/000011-bitcoin-upgrade/scripts/bounds/bounds.py` (`lines 22–25`), `scripts/bounds/second.py` (`lines 30–34`), and `scripts/naest/quantum.py` (`lines 20–23`).
- In `tools/check/lib.sh` (`line 23`), the default coverage array is `covers=(.)`, which `notes/000011-bitcoin-upgrade/check.sh` does not override. When recording (`lib.sh:111, 126`), `record.py` computes `record.digest(["."])` (`record.py:130–141`), where `record.files(["."])` (`record.py:88–107`) scopes `git ls-files -zo --exclude-per-directory=.gitignore` to `top = notes/000011-bitcoin-upgrade`, enumerating all non-ignored files outside `BUILT` inside note `000011` (and omitting `TEXT`-suffixed prose/figures and `results/` unless explicitly named, `lines 131–133`), while `setting()` (`record.py:159`) hashes `../../tools` into the `tools:` header line, which `record.py check` (`record.py:201–208`) does not compare.
- Operational boundary (cf. `FND-241270` on sibling note `000005` Lean imports): during a fresh `./check.sh quick` or `./check.sh full` run without `ONLY`, `stage tests/short` (`check.sh:33–35`, running `bounds/second` and `naest/quantum`) and `stage tests/long` (`check.sh:54–55`, running `bounds/bounds` in `full` only) execute those scripts via `scripts/run.sh` and diff their stdout against the committed `.out` files inside note `000011`, so any edit in `../000006-faest` that alters their printed figures fails `tests/short` or `tests/long` directly. However, during incremental `--record` accumulation with `ONLY` set to a stage pattern excluding `tests/*` (`lib.sh:50–52, 129`), `record.py here` sees note `000011`'s `files: <hash> .` unchanged and carries over `PASS tests/short (earlier run)` / `PASS tests/long (earlier run)` without re-running `bounds.py`, `second.py`, or `quantum.py`.
