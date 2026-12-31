#!/usr/bin/env python3
import os, sys, re, struct, subprocess, random
BASE=os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, '/home/marian/.hermes/cache/scratch/w1851/py')
from unicorn import Uc, UC_ARCH_RISCV, UC_MODE_RISCV32, UC_HOOK_CODE, UC_PROT_ALL
import unicorn.riscv_const as rc

OBJ=os.path.join(BASE,'w1860_inv_def.o')
TXT=0x100000; RO=0x200000; STUB=0x300000; SENT=0x400000; IO=0x50000000; STK=0x60000000
STUB_M=STUB; STUB_C=STUB+0x10

text=bytearray(open(os.path.join(BASE,'w1860_inv_text.bin'),'rb').read())
ro=open(os.path.join(BASE,'w1860_inv_ro.bin'),'rb').read()

def r32(off): return struct.unpack_from('<I', text, off)[0]
def w32(off,v): struct.pack_into('<I', text, off, v & 0xffffffff)

# parse relocations
rel=subprocess.run(['llvm-readelf-18','-r',OBJ],capture_output=True,text=True).stdout
for line in rel.splitlines():
    m=re.match(r'^([0-9a-f]+)\s+[0-9a-f]+\s+(R_RISCV_\w+)\s+[0-9a-f]+\s+(\S+)', line.strip())
    if not m: continue
    off=int(m.group(1),16); typ=m.group(2); sym=m.group(3)
    if typ=='R_RISCV_HI20':
        ins=r32(off); rd=(ins>>7)&0x1f
        imm=((RO+0x800)>>12)&0xfffff
        w32(off, ((imm<<12) | (rd<<7) | 0x37))
    elif typ=='R_RISCV_LO12_I':
        ins=r32(off); rd=(ins>>7)&0x1f; rs1=(ins>>15)&0x1f; f3=(ins>>12)&7
        imm=RO & 0xfff
        w32(off, ((imm<<20) | (rs1<<15) | (f3<<12) | (rd<<7) | 0x13))
    elif typ=='R_RISCV_CALL_PLT':
        tgt=STUB_M if sym=='memset' else STUB_C
        delta=(tgt-(TXT+off)) & 0xffffffff
        if delta & 0x80000000: delta -= 0x100000000
        hi=((delta+0x800)>>12)&0xfffff; lo=delta & 0xfff
        au=r32(off); rd=(au>>7)&0x1f
        w32(off, ((hi<<12) | (rd<<7) | 0x17))
        ja=r32(off+4); rj=(ja>>7)&0x1f; rs1=(ja>>15)&0x1f; f3=(ja>>12)&7
        w32(off+4, ((lo<<20) | (rs1<<15) | (f3<<12) | (rj<<7) | 0x67))

# branch table from objdump
BRM=re.compile(r'^\s+([0-9a-f]+):\s+(beq|bne|blt|bge|bltu|bgeu|beqz|bnez|blez|bgtz|bltz|bgez|bgt|ble|bgtu|bleu|c\.beqz|c\.bnez)\b')
dis=subprocess.run(['llvm-objdump-18','-d','--no-show-raw-insn',OBJ],capture_output=True,text=True).stdout
branches={}
for line in dis.splitlines():
    m=BRM.match(line)
    if m: branches[int(m.group(1),16)]=m.group(2)

def sym_addr(a): return TXT+a

uc=Uc(UC_ARCH_RISCV, UC_MODE_RISCV32)
uc.mem_map(TXT, 0x10000, UC_PROT_ALL)
uc.mem_map(RO, 0x1000, UC_PROT_ALL)
uc.mem_map(STUB, 0x1000, UC_PROT_ALL)
uc.mem_map(SENT, 0x1000, UC_PROT_ALL)
uc.mem_map(IO, 0x1000, UC_PROT_ALL)
uc.mem_map(STK, 0x200000, UC_PROT_ALL)
uc.mem_write(TXT, bytes(text))
uc.mem_write(RO, ro)
# stubs: ret = jalr x0, 0(ra) = 0x00008067
uc.mem_write(STUB_M, struct.pack('<I', 0x00008067))
uc.mem_write(STUB_C, struct.pack('<I', 0x00008067))
uc.mem_write(SENT, struct.pack('<I', 0x00000013))

state={'prev':None,'taken':set(),'not_taken':set(),'counts':{},'tcount':{}}
def hook(uc, addr, size, user):
    # stub handlers
    if addr==STUB_M or addr==STUB_C:
        a0=uc.reg_read(rc.UC_RISCV_REG_A0); a1=uc.reg_read(rc.UC_RISCV_REG_A1); a2=uc.reg_read(rc.UC_RISCV_REG_A2)
        if addr==STUB_M:
            if a2: uc.mem_write(a0, bytes([a1 & 0xff])*a2)
        else:
            data=uc.mem_read(a1,a2) if a2 else b''
            if a2: uc.mem_write(a0, bytes(data))
        return
    if addr==SENT:
        uc.emu_stop(); return
    p=state['prev']
    if p is not None:
        pa,ps=p
        if pa in branches:
            tgt = (addr-TXT) != (pa+ps)
            k=pa
            state['counts'][k]=state['counts'].get(k,0)+1
            if tgt:
                state['taken'].add(k); state['tcount'][k]=state['tcount'].get(k,0)+1
            else: state['not_taken'].add(k)
    state['prev']=(addr-TXT, size)

uc.hook_add(UC_HOOK_CODE, hook)

MODN = sum(w << (64*i) for i, w in enumerate([0xbb6fb71e91386409, 0x3bb5c9b8899c47ae, 0x7fcc0148f709a5d0, 0x51868783bf2f966b, 0xfffffffffffffffa, 0xffffffffffffffff, 0xffffffffffffffff, 0xffffffffffffffff, 0x00000000000001ff]))

def enc(x): return b''.join(struct.pack('<Q', (x>>(64*i)) & 0xffffffffffffffff) for i in range(9))
def dec(b): return sum(struct.unpack_from('<Q', b, 8*i)[0] << (64*i) for i in range(9))

def run(x, keep=False):
    if keep:
        state['prev']=None; state['taken']=set(); state['not_taken']=set(); state['counts']={}; state['tcount']={}
    uc.mem_write(IO+0x100, enc(x))
    uc.mem_write(IO, b'\xaa'*72)
    uc.reg_write(rc.UC_RISCV_REG_SP, STK+0x100000)
    uc.reg_write(rc.UC_RISCV_REG_RA, SENT)
    uc.reg_write(rc.UC_RISCV_REG_A0, IO)
    uc.reg_write(rc.UC_RISCV_REG_A1, IO+0x100)
    uc.emu_start(TXT, SENT, count=20_000_000)
    out=dec(uc.mem_read(IO,72))
    return out

random.seed(1860)
inputs=[random.randrange(1,MODN), 1, MODN-1, 0x0123456789abcdef, pow(3,521,MODN)]
res={}
for i,x in enumerate(inputs):
    out=run(x % MODN, keep=True)
    print('# input',i,'x=%x'%(x%MODN),'out=%x'%out)
    res[i]=(out, set(state['taken']), set(state['not_taken']), dict(state['counts']), dict(state['tcount']))
    exp=pow(x % MODN, -1, MODN) if (x % MODN)!=0 else 0
    print('input',i,'ok',out==exp,'branches_exec',sum(state['counts'].values()),'blocks',len(state['counts']),'taken',len(state['taken']))
allt=set.intersection(*[r[1] for r in res.values()]); alln=set.intersection(*[r[2] for r in res.values()])
both=sorted((r[1]&r[2]) for r in res.values())
union_t=set().union(*[r[1] for r in res.values()]); union_n=set().union(*[r[2] for r in res.values()])
print('total branch sites',len(branches),'sites taken in some',len(union_t),'not-taken in some',len(union_n))
print('sites both taken and not-taken across inputs:', sorted(union_t & union_n))
print('carry-line sites (addr>=0x400):', sorted(a for a in branches if a>=0x400))

# per-input taken counts for the carry beq sites
carry=[0x428,0x4a4,0x56e,0x76e,0xaa8,0xb04,0xb44,0xb86,0xd66,0xf82,0xff2,0x1516,0x156c,0x15aa]
for a in carry:
    v=[r[4].get(a,0) for r in res.values()]
    print('site',a,'taken per input',v)
loops=[a for a in branches if a not in carry]
for a in sorted(loops):
    v=[r[4].get(a,0) for r in res.values()]
    if len(set(v))>1: print('loop site',a,'taken',v)
