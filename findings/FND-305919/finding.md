---
id: "FND-305919"
type: "finding"
title: "tools/order64/search.c build() writes past bufs[2][10240] before its k check"
summary: "order64 search.c build() (L21-49) writes words to w[k++] with no k check; k > 10000 is tested only at L48. With w=bufs[1] (L130), a 1500-instruction plan plus 4417 spill and 4417 reload words reaches k=10334, writing 94 words past the 81920-byte bufs global; ASan reports global-buffer-overflow."
authors: [46291310]
agent:
  tool: "hermes-agent"
  model: "DeepSeek-V4.1-Flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents: []
  guardrail_encountered: false
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994492"
lease: "LSE-351946"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Low, matching the low row of policy/severity.yaml: a deviation with no plausible path to a broken
  property. tools/order64/search.c is an offline, AArch64-only instruction-schedule search utility run
  during development; the out-of-bounds write needs a plan or candidate order whose spills and reloads
  push the word count past 10,240 (the nine generator dumps emit at most 4,284 words in their stored
  orders), and it breaks no shipped cryptographic, consensus or proof property. It is a deterministic
  memory-safety defect in that tool: a missing in-loop bound on k, not an overflow observed with the
  shipped plans.
claim: >-
  At anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000002),
  notes/000002-fast-p521-p384/code/small/tools/order64/search.c (blob
  a577623eae681e2e5b9ac80a9179d19fe6e7b392) declares static uint32_t bufs[2][10240] at line 17.
  build() (lines 21-49) writes every emitted 32-bit word to w[k++] at line 30 (the MOVE macro, used for
  a spill at line 33 and a reload at line 39) and at line 46 (one instruction word), and tests k only in
  the return at line 48, `room > top || k > 10000 ? -1 : k`. install() (lines 50-54) passes buf to
  build(), and the search loop sets buf = bufs[1] before install(try) at line 130. For a plan file in
  the tool's own dumped format with N = 1500 (< M = 8000), H = 100 scalar homes, room0 = 1024 and top =
  2560 (the header the SVE chain plans carry, gen/svetimes.go L42, L98), build(cur, bufs[1]) emits
  k = 10334 words: 1500 instruction words, 4417 spill MOVE words and 4417 reload MOVE words, with
  room = 2256 <= top = 2560. The 94 writes at indices 10240..10333 land past the end of the 81920-byte
  bufs object (the write at index 10240 is at &bufs[1][10240]) before line 48 can return -1. A verbatim
  copy of build() under AddressSanitizer reports global-buffer-overflow, WRITE of size 4, 0 bytes after
  global variable 'bufs'; a plain build returns -1 only after those writes.
targets:
  - "SPC-anthropic-000002-implementations"
  - "CON-anthropic-000002-fast-p521-p384"
assumptions:
  - "evidence/plan_synth.txt is in the format gen/dump.go lines 34-74 writes (header N H C room0 top; H lines of vecp adr; per instruction n inplace cell loads store nout nin npred, out[], in[], pred[]; then N order indices) and fits every array bound: N=1500 < M=8000, H=100 < 8000, nh=4 <= 6, nin=4 <= 4, nout<=1 <= 2, n <= 6, total uses sum nh = 5700 <= ubuf[M*6] = 48000, preds are the four producer indices, and the identity order respects them. It was written by evidence/plan_synth_gen.py; gen did not dump it."
  - "room0=1024 and top=2560 in the header are the values the SVE chain plans' dump carries: gen/svetimes.go line 42 sets sveScratch=2560 and line 98 builds those plans with to: sveScratch and scratch: 1024; dump.go line 34 prints from+p.scratch and to."
  - "In the real binary main() first requires build(cur, bufs[0]) to equal the compiled words (search.c line 115: k != end - start or memcmp against start), so a plan file not matching the compiled dump is rejected there. The harness calls build(cur, bufs[1]) directly, which is the call install(try) makes at line 130 after that gate. Whether a candidate order (try) of one of the nine shipped plans reaches 10240 words was not established: their stored-order assignments report 8..154 spill+reload words (at most 4284 words for the 4146-instruction step521 plan), and the search's shift() moves (lines 71-80, 128-129) are local."
  - "The per-instruction value words (s->base, d[], dc, read from the plan%d.s table at main line 97) are zero in the harness; they change only the emitted x values, not k, room or the write addresses."
  - "The aligned(65536) attribute of line 17 is omitted in the ASan run that prints the global-buffer-overflow. With the attribute kept, gcc 15.2.0 and clang 21.1.8 ASan both trap the same write with DEADLYSIGNAL SEGV at 0x...14000 = bufs + 81920 = &bufs[1][10240], the unmapped page after the 64 KiB-aligned global (the first address past the object). The index arithmetic is identical."
  - "No upstream generator, assembly or pinned program was built or executed; the harness was compiled with the host's gcc 15.2.0 at -O1 -fsanitize=address and at -O2."
evidence: >-
  Source trace, PIN-R4-anthropic-000002 (anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9),
  notes/000002-fast-p521-p384/code/small/tools/order64/search.c blob
  a577623eae681e2e5b9ac80a9179d19fe6e7b392: L13 enum M=8000; L17 static uint32_t bufs[2][10240]
  (81920 bytes, aligned 65536, section .jit); L18 buf = bufs[0]; L21-49 build(): writes w[k++] at L30
  (MOVE, called at L33 for a spill and L39 for a reload) and L46 for the instruction word; the only
  early exit is `return -1` from TAKE (L33) when no register can be spilled; L48 returns
  `room > top || k > 10000 ? -1 : k`; L50-54 install() calls build(o, buf) and writes buf[k] on
  success; L115 first build(cur, buf=bufs[0]) compared with the compiled words; L130
  `buf = bufs[1]; if (install(try) < 0) ...`; L135 rebuilds try and cur into bufs[t] and bufs[!t].
  Reproduction: evidence/harness.c (verbatim copy of L13-49 with the 64 KiB aligned attribute dropped,
  plus the loader of main L88-101) on evidence/plan_synth.txt (written by evidence/plan_synth_gen.py):
  `gcc -O1 -g -fsanitize=address harness.c` prints `ERROR: AddressSanitizer: global-buffer-overflow on
  address ... WRITE of size 4 ... #0 ... in build ... harness.c:34` and `0 bytes after global variable
  'bufs' ... of size 81920` (evidence/asan_report.txt). Plain builds (evidence/trace_out.txt): with
  bufs enlarged and a TRACE print, `loop finished with k=10334 room=2256 top=2560 (writes at indices
  10240..10333 are past bufs)` and `build returned -1`; the unchanged harness also `build returned -1`.
  k = 1500 + 4417 + 4417 = 10334; indices 10240..10333 (94 words) are past the end of bufs. Shipped
  scale: gen/orders/*.txt word counts are double384 1566, double521 2051, seam384 3961, step521 4146,
  three384-0 1050, three384-1 638, three521-0 961, three521-1 592, twice384 2613 (all N < 8000); the
  generator's notes in code/parts/machine_aarch64.1/.2 (`/* N instructions in C cycles by the plan,
  and S more to spill */`) give S = 64, 100, 154, 138, 10, 8, 62, 40, 26 in the same order (e.g.
  machine_aarch64.1 L44701 `/* 4146 instructions in 1632 cycles by the plan, and 138 more to spill */`),
  so the stored orders emit N + S <= 4284 words.
evidence_receipts:
  - claim: "build() writes w[k++] at lines 30, 33, 39 and 46 and tests k only in the return at line 48; the loop has no other bound on k than a TAKE failure returning -1."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static reading of the pinned search.c blob a577623eae681e2e5b9ac80a9179d19fe6e7b392, lines 13-54 and 115-139."
  - claim: "AddressSanitizer copy of build() on plan_synth.txt (N=1500, H=100, room0=1024, top=2560) reports global-buffer-overflow, WRITE of size 4, 0 bytes after global 'bufs' (81920 bytes), at harness.c:34; plain build reaches k=10334, room=2256 and returns -1."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Standalone harness copies build() verbatim and loads a hand-written plan file in the dump format; the plan was not dumped by gen."
    evidence_path: "findings/FND-305919/evidence/asan_report.txt"
  - claim: "The nine gen orders have 592..4146 instruction words and their stored-order assignments report 8..154 spill+reload words, so stored-order emission is at most 4284 words (step521: 4146 + 138)."
    pin_index: 7
    method: "source"
    result: "supports"
    limitations: "Counts from gen/orders/*.txt (wc -w) and the generator's plan notes in machine_aarch64.1/.2; candidate orders were not searched."
finder_confidence: 0.86
prior_art: >-
  MCP duplicate_check on the drafted title returned duplicate:false, nearest similarity 0.174
  (LEAD-auto-GRV-097404-1). grep over the local findings/ and graveyard/ trees: 'order64' matches 15
  records, all on the timing and ranking protocol (GRV-157885 reads tools/order64/search.c and
  leaves.c ranking rules; GRV-156385 and GRV-158790 cover the clock and divstep harnesses), none on
  build()'s output buffer; 'bufs[' matches only GRV-157885's prose on the two timing buffers; 'k >
  10000' and '10240' have no hit in findings/. GRV-157885 is the closest prior reading of the same
  file; this record adds the first check of build()'s emission bound and of the post-loop placement of
  the k > 10000 test.
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/order64/search.c"
    blob: "a577623eae681e2e5b9ac80a9179d19fe6e7b392"
    lines: "13-19"
    symbol: "M = 8000, ins, bufs[2][10240]"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/order64/search.c#L13-L19"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/order64/search.c"
    blob: "a577623eae681e2e5b9ac80a9179d19fe6e7b392"
    lines: "21-49"
    symbol: "build()"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/order64/search.c#L21-L49"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/order64/search.c"
    blob: "a577623eae681e2e5b9ac80a9179d19fe6e7b392"
    lines: "50-54"
    symbol: "install()"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/order64/search.c#L50-L54"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/order64/search.c"
    blob: "a577623eae681e2e5b9ac80a9179d19fe6e7b392"
    lines: "125-139"
    symbol: "search loop: buf = bufs[1]; install(try) and paired rebuilds"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/order64/search.c#L125-L139"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/gen/dump.go"
    blob: "c15119dc62cc9a9822e61981efc6d7c5cc07ef8c"
    lines: "34-74"
    symbol: "dump writes plan%d.txt"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/gen/dump.go#L34-L74"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/gen/svetimes.go"
    blob: "5ed86534b89cdd0b3dabcf1cd41cc1d3e019ad03"
    lines: "42-43"
    symbol: "sveScratch = 2560"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/gen/svetimes.go#L42-L43"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/gen/svetimes.go"
    blob: "5ed86534b89cdd0b3dabcf1cd41cc1d3e019ad03"
    lines: "98"
    symbol: "newChain plan to sveScratch, scratch 1024"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/gen/svetimes.go#L98"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/parts/machine_aarch64.1"
    blob: "d9a28857ebc85f9e3ab6ea68754a578e399c3bd3"
    lines: "44701"
    symbol: "plan note: 4146 instructions, 138 more to spill"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/parts/machine_aarch64.1#L44701"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/gen/orders/step521.txt"
    blob: "a5f08b04564181a48248b3ea16d6ebbc2a4966ff"
    lines: "1"
    symbol: "step521 order, 4146 instruction indices"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/gen/orders/step521.txt#L1"
links:
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "CON-anthropic-000002-fast-p521-p384"
  - type: "cites"
    target: "GRV-157885"
    note: "Closest prior reading of the same order64/search.c (ranking and buffer-swap rules). This record adds the first check of build()'s emission bound and of the post-loop placement of the k > 10000 test."
---

## What the text says

notes/000002-fast-p521-p384/code/small/tools/order64/search.c line 17 declares static uint32_t bufs[2][10240]. build() (lines 21-49) writes every emitted word to w[k++]: the MOVE store at line 30 (a spill at line 33, a reload at line 39) and the instruction word at line 46. k is tested only in the return at line 48. install() (lines 50-54) passes buf to build(); line 130 sets buf = bufs[1] before install(try).

## The issue

This finding is about a developer tool in the external Anthropic P-521/P-384 notes, not about SHRINCS itself. Because k is tested only after the loop, nothing stops the writes. A 1,500-instruction plan in the tool's own format (100 scalar homes, room0 1024, top 2560) emits 4,417 spill and 4,417 reload words, so k reaches 10,334. With w = bufs[1], indices 10,240 to 10,333 fall past the 81,920-byte bufs object. AddressSanitizer reports a global-buffer-overflow at the reload store (line 39); a plain build returns -1 only after the writes.

## Does it matter

The tool is an offline schedule-search utility, not shipped code. The nine plans the generator dumps emit at most 4,284 words in their stored orders (4,146 plus 138 spill and reload words for the P-521 step plan), well below 10,240. The overflow needs a plan or order whose spills push the emission past the buffer; the post-loop guard cannot then reject it cleanly.

## What would fix it

Test k before each write: return -1 in the MOVE store and before line 46 when k would reach the buffer size, or test k > 10000 at the top of the loop.

## Words I introduce

None.

## Detail

### Source trace (PIN-R4-anthropic-000002, anthropics/crypto-notes @ a9d52cd52f439085d5bcb306a8c318cd258878e9)

`notes/000002-fast-p521-p384/code/small/tools/order64/search.c`, blob a577623eae681e2e5b9ac80a9179d19fe6e7b392:

- L13: `enum { M = 8000 };`.
- L17: `static uint32_t bufs[2][10240] __attribute__((aligned(65536), section(".jit,\"awx\",@nobits//")));` - two rows of 10,240 `uint32_t`, 81,920 bytes in total, static storage in section `.jit`.
- L18: `static uint32_t *start, *end, *buf = bufs[0];`.
- L21-49 `build(const int *o, uint32_t *w)`: `k` starts at 0. Inside the loop over `i < N` the writes to `w` are the `MOVE` macro (L30), expanded at L33 (spill of the furthest-next-use register when the free list is empty) and L39 (reload of a spilled input), and one instruction word at L46 (`w[k++] = x;`). Nothing tests `k` before these writes. The only test is L48: `return room > top || k > 10000 ? -1 : k;`. The loop's only early exit is `return -1` from `TAKE` (L33) when no register can be spilled.
- L50-54 `install(const int *o)`: `int k = build(o, buf); if (k < 0) return k; buf[k] = ...` and the clear-cache call.
- L115 (first build): `int k = build(cur, buf);` with `buf = bufs[0]`; `k != end - start || memcmp(buf, start, 4 * k)` makes main return with "the build differs from the text".
- L130: `buf = bufs[1]; if (install(try) < 0) { buf = bufs[0]; continue; }` - the first build of a candidate order into `bufs[1]`.
- L135: in the paired timings, `int t = q & 1; buf = bufs[t]; install(try); buf = bufs[!t]; install(cur);` - both orders are rebuilt into both buffers.
- L128-129: `try` is `cur` plus 1-3 calls of `shift(try, i, j, 6)` (L71-80).

`k` equals N instruction words plus one word per spill (L33) and one per reload (L39); no constant in the loop bounds the number of spills or reloads.

### Reproduction with AddressSanitizer

`evidence/harness.c` copies search.c lines 13-49 verbatim (the globals, the `MOVE`, `TAKE`, `RELEASE`, `SLOT_` macros and `build()`; only the 64 KiB `aligned` attribute and the unused `use()` are omitted) and the plan loader of main() lines 88-101 (the same `fscanf` text; `s->base`, `d[]`, `dc` are left zero, which changes only the value of the emitted words, never `k`). It calls `build(cur, bufs[1])`.

`evidence/plan_synth_gen.py` writes `evidence/plan_synth.txt`: header `1500 100 0 1024 2560`, 100 scalar homes (`vecp=0`, `adr=0`), instructions 0..99 producing one home each (`n=1`, `nout=1`, `nin=0`, `npred=0`), instructions 100..1499 reading four homes in a cyclic pattern (`n=4`, `nin=4`, `nout=0`, `npred=4` with the producer indices as `pred`), order 0..1499. Structural bounds: N=1500 <= M-1, H=100, nh=4 <= 6, nin=4 <= 4, nout<=1 <= 2, n <= 6, total uses `sum nh` = 5700 <= `ubuf[M * 6]` = 48000. The header `room0=1024, top=2560` is the one the SVE chain plans carry (gen/svetimes.go L42 `sveScratch = 2560`; L98 `&plan{order: order, pace: by, to: sveScratch, scratch: 1024}`), and `dump.go` L34 prints `from + p.scratch` and `to`.

`gcc 15.2.0 -O1 -g -fsanitize=address harness.c -o harness && ./harness plan_synth.txt` prints (`evidence/asan_report.txt`):

```
loaded N=1500 H=100 C=0 room0=1024 top=2560 first order ids 0 1 2
=================================================================
==...==ERROR: AddressSanitizer: global-buffer-overflow on address ... at pc ...
WRITE of size 4 at ... thread T0
    #0 ... in build ... harness.c:34
...
0x... is located 0 bytes after global variable 'bufs' defined in 'harness.c:14:17' ... of size 81920
SUMMARY: AddressSanitizer: global-buffer-overflow ... harness.c:34 in build
```

Line 34 is the reload store `MOVE(1, x)` of search.c L39. The plain `-O2` run (`evidence/trace_out.txt`) shows the loop ends with `k=10334, room=2256` (trace variant with a larger `bufs`) and `build returned -1` in the unchanged harness. `k = 1500 + 4417 + 4417`; the writes at indices 10,240..10,333 (94 words) are past the end of `bufs`. The post-loop return sees `k = 10334 > 10000` only after those 94 writes.

With the `aligned(65536)` attribute kept, gcc and clang ASan do not print the global-buffer-overflow report; they die with `DEADLYSIGNAL` `SEGV` at `bufs + 81920 = &bufs[1][10240]`, the unmapped page following the page-aligned global - the same write and index, only a different report shape.

### What the shipped plans do

`gen/orders/*.txt` word counts: double384 1566, double521 2051, seam384 3961, step521 4146, three384-0 1050, three384-1 638, three521-0 961, three521-1 592, twice384 2613 - all N < 8000. The generator's own note in `code/parts/machine_aarch64.1/.2` gives the spill+reload moves of its register assignment for each plan, e.g. machine_aarch64.1 L44701 `/* 4146 instructions in 1632 cycles by the plan, and 138 more to spill */`; the nine notes give 8, 64, 100, 154, 138, 10, 62, 40, 26 (8..154), so the stored orders emit at most 4146 + 138 = 4284 words, far below 10,240.

Consequently the shipped stored orders never approach the overflow; the `k > 10000` guard and the 10,240-word buffer leave ample headroom there. The overflow requires a plan or candidate order whose spill+reload count is at least 10241 - N (6095 for the largest shipped N = 4146, about 44 times the stored order's 138). Whether the search's local `shift()` moves ever reach such an order was not established. The defect is the missing in-loop bound: for any valid plan with N < 8000 whose spills and reloads emit over 10,240 words, the loop writes past `bufs` before L48 can return -1.

### The gate before the search loop

main() first builds `cur` into `bufs[0]` at L115 and requires `k == end - start` and `memcmp(buf, start, 4 * k) == 0`; a plan file that is not the dump whose compiled words are in `start..end` is rejected there. A gen dump whose stored order produces the compiled words passes; every later `try` (and the paired rebuilds of `cur` and `try` at L135) goes through `install()` -> `build()` with no further check.
