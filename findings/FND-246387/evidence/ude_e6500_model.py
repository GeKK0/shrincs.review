# Own model (not a hardware run) of p521_modinv64 (pinned modinv64_impl.h b86d0964, CT path) with e6500 mulld/mulhd timing
# classes from E6500RM Rev 0 Table 10-2. Operand roles from clang 21 -O2 ppc64 asm: rB = t->u/v/q/r
# (72 of 72 muls in update_fg_62, 72 of 110 in update_de_62), rB = modulus.v[i] for the md/me products.
import random, sys
M64=(1<<64)-1; M62=(1<<62)-1; LIMBS=9; ITERS=22
P=(1<<521)-1
def s64(x): x&=M64; return x-(1<<64) if x>>63 else x
def small(x):  # LZB(x)>32 or LZB(~x)>32  <=> -2^31 <= x < 2^31
    return -(1<<31) <= s64(x) < (1<<31)
def lat_rep(a,b):
    if not small(b): return 7,4
    if not small(a): return 5,2
    return (4,2) if s64(a)>=0 else (5,2)
def to62(x):
    v=[]
    for i in range(LIMBS-1): v.append(x&M62); x>>=62
    v.append(x)  # top limb, signed (python int)
    return v
MOD=to62(P); INV62=pow(P,-1,1<<62)
def divsteps_59(zeta,f0,g0):
    u,v,q,r=8,0,0,8; f,g=f0&M64,g0&M64
    for i in range(3,62):
        c1=(s64(zeta)>>63)&M64; mask1=c1; c2=g&1; mask2=(-c2)&M64
        x=((f^mask1)-mask1)&M64; y=((u^mask1)-mask1)&M64; z=((v^mask1)-mask1)&M64
        g=(g+(x&mask2))&M64; q=(q+(y&mask2))&M64; r=(r+(z&mask2))&M64
        mask1&=mask2
        zeta=s64((zeta^s64(mask1))-1)
        f=(f+(g&mask1))&M64; u=(u+(q&mask1))&M64; v=(v+(r&mask1))&M64
        g>>=1; u=(u<<1)&M64; v=(v<<1)&M64
    return zeta,(s64(u),s64(v),s64(q),s64(r))
class Acc:
    def __init__(s): s.n7=0; s.rep=0; s.lat=0; s.nmul=0
    def mul(s,a,b,pair=True):  # one C product = mulld + mulhd (both same operands)
        for _ in range(2 if pair else 1):
            l,r=lat_rep(a,b); s.lat+=l; s.rep+=r; s.nmul+=1; s.n7+= (l==7)
def update_de(d,e,t,acc):
    u,v,q,r=t
    sd=-1 if d[8]<0 else 0; se=-1 if e[8]<0 else 0
    md=(u&sd)+(v&se); me=(q&sd)+(r&se)
    di,ei=d[0],e[0]
    for (a,b) in ((di,u),(ei,v),(di,q),(ei,r)): acc.mul(a,b)
    cd=u*di+v*ei; ce=q*di+r*ei
    md=s64(md-((INV62*(cd&M64)+md)&M62)); me=s64(me-((INV62*(ce&M64)+me)&M62))
    acc.mul(md,MOD[0]); acc.mul(me,MOD[0])
    cd+=MOD[0]*md; ce+=MOD[0]*me
    assert cd&M62==0 and ce&M62==0
    cd>>=62; ce>>=62
    for i in range(1,LIMBS):
        di,ei=d[i],e[i]
        for (a,b) in ((di,u),(ei,v),(di,q),(ei,r),(md,MOD[i]),(me,MOD[i])): acc.mul(a,b)
        cd+=u*di+v*ei+MOD[i]*md; ce+=q*di+r*ei+MOD[i]*me
        d[i-1]=cd&M62; cd>>=62; e[i-1]=ce&M62; ce>>=62
    d[8]=s64(cd); e[8]=s64(ce)
def update_fg(f,g,t,acc):
    u,v,q,r=t
    cf=cg=0
    for i in range(LIMBS):
        fi,gi=f[i],g[i]
        for (a,b) in ((fi,u),(gi,v),(fi,q),(gi,r)): acc.mul(a,b)
        cf+=u*fi+v*gi; cg+=q*fi+r*gi
        if i==0: assert cf&M62==0 and cg&M62==0
        else: f[i-1]=cf&M62; g[i-1]=cg&M62
        cf>>=62; cg>>=62
    f[8]=s64(cf); g[8]=s64(cg)
def val(v): return sum(v[i]<<(62*i) for i in range(LIMBS))
def modinv64(x):
    acc=Acc(); d=to62(0); e=to62(1); f=list(MOD); g=to62(x); zeta=-1; conv=None
    for it in range(ITERS):
        zeta,t=divsteps_59(zeta,f[0],g[0])
        update_de(d,e,t,acc); update_fg(f,g,t,acc)
        if conv is None and val(g)==0: conv=it+1
    assert val(g)==0 and abs(val(f))==1
    D=val(d)*(1 if val(f)==1 else -1)%P
    assert D*x%P==1
    return acc,conv
# Counts only the 72 update_de_62 multiplies per call whose rB is u, v, q or r (clang 21 -O2 roles,
# ude_roles_O2.txt). Each matrix entry is rB of 18 of them; an entry that fits in 31 signed bits
# moves its 18 from 7 cycles / repeat 4 to 4-5 cycles / repeat 2 (E6500RM Rev 0 Table 10-2).
if __name__=='__main__':
    import collections
    n=int(sys.argv[1]) if len(sys.argv)>1 else 300; random.seed(7)
    orig=divsteps_59; small_it=collections.Counter(); slow=[]; rep=[]
    for k in range(n):
        calls=[]
        def ds(z,f0,g0):
            z2,t=orig(z,f0,g0); calls.append(t); return z2,t
        globals()['divsteps_59']=ds
        modinv64(random.randrange(1,P))
        globals()['divsteps_59']=orig
        nslow=0
        for it,t in enumerate(calls):
            for x in t:
                if small(x): small_it[it]+=1
                else: nslow+=18
        slow.append(nslow); rep.append(nslow*4+(1584-nslow)*2)
    print('inputs',n,'calls/inversion',ITERS,'secret-rB update_de_62 muls/inversion',72*ITERS)
    print('slow-class (7c, rep 4) of those: min',min(slow),'max',max(slow),'distinct',len(set(slow)))
    print('their repeat-rate sum (cycles): min',min(rep),'max',max(rep),'distinct',len(set(rep)))
    print('fraction of u,v,q,r entries in 31 signed bits, by call:')
    print(' '.join('%d:%.2f'%(it,small_it[it]/(4*n)) for it in range(ITERS)))
