import subprocess,sys,random,struct,hashlib,re,collections as C
elf,n=sys.argv[1],int(sys.argv[2]); SIM='/work/vein3/b/sim-msp430-elf/sim/msp430/run'; NM='/work/vein3/b/i-msp430-elf/bin/msp430-elf-nm'
sy={l.split()[2]:int(l.split()[0],16) for l in subprocess.run([NM,elf],capture_output=True,text=True).stdout.split('\n') if len(l.split())==3}
d=bytearray(open(elf,'rb').read()); # find KEY file offset via program headers
phoff=struct.unpack_from('<I',d,28)[0]; ne,nn=struct.unpack_from('<HH',d,42); off=None
for i in range(nn):
    t,o,va,pa,fs,ms=struct.unpack_from('<6I',d,phoff+i*ne)
    if t==1 and va<=sy['KEY']<va+fs: off=o+sy['KEY']-va
def one(msg):
    b=bytes(msg)+b'\x80'+bytes(128-17-len(msg))+struct.pack('>QQ',0,8*len(msg)); assert len(b)==128
    d[off:off+128]=b; open('/tmp/k.elf','wb').write(d)
    p=subprocess.run([SIM,'--trace-disasm','/tmp/k.elf'],capture_output=True); ok=p.stdout[:64]==hashlib.sha512(bytes(msg)).digest()
    L=[l for l in p.stderr.split(b'\n') if l.startswith(b'disasm:')]; pcs=[int(l[10:18],16) for l in L]
    a=pcs.index(sy['win_start']); e=pcs.index(sy['win_end']); return ok,pcs[a+2:e],L[a+2:e]
if __name__=='__main__':
    random.seed(3); R=[]
    for k in range(n): R.append(one(random.randbytes(66)))
    c=[len(r[1]) for r in R]; print(elf,'digests correct %d/%d'%(sum(r[0] for r in R),n),'insns %d..%d spread %d unique %d'%(min(c),max(c),max(c)-min(c),len(set(c))))
    cn=[C.Counter(r[1]) for r in R]; var=sorted(a for a in set().union(*cn) if len({x[a] for x in cn})>1); txt={p:l for r in R[:1] for p,l in zip(r[1],r[2])}
    ops=C.Counter(txt[a].split(b'-',1)[1].split(b'\t')[0].decode() if a in txt else '?' for a in var); print(' varying PCs',len(var),'in transform',sum(sy['p521_sha512_transform']<=a<sy['win_start'] for a in var),dict(ops))
    same=one(bytes(66)); again=one(bytes(66)); print(' repeat identical',same[1]==again[1])
