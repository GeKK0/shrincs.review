#!/usr/bin/env python3
"""Time-aware parse of a compiler -S dump for one function: stack slots vs the w[9] clear.

Scan in order, keep the most recent defining instruction for each register, and when a
store to [sp,#off] appears record that definition. Classification of the stored value:
  raw       plain `ldr rX, [r1, #k]` with k < 72  -> a raw 32-bit half of the input words
  copy      `mov rX, rY` where rY's current value is a raw load from [r1,#k]
  packed-w-copy  the value also feeds a store inside the cleared region (a w word)
  derived   lsls/lsrs/orrs/adds/ands/eors of input-derived values
  const     `movs rX, #0`
  other     address/index/loop bookkeeping
"""
import re, sys

STORE = re.compile(r'^\s*(str|strb|strh)\s+(r\d+),\s*\[sp(?:,\s*#(\d+))?\]')
LDRI  = re.compile(r'^\s*ldr\s+(r\d+),\s*\[(r\d+)(?:,\s*#(\d+))?\]')
MOVR  = re.compile(r'^\s*movs?\s+(r\d+|ip|fp),\s*(r\d+|ip|fp|sp|lr)$')
CONST = re.compile(r'^\s*movs?\s+(r\d+),\s*#(\d+)$')
ALU   = re.compile(r'^\s*(lsls?|lsrs?|asrs?|orrs?|ands?|eors?|adds?|subs?|rsbs?|muls|mvns?|uxtb|sxtb|rev)\s+(r\d+),')
DEF   = re.compile(r'^\s*([a-z]+)\s+(r\d+|ip|fp)\b')

def body(path, fn):
    lines = open(path).read().split('\n')
    out, on = [], False
    for ln in lines:
        if re.match(r'^%s:' % re.escape(fn), ln):
            on = True
        if on:
            out.append(ln)
            if re.match(r'^\s*\.size\s+%s,' % re.escape(fn), ln):
                break
    return out

def detect_clear(b, i):
    """base/len of the memset call at line i, following mov copies in order.

    r0 is expected to hold sp+base at the call; r2 holds the length. A register whose
    value is no longer a known sp-relative constant is dropped from the map (so a loop
    pointer that gets incremented is not mistaken for the base).
    """
    m_map, ln = {}, None
    for j in range(0, i):
        t = b[j].strip()
        m = re.match(r'^movs?\s+(r\d+),\s*sp$', t)
        if m:
            m_map[m.group(1)] = 0
            continue
        m = re.match(r'^adds?\s+(r\d+),\s*sp,\s*#(\d+)$', t)
        if m:
            m_map[m.group(1)] = int(m.group(2))
            continue
        m = re.match(r'^movs?\s+(r\d+),\s*(r\d+)$', t)
        if m:
            v = m_map.get(m.group(2))
            if v is None:
                m_map.pop(m.group(1), None)
            else:
                m_map[m.group(1)] = v
            continue
        m = re.match(r'^movs?\s+r2,\s*#(\d+)$', t)
        if m:
            ln = int(m.group(1))
            continue
        m = re.match(r'^\w+\s+(r\d+),', t)
        if m and m.group(1) in m_map:
            m_map.pop(m.group(1), None)
    return (m_map.get('r0'), ln, i)


def analyse(path, fn='w1745_gb'):
    b = body(path, fn)
    cur, stores, clear = {}, [], None
    for i, ln in enumerate(b):
        t = ln.strip()
        if re.match(r'^bl\s+memset', t):
            clear = detect_clear(b, i)
        m = STORE.match(ln)
        if m:
            reg = m.group(2)
            d = cur.get(reg)
            stores.append(dict(i=i, reg=reg, off=int(m.group(3) or 0), width=m.group(1),
                               defn=d[0] if d else None, kind=d[1] if d else ('unresolved', '')))
            continue  # a store does not define its source register
        m = LDRI.match(t)
        if m:
            off = int(m.group(3) or 0)
            if m.group(2) == 'r1' and off < 72:
                n = off // 4
                cur[m.group(1)] = (t, ('raw', 'a->n[%d] %s' % (n // 2, 'low' if n % 2 == 0 else 'high')))
            else:
                cur[m.group(1)] = (t, ('mem', t))
            continue
        m = MOVR.match(t)
        if m:
            src = cur.get(m.group(2))
            if src:
                k = src[1][0]
                cur[m.group(1)] = (t, (('copy-' + k) if k == 'raw' else src[1][1] and (k, src[1][1])) if k == 'raw' else (k, src[1][1]))
            else:
                cur[m.group(1)] = (t, ('other', ''))
            continue
        m = CONST.match(t)
        if m:
            cur[m.group(1)] = (t, ('const', '#' + m.group(2)))
            continue
        m = ALU.match(t)
        if m:
            cur[m.group(2)] = (t, ('derived', t))
            continue
        m = re.match(r'^\s*(add|adds|sub|subs)\s+(r\d+|ip|fp)\s*,', t)
        if m:
            cur[m.group(2)] = (t, ('addr', t))
            continue
        m = DEF.match(t)
        if m:
            cur[m.group(2)] = (t, ('other', t))
    return b, stores, clear

for path, label in [(p, l) for p, l in zip(sys.argv[1::2], sys.argv[2::2])]:
    b, stores, clear = analyse(path)
    nins = sum(1 for x in b if x.strip() and not x.strip().startswith('@') and not x.strip().startswith('.'))
    print('=== %s  (%s)  instructions=%d' % (label, path, nins))
    if not clear or clear[0] is None:
        print('    clear: could not determine base/len; store offsets=%s' % sorted(set(s['off'] for s in stores)))
        print()
        continue
    base, ln, ci = clear
    print('    clear: bl memset  base=sp+%d  len=%d  -> [sp+%d, sp+%d)  at instruction %d of %d' % (base, ln, base, base + ln, ci, nins))
    inside = sorted(set(s['off'] for s in stores if base <= s['off'] < base + ln))
    outside = sorted(set(s['off'] for s in stores if not (base <= s['off'] < base + ln)))
    print('    distinct [sp,#off] store offsets: %d inside, %d outside' % (len(inside), len(outside)))
    if not outside:
        print('    OUTSIDE: none - every stack store lands inside the cleared w[9]')
        print()
        continue
    inside_defs = set(s['defn'] for s in stores if base <= s['off'] < base + ln)
    tail = {}
    for off in outside:
        ss = [s for s in stores if s['off'] == off]
        last = ss[-1]
        dup = last['defn'] in inside_defs
        cls = 'packed-w-copy' if dup else last['kind'][0]
        tail.setdefault(cls, []).append(off)
        print('      sp+%-3d %-4s last store instr %3d  <- %-30s %-9s %s%s' % (
            off, last['width'], last['i'], last['defn'], last['kind'][0],
            ('(' + last['kind'][1] + ')') if last['kind'][1] else '',
            '  [same value also stored inside w]' if dup else ''))
    print('    summary: %s' % {k: (len(v), v) for k, v in tail.items()})
    print()
