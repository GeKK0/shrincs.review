#!/usr/bin/env python3
"""Independent byte-level derivation for FND-242407; imports no contributor code.

Usage: python3 -I equal_hash.py /path/to/notes/000011-bitcoin-upgrade
The directory argument is used only to verify three public source blob IDs.
"""
import hashlib
import json
import sys
from pathlib import Path

CN = Path(sys.argv[1]).resolve()
EXPECTED = {
    'scripts/channel/one_time_key.py': '1bc9ca422c4b82884ba6dd7ae12a44793eb9db8a',
    'scripts/channel/leaves.py': 'ecbf973dbcae47bb5ad61653312fd646dfdda0fb',
    'appendices/a-channel.md': '07b254020517c972388883f6a798d80caf562e22',
}

def blob_id(path):
    data = path.read_bytes()
    return hashlib.sha1(b'blob ' + str(len(data)).encode() + b'\0' + data).hexdigest()

for relative, expected in EXPECTED.items():
    assert blob_id(CN / relative) == expected

H = lambda b: hashlib.sha256(b).digest()
def tagged(tag, data):
    digest = H(tag)
    return H(digest + digest + data)
def branch(a, b):
    return tagged(b'TapBranch', b''.join(sorted((a, b))))
def root_from_path(leaf, path):
    for sibling in path:
        leaf = branch(leaf, sibling)
    return leaf

def fold(hashes):
    nodes = list(hashes)
    while len(nodes) > 1:
        nodes = nodes[:-2] + [branch(nodes[-2], nodes[-1])]
    return nodes[0]

# Independent implementation of the serialization semantics being reviewed.
# These values are public stand-ins, not keys, secrets, or upstream vectors.
push = lambda b: bytes([len(b)]) + b
lock = lambda h: b'\x82\x01\x20\x88\xa8' + push(h) + b'\x88'
key = bytes(range(1, 49))
peer_key = bytes(range(49, 97))
derived_key = bytes(range(97, 145))
payment_hash = bytes(range(32))
revocation_hash = bytes(range(32))
leaf_version = 0xc2

def typed_key(k):
    return push(b'\x01' + k) + b'\xad'
def leaf(conditions):
    parts = {
        'revocation': lock(revocation_hash),
        'preimage': lock(payment_hash),
        'peer': typed_key(peer_key),
        'holder': typed_key(key),
        'derived': b'\x82' + push((549).to_bytes(2, 'little')) + b'\x88' + typed_key(derived_key),
        'locktime': b'',
    }
    script = b''.join(parts[c] for c in conditions) + b'\x51'
    return tagged(b'TapLeaf', bytes([leaf_version]) + push(script) + b''), script

penalty, penalty_script = leaf(('revocation', 'peer'))
claim, claim_script = leaf(('preimage', 'peer'))
timeout, timeout_script = leaf(('derived', 'holder', 'locktime'))
assert penalty_script == claim_script
assert len(penalty_script) == 91
assert penalty == claim
assert penalty != timeout
assert revocation_hash == payment_hash

# Layout 0: root = Branch(P, Branch(C,T)); P=C=L.
L, T = penalty, timeout
layout0_root = branch(L, branch(L, T))
shallow_path = [branch(L, T)]
deep_path = [T, L]
assert layout0_root == fold([L, L, T])
assert root_from_path(L, shallow_path) == layout0_root
assert root_from_path(L, deep_path) == layout0_root
shallow_control = bytes([leaf_version | 1]) + b''.join(shallow_path)
deep_control = bytes([leaf_version | 1]) + b''.join(deep_path)
assert (len(shallow_control), len(deep_control)) == (33, 65)
assert shallow_control != deep_control

# Layout 1 gives the same different-depth split after rotation.
layout1_root = fold([L, T, L])
layout1_shallow = [branch(T, L)]
layout1_deep = [T, L]
assert root_from_path(L, layout1_shallow) == layout1_root
assert root_from_path(L, layout1_deep) == layout1_root
assert layout1_shallow != layout1_deep

# Layout 2 puts the duplicates together at one depth with identical paths.
layout2_root = fold([T, L, L])
layout2_left = [L, T]
layout2_right = [L, T]
assert root_from_path(L, layout2_left) == layout2_root
assert root_from_path(L, layout2_right) == layout2_root

positions = (1, 2, 10, 100, 219)
offered = sum(positions) * 3
all_instances = 2 * offered
assert (offered, all_instances) == (996, 1992)
assert offered * 2 // 3 == 664
assert offered // 3 == 332

# Witness hashes illustrate that fixed body + different witness has different
# wtxid. Placeholder signatures were not executed and are not claimed valid.
def compact(n):
    if n < 253:
        return bytes([n])
    assert n <= 0xffff
    return b'\xfd' + n.to_bytes(2, 'little')
def witness_yaml(items):
    return compact(len(items)) + b''.join(compact(len(x)) + x for x in items)
preimage = bytes(reversed(range(32)))
signature = bytes(549)
script = penalty_script
w_shallow = witness_yaml([signature, preimage, script, shallow_control])
w_deep = witness_yaml([signature, preimage, script, deep_control])
assert len(w_deep) - len(w_shallow) == 32
assert H(H(w_shallow)) != H(H(w_deep))

result = {
    'verified_blobs': len(EXPECTED),
    'equal_leaf_script_bytes': len(script),
    'penalty_leaf': penalty.hex(),
    'claim_leaf': claim.hex(),
    'timeout_leaf': timeout.hex(),
    'layout0_root': layout0_root.hex(),
    'layout0_shallow_control': shallow_control.hex(),
    'layout0_deep_control': deep_control.hex(),
    'controls_recompute_same_root': True,
    'control_length_delta': len(w_deep) - len(w_shallow),
    'layout0_witness_hash_shallow': H(H(w_shallow)).hex(),
    'layout0_witness_hash_deep': H(H(w_deep)).hex(),
    'layout1_distinct_depths': True,
    'layout2_identical_paths': True,
    'offered_layout_instances_equal_hash': offered,
    'offered_layouts_with_distinct_paths': 664,
    'offered_layouts_with_identical_paths': 332,
    'all_original_layout_instances': all_instances,
}
print(json.dumps(result, indent=2, sort_keys=True))
