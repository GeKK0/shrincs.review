Evidence for FND-269932 (task TASK-978667, lease LSE-311666).

Files:
- repro_sign_length.py: loads the pinned p2mr.py / crypto/shrincs.py / crypto/p521.py
  unchanged (import shims for .key and .script, unused on the sign path) and executes
  ShrincsKey.sign and sign_pqc_shrincs on 32-, 31- and 33-byte messages on the
  stateless (depth-0) and stateful (balanced depth-1) paths, with shrincs_verify
  controls over the same and the 32-byte messages.
- repro_sign_length.out.txt: output of `python3 -I repro_sign_length.py` (CPython,
  23.5 s).

Blobs verified with git hash-object at shrincsnet/bitcoin-dev commit
d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node):
  test/functional/test_framework/p2mr.py          c60c44d37441c2a1f128e05fe415a28bc49f39b3
  test/functional/test_framework/crypto/shrincs.py 7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  test/functional/test_framework/crypto/p521.py    059df675256ef1f5632f3dcf8e0f214987d81d37
