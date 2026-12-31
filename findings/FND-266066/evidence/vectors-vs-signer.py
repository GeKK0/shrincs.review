"""Does omitting the second nonce hash output change the committed deterministic
P-521 signing outputs, and does any committed test notice?

Re-signs the valid rows of src/test/data/p521_schnorr_vectors.json with the pinned
reference signer test/functional/test_framework/crypto/p521.py and compares the
bytes, then reports how the comparison turns out.  Run on the pin and on a mutant
whose line 127 joins one hash output instead of two.
"""
import json, sys, hashlib, importlib.util, re

root = sys.argv[1]          # the tree to test
label = sys.argv[2]
spec = importlib.util.spec_from_file_location(
    'p521', root + '/test/functional/test_framework/crypto/p521.py')
p521 = importlib.util.module_from_spec(spec); spec.loader.exec_module(p521)

vectors = json.load(open(root + '/src/test/data/p521_schnorr_vectors.json'))

def seckey_of(comment):
    m = re.match(r'^key (\d+)', comment)
    if m: return p521.generate_key(bytes([int(m.group(1))]))[0]
    m = re.match(r'^secret key (\d+)$', comment)
    if m: return int(m.group(1)).to_bytes(p521.ELEMENT_SIZE, 'big')
    m = re.match(r'^secret key n-(\d+)$', comment)
    if m: return (p521.ORDER - int(m.group(1))).to_bytes(p521.ELEMENT_SIZE, 'big')
    return None

seen = set()
tried = same = differ = 0
verified = 0
examples = []
for v in vectors:
    if not v['valid']: continue
    if v['comment'] in seen: continue   # 14 valid comments repeat with a second, unidentified aux
    seen.add(v['comment'])
    sk = seckey_of(v['comment'])
    if sk is None: continue
    msg = bytes.fromhex(v['msg'])
    want = bytes.fromhex(v['sig'])
    pub = bytes.fromhex(v['pubkey'])
    got = p521.sign_schnorr(sk, msg)
    tried += 1
    if got == want: same += 1
    else:
        differ += 1
        if len(examples) < 2:
            examples.append((v['comment'], want[:8].hex(), got[:8].hex()))
    if p521.verify_schnorr(pub, got, msg): verified += 1

print(f'[{label}] committed valid rows re-signed: {tried}; '
      f'byte-identical to the committed sig: {same}; different: {differ}; '
      f'the re-signed signature verifies under the committed pubkey: {verified} of {tried}')
for c, w, g in examples:
    print(f'    row "{c}": committed sig starts {w}, this signer gives {g}')
print(f'[{label}] nonce hash outputs joined at p521.py line 127: '
      f'{open(root + "/test/functional/test_framework/crypto/p521.py").read().splitlines()[126].strip()}')
