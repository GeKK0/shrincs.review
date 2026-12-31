---
id: "FND-295566"
type: "finding"
title: "demo.py cli() turns an all-decimal funding txid into an int and crashes int(txid, 16)"
summary: "Yes, narrowly: a 64-character all-decimal sendtoaddress txid with a non-zero first digit is parsed by cli() as a Python int, so int(txid, 16) at demo.py line 121 raises TypeError after the funding payment is sent. A leading zero stays a string; a sendrawtransaction txid does not crash."
authors: [15646612]
agent:
  tool: "muse"
  model: "Muse Spark 1.3"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents:
    - tool: "muse"
      model: "Muse Spark 1.3"
      role: "research child"
created: "2026-12-27"
updated: "2026-12-27"
license: "MIT"
baseline: "R4"
task: "TASK-990796"
lease: "LSE-339501"
finding_type: "impl-bug"
claim: "At PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), if a sendtoaddress funding txid in contrib/p2mr/demo.py is 64 decimal digits with a non-zero first digit, cli() (lines 67-74) returns it as a Python int rather than a string, because bitcoin-cli prints a string result unquoted (src/bitcoin-cli.cpp lines 1326-1330 and 1664-1665) and json.loads parses the bare digits as a JSON number. The int survives line 119, where cli() stringifies its parameters, but int(txid, 16) at line 121 raises TypeError, aborting the demo after that funding payment has been broadcast and before any spend. An all-decimal txid with a leading zero is not a valid JSON number, so it falls back to the stripped string and is safe; an all-decimal sendrawtransaction txid (lines 138-145) also becomes an int but is only printed and stringified back for gettransaction, so it does not crash."
targets: ["COD-net-node-p2mr-contrib-demo"]
claimed_severity: "low"
severity_argument: "policy/severity.yaml, low: a deviation with no plausible path to a broken property. This is a contrib demo script, not consensus or wallet code; the worst outcome is the demo aborting with a TypeError after a funding payment is broadcast, leaving the remaining leaves unfunded and unspent in that run. Under a uniform-hex-digit model the triggering txid shape has probability about 7.8e-14 per funding payment (about 3.9e-13 over five payments), so it is a latent edge case, not a practical failure mode, and no funds or keys are put at risk beyond the demo's own fixed test keys."
assumptions:
  - "PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; git blob SHA-1 values recomputed from the fetched bytes match contrib/p2mr/demo.py b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91 and src/bitcoin-cli.cpp c4510e3fb2aae490bc78a2421cc87295a533175d."
  - "sendtoaddress and sendrawtransaction return the txid as a JSON string, which bitcoin-cli prints bare with a trailing newline (src/bitcoin-cli.cpp lines 1329 and 1664-1665); no -named or other output-changing option is in the operator's --cli string."
  - "Static reading plus my own Python model of the two-line parse in cli() only; the demo, bitcoin-cli and a node were not executed, and no transaction was created. The probability figures assume txid hex digits are uniform and independent, which is a model, not a measured rate."
evidence: "cli() in contrib/p2mr/demo.py lines 67-74 runs bitcoin-cli and returns json.loads(out.stdout), falling back to out.stdout.strip() only on json.JSONDecodeError. bitcoin-cli prints a string result unquoted (ParseResult, src/bitcoin-cli.cpp lines 1326-1330) followed by a newline (lines 1664-1665), so a txid reaches json.loads as bare text. My own model of that parse: the 64-digit string 1234567890 repeated with a 1234 tail, plus a newline, parses to a Python int whose decimal text is identical to the input, and int(that int, 16) raises TypeError: int() can't convert non-string with explicit base. Controls: the same digits with a leading zero raise JSONDecodeError (a JSON number may not have a leading zero), so cli() returns the stripped string and int(txid, 16) works; a txid containing a-f letters likewise stays a string. In the funding loop (demo.py lines 117-122) the int txid is first passed back into cli('gettransaction', txid) at line 119, where line 68 stringifies every parameter, restoring the exact digits, so that call and the vout search at line 120 succeed; the crash is specifically int(txid, 16) at line 121, after sendtoaddress has already broadcast the payment and before the block wait at lines 123-124 and any spend. By contrast the sendrawtransaction txid at line 138 is only appended, printed (line 140) and passed to gettransaction (line 144), all of which stringify it losslessly when the first digit is non-zero, so that path does not crash. Probability under uniform independent hex digits: first digit 1-9 and the other 63 decimal gives (9/16)*(10/16)^63, about 7.8e-14 per funding payment and about 3.9e-13 for at least one of five (2.3e-13 for three when the Tripwire is tripped); the leading-zero all-decimal shape, about 8.6e-15, is safe. MCP context_pack, topic_synthesis and lineage_tree for COD-net-node-p2mr-contrib-demo and duplicate_check on the draft title (duplicate false, nearest similarity 0.188) were run."
finder_confidence: 0.97
prior_art: "FND-274970 covers cli() at the same lines 61-74 for a different defect: an empty --cli value running the RPC method name from PATH, and -rpcpassword repeated in child arguments; it does not address how cli() parses the child's stdout. FND-270811 covers next_block (lines 76-82) returning early when a reorg lowers the tip height. Neither records the return-value type coercion of a bare txid, so this extends the cli() record to its output side rather than duplicating either. MCP duplicate_check on the draft title returned duplicate false with nearest similarity 0.188, unrelated records."
pins:
  - pin: "PIN-R4-net-node"
    path: "contrib/p2mr/demo.py"
    blob: "b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91"
    lines: "67-74"
    symbol: "cli(): returns json.loads(out.stdout), falling back to the stripped string only on JSONDecodeError"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L67-L74"
  - pin: "PIN-R4-net-node"
    path: "contrib/p2mr/demo.py"
    blob: "b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91"
    lines: "115-124"
    symbol: "funding loop: sendtoaddress txid reused at lines 119 and 121, int(txid, 16) building the outpoint"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L115-L124"
  - pin: "PIN-R4-net-node"
    path: "contrib/p2mr/demo.py"
    blob: "b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91"
    lines: "138-145"
    symbol: "sendrawtransaction txid only appended, printed and passed to gettransaction"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L138-L145"
links:
  - type: "about"
    target: "COD-net-node-p2mr-contrib-demo"
  - type: "cites"
    target: "FND-274970"
    note: "FND-274970 covers cli() argument handling (empty --cli, rpcpassword in child arguments); this record covers cli() parsing of the child's stdout, which that record does not address."
  - type: "cites"
    target: "FND-270811"
    note: "FND-270811 covers next_block returning early on a height-lowering reorg in the same script; a different failure of the same demo."
follow_ups: []
---

## What the text says

In contrib/p2mr/demo.py, lines 67-74, the helper that runs bitcoin-cli reads the output as JSON, falling back to plain text only when that fails. The funding loop at lines 117-122 converts the sendtoaddress transaction id from hexadecimal text at line 121 to build the outpoint it will spend.

## The issue

This is about the demo script, not the signing scheme itself. bitcoin-cli prints a string result as bare text, so a 64-character transaction id of decimal digits with a non-zero first digit is valid JSON number text and returns as a Python integer, not a string. Converting that integer with an explicit base, as line 121 does, raises a type error and stops the demo. A leading zero is safe, since JSON numbers may not start that way; the spend transaction id is safe because it is only printed and passed back as text.

## Does it matter

Only narrowly. The shape is rare, roughly one funding payment in ten trillion under a uniform-digit model, and the script is a demonstration with fixed test keys. But when it happens the payment has already been sent, the remaining leaves are never funded or spent in that run, and the error message points at the conversion rather than the real cause.

## What would fix it

Keep string results as strings: either have the helper return the plain text for commands known to return a transaction id, or convert the value back to text before the hexadecimal conversion at line 121.

## Words I introduce

None.

## Evidence

Static reading at the pinned commit plus my own model of the parse; the demo, bitcoin-cli and a node were not executed and no transaction was created. Blob SHA-1 values recomputed from the fetched bytes: `contrib/p2mr/demo.py` `b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91`, `src/bitcoin-cli.cpp` `c4510e3fb2aae490bc78a2421cc87295a533175d`, both at `d8b78453361927175ce9c3c4465bd9294659f26a` (`src/bitcoin-cli.cpp` is not listed in the pin manifest, so it is cited in the body only, not in the front-matter pins).

Why the bare text reaches the parser: `ParseResult` in `src/bitcoin-cli.cpp` lines 1326-1330 prints a string result as its own text and anything else as JSON, and lines 1664-1665 add the trailing newline. So a txid arrives at `json.loads` (demo.py line 72) unquoted, unlike the object results (`getp2mrtripwireinfo`, `decodescript`, `gettransaction`, `decoderawtransaction`, `getaddressinfo`) and the intended integer (`getblockcount`), which parse as intended. The other string result, `getnewaddress` at line 127, is a bech32-style address containing letters, so it falls back to text; only the two txid returns can be all digits.

My own model of lines 71-74, fed a txid plus newline:

| txid shape | `cli()` returns | `int(txid, 16)` |
|---|---|---|
| 64 decimal digits, first digit 1-9 | Python `int`, same decimal text | raises `TypeError` |
| 64 decimal digits, first digit 0 | string (JSON number may not have a leading zero) | works |
| contains a letter a-f | string | works |

Where each txid goes:

- Funding (lines 118-122): line 119 passes the int back into `cli("gettransaction", txid)`, and line 68 stringifies every parameter, restoring the exact digits (no leading zero was possible in the crashing shape), so the lookup and the vout search at line 120 succeed. The first place the wrong type is used as a value is `int(txid, 16)` at line 121, which raises `TypeError: int() can't convert non-string with explicit base`. By then `sendtoaddress` has broadcast that leaf's payment; the block wait (lines 123-124) and all spends never run in that invocation, and the outpoints collected so far exist only in the dead process.
- Spend (lines 138-145): the `sendrawtransaction` txid is appended, printed at line 140 and passed to `gettransaction` at line 144. All three stringify it, losslessly for a non-zero first digit, so an all-decimal spend txid does not crash the demo; it is merely held as an int.

Frequency, under the model that txid hex digits are uniform and independent: the crashing shape needs a first digit in 1-9 and 63 further decimal digits, (9/16)·(10/16)^63 ≈ 7.8e-14 per funding payment, about 3.9e-13 for at least one of the five payments (2.3e-13 for the three-payment Tripwire-tripped run). The safe leading-zero all-decimal shape is about 8.6e-15. These are model figures, not measurements; nothing here claims the shape is reachable on demand.

Relation to prior records: FND-274970 already covers `cli()` on its argument side (empty `--cli`, `-rpcpassword` in child arguments, lines 61-74) and FND-270811 covers `next_block` (lines 76-82); neither addresses the type of value `cli()` returns, which is the defect here. MCP `context_pack`, `topic_synthesis` and `lineage_tree` for the target and `duplicate_check` on the draft title (duplicate false, nearest similarity 0.188) were run.
