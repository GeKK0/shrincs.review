#!/bin/sh
# Coverage. The question asks what happens to the 7 excess bits; the sharpest thing that can
# be measured about an answer is how much of the project's own testing ever sees those bits
# set at all. This builds a recording copy of the tree -- the pinned sources with counters
# added and no line removed -- into every shipped test binary, and reports, per binary:
#
#   * how many times the wide reduction runs, and in how many of those the 7 excess bits are
#     non-zero (so the fold does something) versus zero (so folding and masking agree),
#   * the same for the three masked Silent Payments sites: how often the mask clears a bit
#     that was actually set,
#   * and how many of those calls arrive from each 66-byte caller.
#
# A site whose excess bits are always zero in testing is a site where the answer to the
# question is untested, whatever the code says.
set -u
exec > /work/repro/coverage.out 2>&1
R=/work/cov
rm -rf $R; cp -a /work/pin $R

# --- the recorder, included by the scalar header
cat > $R/p521/src/p521_cov.h <<'EOF'
#ifndef P521_COV_H
#define P521_COV_H
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned long p521_cov_wide_calls = 0;
static unsigned long p521_cov_wide_hi_nonzero = 0;
static unsigned long p521_cov_wide_hi_zero = 0;
static unsigned long p521_cov_wide_hi_max = 0;
static unsigned long p521_cov_wide_ge = 0;      /* the single conditional subtraction fired */
static unsigned long p521_cov_strict_calls = 0; /* the strict decoder, which reports overflow */
static unsigned long p521_cov_strict_ov = 0;    /* and reported it */
static unsigned long p521_cov_mask_calls = 0;
static unsigned long p521_cov_mask_cleared = 0; /* the mask actually cleared a set bit */
static void p521_cov_report(void) {
    fprintf(stderr, "COV wide_calls=%lu hi_nonzero=%lu hi_zero=%lu hi_max=%lu subtract=%lu "
            "mask_calls=%lu mask_cleared=%lu strict_calls=%lu strict_overflow=%lu\n",
            p521_cov_wide_calls, p521_cov_wide_hi_nonzero, p521_cov_wide_hi_zero,
            p521_cov_wide_hi_max, p521_cov_wide_ge, p521_cov_mask_calls,
            p521_cov_mask_cleared, p521_cov_strict_calls, p521_cov_strict_ov);
}
static void p521_cov_arm(void) {
    static int armed = 0;
    if (!armed) { armed = 1; atexit(p521_cov_report); }
}
#endif
EOF

# --- the wide reduction records its excess bits; not one line of it is removed
python3 -I - <<'PY'
import re, pathlib
p = pathlib.Path('/work/cov/p521/src/scalar_impl.h'); t = p.read_text()
t = t.replace('static void p521_scalar_set_b66_wide(p521_scalar *r, const unsigned char *bin) {',
              'static void p521_scalar_set_b66_wide(p521_scalar *r, const unsigned char *bin) {\n'
              '    p521_cov_arm();\n'
              '    p521_cov_wide_calls++;\n'
              '    { unsigned long cov_hi = (unsigned long)(((bin[0] << 8) | bin[1]) >> 9);\n'
              '      if (cov_hi) p521_cov_wide_hi_nonzero++; else p521_cov_wide_hi_zero++;\n'
              '      if (cov_hi > p521_cov_wide_hi_max) p521_cov_wide_hi_max = cov_hi; }', 1)
assert 'p521_cov_wide_calls++' in t
old = '    ge = p521_sc_gte_n(w);\n    p521_sc_csub_n(r->d, w, ge);'
assert t.count(old) == 1
t = t.replace(old,
              '    ge = p521_sc_gte_n(w);\n'
              '    if (ge) p521_cov_wide_ge++;\n'
              '    p521_sc_csub_n(r->d, w, ge);')
old = '''    ov = (int)(hi != 0) | p521_sc_gte_n(w);'''
assert t.count(old) == 1
t = t.replace(old,
              '''    ov = (int)(hi != 0) | p521_sc_gte_n(w);
    p521_cov_arm();
    p521_cov_strict_calls++;
    if (ov) p521_cov_strict_ov++;''')
# the header the recorder lives in
t = t.replace('#include "scalar.h"', '#include "scalar.h"\n#include "p521_cov.h"', 1)
if 'p521_cov.h' not in t:
    t = '#include "p521_cov.h"\n' + t
p.write_text(t)

# --- the three masked sites record whether the mask had anything to clear
for path, var in (('/work/cov/p521/src/modules/silentpayments/main_impl.h', None),):
    q = pathlib.Path(path); s = q.read_text()
    for name in ('input_hash', 'hash_ser', 'label_tweak66'):
        old = '    %s[0] &= 0x01;' % name
        new = ('    p521_cov_arm();\n    p521_cov_mask_calls++;\n'
               '    if (%s[0] & 0xfe) p521_cov_mask_cleared++;\n'
               '    %s[0] &= 0x01;' % (name, name))
        assert s.count(old) == 1, name
        s = s.replace(old, new)
    q.write_text(s)
print("    recording copy written: the wide reduction and the three masked sites")
PY

echo "    what the recording copy changes, and nothing else:"
diff -u /work/pin/p521/src/scalar_impl.h /work/cov/p521/src/scalar_impl.h | sed 's/^/      /'
diff -u /work/pin/p521/src/modules/silentpayments/main_impl.h \
        /work/cov/p521/src/modules/silentpayments/main_impl.h | sed 's/^/      /'
echo "    lines removed by it: $(diff /work/pin/p521/src/scalar_impl.h /work/cov/p521/src/scalar_impl.h | grep -c '^<')"

echo
echo "=== every shipped test binary, built from that copy and run"
cd $R/p521
printf '%-26s %-9s %s\n' "target" "result" "what the recorder saw"
for t in test_core test_core_verify test_verify test_verify_verify test_exhaustive \
         test_exhaustive_verify test_link; do
  if ! make B=/work/cov/b CC=clang CFLAGS="-O2 -g" -j8 /work/cov/b/$t > /work/cov/$t.build 2>&1; then
    printf '%-26s %-9s %s\n' "$t" "BUILD" "$(grep -m1 -i error /work/cov/$t.build | cut -c1-60)"
    continue
  fi
  if [ "$t" = test_core ] || [ "$t" = test_core_verify ]; then A=64; else A=; fi
  if /work/cov/b/$t $A > /work/cov/$t.out 2> /work/cov/$t.err; then res=PASSED; else res=failed; fi
  printf '%-26s %-9s %s\n' "$t" "$res" "$(grep -m1 '^COV ' /work/cov/$t.err | cut -c5-)"
done

echo
echo "=== the standalone fuzzer, over all its harnesses"
if make B=/work/cov/b CC=clang CFLAGS="-O2 -g" /work/cov/b/fuzz_p521 > /work/cov/fz.build 2>&1; then
  /work/cov/b/fuzz_p521 2000 > /work/cov/fz.out 2> /work/cov/fz.err
  echo "    exit: $?  $(grep -m1 '^COV ' /work/cov/fz.err | cut -c5-)"
else
  echo "    the fuzzer did not build from the recording copy:"
  grep -m2 -i error /work/cov/fz.build | sed 's/^/      /'
fi

echo
echo "=== how to read this"
echo "    hi_nonzero counts the calls in which the 7 excess bits are not all zero, which are"
echo "    the only calls where folding them in and masking them away give different answers."
echo "    subtract counts the calls in which the fold's single conditional subtraction of n"
echo "    fired, which is the only place the fold's bound could be wrong; for a uniform draw"
echo "    it fires with probability about 2^-255, so a count above zero means a test drove it"
echo "    deliberately rather than by chance."
echo "    strict_overflow counts the calls on which the strict decoder reported a value at or"
echo "    above n, which is the 'checked' answer to the question."
echo "    mask_cleared counts the calls at the three Silent Payments sites where the mask had"
echo "    a set bit to clear. A zero in either column is a site whose handling of those bits"
echo "    the project's own testing never observes."
echo "=== done"
