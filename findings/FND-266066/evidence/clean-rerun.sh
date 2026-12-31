#!/bin/sh
# Rule 3 of 'Looking for a finding': the same two runs again from a clean copy of the
# pinned tree, extracted anew on the host into /work/clean, with only the repro files
# copied in.
set -x
rm -rf /work/clean/mut && cp -a /work/clean/pin /work/clean/mut
sed -i "s|for i in range(2))|for i in range(1))|" /work/clean/mut/test/functional/test_framework/crypto/p521.py
for tree in pin mut; do
  echo "##### clean $tree: committed framework unit test"
  ( cd /work/clean/$tree/test/functional && python3 -m unittest test_framework.crypto.p521.TestFrameworkP521 2>&1 | tail -4 )
  echo "##### clean $tree: committed vectors re-signed"
  python3 /work/repro/vectors-vs-signer.py /work/clean/$tree "clean-$tree"
done
