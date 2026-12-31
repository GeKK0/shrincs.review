import subprocess, re, collections, os, json, sys
BASE=os.path.dirname(os.path.abspath(__file__))
SRC=os.path.expanduser('~/.hermes/cache/scratch/w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258')
LIB=os.path.expanduser('~/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/lib/msp430-sim.ld')
levels=sys.argv[1:] or ['-O1','-O2','-O3','-Os','-Oz']
subprocess.run(['clang-18','--target=msp430','-O1','-fno-addrsig','-c','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_main.c','-o','sc_main_c.o'],check=True)
out={}
for O in levels:
    subprocess.run(['clang-18','--target=msp430',O,'-g','-fno-addrsig','-c','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_clang.c','-o','sc_lvl_g.o'],check=True)
    subprocess.run(['msp430-elf-gcc','-mmcu=msp430','-mcpu=msp430','-mhwmult=none','-Os','-T',LIB,'sc_main_c.o','sc_lvl_g.o','-o','sc_lvl.elf'],check=True,capture_output=True)
    nm=subprocess.run(['msp430-elf-nm','-n','sc_lvl.elf'],capture_output=True,text=True).stdout
    starts={x.split()[2]:int(x.split()[0],16) for x in nm.split('\n') if len(x.split())>=3 and re.match(r'^[0-9a-f]{8}$',x.split()[0])}
    wm=starts['w_marker']
    nms=subprocess.run(['msp430-elf-nm','-n','-S','sc_lvl.elf'],capture_output=True,text=True).stdout
    sizes={}
    for x in nms.split('\n'):
        f=x.split()
        if len(f)>=4 and f[3] in ('w_add','w_half','w_negate'): sizes[f[3]]=int(f[1],16)
    tr='sc_lvl_tr.txt'
    if os.path.exists(tr): os.remove(tr)
    subprocess.run(['msp430-elf-run','--trace=on','--trace-branch=on','--trace-memory=on','--trace-file',tr,'sc_lvl.elf'],timeout=180,capture_output=True)
    rx_branch=re.compile(r'^branch:\s+0x([0-9a-f]+).*?-(J\w+): pc 0x([0-9a-f]+)\s*(?:->|to)\s*0x([0-9a-f]+) sr 0x[0-9a-f]+, (taken|not taken)')
    rx_mark=re.compile(r'^memory:\s+0x[0-9a-f]+ .*-PUT: \[0x%x\]\.(?:8|16) <- (0x[0-9a-f]+)'%wm)
    seg=None; stats=collections.defaultdict(lambda: collections.defaultdict(collections.Counter)); ops={}
    for line in open(tr):
        m=rx_mark.match(line)
        if m:
            v=int(m.group(1),16)
            if 1<=v<=8: seg='add'
            elif 101<=v<=108: seg='half'
            elif 201<=v<=208: seg='negate'
            else: seg=None
            continue
        if seg is None: continue
        b=rx_branch.match(line)
        if not b: continue
        pc=int(b.group(1),16); op=b.group(2); d=b.group(5)
        lo={'add':'w_add','half':'w_half','negate':'w_negate'}[seg]
        if starts[lo]<=pc<starts[lo]+sizes[lo] and op!='JMP':
            stats[seg][pc][d]+=1; ops[(seg,pc)]=op
    res={}
    for kind in ('add','half','negate'):
        rows=[]
        for pc in sorted(stats[kind]):
            T=stats[kind][pc].get('taken',0); N=stats[kind][pc].get('not taken',0)
            ln=subprocess.run(['llvm-addr2line-18','-e','sc_lvl.elf','0x%x'%pc],capture_output=True,text=True).stdout.strip().split('/')[-1]
            rows.append({'pc':hex(pc),'op':ops[(kind,pc)],'taken':T,'not_taken':N,'varying':T>0 and N>0,'line':ln})
        res[kind]={'cond_addrs':len(stats[kind]),'varying':sum(1 for r in rows if r['varying']),'rows':rows}
    out[O]=res
    for kind in ('add','half','negate'):
        print('LEVEL',O,kind,'cond',res[kind]['cond_addrs'],'varying',res[kind]['varying'],
              sorted(set(r['line'] for r in res[kind]['rows'] if r['varying'])))
json.dump(out,open('w1870_emu_stats.json','w'),indent=1)
