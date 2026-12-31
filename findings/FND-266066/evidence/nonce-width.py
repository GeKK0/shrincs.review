"""What the untested property is worth: the width of the nonce the two signers derive.

doc/p2mr-pqc.md L180-182 gives the reason for the 1024 bits: "so that its bias
modulo the 521-bit order is negligible".  This measures the nonce the pinned signer
and the one-output mutant actually produce, over the keys and messages of the
committed vectors, by recomputing the same derivation here.
"""
import json, importlib.util, sys, re
def load(root):
    spec = importlib.util.spec_from_file_location('p521_'+root.replace('/','_'),
            root+'/test/functional/test_framework/crypto/p521.py')
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m

pin = load('/work/pin')
vectors = json.load(open('/work/pin/src/test/data/p521_schnorr_vectors.json'))
print('order n has', pin.ORDER.bit_length(), 'bits')
for outputs in (2, 1):
    ks = []
    seen = set()
    for v in vectors:
        if not v['valid'] or v['comment'] in seen: continue
        seen.add(v['comment'])
        m = re.match(r'^key (\d+)', v['comment'])
        if m: sk = pin.generate_key(bytes([int(m.group(1))]))[0]
        elif re.match(r'^secret key (\d+)$', v['comment']):
            sk = int(v['comment'].split()[-1]).to_bytes(pin.ELEMENT_SIZE, 'big')
        elif re.match(r'^secret key n-(\d+)$', v['comment']):
            sk = (pin.ORDER - int(v['comment'].split('-')[-1])).to_bytes(pin.ELEMENT_SIZE, 'big')
        else: continue
        d = int.from_bytes(sk, 'big')
        point = pin.point_mul(d, pin.G)
        if point[1] % 2 == 1: d = pin.ORDER - d
        pub = point[0].to_bytes(pin.ELEMENT_SIZE, 'big')
        msg = bytes.fromhex(v['msg'])
        t = pin.tagged_hash("P521Schnorr/aux", d.to_bytes(pin.ELEMENT_SIZE, 'big') + bytes(32))
        wide = b''.join(pin.tagged_hash("P521Schnorr/nonce", bytes([i]) + t + pub + msg)
                        for i in range(outputs))
        ks.append(int.from_bytes(wide, 'big') % pin.ORDER)
    print(f'{outputs} hash output(s): {len(ks)} nonces over the committed keys and messages; '
          f'widest {max(k.bit_length() for k in ks)} bits, narrowest {min(k.bit_length() for k in ks)} bits; '
          f'every nonce below 2^512: {all(k < 1 << 512 for k in ks)}')
    print(f'    a nonce above 2^512, which only the full 1024-bit derivation can reach: {sum(1 for k in ks if k >= 1 << 512)} of {len(ks)}')
