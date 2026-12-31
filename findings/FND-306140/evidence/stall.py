import sys,random,collections,re,subprocess
from unicorn import *; from unicorn.mips_const import *
from elftools.elf.elffile import ELFFile
L=[0xbb6fb71e91386409,0x3bb5c9b8899c47ae,0x7fcc0148f709a5d0,0x51868783bf2f966b,0xfffffffffffffffa,0xffffffffffffffff,0xffffffffffffffff,0xffffffffffffffff,0x1ff]
N=sum(w<<(64*i) for i,w in enumerate(L)); P=2**521-1
elf=ELFFile(open('h.elf','rb')); sym={s.name:s['st_value'] for s in elf.get_section_by_name('.symtab').iter_symbols()}
dis=subprocess.run(['mipsel-linux-gnu-objdump','-d','h.elf'],capture_output=True,text=True).stdout
INS={int(m.group(1),16):m.group(2) for m in re.finditer(r'^\s+([0-9a-f]+):\s+[0-9a-f]{8}\s+(\S+)',dis,re.M)}
MD={'mult','multu','madd','maddu','msub','msubu'}; USE=MD|{'mflo','mfhi','mul','div','divu','mthi','mtlo'}
REG=[UC_MIPS_REG_0+i for i in range(32)]
def run(op,a,b,signed):
    mu=Uc(UC_ARCH_MIPS,UC_MODE_MIPS32+UC_MODE_LITTLE_ENDIAN)
    mu.mem_map(0x400000,0x20000); mu.mem_map(0x7f000000,0x100000)
    for seg in elf.iter_segments():
        if seg['p_type']=='PT_LOAD': mu.mem_write(seg['p_vaddr'],seg.data())
    mu.mem_write(sym['inbuf'],op.encode()+a.to_bytes(66,'big')+b.to_bytes(66,'big'))
    st=collections.Counter(); S={'busy':0,'n':0}
    def hook(uc,addr,size,ud):
        i=INS.get(addr); S['n']+=1
        # busy = cycles (insn slots) the MDU still needs before a HI/LO user may proceed
        if i in USE and S['busy']>0: st['stall']+=S['busy']; st['stallsites',addr]+=1; S['busy']=0
        elif S['busy']>0: S['busy']-=1
        if i in MD:
            w=int.from_bytes(uc.mem_read(addr,4),'little'); rt=uc.reg_read(REG[(w>>16)&31])&0xffffffff
            s=rt-(1<<32) if rt>>31 else rt; small=(-0x8000<=s<0x8000) if signed else rt<0x10000
            st['mul']+=1; st['small']+=small; S['busy']=0 if small else 1   # latency 1 vs 2: next slot blocked only when 2
    mu.hook_add(UC_HOOK_CODE,hook)
    mu.reg_write(UC_MIPS_REG_SP,0x7f0ff000); mu.reg_write(UC_MIPS_REG_RA,0)
    try: mu.emu_start(sym['run_op'],0,count=50_000_000)
    except UcError: pass
    got=int.from_bytes(mu.mem_read(sym['outbuf'],66),'big')
    exp={'i':pow(a,-1,N),'f':pow(a,-1,P)}[op]
    return got==exp,st,S['n']
op=sys.argv[1]; random.seed(int(sys.argv[2])); n=int(sys.argv[3]); M=P if op=='f' else N
for signed in (0,1):
    random.seed(int(sys.argv[2])); rows=[run(op,random.randrange(1,M),0,signed) for _ in range(n)]
    v=[r[1]['stall'] for r in rows]; ins=[r[2] for r in rows]
    print(op,'signed16' if signed else 'unsigned16','ok',all(r[0] for r in rows),'insns',sorted(set(ins))[:3],'modelled stall cycles/op min %d max %d distinct %d'%(min(v),max(v),len(set(v))),'small',min(r[1]['small'] for r in rows),max(r[1]['small'] for r in rows))
sites=collections.Counter()
for r in rows:
    for k,c in r[1].items():
        if isinstance(k,tuple): sites[INS[k[1]]]+=c
print(' stalled consumer kinds',dict(sites))
