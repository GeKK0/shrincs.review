import subprocess, re, collections, os, json
SRC=os.path.expanduser('~/.hermes/cache/scratch/w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258')
LIB=os.path.expanduser('~/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/lib/msp430-sim.ld')
out={}
for O in ['-O1','-O2','-O3','-Os']:
    subprocess.run(['clang-18','--target=msp430',O,'-fno-addrsig','-S','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_clang.c','-o','sc_lvl.s'],check=True)
    txt='\n'.join(l for l in open('sc_lvl.s').read().split('\n') if '.addrsig' not in l)
    open('sc_lvl2.s','w').write(txt)
    subprocess.run(['msp430-elf-as','sc_lvl2.s','-o','sc_lvl.o'],check=True)
    subprocess.run(['clang-18','--target=msp430',O,'-g','-c','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem','shim','sc_clang.c','-o','sc_lvl_dbg.o'],check=True)
    subprocess.run(['msp430-elf-gcc','-mmcu=msp430','-Os','-T',LIB,'sc_main.o','sc_lvl.o','-o','sc_lvl.elf'],check=True,capture_output=True)
    nm=subprocess.run(['msp430-elf-nm','-n','sc_lvl.elf'],capture_output=True,text=True).stdout
    syms=[(int(x.split()[0],16),x.split()[2]) for x in nm.split('\n') if len(x.split())>=3 and re.match(r'^[0-9a-f]{8}$',x.split()[0])]
    starts={n:a for a,n in syms}; mr=starts['w_run_wide']; hr=starts['w_run_high']; wm=starts['w_marker']
    nxt=[a for a,n in syms if a>hr]; hend=min(nxt) if nxt else hr+0x800
    tr='sc_lvl_tr.txt'
    if os.path.exists(tr): os.remove(tr)
    subprocess.run(['msp430-elf-run','--trace=on','--trace-branch=on','--trace-memory=on','--trace-file',tr,'sc_lvl.elf'],timeout=90)
    rx_branch=re.compile(r'^branch:\s+0x([0-9a-f]+).*?-(J\w+): pc 0x([0-9a-f]+)\s*(?:->|to)\s*0x([0-9a-f]+) sr 0x[0-9a-f]+, (taken|not taken)')
    rx_mark=re.compile(r'^memory:\s+0x[0-9a-f]+ .*-PUT: \[0x%x\]\.(?:8|16) <- (0x[0-9a-f]+)'%wm)
    seg=None; stats=collections.defaultdict(lambda: collections.defaultdict(collections.Counter)); ops={}; per=collections.defaultdict(lambda: collections.defaultdict(collections.Counter))
    for line in open(tr):
        m=rx_mark.match(line)
        if m:
            v=int(m.group(1),16)
            if 1<=v<=8: seg=('wide',v)
            elif 201<=v<=208: seg=('high',v-200)
            else: seg=None
            continue
        if seg is None: continue
        b=rx_branch.match(line)
        if not b: continue
        pc=int(b.group(1),16); op=b.group(2); d=b.group(5); kind,k=seg
        lo,hi=(mr,hr) if kind=='wide' else (hr,hend)
        if lo<=pc<hi and op!='JMP':
            stats[kind][pc][d]+=1; ops[(kind,pc)]=op; per[kind][pc][(k,d)]+=1
    res={}
    for kind in ('wide','high'):
        base=mr if kind=='wide' else hr
        pcs=sorted(stats[kind]); rows=[]
        for pc in pcs:
            T=stats[kind][pc].get('taken',0); N=stats[kind][pc].get('not taken',0)
            if kind=='wide':
                ln=subprocess.run(['llvm-addr2line-18','-e','sc_lvl_dbg.o','0x%x'%(pc-base)],capture_output=True,text=True).stdout.strip().split('/')[-1]
            else:
                ln=''
            rows.append({'pc':hex(pc),'op':ops[(kind,pc)],'taken':T,'not_taken':N,'varying':T>0 and N>0,'line':ln})
        res[kind]={'cond_addrs':len(pcs),'varying':sum(1 for r in rows if r['varying']),'rows':rows}
    out[O]=res
    print('LEVEL',O,'wide cond',res['wide']['cond_addrs'],'varying',res['wide']['varying'],'high cond',res['high']['cond_addrs'],'varying',res['high']['varying'])
    for r in res['wide']['rows']:
        if r['varying']: print('  VAR wide',r['pc'],r['op'],r['line'],'T',r['taken'],'N',r['not_taken'])
json.dump(out,open('w1864_emu_stats.json','w'),indent=1)
