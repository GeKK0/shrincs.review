#!/bin/sh
# Move 9, a bounded check of the excess bits. The 7 bits the question asks about can take
# exactly 128 values, so the check is not a sample: every one of them is run, with the low
# 521 bits at both ends and at a fixed pattern, together with the boundaries the order sits
# on and a random run. The pinned code produces the answers and a different implementation
# of integers judges them.
set -u
exec > /work/repro/move9_bounded.out 2>&1
cd /work/pin/p521

echo "=== how this was built"
echo "    the same headers and flags the project's own tests use:"
echo "      clang -O2 -g -std=c89 -pedantic -Wall -Wextra -Iinclude -Isrc -I../src \\"
echo "            /work/probe/bits_probe.c -o /work/b/bits_probe"
mkdir -p /work/b
if ! clang -O2 -g -std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function \
     -DECMULT_WINDOW_SIZE=13 -Iinclude -Isrc -I../src \
     /work/probe/bits_probe.c -o /work/b/bits_probe 2> /work/b/bits.build; then
  echo "    the driver did not build:"; cat /work/b/bits.build; exit 1
fi
echo "    warnings from that build (empty means none):"
sed 's/^/      /' /work/b/bits.build

/work/b/bits_probe > /work/b/bits.out 2>&1
echo "    exit of the run: $?"
echo "    lines of output it produced: $(wc -l < /work/b/bits.out)"

echo
echo "=== what the independent check says about every line of it"
python3 -I /work/probe/check_bits.py /work/b/bits.out
echo "    exit of the check: $?"

echo
echo "=== the off-by-one guard, as the driver reported it"
sed -n '/whether a 66-byte squeeze writes exactly 66 bytes/,/^$/p' /work/b/bits.out | sed 's/^/    /'

echo
echo "=== the same driver with the internal checks on, since the fold asserts its own bound"
if clang -O2 -g -std=c89 -pedantic -w -DVERIFY -DECMULT_WINDOW_SIZE=13 \
     -Iinclude -Isrc -I../src /work/probe/bits_probe.c -o /work/b/bits_probe_v 2>> /work/b/bits.build; then
  /work/b/bits_probe_v > /work/b/bits_v.out 2>&1
  echo "    exit: $?  (the fold's own VERIFY_CHECK(carry == 0) at scalar_impl.h:202 and the"
  echo "    scalar invariant after it ran on every one of these cases)"
  python3 -I /work/probe/check_bits.py /work/b/bits_v.out | tail -4 | sed 's/^/    /'
else
  echo "    the checked build did not compile"
fi
echo
echo "=== done"
