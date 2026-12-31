# MC68000 MULU.W timing model for p521_scalar_mul(&s,&e,&sk)
# slot map per mul64(a,b) verified in FND-309616 evidence/ANALYSIS.txt:
#   b-side 17: b0_lo*6, b0_hi*4, b1_lo*3, b1_hi*4
#   a-side 11: a0_lo*3, a0_hi*4, a1_hi*4      const-0: 12
import math
def hw(v):  return [(v >> (16*k)) & 0xffff for k in range(4)]
def pc(x):  return bin(x).count('1')
A_W = [3, 4, 0, 4]; B_W = [6, 4, 3, 4]

lines = open('mul64_calls.txt').read().splitlines()
sigs, cur = {}, None
for ln in lines:
    if ln.startswith('SIG'):
        cur = int(ln.split()[1]); sigs[cur] = []
    elif ln.startswith('M') and cur is not None:
        a, b = [int(x, 16) for x in ln.split()[1:3]]
        sigs[cur].append((a, b))

sk_limbs = list(dict.fromkeys(b for _, b in sigs[0][:81]))
assert len(sk_limbs) == 9
tail_bs = set(b for _, b in sigs[0][81:])
assert not (tail_bs & set(sk_limbs)), "stage boundary wrong"
print(f"stage1 schoolbook: 81 calls (9x9 e*sk); tail 75 = reduction (45 h0*nc + 25 h1*nc + 5 set_b66_wide)")
for i, calls in sorted(sigs.items()):
    st1, tail = calls[:81], calls[81:]
    W_sk = sum(w*pc(h) for a, b in st1 for w, h in zip(B_W, hw(b)))
    W_e  = sum(w*pc(h) for a, b in st1 for w, h in zip(A_W, hw(a)))
    X    = sum(w*pc(h) for a, b in tail for w, h in zip(A_W, hw(a)))
    const_b = sum(w*pc(h) for a, b in tail for w, h in zip(B_W, hw(b)))
    T = 6040*38 + 2*(W_sk + W_e + X + const_b)
    resid = T - 2*W_e - 2*const_b - 6040*38
    print(f"sig {i}: T={T:,} | W_sk={W_sk:,} | X={X:,} | resid={resid:,} | resid-2*W_sk={resid-2*W_sk:,}")
W = sum(w*pc(h) for a, b in sigs[0][:81] for w, h in zip(B_W, hw(b)))
print(f"\nW_sk = {W:,} constant across sigs (same key); max {81*17*16} -> log2 = {math.log2(81*17*16+1):.2f} bits")
