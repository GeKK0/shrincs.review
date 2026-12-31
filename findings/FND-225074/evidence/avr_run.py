#!/usr/bin/env python3
"""avr_run.py - execute one leaf function of a clang -S listing for AVR on an instruction-level model.

Purpose: count executed instructions and CPU cycles of p521_sc_gte_n (compiled from the pinned
p521/src/scalar_impl.h) for chosen inputs, and record the direction of every conditional branch.
The model implements only the instructions that occur in these listings; an unknown mnemonic stops it.
Every run checks the function's return value against the arithmetic result (a >= n), so a modelling
mistake in an instruction would show up as a wrong result.

Cycle counts follow the AVR Instruction Set Manual for the classic 8-bit core (ATmega):
ALU/move/immediate instructions 1, ADIW/SBIW 2, LD/LDD 2, PUSH/POP 2, RJMP 2,
conditional branch 1 (not taken) or 2 (taken), RET 5 (devices with a 22-bit program counter, e.g. ATmega2560).

Usage: avr_run.py <listing.s> <function> [samples]
"""
import re, sys, random, collections

N_WORDS = [0xbb6fb71e91386409, 0x3bb5c9b8899c47ae, 0x7fcc0148f709a5d0, 0x51868783bf2f966b,
           0xfffffffffffffffa, 0xffffffffffffffff, 0xffffffffffffffff, 0xffffffffffffffff, 0x1ff]
N = sum(w << (64 * i) for i, w in enumerate(N_WORDS))
SYM = {'p521_sc_n': 0x0200}
ARG = 0x0300

CYC = dict(add=1, adc=1, sub=1, sbc=1, subi=1, sbci=1, cp=1, cpc=1, cpi=1, mov=1, movw=1, ldi=1, clr=1, eor=1,
           andi=1, ori=1, lsl=1, rol=1, lsr=1, ror=1, com=1, neg=1, inc=1, dec=1,
           adiw=2, sbiw=2, ld=2, ldd=2, push=2, pop=2, rjmp=2, ret=5)
BR = {'brne': lambda f: not f['Z'], 'breq': lambda f: f['Z'], 'brsh': lambda f: not f['C'], 'brlo': lambda f: f['C'],
      'brcc': lambda f: not f['C'], 'brcs': lambda f: f['C']}


def load(path, func):
    lines = open(path).read().split('\n')
    start = None
    prog, labels = [], {}
    for i, l in enumerate(lines):
        if l.startswith(func + ':'):
            start = i
            break
    if start is None:
        raise SystemExit('function %s not found' % func)
    for l in lines[start + 1:]:
        if l.startswith('.Lfunc_end'):
            break
        m = re.match(r'^([A-Za-z_.$][\w.$]*):', l)
        if m:
            labels[m.group(1)] = len(prog)
            continue
        s = l.split(';')[0].strip()
        if not s or s.startswith('.'):
            continue
        parts = s.split(None, 1)
        ops = [o.strip() for o in parts[1].split(',')] if len(parts) > 1 else []
        prog.append((parts[0].lower(), ops))
    return prog, labels


def imm(tok):
    m = re.match(r'^(lo8|hi8)\((-\()?([\w.$]+)(?:\+(\d+))?\)?\)$', tok)
    if m:
        v = SYM[m.group(3)] + int(m.group(4) or 0)
        if m.group(2):
            v = (-v) & 0xffff
        return (v & 0xff) if m.group(1) == 'lo8' else ((v >> 8) & 0xff)
    return int(tok, 0) & 0xff


def run(prog, labels, a_words, limit=200000):
    mem = {}
    for i, w in enumerate(N_WORDS):
        for b in range(8):
            mem[SYM['p521_sc_n'] + 8 * i + b] = (w >> (8 * b)) & 0xff
    for i, w in enumerate(a_words):
        for b in range(8):
            mem[ARG + 8 * i + b] = (w >> (8 * b)) & 0xff
    R = [0] * 32
    R[24], R[25] = ARG & 0xff, ARG >> 8          # first pointer argument in r25:r24
    f = {'C': False, 'Z': False}
    stack = []
    pc = 0
    cycles = insns = 0
    dirs = []                                    # (index of branch instruction, taken?)
    reg = lambda t: int(t[1:])

    def sub8(d, r, c, sticky):
        res = d - r - c
        f['C'] = res < 0
        z = (res & 0xff) == 0
        f['Z'] = (z and f['Z']) if sticky else z
        return res & 0xff

    while True:
        if insns > limit:
            raise SystemExit('step limit')
        op, o = prog[pc]
        insns += 1
        nxt = pc + 1
        if op in BR:
            taken = BR[op](f)
            dirs.append((pc, taken))
            cycles += 2 if taken else 1
            if taken:
                nxt = labels[o[0]]
            pc = nxt
            continue
        cycles += CYC[op]
        if op == 'ret':
            break
        elif op == 'rjmp':
            nxt = labels[o[0]]
        elif op == 'push':
            stack.append(R[reg(o[0])])
        elif op == 'pop':
            R[reg(o[0])] = stack.pop()
        elif op == 'ldi':
            R[reg(o[0])] = imm(o[1])
        elif op == 'mov':
            R[reg(o[0])] = R[reg(o[1])]
        elif op == 'movw':
            d, r = reg(o[0]), reg(o[1])
            R[d], R[d + 1] = R[r], R[r + 1]
        elif op == 'clr':
            R[reg(o[0])] = 0
            f['Z'] = True
        elif op == 'eor':
            d = reg(o[0])
            R[d] ^= R[reg(o[1])]
            f['Z'] = R[d] == 0
        elif op == 'andi':
            d = reg(o[0])
            R[d] &= imm(o[1])
            f['Z'] = R[d] == 0
        elif op == 'ori':
            d = reg(o[0])
            R[d] |= imm(o[1])
            f['Z'] = R[d] == 0
        elif op in ('ld', 'ldd'):
            m = re.match(r'^Z(?:\+(\d+))?$', o[1])
            if not m:
                raise SystemExit('unsupported address mode ' + o[1])
            addr = (R[31] << 8 | R[30]) + int(m.group(1) or 0)
            R[reg(o[0])] = mem[addr]
        elif op in ('add', 'adc'):
            d = reg(o[0])
            res = R[d] + R[reg(o[1])] + (1 if (op == 'adc' and f['C']) else 0)
            f['C'] = res > 0xff
            R[d] = res & 0xff
            f['Z'] = R[d] == 0
        elif op == 'sub':
            d = reg(o[0])
            R[d] = sub8(R[d], R[reg(o[1])], 0, False)
        elif op == 'sbc':
            d = reg(o[0])
            R[d] = sub8(R[d], R[reg(o[1])], 1 if f['C'] else 0, True)
        elif op == 'subi':
            d = reg(o[0])
            R[d] = sub8(R[d], imm(o[1]), 0, False)
        elif op == 'sbci':
            d = reg(o[0])
            R[d] = sub8(R[d], imm(o[1]), 1 if f['C'] else 0, True)
        elif op == 'cp':
            sub8(R[reg(o[0])], R[reg(o[1])], 0, False)
        elif op == 'cpc':
            sub8(R[reg(o[0])], R[reg(o[1])], 1 if f['C'] else 0, True)
        elif op == 'cpi':
            sub8(R[reg(o[0])], imm(o[1]), 0, False)
        elif op == 'lsl':
            d = reg(o[0])
            f['C'] = bool(R[d] & 0x80)
            R[d] = (R[d] << 1) & 0xff
            f['Z'] = R[d] == 0
        elif op == 'rol':
            d = reg(o[0])
            c = 1 if f['C'] else 0
            f['C'] = bool(R[d] & 0x80)
            R[d] = ((R[d] << 1) | c) & 0xff
            f['Z'] = R[d] == 0
        elif op == 'adiw':
            d = reg(o[0])
            v = (R[d + 1] << 8 | R[d]) + int(o[1], 0)
            f['C'] = v > 0xffff
            v &= 0xffff
            R[d], R[d + 1] = v & 0xff, v >> 8
            f['Z'] = v == 0
        else:
            raise SystemExit('instruction not modelled: %s %s' % (op, ','.join(o)))
        pc = nxt
    return (R[25] << 8 | R[24]), cycles, insns, dirs


def words(x):
    return [(x >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]


def model_bits(x):
    a = words(x)
    b, bits = 0, []
    for i in range(9):
        blo = 1 if (a[i] & 0xffffffff) < (N_WORDS[i] & 0xffffffff) + b else 0
        hi = ((a[i] >> 32) - (N_WORDS[i] >> 32) - blo) & ((1 << 64) - 1)
        b = hi >> 63
        bits.append(blo)
    return bits


if __name__ == '__main__':
    path, func = sys.argv[1], sys.argv[2]
    cnt = int(sys.argv[3]) if len(sys.argv) > 3 else 2000
    prog, labels = load(path, func)
    rnd = random.Random(20261224)
    fixed = [1, 0xffffffff, N - 1, N, N + 1, (1 << 521) - 1, 0]
    by_cycles = collections.Counter()
    traces = collections.Counter()
    fit = collections.defaultdict(set)
    data_sites = collections.defaultdict(set)
    for k in range(cnt + len(fixed)):
        x = fixed[k] if k < len(fixed) else rnd.randrange(1, 2 * N)
        ret, cyc, ins, dirs = run(prog, labels, words(x))
        assert ret == (1 if x >= N else 0), 'wrong result for 0x%x' % x
        by_cycles[cyc] += 1
        traces[tuple(t for _, t in dirs)] += 1
        z = 9 - sum(model_bits(x))
        fit[z].add(cyc)
        per = collections.defaultdict(list)
        for pcx, t in dirs:
            per[pcx].append(t)
        for pcx, seq in per.items():
            data_sites[pcx].add(tuple(seq))
        if k < 2:
            print('  input 0x%x: return %d, %d instructions, %d cycles, low-half borrow bits %s'
                  % (x, ret, ins, cyc, ''.join(map(str, model_bits(x)))))
    both = sorted(p for p, s in data_sites.items() if len(s) > 1)
    print('  runs: %d (all return values equal [a >= n])' % (cnt + len(fixed)))
    print('  conditional-branch instructions whose direction sequence differs between inputs: %d of %d  (%s)'
          % (len(both), len(data_sites), ', '.join('%s @%d' % (prog[p][0], p) for p in both)))
    print('  distinct branch-direction sequences: %d' % len(traces))
    print('  distinct cycle counts: %d  -> %s' % (len(by_cycles), ', '.join('%d (%d runs)' % (c, n) for c, n in sorted(by_cycles.items()))))
    print('  cycles by Z = number of words without low-half borrow: ' + '; '.join('Z=%d: %s' % (z, sorted(v)) for z, v in sorted(fit.items())))
