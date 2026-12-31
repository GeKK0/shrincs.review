"""L6: cost model (validated on openE902 RTL in FND-200523 and re-checked below) for pinned p521_scalar_mul."""
import sys, random, statistics; sys.path.insert(0,'.')
from emu import Emu
N=0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409
e=Emu('em.elf')
sy=e.sy; ds,de,er=sy['__data_start__'],sy['__data_end__'],sy['__erodata']
e.uc.mem_write(ds,bytes(e.uc.mem_read(er,de-ds)))
random.seed(11)
def run(a,b):
    e.call('em_load',a.to_bytes(66,'big')+b.to_bytes(66,'big'))
    c,n,_=e.call('em_mul')
    out=e.call('em_out')[2]
    assert int.from_bytes(out,'big')==a*b%N, 'wrong product'
    return c,n
r=random.randrange(1,N)   # public value (e.g. ECDSA r)
cs=[]
for i in range(int(sys.argv[1])):
    d=random.randrange(1,N); c,n=run(r,d); cs.append(c)
print('scalar_mul(r_public, d_secret): %d secrets, model mul-cycles min %d max %d mean %.0f sd %.0f distinct %d nmul %d'%(len(cs),min(cs),max(cs),statistics.mean(cs),statistics.pstdev(cs),len(set(cs)),n))
d=random.randrange(1,N); print('repeat same d:',run(r,d)[0],run(r,d)[0],' d^1:',run(r,d^1)[0])
cs2=[run(random.randrange(1,N),d)[0] for _ in range(200)]
print('scalar_mul(a varying, d fixed): 200 a, min %d max %d sd %.0f'%(min(cs2),max(cs2),statistics.pstdev(cs2)))
# low-weight vs high-weight secret halves
small=[run(r,random.randrange(1,2**260))[0] for _ in range(50)]
print('d < 2^260 (upper 4 limbs zero): mean %.0f vs full-size mean %.0f'%(statistics.mean(small),statistics.mean(cs)))
