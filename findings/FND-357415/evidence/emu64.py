import os,sys,re,struct,subprocess,random
sys.path.insert(0, '/home/marian/.hermes/cache/scratch/w1851/py')
from unicorn import Uc, UC_ARCH_RISCV, UC_MODE_RISCV64, UC_HOOK_CODE, UC_PROT_ALL
import unicorn.riscv_const as rc
BASE=os.path.dirname(os.path.abspath(__file__))
OBJDUMP=os.path.join(BASE,'debs/bx/usr/bin/riscv64-unknown-elf-objdump')
ELF=os.path.join(BASE,sys.argv[1] if len(sys.argv)>1 else 'emu_nat.elf')
FN=sys.argv[2] if len(sys.argv)>2 else 'emu_scalar_mul'

# parse program headers
data=open(ELF,'rb').read()
eh=struct.unpack_from('<16sHHIQQQIHHHHHH',data,0)
phoff=eh[5]; phentsize=eh[9]; phnum=eh[10]
segs=[]
for i in range(phnum):
    p=struct.unpack_from('<IIQQQQQQ',data,phoff+i*phentsize)
    typ,flags,off,vaddr,paddr,filesz,memsz,align=p
    if typ==1 and filesz>0:
        segs.append((vaddr,off,filesz,memsz,flags))
lo=min(s[0] for s in segs)&~0xfff; hi=max(s[0]+s[3] for s in segs); hi=(hi+0xfff)&~0xfff
SIZE=hi-lo
STK=0x60000000; STKSZ=0x400000; IO=0x50000000; SENT=0x400000
uc=Uc(UC_ARCH_RISCV, UC_MODE_RISCV64)
uc.mem_map(lo, (SIZE+0xfff)&~0xfff, UC_PROT_ALL)
for vaddr,off,filesz,memsz,flags in segs:
    uc.mem_write(vaddr, data[off:off+filesz])
uc.mem_map(STK, STKSZ, UC_PROT_ALL)
uc.mem_map(IO, 0x1000, UC_PROT_ALL)
uc.mem_map(SENT, 0x1000, UC_PROT_ALL)
uc.mem_write(SENT, struct.pack('<I',0x00008067))

dis=subprocess.run([OBJDUMP,'-d','--no-show-raw-insn',ELF],capture_output=True,text=True).stdout
BRM=re.compile(r'^\s*([0-9a-f]+):\s+(c\.beqz|c\.bnez|beq|bne|blt|bge|bltu|bgeu|beqz|bnez|blez|bgtz|bltz|bgez|bgt|ble|bgtu|bleu)\b')
branches={}
for l in dis.splitlines():
    m=BRM.match(l)
    if m: branches[int(m.group(1),16)]=m.group(2)
# symbols
syms={}
nm=subprocess.run([os.path.join(BASE,'debs/bx/usr/bin/riscv64-unknown-elf-nm'),ELF],capture_output=True,text=True).stdout
for l in nm.splitlines():
    p=l.split()
    if len(p)==3: syms[p[2]]=int(p[0],16)
state={'prev':None,'counts':{},'tcount':{}}
def hook(uc, addr, size, user):
    if addr==SENT: uc.emu_stop(); return
    p=state['prev']
    if p is not None:
        pa,ps=p
        if pa in branches:
            k=pa; state['counts'][k]=state['counts'].get(k,0)+1
            if addr!=pa+ps: state['tcount'][k]=state['tcount'].get(k,0)+1
    state['prev']=(addr,size)
uc.hook_add(UC_HOOK_CODE, hook)

def run(fn, args, outlen):
    state.update({'prev':None,'counts':{},'tcount':{}})
    uc.mem_write(IO, b'\xaa'*outlen)
    for i,a in enumerate(args):
        reg=getattr(rc, 'UC_RISCV_REG_'+'A'*0 + 'ABCDEF'[i]) if False else getattr(rc, 'UC_RISCV_REG_A%d'%i)
        uc.reg_write(reg,a)
    uc.reg_write(rc.UC_RISCV_REG_SP, STK+STKSZ-0x100)
    uc.reg_write(rc.UC_RISCV_REG_RA, SENT)
    uc.emu_start(fn, SENT, count=200_000_000)
    return bytes(uc.mem_read(IO,outlen))
