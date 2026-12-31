import subprocess,sys,random,re,hashlib,struct
P=2**521-1;N=int("01FF"+"F"*56+"FFFFFFFA"+"51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409",16)
elf=sys.argv[1];ops=sys.argv[2];n=int(sys.argv[3]);cpu=sys.argv[4]
b=lambda x:x.to_bytes(66,'big')
def run(op,a,c):
    p=subprocess.run(['qemu-xtensa','-cpu',cpu,elf],input=op.encode()+b(a)+b(c),capture_output=True,timeout=60); return p.stdout[:66],p
def trace(op,a,c):
    p=subprocess.Popen(['qemu-xtensa','-cpu',cpu,'-one-insn-per-tb','-d','exec,nochain','-D','/dev/stderr',elf],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    out,err=p.communicate(op.encode()+b(a)+b(c)); L=err.split(b'\n')
    i=[k for k,l in enumerate(L) if l.endswith(b'win_start')]; j=[k for k,l in enumerate(L) if l.endswith(b'win_end')]
    w=L[i[-1]+1:j[0]]; return out[:66],len(w),w
exp={'m':lambda a,c:a*c%P,'q':lambda a,c:a*a%P,'v':lambda a,c:pow(a,-1,P),'s':lambda a,c:a*c%N,'i':lambda a,c:pow(a,-1,N),'a':lambda a,c:(a+c)%N,'n':lambda a,c:-a%N,'h':lambda a,c:a*pow(2,-1,N)%N,'c':lambda a,c:a if (a>>520)&1 else c}
random.seed(1)
if __name__=='__main__':
  fixed=random.randrange(1,N)
  for op in ops:
    cs=[];ok=0
    for k in range(n):
        a=random.randrange(1,N)
        o,c,_=trace(op,a,fixed); want=hashlib.sha512(b(a)).digest()+b'\0\0' if op=='5' else b(exp[op](a,fixed)); ok+=o[:66]==want; cs.append(c)
    print(op,'correct %d/%d'%(ok,n),'insns %d..%d spread %d unique %d'%(min(cs),max(cs),max(cs)-min(cs),len(set(cs))),flush=True)
