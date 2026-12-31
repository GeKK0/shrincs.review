#!/usr/bin/env python3
"""w1735 evidence generator for TASK-939787 / FND-302634.

Compiles wrap4.c (the four 21x25 normalize routines from field_21x25_impl.h
L41-130 at libsecp521r1 5576d1da) with clang-18 (thumbv6m-none-eabi) and
arm-none-eabi-gcc 13.2.1 (armv6-m) at -O1 -O2 -O3 -Os, parses the -S output
and reports, per routine, the frame slots outside the 84-byte array t that
receive stores before the clear call, and any stores after it.
Compile-only (-S); nothing is linked or executed.
"""
import re, subprocess, os, sys

B = '/home/marian/.hermes/cache/scratch/w1735'
os.chdir(B)
SRC = B + '/srcroot'
INC = ('-nostdinc -isystem /usr/lib/llvm-18/lib/clang/18/include -isystem shim '
       '-I %s/p521/src -I %s/src -I %s/include -I %s/p521/include' % (SRC, SRC, SRC, SRC))
GINC = ('-isystem shim -I %s/p521/src -I %s/src -I %s/include -I %s/p521/include' % (SRC, SRC, SRC, SRC))
GCC = '/home/marian/.hermes/cache/scratch/w1722/crossroot/usr/bin/arm-none-eabi-gcc'
FUNCS = ['w1735_norm', 'w1735_norm_weak', 'w1735_norm_var', 'w1735_ntz']

def run(cmd):
    r = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return r.returncode, (r.stderr.splitlines() or [''])[0]

def tbase_for(lines):
    bi = next((i for i, l in enumerate(lines) if l.startswith('bl')), None)
    if bi is None:
        return None
    r = None
    for l in reversed(lines[:bi]):
        m = re.match(r'movs?\s+r0,\s*(r\d+)', l)
        if m:
            r = m.group(1); break
        m = re.match(r'adds?\s+r0,\s*sp,\s*#(\d+)', l)
        if m:
            return int(m.group(1))
        if re.match(r'movs?\s+r0,\s*sp', l):
            return 0
    if r is None:
        return None
    for l in reversed(lines[:bi]):
        m = re.match(r'adds?\s+' + r + r',\s*sp,\s*#(\d+)', l)
        if m:
            return int(m.group(1))
        if re.match(r'movs?\s+' + r + r',\s*sp\b', l):
            return 0
    return None

def analyze(path, clear_word):
    txt = open(path).read()
    res = []
    for fn in FUNCS:
        m = re.search(r'^' + fn + r':\s*$(.*?)^\s*\.size\s+' + fn, txt, re.M | re.S)
        if not m:
            res.append('%s: MISSING' % fn.replace('w1735_', '')); continue
        lines = [l.strip() for l in m.group(1).splitlines()
                 if l.strip() and not l.strip().startswith('@') and not l.strip().startswith('.')]
        tb = tbase_for(lines)
        ci = None
        for i, l in enumerate(lines):
            if clear_word in l:
                ci = i; break
        offs = set()
        for l in lines[:ci if ci is not None else len(lines)]:
            mm = re.match(r'str\s+r\d+,\s*\[sp(?:,\s*#(\d+))?\]', l)
            if mm:
                k = int(mm.group(1) or 0)
                if tb is None or not (tb <= k < tb + 84):
                    offs.add(k)
        after = 0
        if ci is not None:
            after = sum(1 for l in lines[ci + 1:] if re.match(r'(str|stm)\b', l))
        res.append('%s: t@sp+%s, clear@insn %s/%d, slots outside t=%d%s, stores after clear=%d' % (
            fn.replace('w1735_', ''), tb, ci, len(lines), len(offs),
            (' [' + str(min(offs)) + '..' + str(max(offs)) + ']') if offs else '', after))
    return res

out = []
out.append('w1735 evidence: TASK-939787 (LEAD-auto-GRV-089414-1), lease LSE-348091, finding FND-302634')
out.append('pinned source: rbitcoin-org/libsecp521r1 5576d1da62415864b2046e0e208ad63f89d95258')
out.append('pin: PIN-EXT-ext-libsecp521r1')
for p in ['p521/src/field_21x25_impl.h', 'src/util.h', 'p521/src/field_impl.h', 'p521/README.md']:
    h = subprocess.run(['git', 'hash-object', SRC + '/' + p], capture_output=True, text=True).stdout.strip()
    out.append('  blob %s  %s' % (h, p))
out.append('')
out.append('source compiled: w1735_wrap4.c (#include "field_impl.h" with -DUSE_FORCE_WIDEMUL_INT64, 21x25 backend)')
out.append('compilers:')
out.append('  ' + subprocess.run('clang-18 --version | head -1', shell=True, capture_output=True, text=True).stdout.strip())
out.append('  ' + subprocess.run(GCC + ' --version | head -1', shell=True, capture_output=True, text=True).stdout.strip())
out.append('')
out.append('method: per variant the .s body of each wrapper is parsed; t is the 84-byte array passed')
out.append('to the clear (its base is the address moved into r0 for memcpy: add rX, sp, #N before the')
out.append('first bl). Counted are distinct [sp, #off] store offsets outside [t, t+84) before the')
out.append('clear call, and stores after the clear call. Compile-only (-S), no linking or execution.')
out.append('')
out.append('NOTE: at -O1/-Os clang-18 the single slot outside t is [sp, #4], which holds the input')
out.append('pointer r (stored at entry); it is not a limb. At -O3 normalizes_to_zero clang-18 moves the')
out.append('clear call before the reduction loop (insn 51 of 202) and continues from the spill slots.')
out.append('')
for o in ['O1', 'O2', 'O3', 'Os']:
    f = 'w1735_%s.s' % o
    rc, err = run('clang-18 --target=thumbv6m-none-eabi -%s -std=gnu99 -DUSE_FORCE_WIDEMUL_INT64 %s -S -fno-asynchronous-unwind-tables wrap4.c -o %s' % (o, INC, f))
    out.append('clang-18 18.1.3 --target=thumbv6m-none-eabi -%s  rc=%d %s' % (o, rc, err[:80]))
    for r in analyze(f, 'memclr'):
        out.append('    ' + r)
for o in ['O1', 'O2', 'O3', 'Os']:
    f = 'w1735_gcc_armv6m_%s.s' % o
    rc, err = run('%s -march=armv6-m -mthumb -%s -std=gnu99 -DUSE_FORCE_WIDEMUL_INT64 %s -S -fno-asynchronous-unwind-tables wrap4.c -o %s' % (GCC, o, GINC, f))
    out.append('arm-none-eabi-gcc 13.2.1 -march=armv6-m -mthumb -%s  rc=%d %s' % (o, rc, err[:80]))
    for r in analyze(f, 'memset'):
        out.append('    ' + r)
print('\n'.join(out))
open(B + '/w1735_probe.txt', 'w').write('\n'.join(out) + '\n')
