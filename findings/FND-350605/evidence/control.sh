#!/bin/bash
# Refute: the same probe and the same runs (m68k.sh) against a copy of the pinned tree in /tmp whose return line at
# field_9x58_impl.h:156 alone is rewritten without C equality tests: each 64-bit word is folded to 32 bits
# (low | high, non-zero exactly when the word is) and turned into 0/1 with ((x | -x) >> 31). If the branches and the
# input-dependent instruction counts come from that line, they disappear here; the verdicts must not change.
P=/work/pin; C=/tmp/ctl-tree; rm -rf $C; cp -r $P $C
F=$C/p521/src/field_9x58_impl.h
old='    return (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t8 == P521_FE_TOPM));'
new='    { uint64_t a = z0, b = (z1 ^ P521_FE_M) | (t8 ^ P521_FE_TOPM); uint32_t a32 = (uint32_t)a | (uint32_t)(a >> 32), b32 = (uint32_t)b | (uint32_t)(b >> 32); return (int)(((a32 | (0u - a32)) >> 31) ^ 1) | (int)(((b32 | (0u - b32)) >> 31) ^ 1); }'
[ "$(sed -n 156p $F)" = "$old" ] || { echo "line 156 is not the return line"; exit 1; }
sed -i "156s/.*/$new/" $F
echo "# control tree: $C, field_9x58_impl.h line 156 replaced; diff against the pin:"
diff $P/p521/src/field_9x58_impl.h $F
echo "# the other 313 files identical to the pin: $(diff -rq $P $C | grep -vc field_9x58_impl.h) others differ"
bash /work/repro/m68k.sh $C /tmp/ctl.out > /dev/null
cat /tmp/ctl.out
echo "# the representation sweep (nz.c sweep 4) on the control tree, 9x58, natively: the rewritten line gives the same verdicts"
gcc -O2 -w -I$C/p521/src -I$C/src /work/repro/nz.c -o /tmp/nz-ctl && /tmp/nz-ctl sweep 4 | tail -1
gcc -O2 -w -I$P/p521/src -I$P/src /work/repro/nz.c -o /tmp/nz-pin && /tmp/nz-pin sweep 4 | tail -1
rm -rf $C
