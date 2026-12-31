import subprocess, re, collections, os, json
BASE='/home/marian/.hermes/cache/scratch/w1864'
SRC=os.path.expanduser('~/.hermes/cache/scratch/w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258')
LIB=os.path.expanduser('~/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/lib/msp430-sim.ld')
out={}
for O in ['-O1','-O2','-O3','-Os']:
    subprocess.run(['clang-18','--target=msp430',O,'-g','-fno-addrsig','-S','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem',BASE+'/shim',BASE+'/sc_clang.c','-o',BASE+'/hi_g.s'],check=True)
    lines=open(BASE+'/hi_g.s').read().split('\n'); fn=None; fl=[]
    for l in lines:
        if re.match(r'^w_run_high:',l): fn='hi'
        elif re.match(r'^w_run_wide:',l): fn=None
        if fn=='hi' and re.match(r'^\s*(jeq|jne|jlo|jhs|jge|jl)\b',l): fl.append(l.strip())
    # line mapping via -loc tracking
    cur=None; fn=None; fl=[]
    for l in lines:
        if re.match(r'^w_run_high:',l): fn='hi'
        elif re.match(r'^w_run_wide:',l): fn=None
        m=re.search(r'\.loc\s+\d+\s+(\d+)\s+(\d+)',l)
        if m: cur=(int(m.group(1)),int(m.group(2)))
        if fn=='hi' and re.match(r'^\s*(jeq|jne|jlo|jhs|jge|jl)\b',l): fl.append((cur,l.strip().split('\t')[0]))
    subprocess.run(['clang-18','--target=msp430',O,'-fno-addrsig','-S','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem',BASE+'/shim',BASE+'/sc_clang.c','-o',BASE+'/hi_m.s'],check=True)
    txt='\n'.join(l for l in open(BASE+'/hi_m.s').read().split('\n') if '.addrsig' not in l)
    open(BASE+'/hi_m2.s','w').write(txt)
    subprocess.run(['msp430-elf-as',BASE+'/hi_m2.s','-o',BASE+'/hi_m.o'],check=True)
    subprocess.run(['msp430-elf-gcc','-mmcu=msp430','-Os','-T',LIB,BASE+'/sc_main.o',BASE+'/hi_m.o','-o',BASE+'/hi.elf'],check=True,capture_output=True)
    nm=subprocess.run(['msp430-elf-nm','-n',BASE+'/hi.elf'],capture_output=True,text=True).stdout
    syms=[(int(x.split()[0],16),x.split()[2]) for x in nm.split('\n') if len(x.split())>=3 and re.match(r'^[0-9a-f]{8}$',x.split()[0])]
    starts={n:a for a,n in syms}; hr=starts['w_run_high']; wm=starts['w_marker']
    nxt=[a for a,n in syms if a>hr]; he=min(nxt) if nxt else hr+0x800
    tr=BASE+'/hi_tr.txt'
    if os.path.exists(tr): os.remove(tr)
    subprocess.run(['msp430-elf-run','--trace=on','--trace-branch=on','--trace-memory=on','--trace-file',tr,BASE+'/hi.elf'],timeout=120)
    rx_branch=re.compile(r'^branch:\s+0x([0-9a-f]+).*?-(J\w+): pc 0x([0-9a-f]+)\s*(?:->|to)\s*0x([0-9a-f]+) sr 0x[0-9a-f]+, (taken|not taken)')
    rx_mark=re.compile(r'^memory:\s+0x[0-9a-f]+ .*-PUT: \[0x%x\]\.(?:8|16) <- (0x[0-9a-f]+)'%wm)
    seg=None; ev=collections.defaultdict(lambda:[0,0]); ops={}
    for line in open(tr):
        m=rx_mark.match(line)
        if m:
            v=int(m.group(1),16); seg=(v-200) if 201<=v<=208 else None; continue
        if seg is None: continue
        b=rx_branch.match(line)
        if not b: continue
        pc=int(b.group(1),16); op=b.group(2); d=b.group(5)
        if hr<=pc<he and op!='JMP': ev[pc][0 if d=='taken' else 1]+=1; ops[pc]=op
    pcs=sorted(ev); rows=[]
    for i,pc in enumerate(pcs):
        T,N=ev[pc]; loc=fl[i][0] if i<len(fl) else None
        rows.append({'pc':hex(pc),'op':ops[pc],'line':loc[0] if loc else None,'col':loc[1] if loc else None,'taken':T,'not_taken':N,'varying':T>0 and N>0})
    out[O]={'cond':len(pcs),'varying':sum(1 for r in rows if r['varying']),'rows':rows,'asm':fl}
    print('LEVEL',O,'high cond',len(pcs),'vary',out[O]['varying'])
    for r in rows:
        if r['varying']: print('  ',r['pc'],r['op'],'L',r['line'],'c',r['col'],'T',r['taken'],'N',r['not_taken'])
json.dump(out,open(BASE+'/w1864_high_stats.json','w'),indent=1)
