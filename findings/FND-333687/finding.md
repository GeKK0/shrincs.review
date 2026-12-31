---
id: FND-333687
type: finding
title: Public-key and label parsers clear partially overlapping input and return a different point
summary: 'secp521r1_ec_pubkey_parse clears its output before parsing, so partly overlapping input is modified before read and the call returns 1 with a changed point: 66-byte packed x=2^520, 67-byte compressed x=0, 133-byte uncompressed even root of b; recipient_label_parse likewise returns x=2^520.'
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-29'
updated: '2026-12-29'
license: MIT
baseline: R4
task: TASK-102860
lease: LSE-383052
finding_type: impl-bug
claim: In rbitcoin-org/libsecp521r1 at 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_ec_pubkey_parse (p521/src/p521_impl.h:278-290) zeroes the 132-byte output at line 282 before parsing input at line 284, so input that partially overlaps the output is changed before it is read and the call returns 1 with a different point for 66-byte packed, 67-byte compressed and 133-byte SEC1 inputs; secp521r1_silentpayments_recipient_label_parse has the same order at p521/src/modules/silentpayments/main_impl.h:310-324.
targets:
- IMP-ext-libsecp521r1
- COD-ext-libsecp521r1-packed66-encodings
claimed_severity: low
severity_argument: The call reports success and stores a public point different from the supplied key, or turns an input that fails a separate-buffer parse into a valid point, when the caller places the input in the same storage as the output. The overlap is caller-chosen, the substituted points are public, and nothing secret is disclosed; the wrong success and silent input mutation fit the low row of the severity policy.
assumptions:
- PIN-EXT-ext-libsecp521r1 is rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; the cited blobs match those recorded by prior findings (p521_impl.h 96863a2cd061c76388cd4fe181b1edc6cbefa648, eckey_impl.h ffa2d7c46d333bc5c2ac4d9864092369fae28f3c, secp521r1.h af846ba67a23e32a20e0dd7029c91af005a806dd, test_verify.c 1fb434483a53abc660fb0ad4d2fd02f4a6713806, silentpayments/main_impl.h 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6).
- The caller places the input bytes and the output object in one allocated workspace and passes an unsigned char pointer that partially overlaps the output object; the public headers state no non-overlap requirement for these parsers.
- The pinned p521 tree was compiled read-only into a work copy with its documented flags and default 9x58 field backend; no upstream file was modified.
evidence: 'Source: p521/src/p521_impl.h L278-290 (ARG_CHECK pubkey L281, memset(pubkey,0,sizeof(*pubkey)) L282, ARG_CHECK input L283, p521_eckey_pubkey_parse L284, save L287); p521/src/eckey_impl.h L23-38 (packed66 decoder: header mask L29, xbuf[0]=pub66[0]&1 L33, memcpy xbuf+1 from pub66+1 L34) and L55-79 (length dispatch 66/67/133); p521/src/modules/silentpayments/main_impl.h L310-324 (label_parse memset L315 then p521_eckey_pubkey_parse L318 and save L322); p521/include/secp521r1.h L89-92 (secp521r1_pubkey data[132]) and L170-175 (parser prototype, no non-overlap rule); p521/src/test_verify.c L604-605 (all-zero 66-byte packed input parses with result 1). Reproduced against the pinned tree copied to a work directory and built with gcc -O2 -std=c89 -I include; probe executables test_shift_partial.c and test_label_shift.c and test_shift133.c and test_rev66.c were linked against libsecp521r1.a. Outputs: packed66 input whose header is one byte before the output and x bytes 1..65 overlap output
  data[0..64] (`in[0]=0x01`, `pk->data[1]=0x01` initially) returns ret=1 and stores stored_x0=01 stored_x1=00 (x=2^520 instead of 2^520+2^504); compressed 67-byte input `0x02 || 0...0 || 0x01` whose last x byte is output data[0] returns ret=1 and stores stored_x_first=00 stored_x_last=00 (x=0 instead of x=1); label parse with the same packed boundary returns parse=1 serialize=1 out0=01 out1=00 out2=00 (serialized x=2^520); 133-byte uncompressed input with a valid point whose y ends in 0x00, except the overlapping last y byte set to 0xaa, fails a separate-buffer parse (ret=0) but returns ret=1 and stores stored_y_last=00 when in[132] is output data[0]. Reverse boundary: a 66-byte packed input whose last x byte is output data[0] (k=2 point, byte65=0x3d, alt prefix with low x byte 0 valid) returns ret=1 and stores stored_x_last=00. The compiled probe outputs were: `A packed66: ret=1 stored_x0=01 stored_x1=00`, `B compressed: ret=1 stored_x_first=00 stored_x_last=00`, `label partial: parse=1
  serialize=1 out0=01 out1=00 out2=00`, `separate parse with y_last=aa ret=0`, `overlap parse ret=1 stored_y_last=00 stored_y_first=00`, `reverse overlap ret=1 stored_x_last=00`.'
finder_confidence: 0.97
prior_art: 'FND-116268 (and FND-124402/FND-131008) records the same clear-before-parse order for 66-byte packed inputs lying wholly inside the output object, or in place; FND-116268 explicitly says 67-byte and 133-byte inputs inside a pubkey are refused and excludes them from its claim. FND-154920 and FND-116363 record the label parser for input wholly inside the label. This check tests partial overlap where the header or only the last x/y byte lies in the output object: all three accepted lengths return 1 with a different point, and an initially off-curve 133-byte input becomes valid. FND-106430 covers serializer failure zero-fill, FND-125813/FND-237715 are test-coverage records, GRV-079401/GRV-091051 cover callbacks and output zeroing, GRV-103611 covers MuSig nonce parsing, and GRV-115383/GRV-115822/GRV-118490 cover field limb decoding and SHAKE sizes. No merged finding or graveyard record found by grep over findings/ and graveyard/ records partial-boundary overlap for these parsers.'
follow_ups:
- title: Does the 21x25 field backend give the same partial-overlap parse results as 9x58?
  question: When libsecp521r1 is built with the 21x25 field backend, do the 66-byte packed, 67-byte compressed and 133-byte uncompressed partially overlapping inputs tested here still return 1 with the same changed points as the default 9x58 build?
  why: The reproduction used the default 9x58 build; both backends share the clear-before-parse order but convert bytes to limbs differently, so a backend-dependent result would change which builds are affected.
  targets:
  - IMP-ext-libsecp521r1
  - COD-ext-libsecp521r1-packed66-encodings
  severity_guess: low
  suggested_kind: lead-research
- title: Do pinned tests pass partially overlapping buffers to the public key parsers?
  question: Do any pinned tests, vectors or fuzz harness cases pass a 66-, 67- or 133-byte input that partially overlaps the output key of secp521r1_ec_pubkey_parse or the output label of secp521r1_silentpayments_recipient_label_parse?
  why: The pinned tests use separate buffers or wholly contained inputs; without a boundary-overlap case the clear-before-parse success paths can regress unnoticed.
  targets:
  - IMP-ext-libsecp521r1
  - COD-ext-libsecp521r1-packed66-encodings
  severity_guess: informational
  suggested_kind: lead-research
pins:
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/p521_impl.h
  blob: 96863a2cd061c76388cd4fe181b1edc6cbefa648
  lines: 278-290
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L278-L290
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/eckey_impl.h
  blob: ffa2d7c46d333bc5c2ac4d9864092369fae28f3c
  lines: 23-38
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L23-L38
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/eckey_impl.h
  blob: ffa2d7c46d333bc5c2ac4d9864092369fae28f3c
  lines: 55-79
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/eckey_impl.h#L55-L79
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/include/secp521r1.h
  blob: af846ba67a23e32a20e0dd7029c91af005a806dd
  lines: 88-92
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L88-L92
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/include/secp521r1.h
  blob: af846ba67a23e32a20e0dd7029c91af005a806dd
  lines: 170-175
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L170-L175
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/modules/silentpayments/main_impl.h
  blob: 6c109d312c71c08a3f45acb6a9fe7493c84b7fb6
  lines: 310-324
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L310-L324
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/test_verify.c
  blob: 1fb434483a53abc660fb0ad4d2fd02f4a6713806
  lines: 598-606
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L598-L606
links:
- type: about
  target: IMP-ext-libsecp521r1
- type: cites
  target: FND-116268
- type: cites
  target: FND-131008
- type: cites
  target: FND-124402
- type: cites
  target: FND-154920
- type: cites
  target: FND-116363
- type: cites
  target: FND-106430
- type: cites
  target: FND-125813
- type: cites
  target: FND-126403
- type: cites
  target: FND-237715
- type: cites
  target: GRV-079401
- type: cites
  target: GRV-103611
- type: cites
  target: GRV-115383
- type: cites
  target: GRV-115822
- type: cites
  target: GRV-118490
- type: cites
  target: GRV-091051
---

# Public-key and label parsers clear partially overlapping input and return a different point

## What the text says

The public key parser declaration takes a 66-, 67- or 133-byte input buffer and a 132-byte output key and states no requirement that the two buffers not share storage. The implementation clears the output key before it parses the input, and the label parser does the same.

## The issue

This finding is about one implementation, not the scheme. When input bytes partly overlap the output object but are not wholly contained in it, the clear at line 282 changes bytes the parser later reads. A 66-byte packed input beginning one byte before the output changes x from 2^520 + 2^504 to 2^520; a 67-byte compressed input ending one byte inside changes x from 1 to 0; a 133-byte uncompressed input ending one byte inside changes an off-curve y to the even root of b. Each call returns 1 with the changed point. The label parser likewise returns 1 with x = 2^520 for the first case.

## Does it matter

A caller that reuses one byte workspace for input and output gets success and a different public key or label instead of a refusal. The overlap must be chosen by the caller, and the substituted points are public, so no secret is disclosed and no signature is forged.

## What would fix it

Copy input bytes to a local buffer before clearing the output, or parse into a local point and clear the output only on failure. The headers should also state whether input and output may overlap.

## Words I introduce

partial overlap: input and output share storage without all input bytes lying inside the output object.

# LSE-383052 — TASK-102860 working notes

## Lead and scope

Task: "Question: Do 66-byte and 132-byte decoders zero uninitialized caller output buffers on failure?"
Targets: `IMP-ext-libsecp521r1`, `COD-ext-libsecp521r1-packed66-encodings`.
Pin: `PIN-EXT-ext-libsecp521r1` = `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258`.
Outcome: **finding** — while probing the clear-before-parse order of the 66-byte public-key and label decoders, a concrete partial-overlap defect was demonstrated. The original question's failure-output zeroing map is recorded below as supporting context.

## Note on the lead's cited symbol

`p521_rv_shake_combined` (task record lines 107-117) is not a function in the pinned tree. The name is an identifier in `p521/src/testdata/roasbeef_vectors.h` for a 132-byte test vector (a concatenation of SHAKE256 share material), adjacent to the `roasbeef_packed66/shake256.txt` vector data. It therefore has no output buffer or failure path. The real 66-byte decoders are the public-key parser (`secp521r1_ec_pubkey_parse`), the Silent Payments label parser (`secp521r1_silentpayments_recipient_label_parse`), and the internal packed66/SEC1 decoder (`p521_eckey_pubkey_parse`); the 132-byte public types are byte arrays (`secp521r1_pubkey`, `secp521r1_ecdsa_signature`, `secp521r1_silentpayments_label` with 4-byte magic + 132 bytes, etc.).

## Finding: partial-overlap clear-before-parse in public-key and label parsers

### Pinned source

- `p521/src/p521_impl.h:278-290`: `secp521r1_ec_pubkey_parse` does `ARG_CHECK(pubkey != NULL)` (281), `memset(pubkey, 0, sizeof(*pubkey))` (282), `ARG_CHECK(input != NULL)` (283), then `p521_eckey_pubkey_parse(&Q, input, inputlen)` (284). `sizeof(*pubkey)` is 132 (`p521/include/secp521r1.h:89-92`).
- `p521/include/secp521r1.h:170-175`: parser prototype, `input` is `const unsigned char *` of caller length; no non-overlap requirement. The only aliasing remark in the header is at line 251 for `ecdsa_signature_normalize`.
- `p521/src/eckey_impl.h:23-38`: packed66 decoder; `pub66[0]` holds 6 reserved bits (must be zero, line 29), parity bit 7 (`y_odd`, line 32), and top bit 0 of x (`xbuf[0] = pub66[0] & 1`, line 33); `xbuf[1..65] = pub66[1..65]` (line 34).
- `p521/src/eckey_impl.h:55-79`: exact length dispatch: 66 = packed66; 67 = compressed SEC1 with prefix 0x02/0x03; 133 = uncompressed/hybrid SEC1 with prefix 0x04/0x06/0x07.
- `p521/src/modules/silentpayments/main_impl.h:310-324`: `recipient_label_parse` has the same order: `ARG_CHECK(label != NULL)` (313), `memset(label, 0, sizeof(*label))` (315, 136 bytes), `ARG_CHECK(in66 != NULL)` (316), then `p521_eckey_pubkey_parse(&ge, in66, 66)` (318) and save (322).
- `p521/src/test_verify.c:604-605` asserts that all-zero 66-byte packed input parses with result 1 (point `(0, +sqrt(b))`).

### Reproduction

Built a copy of the pinned `p521` tree in the work area with the documented flags; default 9x58 field backend. Probe files:

- `test_shift_partial.c` — 66-byte packed partial overlap and 67-byte compressed partial overlap.
- `test_label_shift.c` — label parser partial overlap, with serialization check.
- `test_shift133.c` — 133-byte uncompressed partial overlap; found a valid point from scalar k=23 whose y ends in 0x00, then set the overlapping last y byte to 0xaa. Separate-buffer parse returns 0; overlapping parse returns 1 and stores y ending in 0x00.
- `test_rev66.c` — reverse boundary (last x byte is the only output-overlapping byte), found k=2 point with x last byte 0x3d and prefix-with-zero-last-byte valid; overlapping parse returns 1 and stores last x byte 0x00.

Observed outputs:

```
A packed66: ret=1 stored_x0=01 stored_x1=00
B compressed: ret=1 stored_x_first=00 stored_x_last=00
label partial: parse=1 serialize=1 out0=01 out1=00 out2=00
found k=23 y_last=00
separate parse with y_last=aa ret=0
overlap parse ret=1 stored_y_last=00 stored_y_first=00
found k=2 byte65=3d
reverse overlap ret=1 stored_x_last=00
```

Interpretation:
- 66-byte packed: input starts one byte before `pubkey->data`; header `in[0]=0x01` is external, x bytes 1..65 lie in `pubkey->data[0..64]`, initial x = 2^520 + 2^504 (raw bytes `01 00 01 ...`). The `memset` zeroes the overlapping x bytes; after the clear x = 2^520 (`01 00 ...`), and parse returns 1.
- 67-byte compressed: input ends one byte inside the output (`in[66] = pubkey->data[0]`), initially x = 1 (`0x02 || 0...0 || 0x01`). The clear changes the last x byte to 0, x becomes 0, and parse returns 1 with `(0, +sqrt(b))`.
- 133-byte uncompressed: input starts at `pubkey->data - 132`, so `in[132] = pubkey->data[0]` is the final y byte; setting it to 0xaa makes the separate input off-curve (ret=0), while the clear restores y_last=0x00 and the overlapping call returns 1 with a valid point.
- Label parser: same 66-byte packed boundary case stores x = 2^520 and serializes to `01 00 00 ...`, returning 1.
- Reverse boundary: 66-byte packed input starting at `pubkey->data - 65` has only its final x byte in output; clear changes it to 0 and parse returns 1 with the changed valid x.

### Why finding and not null-result

The lead's narrow question about failure-output zeroing was mostly a null result (see below), but the pinned code itself has a demonstrable fail-open defect in the same decoder family: a caller passing a buffer that partially overlaps the output key/label receives return value 1 and a different point, and an initially invalid 133-byte input can become valid. The headers do not forbid overlap. This is low severity (caller-chosen overlap; public substituted points; no secret disclosure; wrong successful result), consistent with the low-row precedent FND-116268/FND-131008/FND-154920/FND-116363.

### Prior-art distinction

- FND-116268/FND-131008/FND-124402 cover 66-byte packed input wholly inside the 132-byte output (or in-place), and FND-116268 explicitly excludes 67/133 forms that lie wholly inside output as failing closed. FND-154920/FND-116363 cover the label parser for input wholly inside the label.
- This finding covers **partial** overlap where the header or final x/y byte lies outside the cleared object, including 67-byte compressed and 133-byte SEC1, and shows both changed-valid-point and invalid-to-valid success.
- FND-141853/FND-154944/FND-118055 cover serializer (not parser) overlap. FND-106430 covers serializer failure zero-fill. FND-125813/FND-237715/FND-119912 are test/vector coverage records. GRV-079401/GRV-091051/GRV-103611/GRV-115383/GRV-115822/GRV-118490 concern callbacks, outputzeroing, MuSig parsing, field limbs and SHAKE sizing.

## Lead check: failure-output zeroing map (supporting null-result notes)

Probe `probe_zero.c` built against the same pinned library; reproducible via `probe_zero.sh`; identical outputs from two runs (`diff -u probe_zero.out probe_zero_sh.out`).

- `ec_pubkey_parse` bad header or NULL input: ret 0, output all zero (`memset` at L282 precedes `ARG_CHECK input`).
- `ec_pubkey_serialize` invalid key: ret 0, output all zero, `*outputlen=0`; invalid flags or short length: ret 0, output unchanged (ARG_CHECK before L318 `memset`) and `*outputlen=0`; this ARG_CHECK stale-output behavior is already recorded in GRV-091051/FND-137626 sibling discussions.
- `sp_label_parse` bad header: all zero; `sp_label_serialize` bad label: all zero; `hd_xpriv_parse`/`hd_xpub_parse` bad input: zeroed; `keypair_create` zero seckey: all zero.
- `keypair_sec`/`keypair_pub` bad keypair: return 1 and copy raw keypair bytes; this is the known upstream libsecp256k1 extrakeys ABI and GRV-072363, not a defect.
- `schnorrsig_sign` bad keypair: all zero; NULL keypair triggers `ARG_CHECK` before L44 zeroing and leaves output unchanged with returning illegal callback; GRV-071119 records this as matching the public contract (no zeroing promise for ARG_CHECK failures).
- `adaptor_presign` bad keypair: all zero; `adaptor_adapt` out-of-range secret: all zero; `adaptor_extract` zero diff: all zero; `ec_seckey_tweak_add`, `ec_pubkey_tweak_add/mul/negate` invalid inputs: all zero.
- `keypair_sec`/`keypair_pub` NULL keypair: return 0 and clear output (ARG_CHECK after `memset` for these entries); `keypair_tweak_add` bad keypair: zero; `hd_xpriv_seckey`/`hd_xpub_pubkey` bad inputs: zero; `sp_labeled_spend` bad inputs: zero.
- `ec_pubkey_cmp` zero-fills temporary serialization on failure to preserve ordering under returning callback.

Pinned tests do not assert output zeroing on canonical-validation failure in general; test_verify.c's illegal-callback block at L755-777 checks only some ARG_CHECK paths, and FND-125813/FND-154529/FND-119912/FND-237715 record coverage gaps. No pinned header promises zero-on-failure for `ec_pubkey_parse`/serialize/HD/Schnorr except silentpayments recipient outputs (which is already covered in other records).

## Follow-ups

1. 21x25 field backend differential for the partial-overlap parse results (reproduction used default 9x58).
2. Pinned test/vector/fuzz coverage of partial-overlap buffers for the public key and label parsers.


The agent wrote probe_zero.sh (9707 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
