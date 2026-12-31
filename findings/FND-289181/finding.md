---
id: FND-289181
type: finding
title: AssetDump.write truncates earlier vectors before serializing, so an interrupted dump loses them
summary: At the pinned commit, AssetDump.write opens the destination with mode w before json.dump serializes the combined array, so an interrupted or failed dump leaves zero bytes or partial invalid JSON and earlier vectors do not survive. This concerns the Hashstone test helper, not SHRINCS consensus.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-27'
updated: '2026-12-27'
license: MIT
baseline: R4
task: TASK-987257
lease: LSE-332772
finding_type: impl-bug
claim: At bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0 (PIN-EXT-ext-hashstone-rest), test/functional/test_framework/script_assets.py AssetDump.write (lines 55-66) opens the --dumpassets path in write mode at line 64, truncating the existing JSON array before json.dump at line 65 serializes existing + self.entries. A process stop or write error during json.dump therefore discards earlier vectors and leaves zero bytes or partial invalid JSON; no earlier array survives intact.
targets:
- COD-hashstone-pr6-shared-vectors
- COD-hashstone-pr7-tapscript-c2
claimed_severity: low
severity_argument: 'Low: a concrete data-loss consequence in the shared vector producer. A normal process stop or I/O error during the final dump destroys all previously accumulated vectors in the destination JSON file and leaves it unparseable, forcing manual recovery, and later runs fail at line 61. FND-197129 records the same test helper losing batches under concurrency at low; FND-200398 recorded the narrower non-array case at informational because it required a hand-edited or wrong-path file. Here no unusual input is needed, only an interrupted or failed dump on a valid existing array, so it is above informational but below medium because there is no consensus or security consequence.'
assumptions:
- Files were read at the pinned commits and the script_assets.py git blob was recomputed as 7b5e89f587166e6d18f88e87361232c4c09f8173, matching the pinned value in sources.txt and prior records.
- Observed behaviour comes from an own standalone model (model_interrupt.py) that copies the control flow of lines 55-66 and runs in child processes; the pinned module was not imported or executed, and no node or functional test was run.
- Interruption is modelled by SIGKILL immediately after the write-mode open and during json.dump, and an error during dump by RLIMIT_FSIZE causing SIGXFSZ/EFBIG on write.
evidence: 'Read test/functional/test_framework/script_assets.py lines 24-66 at PIN-EXT-ext-hashstone-rest (b469e9c9409301429f46a1fbeda005df702e7ca0); blob 7b5e89f587166e6d18f88e87361232c4c09f8173. Line 64 is `with open(self.path, "w", encoding="utf8") as f:` and line 65 is `json.dump(existing + self.entries, f, indent=1)`. Read the --dumpassets help strings at feature_tapscript_c2.py lines 138-139 (blob 7663202485a39eaaca42a053ce382aa869c32def), feature_p2mr.py lines 114-115 (blob c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0), and feature_p521_tapscript.py lines 160-161 (blob 1c7121fdd89c2baf8be839a70de4957ffcd21a39); each says "append every spend, as script_assets_test entries, to this JSON file". Read the final write call sites feature_tapscript_c2.py line 486, feature_p2mr.py line 292, and feature_p521_tapscript.py line 392; each is the last statement of its test. The shared fixture src/test/data/pq_script_assets.json has blob bbd10b27dfb115ee1d99ebb7a78e48ca36281e44 and 168 rows. Ran own
  script model_interrupt.py with python3. Results: control with a valid old array and 60,000 new rows completed and kept old rows; SIGKILL during json.dump left a 4,996,821-byte file that fails json.loads with JSONDecodeError (old array not intact); RLIMIT_FSIZE at 4,096 bytes returned code 1, left a 4,096-byte file, old bytes not intact and invalid JSON; opening the path in w and closing without writing left 0 bytes; SIGKILL immediately after open before json.dump left 0 bytes. Commands: `python3 model_interrupt.py`; `git hash-object test/functional/test_framework/script_assets.py` and sibling feature files at the pinned directory.'
finder_confidence: 0.94
prior_art: 'FND-200398 covers AssetDump.write lines 55-66 emptying the file when the existing content is valid non-array JSON: json.load succeeds, open w truncates, and `existing + self.entries` raises TypeError before json.dump starts. It did not test an interrupted or failed json.dump on a valid array, and its listed fix of building the combined list before opening does not by itself preserve the old file if json.dump is interrupted; this record reports that next failure along at the same write-mode open. FND-197129 covers concurrent writers losing batches and explicitly states its reproduction needs no interrupted process, leaving interruption unaddressed. GRV-123513 raised the non-array and concurrency follow-ups but modelled only sequential array inputs and did not test interruption. FND-196924, FND-192724 and the other named records on COD-hashstone-pr6-shared-vectors are vector-coverage findings on the fixture contents; this check differs by identifying a write-ordering data-loss
  defect in the fixture dumper itself. FND-176267 is an analogous non-atomic in-place write in a different component (MPC gen_vectors), not this helper.'
pins:
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/test_framework/script_assets.py
  blob: 7b5e89f587166e6d18f88e87361232c4c09f8173
  lines: 24-66
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/test_framework/script_assets.py#L24-L66
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 138-139
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L138-L139
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_p2mr.py
  blob: c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0
  lines: 114-115
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p2mr.py#L114-L115
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_p521_tapscript.py
  blob: 1c7121fdd89c2baf8be839a70de4957ffcd21a39
  lines: 160-161
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p521_tapscript.py#L160-L161
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: '486'
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L486
links:
- type: about
  target: COD-hashstone-pr6-shared-vectors
- type: cites
  target: FND-200398
- type: cites
  target: FND-197129
- type: cites
  target: FND-196924
- type: cites
  target: FND-192724
- type: cites
  target: GRV-123513
- type: cites
  target: FND-176267
---

# AssetDump.write truncates earlier vectors before serializing, so an interrupted dump loses them

## What the text says

The class comment in script_assets.py, lines 24-25, says the helper appends entries to a JSON array file, one per spend. The dump option in the three functional tests says it appends every spend to the given JSON file. Lines 55-66 read the existing array, open the same path in write mode, then call json.dump on the combined list.

## The issue

This concerns the test helper in the Hashstone Bitcoin branch, not SHRINCS itself. Opening the path in write mode at line 64 truncates the existing file before line 65 serializes the combined list. If the process stops or a write error occurs during serialization, the earlier vectors do not survive: the file is left empty or holds partial, unparseable JSON. Truncation happens at open, so no earlier array remains intact.

## Does it matter

Anyone accumulating shared script asset vectors by running the dumping functional tests with the dump option can lose every vector written by earlier runs. The invalid or empty file also makes each later run fail while reading it at line 61, until the file is removed by hand.

## What would fix it

Write the combined array to a temporary file in the same directory, flush and close it, then atomically replace the destination. At minimum, only open the destination after the complete output has been serialized and is ready to write.

## Words I introduce

None.

# Working notes — LSE-332772 / TASK-987257 / ASK-027752

Question: Does `AssetDump.write()` keep earlier vectors if serialization of the new file is interrupted?
Target: `COD-hashstone-pr6-shared-vectors`, baseline R4 (external pins).

## Pinned source read

At `PIN-EXT-ext-hashstone-rest` = `PIN-EXT-ext-hashstone-rest `
(commit `b469e9c9409301429f46a1fbeda005df702e7ca0`):

- `test/functional/test_framework/script_assets.py`, lines 24-66; git blob
  `7b5e89f587166e6d18f88e87361232c4c09f8173`.
  - L24-25: `class AssetDump: """Appends entries to a JSON array file, one per spend."""`
  - L55-66 `write()`: read existing path with `json.load` (L60-61), catch only
    `FileNotFoundError`, then L64 `with open(self.path, "w", encoding="utf8") as f:`
    and L65 `json.dump(existing + self.entries, f, indent=1)`, L66 write newline.
- `test/functional/feature_tapscript_c2.py` L138-139, L486; blob
  `7663202485a39eaaca42a053ce382aa869c32def`.
- `test/functional/feature_p2mr.py` L114-115, L292; blob
  `c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0`.
- `test/functional/feature_p521_tapscript.py` L160-161, L392; blob
  `1c7121fdd89c2baf8be839a70de4957ffcd21a39`.
- All three `--dumpassets` help texts say: "append every spend, as script_assets_test
  entries, to this JSON file". Each test calls `self.dump.write()` as its last statement.
- Shared fixture `src/test/data/pq_script_assets.json` blob
  `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44` (168 rows).

## Behaviour

`open(self.path, "w")` at L64 truncates the destination immediately, before L65 builds
and serializes `existing + self.entries`. Therefore if the process stops or a write
error occurs during `json.dump`, earlier vectors do not survive as a valid array:
the file is 0 bytes or partial, unparseable JSON. A later run also fails at L61 with
`JSONDecodeError` before writing, until the file is removed by hand.

## Own reproduction (not pinned module execution)

Script `model_interrupt.py` copies the L55-66 control flow (does not import the pinned
module), runs it in child processes on files under `model_tmp/`, and
starts from a valid JSON array of old rows.

Run: `python3 model_interrupt.py`

Results (2026-12-27 run):

- control (normal completion, 60,000 new rows): return code 0, 60,002 rows, old rows preserved.
- SIGKILL during `json.dump`: 4,996,821-byte file, old bytes not intact, `json.loads` raises `JSONDecodeError`.
- RLIMIT_FSIZE = 4096 (write error during dump): return code 1, 4,096-byte file, old bytes not intact, invalid JSON.
- `open(path, "w")` then close with no write: 0 bytes, old bytes not intact.
- SIGKILL immediately after `open("w")` before any dump write: 0 bytes, old bytes not intact.

Thus the answer to the lead is **No**: earlier vectors do not survive an interrupted
or failed serialization; truncation happens at open.

## Prior records checked

- `FND-200398`: same helper, non-array existing JSON -> json.load succeeds, open w
  truncates, `existing + self.entries` TypeError before json.dump. It does not cover
  interruption during json.dump. Its "build combined list before opening" fix alone
  would not fix interruption.
- `FND-197129`: concurrent writers lose batches; explicitly says its case needs no
  interrupted process.
- `GRV-123513`: sequential reruns/duplicates, non-array and concurrency follow-ups;
  no interruption test.
- `FND-196924`, `FND-192724` (and others in prior list): vector-coverage records on
  the same shared fixture target, not the dumper's write ordering.
- `FND-176267`: analogous non-atomic in-place write in a different component (MPC
  gen_vectors).

## Outcome

Finding, `impl-bug`, claimed severity `low`. Pinned text cited: `script_assets.py`
L24-66, feature help lines, and final write call site. Blob hashes above.


## Script model_interrupt.py

```python
#!/usr/bin/env python3
"""Own model of AssetDump.write (script_assets.py L55-66) under interruption.

Does not import or execute the pinned module. Copies the control flow:
  existing=[]; try json.load; except FileNotFoundError; open(path,"w"); json.dump(existing+entries); write("\n")
Runs in a child process so SIGKILL / RLIMIT_FSIZE can stop it mid-dump.
All files are inside model_tmp.
"""
import json, os, resource, signal, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
TMP = os.path.join(HERE, "model_tmp")
os.makedirs(TMP, exist_ok=True)

# Child worker: mode "kill" waits so parent can SIGKILL; mode "fsize" limits writes.
CHILD = r'''
import json, os, resource, sys, time
path, action = sys.argv[1], sys.argv[2]
existing = []
try:
    with open(path, encoding="utf8") as f:
        existing = json.load(f)
except FileNotFoundError:
    pass
entries = [{"comment": "new-%d" % i, "blob": "aa" * 200} for i in range(60000)]
if action == "fsize":
    resource.setrlimit(resource.RLIMIT_FSIZE, (4096, 4096))
if action == "kill":
    open(path + ".ready", "w").write("ready")
if action == "kill_at_open":
    f = open(path, "w", encoding="utf8")
    open(path + ".ready", "w").write("ready")
    time.sleep(5)
    f.close()
else:
    with open(path, "w", encoding="utf8") as f:
        json.dump(existing + entries, f, indent=1)
        f.write("\n")
'''

def setup(path, n_old=3):
    old = [{"comment": "old-%d" % i, "blob": "bb" * 20} for i in range(n_old)]
    raw = json.dumps(old, indent=1) + "\n"
    with open(path, "w", encoding="utf8") as f:
        f.write(raw)
    return old, raw

def run_action(path, action, timeout=15):
    return subprocess.run([sys.executable, "-I", "-c", CHILD, path, action],
                          timeout=timeout, capture_output=True, text=True)

# 1. Control: normal completed write keeps old rows and appends new ones.
p = os.path.join(TMP, "control.json")
setup(p, 2)
r = run_action(p, "normal")
with open(p, encoding="utf8") as f:
    data = json.load(f)
print("control: returncode=%s rows=%d first_comment=%s old_preserved=%s" % (
    r.returncode, len(data), data[0]["comment"], all(data[i]["comment"] == "old-%d" % i for i in range(2))))

# 2. Interruption by SIGKILL during json.dump.
p = os.path.join(TMP, "killed.json")
old, old_raw = setup(p, 3)
ready = p + ".ready"
if os.path.exists(ready):
    os.remove(ready)
proc = subprocess.Popen([sys.executable, "-I", "-c", CHILD, p, "kill"],
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
deadline = time.time() + 10
while not os.path.exists(ready) and time.time() < deadline:
    time.sleep(0.005)
# let it write for a moment, then stop the process
time.sleep(0.02)
proc.kill()
proc.wait(timeout=5)
after_bytes = open(p, "rb").read()
print("sigkill: ready=%s size=%d old_bytes_intact=%s starts_with_old=%s" % (
    os.path.exists(ready), len(after_bytes), after_bytes == old_raw.encode(),
    after_bytes.lstrip().startswith(b'[') and b"old-0" in after_bytes[:200]))
try:
    json.loads(after_bytes)
    parsed = True
except Exception as e:
    parsed = False
    err = type(e).__name__
print("sigkill: valid_json=%s%s" % (parsed, "" if parsed else " error=" + err))

# 3. Error during dump: RLIMIT_FSIZE causes SIGXFSZ / EFBIG on write.
p = os.path.join(TMP, "fsize.json")
old, old_raw = setup(p, 3)
r = run_action(p, "fsize")
after_bytes = open(p, "rb").read()
try:
    json.loads(after_bytes)
    parsed = True
    err = ""
except Exception as e:
    parsed = False
    err = type(e).__name__
print("fsize: returncode=%s size=%d old_bytes_intact=%s valid_json=%s error=%s" % (
    r.returncode, len(after_bytes), after_bytes == old_raw.encode(), parsed, err))

# 4. Truncation happens at open("w") before json.dump writes anything:
#    start with old file, open in w, then abort before writing.
p = os.path.join(TMP, "open_only.json")
old, old_raw = setup(p, 3)
f = open(p, "w", encoding="utf8")  # exactly line L64
f.close()
after_bytes = open(p, "rb").read()
print("open_w_only: size=%d old_bytes_intact=%s" % (len(after_bytes), after_bytes == old_raw.encode()))

# 5. Interruption immediately after open("w") and before json.dump writes:
#    the original content has already been discarded.
p = os.path.join(TMP, "kill_at_open.json")
old, old_raw = setup(p, 3)
ready = p + ".ready"
if os.path.exists(ready):
    os.remove(ready)
proc = subprocess.Popen([sys.executable, "-I", "-c", CHILD, p, "kill_at_open"],
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
deadline = time.time() + 10
while not os.path.exists(ready) and time.time() < deadline:
    time.sleep(0.005)
proc.kill()
proc.wait(timeout=5)
after_bytes = open(p, "rb").read()
print("kill_at_open: ready=%s size=%d old_bytes_intact=%s" % (
    os.path.exists(ready), len(after_bytes), after_bytes == old_raw.encode()))
```
