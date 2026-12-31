#!/usr/bin/env python3
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch.
"""For each pair 'port_header:upstream_header' given, the functions declared in both and whether a comment stands
right above each declaration (a block ending in */ on the nearest non-blank line before it)."""
import re, sys
def scan(path, prefix):
    lines = open(path).read().split('\n'); out = {}
    for i, l in enumerate(lines):
        m = re.match(r'\s*(?:SECP256K1_INLINE\s+)?static\s+[\w\s\*]+?\b' + prefix + r'(\w+)\s*\(', l)
        if m and l.rstrip().endswith(';'):
            j = i - 1
            while j >= 0 and lines[j].strip() == '': j -= 1
            out[m.group(1)] = j >= 0 and lines[j].strip().endswith('*/')
    return out
verbose = sys.argv[1] == '-v'
for pair in sys.argv[2 if verbose else 1:]:
    p, u = pair.split(':')
    port = scan(p, 'p521_'); up = scan(u, 'secp256k1_')
    common = sorted(set(port) & set(up))
    lost = [k for k in common if up[k] and not port[k]]
    print("%s against upstream %s: declared %d and %d, in both %d; commented above the declaration: upstream %d, port %d of those %d (port, all its own: %d of %d)" % (
        p.split('/p521/')[-1] if '/p521/' in p else p, u.split('/')[-1], len(port), len(up), len(common),
        sum(up[k] for k in common), sum(port[k] for k in common), len(common), sum(port.values()), len(port)))
    if verbose:
        print("  commented upstream, bare in the port (%d): %s" % (len(lost), ", ".join(lost)))
