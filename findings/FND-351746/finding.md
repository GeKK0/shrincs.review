---
id: FND-351746
type: finding
title: Comb-table index can equal or wrap past a wrapped element count on 16/32-bit size_t
summary: At p521/src/ecmult_gen_compute_table_impl.h line 19, blocks*points is unchecked in size_t; with valid teeth 1..8 on 16/32-bit size_t, total wraps and the line-67 index reaches or wraps past total, writing out of bounds even when the byte-size allocation does not wrap.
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
task: TASK-106542
lease: LSE-402672
finding_type: impl-bug
claim: 'In p521/src/ecmult_gen_compute_table_impl.h:19, total = (size_t)blocks * points is computed without an overflow check while line 26 checks only teeth, and the resulting table feeds p521_ecmult_gen used by the library''s public-key and signing paths in the pinned SHRINCS dependency. On 16-bit and 32-bit size_t targets with valid positive blocks and teeth in [1,8], blocks above 2^width/points makes total wrap so the line-67 index (size_t)block * points + i can equal or exceed total and can itself wrap, writing past the total-element vs allocation even when total * sizeof(p521_gej) does not wrap (32-bit witness: teeth=8, blocks=33554433 gives total=128, index=128 at block=1,i=0, and 128*256=32768 bytes; 16-bit witness: teeth=8, blocks=513 gives total=128, index=128, and 128*sizeof(p521_gej) stays within 16-bit size_t).'
targets:
- IMP-ext-libsecp521r1
- COD-ext-libsecp521r1-scalar-group-ecmult
claimed_severity: low
severity_argument: 'Low: default and exhaustive geometries are safe on all widths and standard 64-bit builds cannot wrap, while the defect is a portability/index-boundary arithmetic bug requiring a 16-bit or 32-bit size_t target, a positive blocks override above 2^width/points, and a direct caller because in-tree callers declare table[COMB_BLOCKS][COMB_POINTS] whose size at such block counts exceeds maximum object size. With such a call, however, line 67 writes a wrong index at block=1,i=0 immediately (index=128 equal to total=128 on 32-bit) and wraps to 0 at block=2^25, so the element write leaves the total-element allocation. This matches the low portability/arithmetic class of accepted FND-129939 and FND-158931.'
assumptions:
- The lead's domain is blocks > 0 (parameter int) and teeth in [1,8]; line 26's VERIFY_CHECK is a release no-op, but the witness uses valid teeth=8.
- 'A conforming target may have 16-bit or 32-bit size_t: src/assumptions.h:22-27 asserts only CHAR_BIT == 8 and UINT_MAX <= UINT32_MAX and sets no lower bound on size_t; accepted records FND-129939 and FND-158931 treat 32-bit and 16-bit size_t targets as in scope.'
- On a 32-bit size_t target src/util.h:341-343 selects WIDEMUL_INT64 (when no native 128-bit type or forced option applies; src/util.h:315-329) and p521/src/curves/secp521r1.h:9-14 selects P521_FE_N=21, so p521_fe is 21*4=84 bytes and p521_gej is 3*84+4=256 bytes; with VERIFY fields 88*3+4=268. On 16-bit int the struct is 4-byte aligned, so sizeof(p521_gej) is 256 (268 with VERIFY), and 128*268=34304 < 65535, so the witness allocation does not wrap 16-bit size_t either way.
- All arithmetic is unsigned size_t modulo 2^width; check_index.py models the exact expressions from lines 18-19 and 45/58/67 and also checks the allocation byte products.
evidence: 'PIN-EXT-ext-libsecp521r1 (rbitcoin-org/libsecp521r1 5576d1da62415864b2046e0e208ad63f89d95258), blobs verified by git hash-object in pins/rbitcoin-org--libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258: p521/src/ecmult_gen_compute_table_impl.h d0cd4cdc63906a31c565700a9154a93cc870b898 lines 17-74 (line 18 points=(size_t)1<<(teeth-1); line 19 total=(size_t)blocks*points; line 26 VERIFY_CHECK(teeth>=1&&teeth<=8); line 45 block blocks; line 58 i points; line 67 vs[(size_t)block*points+i]=sum; line 71 p521_ge_set_all_gej_var(va,vs,total); lines 72-74 table[i] for i<total). p521/src/precomputed_ecmult_gen.h 11994fbe8a6c6aaf3ad96d3bd1933de944f7db44 lines 29-41 (COMB_BLOCKS default 11, COMB_TEETH default 6, COMB_POINTS 1<<(COMB_TEETH-1), table[COMB_BLOCKS][COMB_POINTS], no blocks upper bound). p521/src/precompute_ecmult_gen.c a1c13793a1f83750c325f8109134efbcaf041838 lines 37-43 (stack table[COMB_BLOCKS][COMB_POINTS] and call). p521/src/tests_exhaustive_order_impl.h f66c556771aa63c1215aeb5dbdfcb329b3af4a5f
  line 379 (only other caller, same macros; exhaustive COMB_BLOCKS=2, COMB_TEETH=2). src/assumptions.h c87c74c9cf29e0708b29fd649cf1f818e436b625 lines 22-27; src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3 lines 174-180 (checked_malloc tests NULL only) and 335-344 (WIDEMUL_INT64 when SIZE_MAX<=0xffffffff); p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa lines 9-14; p521/src/field_21x25.h 7df9ca939b4d3f6d0ea38cefe04d568396827117 lines 16-23; p521/src/group.h ea63f532c92c0a352832d950a1f1f738dd79a781 lines 13-32. Ran python3 check_index.py: 32-bit teeth=8 blocks=33554433 gives exact blocks*points=4294967424, total mod 2^32=128, total*sizeof(p521_gej)=32768 (does not wrap), block=1,i=0 gives index=128 (not < total), block=2^25,i=0 gives index=0 after wrap; 16-bit teeth=8 blocks=513 gives exact 65664, total=128, allocation 32768 (34304 with VERIFY fields) does not wrap, block=1,i=0 index=128; defaults 11x6 (total 352, max index 351) and exhaustive 2x2 (total 4, max index
  3) are safe on 16/32/64-bit widths; 64-bit size_t with 32-bit int cannot wrap for any teeth in [1,8] because (2^31-1)*128 < 2^38.'
finder_confidence: 0.96
prior_art: 'FND-129939 reports the separate byte-size allocation multiplication total * sizeof(p521_gej) at line 27 wrapping to 0 on 32-bit size_t (teeth=6, blocks=524288, total=2^24, total*256=2^32); its witness keeps total unwrapped and its fix would not catch blocks*points wrapping. FND-158931 reports the same byte-size multiplication wrapping at default 16-bit geometry (blocks=11, teeth=6, total=352). This check differs: it addresses the element-count product at line 19 and the flat index bound itself, with witnesses where total*sizeof does NOT wrap (32-bit total=128, allocation=32768; 16-bit total=128, allocation=32768), so line 67 writes index=total. GRV-084849 answered this exact question for TASK-095881 (and GRV-214007 repeats max=total-1) claiming no size_t wrap for teeth in [1,8], but its bound total<2^38 only holds on 64-bit size_t; on 16/32-bit size_t total and the index wrap as shown here. FND-115372 and FND-116527 cover COMB_TEETH outside [1,8] and inner-array flat indexing,
  not teeth in [1,8] with wrapped element count. FND-134535, GRV-115416, GRV-117224, GRV-187683 and GRV-085284 concern other functions or the window table, not this line-19/67 product.'
follow_ups:
- title: Does the in-tree comb generator compile at block counts where total wraps?
  question: On conforming 16-bit and 32-bit size_t targets, does the in-tree caller at p521/src/precompute_ecmult_gen.c:41-43 fail to compile for every COMB_BLOCKS value that makes (size_t)blocks * points wrap at p521/src/ecmult_gen_compute_table_impl.h:19, because the declared table[COMB_BLOCKS][COMB_POINTS] exceeds the implementation's maximum object size, leaving only a custom direct caller able to reach the wrapped index?
  why: This decides whether the wrapped total and index path is reachable from the pinned build flow or only through a custom caller, fixing the practical reachability and severity of the defect.
  targets:
  - IMP-ext-libsecp521r1
  - COD-ext-libsecp521r1-scalar-group-ecmult
  severity_guess: low
  suggested_kind: lead-research
- title: Do runtime comb reads see entries the wrapped builder did not write?
  question: When (size_t)blocks * points wraps at p521/src/ecmult_gen_compute_table_impl.h:19 so lines 71-73 initialize only the wrapped total entries, do the runtime comb reads at p521/src/ecmult_gen_impl.h:72-88 and the COMB_BLOCKS/COMB_POINTS constants ever index table entries that the wrapped builder did not write, and what values are read there?
  why: A wrapped element count makes the builder initialize fewer table entries than the declared comb geometry addresses, so scalar multiplication could consume unwritten table storage even independently of the line-67 write.
  targets:
  - IMP-ext-libsecp521r1
  - COD-ext-libsecp521r1-scalar-group-ecmult
  severity_guess: low
  suggested_kind: lead-research
pins:
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/ecmult_gen_compute_table_impl.h
  blob: d0cd4cdc63906a31c565700a9154a93cc870b898
  lines: 17-74
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_compute_table_impl.h#L17-L74
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/precomputed_ecmult_gen.h
  blob: 11994fbe8a6c6aaf3ad96d3bd1933de944f7db44
  lines: 29-41
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/precomputed_ecmult_gen.h#L29-L41
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/precompute_ecmult_gen.c
  blob: a1c13793a1f83750c325f8109134efbcaf041838
  lines: 37-43
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/precompute_ecmult_gen.c#L37-L43
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/tests_exhaustive_order_impl.h
  blob: f66c556771aa63c1215aeb5dbdfcb329b3af4a5f
  lines: '379'
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/tests_exhaustive_order_impl.h#L379
- pin: PIN-EXT-ext-libsecp521r1
  path: src/assumptions.h
  blob: c87c74c9cf29e0708b29fd649cf1f818e436b625
  lines: 22-27
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/assumptions.h#L22-L27
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/group.h
  blob: ea63f532c92c0a352832d950a1f1f738dd79a781
  lines: 13-32
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group.h#L13-L32
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/field_21x25.h
  blob: 7df9ca939b4d3f6d0ea38cefe04d568396827117
  lines: 16-23
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25.h#L16-L23
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/src/curves/secp521r1.h
  blob: 76a696973965b6a16b1ebf3c4aab824aba6760aa
  lines: 9-14
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1.h#L9-L14
- pin: PIN-EXT-ext-libsecp521r1
  path: src/util.h
  blob: 3a8797debe09271ebc3a9519e16d6a8fba2d48c3
  lines: 174-180
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L174-L180
- pin: PIN-EXT-ext-libsecp521r1
  path: src/util.h
  blob: 3a8797debe09271ebc3a9519e16d6a8fba2d48c3
  lines: 335-344
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L335-L344
links:
- type: about
  target: IMP-ext-libsecp521r1
- type: cites
  target: FND-129939
- type: cites
  target: FND-158931
- type: cites
  target: GRV-084849
- type: cites
  target: GRV-214007
- type: cites
  target: FND-115372
- type: cites
  target: FND-116527
- type: cites
  target: FND-134535
- type: cites
  target: GRV-115416
- type: cites
  target: GRV-117224
- type: cites
  target: GRV-187683
- type: cites
  target: GRV-085284
---

# Comb-table index can equal or wrap past a wrapped element count on 16/32-bit size_t

## What the text says

The comb table builder computes the element count as the size_t product of blocks and points per block, then writes each entry at flat index block times points plus i for block below blocks and i below points; a comment gives the table as blocks by one shifted left by teeth minus one.

## The issue

This is an implementation defect in the P-521 comb table builder: the element-count product on line 19 has no overflow check, and line 26 checks only teeth. On 16-bit and 32-bit size_t targets, a valid block count above the width limit divided by points makes the element count wrap. With 32-bit size_t, teeth 8 and 33,554,433 blocks, the element count becomes 128, so line 67 for block 1, i 0 addresses index 128, equal to it; block 33,554,432 wraps the index. The allocation byte product 128 times 256 does not wrap.

## Does it matter

Builds with a 16-bit or 32-bit size_t and a block-count override crossing the width are affected. Default and exhaustive geometries are safe on every width; 64-bit targets cannot wrap because blocks is an int and the largest element count stays below 2^38. An affected call writes outside the element array before the batch conversion.

## What would fix it

Reject block counts above the maximum unsigned size divided by points and check the flat index against the element count before allocating or looping; alternatively bound the block count in the comb header beside the teeth range and widen the index arithmetic.

## Words I introduce

Wraparound: unsigned size_t arithmetic reduced modulo two to the width of size_t. Element-count product: the multiplication of blocks by points on line 19. Witness: a specific choice of parameters exhibiting the divergence.

# Working notes for LSE-402672 (TASK-106542), baseline R4

Target: rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1, commit
5576d1da62415864b2046e0e208ad63f89d95258.

## Question

Is `(size_t)block * points + i` on p521/src/ecmult_gen_compute_table_impl.h line 67
strictly less than `total` on line 19, for `blocks > 0` and `teeth` in [1,8], and can
it wrap?

## Answer

On 64-bit `size_t` with a 32-bit `int` parameter, yes: the largest `blocks` is
`INT_MAX = 2^31 - 1` and the largest `points` at `teeth=8` is 128, so
`blocks*points <= (2^31-1)*128 < 2^38`, well below `2^64`; and for
`0 <= block < blocks`, `0 <= i < points`, the integer index is at most
`(blocks-1)*points + (points-1) = total - 1`.

On 16-bit and 32-bit `size_t` targets it is false. Line 19 computes
`total = (size_t)blocks * points` modulo `2^W` with no guard, and line 26 checks
only `teeth`. Once `blocks*points >= 2^W`, `total` is the wrapped value and line 67's
index `(size_t)block * points + i` is itself computed modulo `2^W`; it can equal or
exceed `total` and can wrap.

## Witnesses (exact arithmetic, check_index.py)

- 32-bit size_t, int32: teeth=8 (points=128), blocks=33,554,433 (= 2^25 + 1).
  Exact blocks*points = 4,294,967,424; total = 128 mod 2^32.
  Line 67 at block=1, i=0 gives index = 128, which is equal to total (not < total).
  At block=2^25 = 33,554,432 the product `(size_t)block * 128` wraps to 0 mod 2^32.
  `total * sizeof(p521_gej) = 128 * 256 = 32,768` does NOT wrap (32-bit WIDEMUL_INT64 /
  21x25 gives sizeof(p521_gej)=3*84+4=256). So this is distinct from FND-129939, whose
  witness keeps total=2^24 and wraps only `total * sizeof(p521_gej)`.
- 16-bit size_t/int, teeth=8, blocks=513.
  Exact blocks*points = 65,664; total = 128 mod 2^16; block=1,i=0 gives index=128.
  `128 * sizeof(p521_gej)` does not wrap 16-bit size_t: the struct is 4-byte
  aligned (p521_fe has uint32_t members), so sizeof(p521_gej) is 256 without
  VERIFY and 268 with VERIFY fields; 128*268 = 34,304 < 65,535.
- 16-bit size_t/int, teeth=6, blocks=2049: exact 65,568, total=32, index=32 at
  block=1,i=0, allocation 32*268=8576 does not wrap.
- Defaults 11 blocks x 6 teeth (points=32, total=352, max index 351) and exhaustive
  2 x 2 (points=2, total=4, max index 3) satisfy index < total on 16/32/64-bit size_t.

## Pinned lines and blobs

- p521/src/ecmult_gen_compute_table_impl.h d0cd4cdc63906a31c565700a9154a93cc870b898:
  L17-19 signature/points/total; L26 VERIFY_CHECK teeth in [1,8]; L45 loop block<blocks;
  L58 loop i<points; L67 `vs[(size_t)block * points + i] = sum`; L71 batch conversion
  with `total`; L72-74 `table[i]` for i<total.
- p521/src/precomputed_ecmult_gen.h 11994fbe8a6c6aaf3ad96d3bd1933de944f7db44 L29-41:
  COMB_BLOCKS default 11, COMB_TEETH default 6, no upper bound on either, COMB_POINTS =
  1 << (COMB_TEETH-1), table[COMB_BLOCKS][COMB_POINTS].
- p521/src/precompute_ecmult_gen.c a1c13793a1f83750c325f8109134efbcaf041838 L37-43:
  stack `table[COMB_BLOCKS][COMB_POINTS]`, call with COMB_BLOCKS/COMB_TEETH.
- p521/src/tests_exhaustive_order_impl.h f66c556771aa63c1215aeb5dbdfcb329b3af4a5f L379:
  the only other caller; exhaustive COMB_BLOCKS=2, COMB_TEETH=2.
- src/assumptions.h c87c74c9cf29e0708b29fd649cf1f818e436b625 L22-27: only CHAR_BIT==8
  and UINT_MAX<=UINT32_MAX; no lower bound on size_t.
- src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3 L174-180 checked_malloc only
  tests NULL; L335-344 selects WIDEMUL_INT64 when SIZE_MAX<=0xffffffff.
- p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa L9-14:
  P521_FE_N=21 under WIDEMUL_INT64.
- p521/src/field_21x25.h 7df9ca939b4d3f6d0ea38cefe04d568396827117 L16-23.
- p521/src/group.h ea63f532c92c0a352832d950a1f1f738dd79a781 L13-32: p521_ge/p521_gej.

All blobs recomputed with `git hash-object` in the pinned checkout.

## Prior records checked against the pinned text

- GRV-084849 answers the same question for TASK-095881: "no size_t wrap for teeth in
  [1,8]" using `total <= (2^31-1)*128 < 2^38`. That bound only holds for 64-bit size_t;
  on 32-bit and 16-bit size_t it is false, as FND-129939 already noted for the byte
  product and as this witness shows for `total` itself.
- GRV-214007 repeats `max = total - 1` and the row-major mapping without the width caveat.
- FND-129939 reports `total * sizeof(p521_gej)` wrapping to 0 on 32-bit size_t with
  blocks=524288, teeth=6 (total=2^24 unchanged). Its finding doesn't cover `total` or the
  index wrapping; a guard on the allocation multiplication would not reject blocks above
  2^32/points where the allocation is small (128*256) and the index is out of range.
- FND-158931 reports the same byte-size product wrap at default 16-bit geometry (352
  entries) and not total/index wrapping.
- FND-115372 / FND-116527 cover COMB_TEETH outside [1,8] and flat inner-array indexing;
  our witnesses use valid teeth=8.
- FND-134535, GRV-115416, GRV-117224, GRV-187683, GRV-085284 are in other functions.

## Reachability caveat

In-tree callers declare `table[COMB_BLOCKS][COMB_POINTS]`; at blocks >= 2^W/points the
number of elements is >= 2^W, so this object would exceed size_t/max object limits and
cannot be instantiated as a C object. Thus the wrapped-index write is reached via a
custom direct caller (the function is static). This mirrors FND-129939's reachability
caveat and keeps severity low. Defect is in the code's arithmetic contract and the
answer to the lead is "no" on 16/32-bit size_t.

## Follow-ups

1. Whether the in-tree precompute caller fails to compile at every wrapping blocks value
   because of the table object size (reachability/severity).
2. Whether runtime comb reads index table entries the wrapped builder did not write.

## Scripts

- check_index.py: models `points`, `total`, and the line-67 index modulo 2^W for
  W in {16,32,64}, enumerates the minimal blocks where total wraps for each teeth in
  [1,8], checks witnesses and defaults, and prints allocation byte product wrap status.


## Script check_index.py

```python
#!/usr/bin/env python3
"""Recompute the line-19 total and line-67 index arithmetic of
p521/src/ecmult_gen_compute_table_impl.h at PIN-EXT-ext-libsecp521r1
(commit 5576d1da, blob d0cd4cdc63906a31c565700a9154a93cc870b898).

Expressions under test:
  points = (size_t)1 << (teeth - 1)              # line 18
  total  = (size_t)blocks * points               # line 19
  index  = (size_t)block * points + i            # line 67
for blocks > 0, 0 <= block < blocks, 0 <= i < points, teeth in [1,8].
All arithmetic is unsigned modulo 2**W, W = bit width of size_t.
"""
import math

def check_width(W, int_bits):
    mod = 1 << W
    int_max = (1 << (int_bits - 1)) - 1
    print(f"\n=== size_t {W}-bit, int {int_bits}-bit (INT_MAX={int_max}) ===")
    for teeth in range(1, 9):
        points = 1 << (teeth - 1)
        # smallest positive blocks that makes total wrap modulo mod
        b_min = mod // points + 1
        if b_min > int_max:
            print(f"teeth={teeth} points={points}: total cannot wrap (min blocks {b_min} > INT_MAX)")
            continue
        blocks = b_min
        total = (blocks * points) % mod
        # block=1, i=0 is in range if blocks > 1
        index = (1 * points + 0) % mod
        # also find first block whose write index exceeds total-1
        bad = None
        for block in range(min(blocks, 1 << 16)):
            for i in range(points):
                idx = (block * points + i) % mod
                if idx >= total:
                    bad = (block, i, idx)
                    break
            if bad:
                break
        # first block whose index expression can wrap (mathematical >= mod):
        # block*points + i >= mod for some i<points, i.e. block = mod/points
        wrap_block = mod // points if mod // points < blocks else None
        print(f"teeth={teeth} points={points}: min wrapping blocks={blocks}, total={total}, "
              f"index(block=1,i=0)={index}, first index>=total={bad}, "
              f"first index wrap block={wrap_block}")

def witness(W, int_bits, teeth, blocks, sizeof_gej):
    mod = 1 << W
    points = 1 << (teeth - 1)
    total = (blocks * points) % mod
    alloc = (total * sizeof_gej) % mod
    print(f"\n--- witness W={W} teeth={teeth} points={points} blocks={blocks} ---")
    print(f"blocks*points (exact) = {blocks*points}")
    print(f"total (mod 2^{W})      = {total}")
    print(f"total*sizeof(gej) mod 2^{W} = {alloc} (exact {total*sizeof_gej}) "
          f"{'WRAPS' if total*sizeof_gej >= mod else 'does NOT wrap'}")
    for block, i in [(0,0),(0,points-1),(1,0),(blocks-1,points-1)]:
        exact = block*points + i
        idx = exact % mod
        print(f"  block={block} i={i}: exact={exact} index_mod={idx} "
              f"index<total? {idx < total} wrapped? {exact >= mod}")

# 64-bit: the stated domain blocks in [1, INT_MAX], teeth in [1,8]
# 64-bit size_t with a 32-bit int (LP64)
check_width(64, 32)
# 32-bit size_t, 32-bit int
check_width(32, 32)
# 16-bit size_t, 16-bit int (avr/msp430 model, assumptions.h permits)
check_width(16, 16)

# Concrete witnesses where allocation byte product does NOT wrap,
# yet line 67 writes index >= total.
witness(32, 32, teeth=8, blocks=(1 << 25) + 1, sizeof_gej=256)
witness(16, 16, teeth=8, blocks=513, sizeof_gej=256)
witness(16, 16, teeth=6, blocks=2049, sizeof_gej=256)

# Default parameters: safe on all three widths.
print("\n--- defaults (blocks=11, teeth=6, points=32, total=352) ---")
for W in (16,32,64):
    total = (11*32) % (1<<W)
    maxidx = (10*32 + 31) % (1<<W)
    print(f"W={W}: total={total}, max_index={maxidx}, index<total? {maxidx < total}")

# Exhaustive-test parameters (blocks=2, teeth=2, points=2, total=4)
print("\n--- exhaustive (blocks=2, teeth=2, points=2, total=4) ---")
for W in (16,32,64):
    total = (2*2) % (1<<W)
    maxidx = (1*2 + 1) % (1<<W)
    print(f"W={W}: total={total}, max_index={maxidx}, index<total? {maxidx < total}")
```
