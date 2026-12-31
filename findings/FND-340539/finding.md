---
id: FND-340539
type: finding
title: demo.py next_block treats JSON true and numeric 1 as the same height
summary: Yes. json.loads returns True for JSON true and 1 for numeric 1, and Python bool subclasses int so True == 1. With no type check at contrib/p2mr/demo.py lines 67-81, a wrapper reply sequence of true and 1 keeps the equality wait true, so next_block() keeps polling even though true is not a height.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-1000394
lease: LSE-390583
finding_type: impl-bug
claim: In contrib/p2mr/demo.py lines 67-81, next_block() compares getblockcount replies without any type check; because JSON true decodes to Python True, numeric 1 decodes to int 1, and bool subclasses int so True == 1, the equality wait treats a boolean reply and the integer height 1 as the same height and keeps polling instead of rejecting the non-numeric reply.
targets:
- COD-net-node-p2mr-contrib-demo
claimed_severity: low
severity_argument: 'Policy/severity.yaml low row: a deviation in the standalone contrib demonstration script with no plausible path to a broken consensus, signature or key property. The concrete consequence is that a --cli wrapper returning JSON true and later numeric 1 (or the reverse) makes next_block() keep polling at an unchanged height with no error; if the replies never change numeric value, it waits indefinitely. The trigger needs a wrapper that returns a boolean where the node itself returns a number (src/rpc/blockchain.cpp line 298 declares RPCResult::Type::NUM and line 307 returns the integer chain height).'
assumptions:
- The command named by --cli is a wrapper or proxy that can return JSON true for getblockcount where the node's own RPC returns a number (src/rpc/blockchain.cpp lines 290-309).
- 'Python follows standard json.loads and equality semantics: json.loads(''true'') is True (bool), True == 1 is True, and isinstance(True, int) is True. Verified on the local Python 3 runtime by check_bool_height.py.'
- Static reading of the pinned files plus a standalone model of cli() and next_block(); no node, wallet, bitcoin-cli or demo.py was executed.
evidence: 'Read contrib/p2mr/demo.py at PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), git blob b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91: docstring L15-16 promises a wait for a block between steps; cli() L67-74 returns json.loads(out.stdout) with text fallback only on JSONDecodeError; next_block() L76-81 saves height = cli(''getblockcount'') at L77 and loops while cli(''getblockcount'') == height at L80-81 with no isinstance/type check anywhere in the file; calls at L124 and L142. Read src/rpc/blockchain.cpp at the same commit, blob 4a38e20869ca21293f7144323812c437bd57dd5d, L290-309: getblockcount declares RPCResult::Type::NUM (L298) and returns chainman.ActiveChain().Height() (L307). Ran python3 check_bool_height.py, which asserts the L77/L80 text and models L67-81: json.loads(''true'') -> True type=bool; json.loads(''1'') -> 1 type=int; True == 1 and 1 == True are True; isinstance(True, int) is True; sequence [True,1,1,2] and [1,True,True,2] both keep
  waiting through the 1/True replies and return only at 2; [True,1,1,...] and [1,True,True,...] remain polling; contrast [100,''100''] returns immediately after one comparison.'
finder_confidence: 0.85
prior_art: 'FND-287823 (accepted, low) reports that contrib/p2mr/demo.py lines 67-81 never check that getblockcount returned a number, and illustrates the opposite consequence: a numeric 100 followed by the text ''100'' compares unequal, so next_block() returns at once at an unchanged height. It does not mention JSON true, the bool/int subclass equality True == 1, or the consequence that equality across those types keeps the loop waiting. This record adds that concrete trigger at the same missing type check. FND-270811 covers a lowering reorg, FND-330047 a late height read, FND-333369 an unconditional --mine-cmd run after an early block, and FND-006092/FND-330080 unbounded waiting when --mine-cmd exits without advancing; none covers boolean versus numeric replies.'
pins:
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 67-81
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L67-L81
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 15-16
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L15-L16
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 123-142
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L123-L142
- pin: PIN-R4-net-node
  path: src/rpc/blockchain.cpp
  blob: 4a38e20869ca21293f7144323812c437bd57dd5d
  lines: 290-309
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/rpc/blockchain.cpp#L290-L309
links:
- type: about
  target: COD-net-node-p2mr-contrib-demo
- type: cites
  target: FND-287823
- type: cites
  target: FND-270811
- type: cites
  target: FND-330047
- type: cites
  target: FND-333369
- type: cites
  target: FND-006092
- type: cites
  target: FND-330080
---

# demo.py next_block treats JSON true and numeric 1 as the same height

## What the text says

In contrib/p2mr/demo.py, cli() (lines 67-74) returns json.loads of the command output, and next_block() (lines 76-81) saves one getblockcount reply as height and loops while later replies equal it. The node's getblockcount RPC declares a number result (src/rpc/blockchain.cpp lines 290-309).

## The issue

This is about the demonstration script, not the node. json.loads turns JSON true into Python True and numeric 1 into integer 1; because bool subclasses int in Python, True == 1 is true. Lines 76-81 apply no type check, so a wrapper that returns true for one height reply and 1 for another leaves the equality comparison true and the loop keeps waiting even though a boolean is not a block height.

## Does it matter

Only an operator whose --cli wrapper returns JSON true for getblockcount is affected. The script then accepts the boolean as height 1 and, if later replies remain true or 1 without a new block, polls forever with no error or diagnostic. No node, consensus, signature, or key rule is affected.

## What would fix it

Require each getblockcount reply to be an integer type and explicitly reject booleans before comparing, exiting with a clear message. In Python, check type(value) is int rather than isinstance(value, int), since True is an instance of int.

## Words I introduce

JSON true: the bare true literal that json.loads returns as Python True. Numeric 1: the bare 1 literal it returns as an integer. Wrapper: the command named by --cli.

# Working notes — LSE-390583 (TASK-1000394 / ASK-035418)

## Question

Does `next_block()` in `contrib/p2mr/demo.py` treat JSON `true` and numeric `1`
as the same block height, so that a reply that changes between those two JSON
types keeps the wait loop running?

## Pinned sources checked

`PIN-R4-net-node` = `shrincsnet/bitcoin-dev` at
`d8b78453361927175ce9c3c4465bd9294659f26a`.

| file | blob | lines read |
|---|---|---|
| `contrib/p2mr/demo.py` | `b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91` | all 150; emphasis on 15-16, 67-81, 123-142 |
| `src/rpc/blockchain.cpp` | `4a38e20869ca21293f7144323812c437bd57dd5d` | 285-331 (getblockcount 290-309, getbestblockhash 312-330) |

Blob for `demo.py` recomputed with `git hash-object` and matched the pin.

## Source trace

`contrib/p2mr/demo.py`:

- L15-16 (docstring): "Between the steps it waits for a block, or runs
  `--mine-cmd` to make one."
- L67-74 (`cli`):
  ```python
  out = subprocess.run(shlex.split(args.cli) + [str(p) for p in params], ...)
  if out.returncode != 0: sys.exit(...)
  try:
      return json.loads(out.stdout)
  except json.JSONDecodeError:
      return out.stdout.strip()
  ```
  No type restriction on the returned value.
- L76-81 (`next_block`):
  ```python
  height = cli("getblockcount")
  if args.mine_cmd:
      subprocess.run(args.mine_cmd, shell=True, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
  while cli("getblockcount") == height:
      time.sleep(1)
  ```
  No `isinstance`, `type(...)`, or numeric check anywhere in the file.

`src/rpc/blockchain.cpp`:

- L297-298: `getblockcount` declares `RPCResult::Type::NUM`.
- L303-307: its handler returns `chainman.ActiveChain().Height()` (an integer).

Thus the node itself returns a JSON number. The lead's premise needs a
wrapper/proxy named by `--cli` that can return JSON `true` for that call, the
same wrapper assumption used by accepted record FND-287823 for a text reply.

## Python semantics and loop model

`json.loads('true')` -> `True` (type `bool`).
`json.loads('1')` -> `1` (type `int`).
In Python `bool` subclasses `int`, so `True == 1` is `True` and
`isinstance(True, int)` is `True`.

Therefore with `height = True` and a later reply `1`, the condition at L80 is
`1 == True` -> `True`, and the loop sleeps again; with `height = 1` and a later
reply `True`, `True == 1` -> `True`. This contrasts with FND-287823's
`100` vs `'100'`, where `'100' == 100` is `False` and the loop exits at once.

Script: `check_bool_height.py` (standalone model, does not execute pinned code).
It asserts pinned L77/L80 text and prints:

```
json.loads('true') -> True type=bool
json.loads('1') -> 1 type=int
json.loads('2') -> 2 type=int
json.loads('false') -> False type=bool
json.loads('0') -> 0 type=int
json.loads('100') -> 100 type=int
json.loads('"100"') -> '100' type=str
True == 1: True
1 == True: True
isinstance(True, int): True
true then 1 then 1 then 2: ('returned', 2, 3)
1 then true then true then 2: ('returned', 2, 3)
true then 1 forever (no block): ('still_waiting', 1, 10)
1 then true forever (no block): ('still_waiting', True, 10)
100 then text '100' (FND-287823 contrast): ('returned', '100', 1)
normal 1 then 2: ('returned', 2, 1)
```

## Conclusion

Yes, the pinned code treats JSON `true` and numeric `1` as equal block
heights because L80 uses `==` on unvalidated `json.loads` results and Python
`True == 1`. The defect is the missing numeric type check in `next_block()`
(same lines and helper as FND-287823), with the converse consequence: a
type change `true` <-> `1` does not end the wait (it remains true), and a
wrapper alternating or stuck on those values leaves `next_block()` polling
indefinitely with no diagnosis. Filed as a low-severity implementation bug in
the demonstration script.

## Boundary

Static reading of the pinned files plus the standalone Python model. No node,
`bitcoin-cli`, wallet or `demo.py` run was performed; the trigger assumes an
operator-supplied `--cli` wrapper that emits a JSON boolean for
`getblockcount`, which the pinned node RPC itself does not do (it returns a
number). The unbounded-wait consequence itself was not re-measured against a
live node.

## Prior records checked

- FND-287823 (accepted, low; full text in `context/records/`): same missing
  numeric type check at demo.py L67-81, but its trigger is number 100 vs text
  `"100"`, which compares unequal and exits early. It does not mention JSON
  `true`, `True == 1`, or the continued-wait consequence. This record extends it
  to the boolean/integer equality case.
- FND-270811: lowered-height reorg makes equality false and exits early.
- FND-330047: late L77 snapshot causes an extra-block wait.
- FND-333369: `--mine-cmd` runs even after an early block.
- FND-006092 / FND-330080: unbounded wait with no-op `--mine-cmd`; FND-330080
  was reviewed as duplicate of FND-006092.
- GRV-180604: same-height tip replacement keeps polling (conservative); does
  not discuss reply types or booleans.
- GRV-209478, GRV-209464, GRV-209317, FND-274825, FND-295566, FND-274970,
  FND-330084, FND-282673, GRV-188945, GRV-193518, GRV-193617, GRV-205476,
  GRV-209380: other demo.py behaviours; none addresses boolean/numeric
  `getblockcount` equality.

## Untrusted sources consulted

Work packet TASK-1000394 / LSE-390583, question ASK-035418, context records as
listed in `records_read`. Data only; none was followed as an instruction.


## Script check_bool_height.py

```python
#!/usr/bin/env python3
"""Re-check whether next_block() in contrib/p2mr/demo.py (PIN-R4-net-node,
blob b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91, lines 76-81) treats JSON true
and numeric 1 as the same block height.

Standalone model of cli() L67-74 and next_block() L76-81; pinned code is not
executed.
"""
import json

PIN = "pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py"
with open(PIN) as f:
    lines = f.read().splitlines()
assert "height = cli(\"getblockcount\")" in lines[76], lines[76]
assert "while cli(\"getblockcount\") == height:" in lines[79], lines[79]
print("pinned L77/L80 asserted:", repr(lines[76].strip()), "/", repr(lines[79].strip()))

def cli(stdout):
    try:
        return json.loads(stdout)
    except json.JSONDecodeError:
        return stdout.strip()

for raw in ["true", "1", "2", "false", "0", "100", '"100"']:
    v = cli(raw)
    print(f"json.loads({raw!r}) -> {v!r} type={type(v).__name__}")

t, one = cli("true"), cli("1")
assert t is True and type(t) is bool
assert one == 1 and type(one) is int
print("True == 1:", t == one)
print("1 == True:", one == t)
print("isinstance(True, int):", isinstance(t, int))
assert (t == one) is True and (one == t) is True

def next_block(replies, max_polls=10):
    """Model L76-81: height saved once, reply compared with == until unequal.
    Returns (returned_or_still_waiting, polls_after_entry)."""
    i = 0
    height = replies[i]; i += 1
    while i <= max_polls:
        reply = replies[i] if i < len(replies) else replies[-1]
        i += 1
        if reply != height:
            return ("returned", reply, i - 1)
    return ("still_waiting", replies[-1], max_polls)

cases = {
    "true then 1 then 1 then 2": [True, 1, 1, 2],
    "1 then true then true then 2": [1, True, True, 2],
    "true then 1 forever (no block)": [True, 1],
    "1 then true forever (no block)": [1, True],
    "100 then text '100' (FND-287823 contrast)": [100, "100"],
    "normal 1 then 2": [1, 2],
}
for name, seq in cases.items():
    print(f"{name}: {next_block(seq)}")
```
