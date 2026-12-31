#!/bin/sh
# Why the two survivors survive. At each of the three masked sites the first byte of the
# 66-byte hash output decides whether a narrower or wider mask would change anything: the
# seven high bits are the ones the mask is there to clear, and bit 520 is the one it must
# keep. This builds a recording copy -- the pinned sources with one printf added at each of
# the three sites and no line removed -- into every shipped test, and lists the first byte of
# every hash the suite ever masks.
#
# If the suite only ever masks bytes whose bit 521 is clear, then a mask of 0x03 instead of
# 0x01 cannot change anything it computes; if it only ever masks bytes whose bit 520 is
# clear, then a mask of 0x00 cannot either. That is the whole of the explanation, and these
# are the numbers that settle it.
set -u
exec > /work/repro/spbits.out 2>&1
R=/work/spb
rm -rf $R; cp -a /work/pin $R

python3 -I - <<'PY'
import pathlib
q = pathlib.Path('/work/spb/p521/src/modules/silentpayments/main_impl.h'); s = q.read_text()
sites = (('input_hash', 'sp/inputs'), ('hash_ser', 'sp/sharedsecret'), ('label_tweak66', 'sp/label'))
for var, tag in sites:
    old = '    %s[0] &= 0x01;' % var
    assert s.count(old) == 1, var
    new = ('    fprintf(stderr, "SPMASK site=%s byte0=0x%%02x bit521=%%d bit520=%%d\\n",\n'
           '            (unsigned)%s[0], (%s[0] >> 1) & 1, %s[0] & 1);\n'
           '%s' % (tag, var, var, var, old))
    s = s.replace(old, new)
if '#include <stdio.h>' not in s:
    s = s.replace('#include', '#include <stdio.h>\n#include', 1)
q.write_text(s)
print("    recording copy written: one printf at each of the three masked sites")
PY

echo "    what it changes, and nothing else:"
diff -u /work/pin/p521/src/modules/silentpayments/main_impl.h \
        /work/spb/p521/src/modules/silentpayments/main_impl.h | sed 's/^/      /'
echo "    lines removed: $(diff /work/pin/p521/src/modules/silentpayments/main_impl.h /work/spb/p521/src/modules/silentpayments/main_impl.h | grep -c '^<')"

cd $R/p521
echo
echo "=== every first byte the suite ever masks, per shipped target"
for t in test_core test_core_verify test_verify test_verify_verify test_exhaustive \
         test_exhaustive_verify test_link; do
  if ! make B=$R/b CC=clang CFLAGS="-O2 -g" -j8 $R/b/$t > $R/$t.build 2>&1; then
    echo "--- $t: did not build -- $(grep -m1 -i error $R/$t.build | cut -c1-60)"; continue
  fi
  case $t in test_core|test_core_verify) A=64 ;; *) A= ;; esac
  $R/b/$t $A > $R/$t.out 2> $R/$t.err && res=PASSED || res=failed
  n=$(grep -c "^SPMASK" $R/$t.err)
  echo "--- $t ($res): $n masked hashes"
  if [ "$n" -gt 0 ]; then
    grep "^SPMASK" $R/$t.err | sort | uniq -c | sed 's/^/      /'
    echo "      per site, how many had bit 521 set (the bit a 0x03 mask would keep):"
    for s in sp/inputs sp/sharedsecret sp/label; do
      tot=$(grep "^SPMASK site=$s " $R/$t.err | wc -l | tr -d ' ')
      one=$(grep "^SPMASK site=$s " $R/$t.err | grep -c "bit521=1")
      z20=$(grep "^SPMASK site=$s " $R/$t.err | grep -c "bit520=1")
      echo "        $s: $tot calls, bit521 set in $one, bit520 set in $z20"
    done
  fi
done

echo
echo "=== the standalone fuzzer, over all its harnesses"
if make B=$R/b CC=clang CFLAGS="-O2 -g" $R/b/fuzz_p521 > $R/fz.build 2>&1; then
  $R/b/fuzz_p521 4000 > $R/fz.out 2> $R/fz.err
  echo "    exit $?: $(grep -c '^SPMASK' $R/fz.err) masked hashes"
  grep "^SPMASK" $R/fz.err | sort | uniq -c | head -8 | sed 's/^/      /'
else
  echo "    did not build -- $(grep -m1 -i error $R/fz.build | cut -c1-60)"
fi

echo
echo "=== how to read this"
echo "    A site whose calls all have bit 521 clear is a site where widening the mask to"
echo "    0x03 changes nothing the suite computes; a site whose calls all have bit 520 clear"
echo "    is a site where narrowing it to 0x00 changes nothing either. The mask is then"
echo "    pinned by no test, whatever the specification says it must be."
echo "=== done"
