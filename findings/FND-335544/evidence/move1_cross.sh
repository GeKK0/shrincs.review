#!/bin/sh
# Move 1, other processors. The answer to the question is arithmetic on bytes, so the place
# it could differ is a machine with another word order or another width. The driver and the
# project's own tests are built for s390x (big-endian), powerpc (big-endian) and riscv64, and
# run under emulation; the independent big-integer check judges the driver's output the same
# way on each.
set -u
exec > /work/repro/move1_cross.out 2>&1
cd /work/pin/p521

for arch in s390x powerpc riscv64; do
  case $arch in
    s390x)   CC=s390x-linux-gnu-gcc;   QEMU=qemu-s390x;   LIB=/usr/s390x-linux-gnu ;;
    powerpc) CC=powerpc-linux-gnu-gcc; QEMU=qemu-ppc;     LIB=/usr/powerpc-linux-gnu ;;
    riscv64) CC=riscv64-linux-gnu-gcc; QEMU=qemu-riscv64; LIB=/usr/riscv64-linux-gnu ;;
  esac
  echo "=== $arch"
  if ! command -v $CC > /dev/null; then echo "    no compiler for it here"; continue; fi
  echo "    byte order and word size, as the compiler itself reports them:"
  printf '#include <stdio.h>\n#include <limits.h>\nint main(void){unsigned long x=1;printf("      endian=%%s sizeof(long)=%%d\\n",*(char*)&x?"little":"big",(int)sizeof(long));return 0;}\n' \
    > /work/b/end_$arch.c
  $CC -O2 /work/b/end_$arch.c -o /work/b/end_$arch 2>/dev/null && $QEMU -L $LIB /work/b/end_$arch

  mkdir -p /work/b
  if ! $CC -O2 -g -std=c89 -w -DECMULT_WINDOW_SIZE=13 -Iinclude -Isrc -I../src \
       /work/probe/bits_probe.c -o /work/b/bits_$arch 2> /work/b/bits_$arch.build; then
    echo "    the driver did not build for it:"; head -3 /work/b/bits_$arch.build | sed 's/^/      /'; continue
  fi
  $QEMU -L $LIB /work/b/bits_$arch > /work/b/bits_$arch.out 2>&1
  echo "    driver exit: $?   lines: $(wc -l < /work/b/bits_$arch.out)"
  python3 -I /work/probe/check_bits.py /work/b/bits_$arch.out | sed 's/^/    /'
  echo "    check exit: $?"
  echo "    the off-by-one guard on this machine:"
  sed -n '/whether a 66-byte squeeze writes exactly 66 bytes/,/^$/p' /work/b/bits_$arch.out \
    | tail -2 | sed 's/^/      /'

  echo "    and the project's own scalar tests on this machine:"
  if make B=/work/b/$arch CC=$CC CFLAGS="-O2 -g -w" -j8 /work/b/$arch/test_core \
       > /work/b/$arch.build 2>&1; then
    $QEMU -L $LIB /work/b/$arch/test_core 16 > /work/b/$arch.tc 2>&1 \
      && echo "      test_core PASSED" \
      || echo "      test_core failed -- $(grep -m1 -i 'fail\|CHECK' /work/b/$arch.tc | cut -c1-70)"
  else
    echo "      test_core did not build -- $(grep -m1 -i error /work/b/$arch.build | cut -c1-70)"
  fi
done
echo "=== done"
