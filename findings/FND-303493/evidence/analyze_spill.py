import re, sys

def analyze(path, fn):
    txt = open(path).read()
    m = re.search(r'^' + fn + r':\s*$(.*?)^\s*\.size\s+' + fn, txt, re.M | re.S)
    if not m:
        return None
    b = m.group(1)
    ins = [l.strip() for l in b.splitlines() if l.strip() and not l.strip().startswith('@') and not l.strip().startswith('.')]
    # find last clear call and its base/len
    clr = [i for i, l in enumerate(ins) if 'memclr' in l or 'memset' in l]
    base = length = None
    if clr:
        ci = clr[-1]
        seg = ins[max(0, ci - 8):ci]
        for s in seg:
            mm = re.search(r'add\s+r\d+,\s*sp,\s*#(\d+)', s)
            if mm:
                base = int(mm.group(1))
        for s in seg:
            mm = re.search(r'movs\s+r1,\s*#(\d+)', s)
            if mm:
                length = int(mm.group(1))
    stores = {}
    for i, l in enumerate(ins):
        mm = re.match(r'str\s+r\d+,\s*\[sp(?:,\s*#(\d+))?\]', l)
        if mm:
            stores.setdefault(int(mm.group(1) or 0), []).append(i)
    outside = {}
    if base is not None and length is not None:
        for off in sorted(stores):
            if off < base or off >= base + length:
                outside[off] = stores[off]
    return {'n': len(ins), 'clear': clr, 'base': base, 'len': length,
            'frame': (re.search(r'sub\s+sp,\s+#(\d+)', b).group(1) if re.search(r'sub\s+sp,\s+#(\d+)', b) else '?'),
            'nsp': len(stores), 'outside': outside, 'ins': ins}

if __name__ == '__main__':
    fn = sys.argv[1]
    for O in ['O1', 'O2', 'O3', 'Os']:
        for pre in ['w1745_9_', 'w1745_9gcc_']:
            p = '/home/marian/.hermes/cache/scratch/w1745/%s%s.s' % (pre, O)
            r = analyze(p, fn)
            if not r:
                continue
            print('%s %s %s: n=%d frame=%s clear_at=%s base=%s len=%s sp_offsets=%d outside=%s' % (
                pre, O, fn, r['n'], r['frame'], r['clear'], r['base'], r['len'], r['nsp'], sorted(r['outside'])))
            for off, idxs in sorted(r['outside'].items()):
                i = idxs[-1]
                print('   sp+%3d n=%d last@%d: %s' % (off, len(idxs), i, ' ; '.join(r['ins'][max(0, i - 2):i + 1])[:160]))
