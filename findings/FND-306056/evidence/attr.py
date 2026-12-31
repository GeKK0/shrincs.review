import sys,random,collections as C,subprocess,re
sys.argv=['x',sys.argv[1],'','0','dc233c']; exec(open('/work/esp/scripts/run.py').read().split("if __name__")[0])
fixed=random.randrange(1,N)
dis=subprocess.run(['/work/esp/dl/t13/xtensa-esp-elf/bin/xtensa-esp32-elf-objdump','-d',elf],capture_output=True,text=True).stdout
ins=dict((int(m[1],16),m[2]) for m in re.finditer(r'^\s+([0-9a-f]+):\s+[0-9a-f]+\s+(.*)$',dis,re.M)); ad=sorted(ins); import bisect
for op in 'mvs5hn':
    cn=[]
    for k in range(6):
        o,c,w=trace(op,random.randrange(1,N),fixed); cn.append(C.Counter(int(l.split(b'/')[1],16) for l in w if b'Trace' in l))
    var=[a for a in set().union(*cn) if len({x[a] for x in cn})>1]
    pr=[]
    for a in sorted(var):
        p=ad[bisect.bisect_left(ad,a)-1]; pr.append((a,p,ins[p].split('\t')[0]))
    al=subprocess.run(['/work/esp/dl/t13/xtensa-esp-elf/bin/xtensa-esp32-elf-addr2line','-e',elf]+['%x'%p for a,p,i in pr],capture_output=True,text=True).stdout.split('\n')
    print(op,'varying PCs',len(var),C.Counter(i for _,_,i in pr),'branch at',sorted({re.sub('.*/','',x).split(' ')[0] for (a,p,i),x in zip(pr,al) if i.startswith('b')}))
