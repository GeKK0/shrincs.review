import subprocess,sys,random,struct,hashlib,collections as C,re
elf=sys.argv[1]; n=int(sys.argv[2]); seed=int(sys.argv[3]) if len(sys.argv)>3 else 3
B='../msp430-gcc-9.3.1.11_linux64/bin/'
SIM=B+'msp430-elf-run'; NM=B+'msp430-elf-nm'
sy={l.split()[2]:int(l.split()[0],16) for l in subprocess.run([NM,elf],capture_output=True,text=True).stdout.split('\n') if len(l.split())==3}
d=bytearray(open(elf,'rb').read())
phoff=struct.unpack_from('<I',d,28)[0]; ne,nn=struct.unpack_from('<HH',d,42); off=None
for i in range(nn):
    t,o,va,pa,fs,ms=struct.unpack_from('<6I',d,phoff+i*ne)
    if t==1 and va<=sy['KEY']<va+fs: off=o+sy['KEY']-va
def one(msg):
    b=bytes(msg)+b'\x80'+bytes(128-17-len(msg))+struct.pack('>QQ',0,8*len(msg)); assert len(b)==128
    d[off:off+128]=b; open('/tmp/t994696.elf','wb').write(d)
    p=subprocess.run([SIM,'--trace-disasm','/tmp/t994696.elf'],capture_output=True)
    ok=p.stdout[:64]==hashlib.sha512(bytes(msg)).digest()
    L=[l for l in p.stderr.split(b'\n') if l.startswith(b'disasm:')]
    pcs=[int(l.split()[1],16) for l in L]
    a=pcs.index(sy['win_start']); e=pcs.index(sy['win_end'])
    return ok,pcs[a+2:e],L[a+2:e]
random.seed(seed); R=[one(random.randbytes(66)) for _ in range(n)]
c=[len(r[1]) for r in R]
print(elf,'digests correct %d/%d'%(sum(r[0] for r in R),n),'window insns %d..%d spread %d unique %d'%(min(c),max(c),max(c)-min(c),len(set(c))))
cn=[C.Counter(r[1]) for r in R]
var=sorted(a for a in set().union(*cn) if len({x[a] for x in cn})>1)
txt={}
for r in R:
    for p_,l in zip(r[1],r[2]): txt.setdefault(p_,l.decode(errors='replace'))
def opn(a):
    s=txt.get(a,'?'); s=s.split('-',1)[1].strip() if '-' in s else s
    return s.split()[0] if s else '?'
ops=C.Counter(opn(a) for a in var)
intr=sum(sy['p521_sha512_transform']<=a<sy['win_start'] for a in var)
print(' varying PCs',len(var),'in transform',intr,dict(ops))
print(' varying PC list',' '.join('%x:%s'%(a,opn(a)) for a in var))
same=one(bytes(66)); again=one(bytes(66)); print(' repeat identical',same[1]==again[1], 'zero-secret window insns', len(same[1]))
