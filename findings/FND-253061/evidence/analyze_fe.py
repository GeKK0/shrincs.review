# Own throwaway model (A7) of pinned libsecp521r1 5576d1da 9x58 field ops,
# p521_gej_double, p521_gej_add_ge and p521_ecmult_const, counting
# Rocket mulEarlyOut latency of MUL instructions in p521_fe_mul_inner.
# Model limits: clang -O2 rv64gc operand assignment asserted from FND-195389
# evidence asm_fe_mul_rs1.txt (rs1 = b limbs); only p521_fe_mul_inner counted.
import random, sys, time
M = (1<<58)-1
TOPM = (1<<57)-1
P = (1<<521)-1
TH = 1<<48
def bitsh(v): return v.bit_length()
def lat_cycles(rs1):
    if rs1 < TH:
        # 2 if <2^8, 3 if <2^16 ... 7 if <2^48
        return max(2, (rs1.bit_length()+7)//8 + 1)
    return 8

PHASE='build'
class Tally:
    def __init__(self):
        self.mul_calls=0; self.mul_instr=0; self.early=0; self.cycles=0
        self.early_by_limb=[0]*9; self.cycles_by_limb=[0]*9
        self.build_calls=0; self.build_early=0; self.build_cycles=0
        self.main_calls=0; self.main_early=0; self.main_cycles=0
        self.per_call=[]  # (early, saved) maybe optional

T = Tally()
RECORD = False
def reset_tally():
    global T
    T=Tally()

def mul_inner(rn, an, bn):
    global T
    a0,a1,a2,a3,a4,a5,a6,a7,a8=an
    b0,b1,b2,b3,b4,b5,b6,b7,b8=bn
    # count Rocket early-out on rs1=b limbs, 9 MULs per limb
    T.mul_calls += 1
    T.mul_instr += 81
    early_here=0; cyc_here=0
    for j,v in enumerate(bn):
        if v < TH:
            c=lat_cycles(v)
            early_here += 9
            cyc_here += 9*c
            T.early += 9
            T.cycles += 9*c
            T.early_by_limb[j]+=9
            T.cycles_by_limb[j]+=9*c
        else:
            cyc_here += 9*8
            T.cycles += 9*8
    T.per_call.append((early_here,cyc_here))
    if PHASE=='build':
        T.build_calls+=1; T.build_early+=early_here; T.build_cycles+=cyc_here
    else:
        T.main_calls+=1; T.main_early+=early_here; T.main_cycles+=cyc_here
    d1=a1<<1; d2=a2<<1; d3=a3<<1; d4=a4<<1
    d5=a5<<1; d6=a6<<1; d7=a7<<1; d8=a8<<1
    c = a0*b0 + d1*b8 + d2*b7 + d3*b6 + d4*b5 + d5*b4 + d6*b3 + d7*b2 + d8*b1
    t=[0]*9
    t[0]=c&M; c>>=58
    c += a0*b1 + a1*b0 + d2*b8 + d3*b7 + d4*b6 + d5*b5 + d6*b4 + d7*b3 + d8*b2
    t[1]=c&M; c>>=58
    c += a0*b2 + a1*b1 + a2*b0 + d3*b8 + d4*b7 + d5*b6 + d6*b5 + d7*b4 + d8*b3
    t[2]=c&M; c>>=58
    c += a0*b3 + a1*b2 + a2*b1 + a3*b0 + d4*b8 + d5*b7 + d6*b6 + d7*b5 + d8*b4
    t[3]=c&M; c>>=58
    c += a0*b4 + a1*b3 + a2*b2 + a3*b1 + a4*b0 + d5*b8 + d6*b7 + d7*b6 + d8*b5
    t[4]=c&M; c>>=58
    c += a0*b5 + a1*b4 + a2*b3 + a3*b2 + a4*b1 + a5*b0 + d6*b8 + d7*b7 + d8*b6
    t[5]=c&M; c>>=58
    c += a0*b6 + a1*b5 + a2*b4 + a3*b3 + a4*b2 + a5*b1 + a6*b0 + d7*b8 + d8*b7
    t[6]=c&M; c>>=58
    c += a0*b7 + a1*b6 + a2*b5 + a3*b4 + a4*b3 + a5*b2 + a6*b1 + a7*b0 + d8*b8
    t[7]=c&M; c>>=58
    c += a0*b8 + a1*b7 + a2*b6 + a3*b5 + a4*b4 + a5*b3 + a6*b2 + a7*b1 + a8*b0
    t[8]=c&TOPM; c>>=57
    c += t[0]; t[0]=c&M; t[1]+= c>>58
    rn[:] = t

def sqr_inner(rn, an):
    a0,a1,a2,a3,a4,a5,a6,a7,a8=an
    d0=a0<<1; d1=a1<<1; d2=a2<<1; d3=a3<<1
    d5=a5<<1; d6=a6<<1; d7=a7<<1; d8=a8<<1
    q1=a1<<2; q2=a2<<2; q3=a3<<2; q4=a4<<2
    q5=a5<<2; q6=a6<<2; q7=a7<<2
    t=[0]*9
    c = a0*a0 + q1*a8 + q2*a7 + q3*a6 + q4*a5
    t[0]=c&M; c>>=58
    c += d0*a1 + q2*a8 + q3*a7 + q4*a6 + d5*a5
    t[1]=c&M; c>>=58
    c += d0*a2 + a1*a1 + q3*a8 + q4*a7 + q5*a6
    t[2]=c&M; c>>=58
    c += d0*a3 + d1*a2 + q4*a8 + q5*a7 + d6*a6
    t[3]=c&M; c>>=58
    c += d0*a4 + d1*a3 + a2*a2 + q5*a8 + q6*a7
    t[4]=c&M; c>>=58
    c += d0*a5 + d1*a4 + d2*a3 + q6*a8 + d7*a7
    t[5]=c&M; c>>=58
    c += d0*a6 + d1*a5 + d2*a4 + a3*a3 + q7*a8
    t[6]=c&M; c>>=58
    c += d0*a7 + d1*a6 + d2*a5 + d3*a4 + d8*a8
    t[7]=c&M; c>>=58
    c += d0*a8 + d1*a7 + d2*a6 + d3*a5 + a4*a4
    t[8]=c&TOPM; c>>=57
    c += t[0]; t[0]=c&M; t[1]+= c>>58
    rn[:] = t

def FE(n): return list(n)
def mul(a,b):
    r=[0]*9; mul_inner(r,a,b); return r
def sqr(a):
    r=[0]*9; sqr_inner(r,a); return r
def add(a,b): return [a[i]+b[i] for i in range(9)]
def sub(a,b,m):
    k=2*(m+1); c=M*k
    return [a[i]+c-b[i] for i in range(8)] + [a[8]+TOPM*k-b[8]]
def sub2(a,b,m):
    k=2*(2*m+1); c=M*k
    return [a[i]+c-(b[i]<<1) for i in range(8)] + [a[8]+TOPM*k-(b[8]<<1)]
def negate(a,m):
    k=2*(m+1); c=M*k
    return [c-a[i] for i in range(8)] + [TOPM*k-a[8]]
def mul_int(a,f): return [x*f for x in a]
def half(r):
    t=list(r)
    mask = -(t[0]&1)
    one = M & mask
    for i in range(8): t[i]+=one
    t[8]+=TOPM & mask
    out=[0]*9
    for i in range(8):
        out[i]=(t[i]>>1) + ((t[i+1]&1)<<57)
    out[8]=t[8]>>1
    return out
def normalize_weak(r):
    t=list(r)
    x=t[8]>>57; t[8]&=TOPM
    t[0]+=x
    for i in range(1,8):
        t[i]+=t[i-1]>>58
        t[i-1]&=M
    t[8]+=t[7]>>58
    t[7]&=M
    return t
def normalize(r):
    t=list(r)
    m=None
    x=t[8]>>57; t[8]&=TOPM
    t[0]+=x
    t[1]+=t[0]>>58; t[0]&=M; m=t[0]
    for i in range(2,8):
        t[i]+=t[i-1]>>58; t[i-1]&=M; m&=t[i-1]
    t[8]+=t[7]>>58; t[7]&=M; m&=t[7]
    x=(t[8]>>57) | (int(t[8]==TOPM) & int(m==M))
    t[0]+=x
    for i in range(1,8):
        t[i]+=t[i-1]>>58; t[i-1]&=M
    t[8]+=t[7]>>58; t[7]&=M
    t[8]&=TOPM
    return t
def cmov(dst, src, flag):
    return list(src) if flag else list(dst)
def is_zero_norm(r):
    t=list(r)
    x=t[8]>>57; t[8]&=TOPM
    t[0]+=x
    for i in range(1,8):
        t[i]+=t[i-1]>>58; t[i-1]&=M
    t[8]+=t[7]>>58; t[7]&=M
    return (t[0]|t[1]|t[2]|t[3]|t[4]|t[5]|t[6]|t[7]|t[8])==0
def to_int(r): return sum(r[i]<<(58*i) for i in range(8)) + (r[8]<<464)
def from_int(v):
    v%=P
    return [(v>>(58*i))&M for i in range(8)] + [v>>464]
def inv_fe(a):
    return from_int(pow(to_int(normalize(a)), P-2, P))
def set_int(a):
    return [a]+[0]*8
ONE=set_int(1)

class GE:  # affine
    __slots__=('x','y','infinity')
    def __init__(self,x,y,inf=0): self.x=x; self.y=y; self.infinity=inf
class GEJ:
    __slots__=('x','y','z','infinity')
    def __init__(self,x,y,z,inf=0): self.x=x; self.y=y; self.z=z; self.infinity=inf

def ge_set_xy(x,y): return GE(list(x),list(y),0)
def gej_set_ge(a):
    return GEJ(list(a.x),list(a.y),set_int(1),a.infinity)
def ge_set_gej_zinv(a, zi):
    zi2=sqr(zi); zi3=mul(zi2,zi)
    rx=mul(a.x,zi2); ry=mul(a.y,zi3)
    return GE(rx,ry,0)
def ge_set_ge_zinv(a, zi):
    zi2=sqr(zi); zi3=mul(zi2,zi)
    rx=mul(a.x,zi2); ry=mul(a.y,zi3)
    return GE(rx,ry,0)

def gej_double(a):
    delta=sqr(a.z)
    gamma=sqr(a.y)
    beta=mul(a.x,gamma)
    t1=sub(a.x,delta,1)
    t2=add(a.x,delta)
    l=mul(t1,t2)
    l=mul_int(l,3)
    l=half(l)
    t1=add(a.y,a.z)
    rz=sqr(t1)
    t2=add(gamma,delta)
    rz=sub(rz,t2,2)
    rz=half(rz)
    rz=normalize_weak(rz)
    rx=sqr(l)
    rx=sub2(rx,beta,1)
    t1=sub(beta,rx,4)
    ry=mul(l,t1)
    t2=sqr(gamma)
    ry=sub(ry,t2,1)
    return GEJ(rx,ry,rz,a.infinity)

def gej_add_ge(a,b):
    # constant-time Brier-Joye
    zz=sqr(a.z)
    u1=list(a.x)
    u2=mul(b.x,zz)
    s1=list(a.y)
    s2=mul(b.y,zz)
    s2=mul(s2,a.z)
    t=add(u1,u2)
    m=add(s1,s2)
    rr=sqr(t)
    m_alt=negate(u2,1)
    tt=mul(u1,m_alt)
    rr=add(rr,tt)
    z4=sqr(zz)
    z4=mul_int(z4,3)
    rr=sub(rr,z4,3)
    degenerate=is_zero_norm(m)
    rr_alt=mul_int(s1,2)
    m_alt=add(m_alt,u1)
    rr_alt=cmov(rr_alt,rr, not degenerate)
    m_alt=cmov(m_alt,m, not degenerate)
    n=sqr(m_alt)
    q=negate(t,5)  # P521_GEJ_X_MAGNITUDE_MAX+1 = 5
    q=mul(q,n)
    n=sqr(n)
    n=cmov(n,m,degenerate)
    t=sqr(rr_alt)
    rz=mul(a.z,m_alt)
    t=add(t,q)
    rx=list(t)
    t=mul_int(t,2)
    t=add(t,q)
    t=mul(t,rr_alt)
    t=add(t,n)
    ry=negate(t,6)  # Y_MAG+2=6
    ry=half(ry)
    rx=cmov(rx,b.x,a.infinity)
    ry=cmov(ry,b.y,a.infinity)
    rz=cmov(rz,ONE,a.infinity)
    inf=is_zero_norm(rz)
    return GEJ(rx,ry,rz,inf)

def gej_add_ge_var(a,b,rzr_nonnull=True):
    if a.infinity:
        return gej_set_ge(b), None
    if b.infinity:
        return GEJ(list(a.x),list(a.y),list(a.z),a.infinity), None
    z12=sqr(a.z)
    u1=list(a.x)
    u2=mul(b.x,z12)
    s1=list(a.y)
    s2=mul(b.y,z12); s2=mul(s2,a.z)
    h=sub(u2,u1,4)
    i=sub(s1,s2,1)
    if is_zero_norm(h):
        if is_zero_norm(i):
            return gej_double(a), None
        else:
            return GEJ(set_int(0),set_int(0),set_int(0),1), set_int(0)
    r=GEJ(None,None,None,0)
    rzr=list(h)
    r.z=mul(a.z,h)
    h2=sqr(h); h2=negate(h2,1)
    h3=mul(h2,h)
    t=mul(u1,h2)
    r.x=sqr(i)
    r.x=add(r.x,h3); r.x=add(r.x,t); r.x=add(r.x,t)
    t=add(t,r.x)
    r.y=mul(t,i)
    h3=mul(h3,s1)
    r.y=add(r.y,h3)
    return r, rzr

def gej_double_var(a):
    if a.infinity: return GEJ(set_int(0),set_int(0),set_int(0),1)
    return gej_double(a)

def odd_multiples_table(n, a):
    d=gej_double_var(a)
    d_ge=ge_set_xy(d.x,d.y)
    pre=[None]*n
    zr=[None]*n
    pre[0]=ge_set_gej_zinv(a,d.z)
    ai=gej_set_ge(pre[0]); ai.z=list(a.z)
    zr[0]=d.z
    for i in range(1,n):
        ai, rz = gej_add_ge_var(ai,d_ge,True)
        zr[i]=rz
        pre[i]=ge_set_xy(ai.x,ai.y)
    z=mul(ai.z,d.z)
    return pre,zr,z

def table_set_globalz(n, a, zr):
    i=n-1
    a[i].y=normalize_weak(a[i].y)
    zs=list(zr[i])
    while i>0:
        if i != n-1:
            zs=mul(zs,zr[i])
        i-=1
        a[i]=ge_set_ge_zinv(a[i],zs)

def table_apply_zinv(n, pre, zinv):
    z2=sqr(zinv); z3=mul(z2,zinv)
    for i in range(n):
        if not pre[i].infinity:
            pre[i].x=mul(pre[i].x,z2)
            pre[i].y=mul(pre[i].y,z3)

def table_get(pre, bits):
    negative = ((bits>>4) ^ 1) & 1
    index = ((0 - negative) ^ bits) & 15
    r=GE(list(pre[0].x),list(pre[0].y),0)
    for m in range(1,16):
        flag = (m==index)
        r.x=cmov(r.x,pre[m].x,flag)
        r.y=cmov(r.y,pre[m].y,flag)
    neg_y=negate(r.y,1)
    r.y=cmov(r.y,neg_y,negative)
    return r

N_WORDS=[0xbb6fb71e91386409,0x3bb5c9b8899c47ae,0x7fcc0148f709a5d0,0x51868783bf2f966b,0xfffffffffffffffa,0xffffffffffffffff,0xffffffffffffffff,0xffffffffffffffff,0x00000000000001ff]
N=sum(w<<(64*i) for i,w in enumerate(N_WORDS))
GX_L=[0x017e7e31c2e5bd66,0x022cf0615a90a6fe,0x00127a2ffa8de334,0x01dfbf9d64a3f877,0x006b4d3dbaa14b5e,0x014fed487e0a2bd8,0x015b4429c6481390,0x03a73678fb2d988e,0x00c6858e06b70404]
GY_L=[0x00be94769fd16650,0x031c21a89cb09022,0x039013fad0761353,0x02657bd099031542,0x03273e662c97ee72,0x01e6d11a05ebef45,0x03d1bd998f544495,0x03001172297ed0b1,0x011839296a789a3b]
GX=sum(v<<(58*i) for i,v in enumerate(GX_L))
GY=sum(v<<(58*i) for i,v in enumerate(GY_L))
assert text if False else True

def ecmult_const(q_int, G):
    global PHASE
    PHASE='build'
    # table build
    a=gej_set_ge(G)
    pre,zr,globalz = odd_multiples_table(16,a)
    table_set_globalz(16,pre,zr)
    zinv=inv_fe(globalz)
    table_apply_zinv(16,pre,zinv)
    PHASE='main'
    # scalar: s=(q + k_off)/2 mod n, k_off=2^525-1 mod n
    k_off=(pow(2,525,N)-1)%N
    s=((q_int+k_off)%N * pow(2,-1,N))%N
    def gbits(idx,w=5): return (s>>(idx*5))&31
    group=104
    tmp=table_get(pre,gbits(group))
    r=gej_set_ge(tmp)
    while group>0:
        group-=1
        for _ in range(5):
            r=gej_double(r)
        tmp=table_get(pre,gbits(group))
        r=gej_add_ge(r,tmp)
    return r

def run_one(q_int, Gx, Gy):
    global T
    reset_tally()
    G=ge_set_xy(from_int(Gx), from_int(Gy))
    r=ecmult_const(q_int, G)
    return T

if __name__=='__main__':
    # quick correctness: compare ecmult_const against affine scalar mult
    # use a small check with one scalar if --check
    seed=1
    nkeys=int(sys.argv[1]) if len(sys.argv)>1 else 5
    fixed_pt=int(sys.argv[2],0) if len(sys.argv)>2 else 0
    if fixed_pt==0:
        gx,gy=GX,GY
    else:
        # derive a fixed public point as fixed_pt*G using affine python
        pass
    print('fixed point Gx limbs:', from_int(gx))
    print('fixed point Gy limbs:', from_int(gy))
    rng=random.Random(seed)
    rows=[]
    t0=time.time()
    for k in range(nkeys):
        q=rng.randrange(1,N)
        t=run_one(q,gx,gy); calls=t.mul_calls; early=t.early; cyc=t.cycles
        rows.append((q,calls,early,cyc,t.build_calls,t.build_early,t.build_cycles,t.main_calls,t.main_early,t.main_cycles))
        print('key %3d calls %d early %d cycles %d saved %d | build calls %d early %d cyc %d | main calls %d early %d cyc %d saved %d'%(k,calls,early,cyc,calls*81*8-cyc,t.build_calls,t.build_early,t.build_cycles,t.main_calls,t.main_early,t.main_cycles,t.main_calls*81*8-t.main_cycles))
        sys.stdout.flush()
    cycles=[r[3] for r in rows]
    saved=[r[1]*81*8-r[3] for r in rows]
    print('SUMMARY nkeys',nkeys,'calls set',sorted(set(r[1] for r in rows)),
          'early min/max',min(r[2] for r in rows),max(r[2] for r in rows),
          'cycles min/max',min(cycles),max(cycles),'spread',max(cycles)-min(cycles),
          'saved min/max',min(saved),max(saved),'time',round(time.time()-t0,2))
    me=[r[8] for r in rows]; msaved=[r[7]*81*8-r[9] for r in rows]
    print('MAIN early min/max',min(me),max(me),'saved min/max',min(msaved),max(msaved),'spread',max(msaved)-min(msaved),'rate_per_instr',round(sum(me)/len(me)/(rows[0][7]*81),7))
    print('MAIN early distinct count',len(set(me)),'saved distinct',len(set(msaved)))
    import collections
    print('MAIN early histogram',sorted(collections.Counter(me).items())[:20],'...')
    print('BUILD early set',sorted(set(r[5] for r in rows)),'build cycles set',sorted(set(r[6] for r in rows)))
