#!/bin/sh
# The mutation move of rule 2: omit the second nonce hash output at p521.py L127 and
# run every committed test that touches the reference signer.
set -x
rm -rf /work/mut && cp -a /work/pin /work/mut
sed -i "s|for i in range(2))|for i in range(1))|" /work/mut/test/functional/test_framework/crypto/p521.py
grep -n "range(1))" /work/mut/test/functional/test_framework/crypto/p521.py
for tree in pin mut; do
  echo "##### $tree: the committed framework unit test of the signer"
  ( cd /work/$tree/test/functional && python3 -m unittest -v \
      test_framework.crypto.p521.TestFrameworkP521 2>&1 | tail -6 )
  echo "##### $tree: the committed vectors re-signed"
  python3 /work/repro/vectors-vs-signer.py /work/$tree $tree
done
