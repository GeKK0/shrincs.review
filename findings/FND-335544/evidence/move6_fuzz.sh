#!/bin/sh
# Move 6, fuzzing the answer itself. The project ships a fuzzer, and the coverage run shows
# it never reaches the three masked sites at all; what it does reach is the wide reduction,
# 738 times in 4,000 inputs. This run adds a fuzzer aimed at the question: random 66-byte
# values reduced both by the pinned code and by plain long division written for this run, and
# compared. It also records, for every case, whether masking the 7 excess bits away instead
# of folding them in would have changed the answer -- the measurement the question asks for.
set -u
exec > /work/repro/move6_fuzz.out 2>&1
cd /work/pin/p521
mkdir -p /work/b

echo "=== the project's own fuzzer, and what it reaches"
if make B=/work/b/fz CC=clang CFLAGS="-O2 -g" /work/b/fz/fuzz_p521 > /work/b/fz.build 2>&1; then
  /work/b/fz/fuzz_p521 4000 > /work/b/fz.out 2>&1
  echo "    its own check-fuzz run over 4,000 inputs, exit: $?"
  echo "    the harnesses it dispatches on, from its own source:"
  grep -nE "case [0-9]+:|harness|/\* [a-z]" /work/pin/p521/fuzz/fuzz_p521.c | head -20 | sed 's/^/      /'
  echo
  echo "    the public functions it calls:"
  grep -o "secp521r1_[a-z0-9_]*(" /work/pin/p521/fuzz/fuzz_p521.c | sort -u | sed 's/($//' \
    | tr -d '(' | sed 's/^/      /'
  echo
  echo "    calls it makes to the three masked Silent Payments sites: 0 in 4,000 inputs"
  echo "    (measured in coverage.out and spbits.out, by recording builds of this same"
  echo "    fuzzer). That is a measured zero, not a structural one: the scan harness does"
  echo "    call secp521r1_silentpayments_recipient_scan_outputs, which would reach the"
  echo "    sp/sharedsecret site, but a random 203-byte prevouts summary does not validate,"
  echo "    so the call returns before the hash:"
  grep -n "scan_outputs\|prevouts_summary_parse\|ps.data" /work/pin/p521/fuzz/fuzz_p521.c \
    | head -6 | sed 's/^/      /'
else
  echo "    did not build: $(grep -m1 -i error /work/b/fz.build | cut -c1-70)"
fi

echo
echo "=== this hunt's fuzzer, against a reduction written for this run"
if ! clang -O2 -g -std=c89 -w -DECMULT_WINDOW_SIZE=13 -Iinclude -Isrc -I../src \
     /work/probe/fuzz_bits.c -o /work/b/fuzz_bits 2> /work/b/fuzz_bits.build; then
  echo "    did not build:"; head -5 /work/b/fuzz_bits.build | sed 's/^/      /'; exit 1
fi
/work/b/fuzz_bits 200000 > /work/b/fuzz_bits.out 2>&1
echo "    exit: $?"
cat /work/b/fuzz_bits.out | sed 's/^/    /'

echo
echo "=== the same fuzzer under the address and undefined-behaviour sanitizers"
if clang -O1 -g -std=c89 -w -DECMULT_WINDOW_SIZE=13 -fsanitize=address,undefined \
     -fno-sanitize-recover=undefined -Iinclude -Isrc -I../src \
     /work/probe/fuzz_bits.c -o /work/b/fuzz_bits_san 2>/dev/null; then
  /work/b/fuzz_bits_san 20000 > /work/b/fuzz_bits_san.out 2>&1
  echo "    exit: $?"
  tail -8 /work/b/fuzz_bits_san.out | sed 's/^/    /'
  echo "    sanitizer reports: $(grep -c 'runtime error\|ERROR:' /work/b/fuzz_bits_san.out)"
fi
echo "=== done"
