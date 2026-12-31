import subprocess, re, collections, os, json, shutil
BASE='/home/marian/.hermes/cache/scratch/w1864'
SRC=os.path.expanduser('~/.hermes/cache/scratch/w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258')
LIB=os.path.expanduser('~/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/lib/msp430-sim.ld')
out={}
for O in ['-O1','-O2','-O3','-Os']:
    # branch order and source lines from -g -S
    subprocess.run(['clang-18','--target=msp430',O,'-g','-fno-addrsig','-S','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem',BASE+'/shim','mul_clang.c','-o',BASE+'/field_g.s'],check=True)
    lines=open(BASE+'/field_g.s').read().split('\n'); cur=None; fn=None; fl={'w_run_mul':[],'w_run_sqr':[]}
    for l in lines:
        if re.match(r'^w_run_mul:',l): fn='w_run_mul'
        elif re.match(r'^w_run_sqr:',l): fn='w_run_sqr'
        m=re.search(r'\.loc\s+\d+\s+(\d+)\s+(\d+)',l)
        if m: cur=(int(m.group(1)),int(m.group(2)))
        if fn and re.match(r'^\s*(jeq|jne|jlo|jhs|jge|jl)\b',l):
            fl[fn].append((cur,l.strip().split('\t')[0]))
    # code asm
    subprocess.run(['clang-18','--target=msp430',O,'-fno-addrsig','-S','-I',SRC+'/p521/src','-I',SRC+'/src','-isystem',BASE+'/shim','mul_clang.c','-o',BASE+'/field_m.s'],check=True)
    txt='\n'.join(l for l in open(BASE+'/field_m.s').read().split('\n') if '.addrsig' not in l)
    open(BASE+'/field_m2.s','w').write(txt)
    subprocess.run(['msp430-elf-as',BASE+'/field_m2.s','-o',BASE+'/field_m.o'],check=True)
    subprocess.run(['msp430-elf-gcc','-mmcu=msp430','-Os','-T',LIB,BASE+'/emu_main_clang.o',BASE+'/field_m.o','-o',BASE+'/field.elf'],check=True,capture_output=True)
    nm=subprocess.run(['msp430-elf-nm','-n',BASE+'/field.elf'],capture_output=True,text=True).stdout
    syms=[(int(x.split()[0],16),x.split()[2]) for x in nm.split('\n') if len(x.split())>=3 and re.match(r'^[0-9a-f]{8}$',x.split()[0])]
    starts={n:a for a,n in syms}; mr=starts['w_run_mul']; sr=starts['w_run_sqr']; wm=starts['w_marker']
    nxt=[a for a,n in syms if a>sr]; sh=min(nxt) if nxt else sr+0x1200
    tr=BASE+'/field_tr.txt'
    if os.path.exists(tr): os.remove(tr)
    subprocess.run(['msp430-elf-run','--trace=on','--trace-branch=on','--trace-memory=on','--trace-file',tr,BASE+'/field.elf'],timeout=120)
    rx_branch=re.compile(r'^branch:\s+0x([0-9a-f]+).*?-(J\w+): pc 0x([0-9a-f]+)\s*(?:->|to)\s*0x([0-9a-f]+) sr 0x[0-9a-f]+, (taken|not taken)')
    rx_mark=re.compile(r'^memory:\s+0x[0-9a-f]+ .*-PUT: \[0x%x\]\.(?:8|16) <- (0x[0-9a-f]+)'%wm)
    seg=None; ev=collections.defaultdict(lambda: collections.defaultdict(lambda:[0,0])); ops={}
    for line in open(tr):
        m=rx_mark.match(line)
        if m:
            v=int(m.group(1),16)
            seg=('mul',v) if 1<=v<=8 else (('sqr',v-100) if 101<=v<=108 else None)
            continue
        if seg is None: continue
        b=rx_branch.match(line)
        if not b: continue
        pc=int(b.group(1),16); op=b.group(2); d=b.group(5)
        if seg[0]=='mul' and mr<=pc<sr and op!='JMP': ev['mul'][pc][0 if d=='taken' else 1]+=1; ops[('mul',pc)]=op
        if seg[0]=='sqr' and sr<=pc<sh and op!='JMP': ev['sqr'][pc][0 if d=='taken' else 1]+=1; ops[('sqr',pc)]=op
    res={}
    for kind in ('mul','sqr'):
        pcs=sorted(ev[kind]); rows=[]; seq=fl['w_run_mul' if kind=='mul' else 'w_run_sqr']
        for i,pc in enumerate(pcs):
            T,N=ev[kind][pc]
            loc=seq[i][0] if i<len(seq) else None; mnem=seq[i][1] if i<len(seq) else '?'
            rows.append({'pc':hex(pc),'op':ops[(kind,pc)],'line':loc[0] if loc else None,'col':loc[1] if loc else None,'seq_op':mnem,'taken':T,'not_taken':N,'varying':T>0 and N>0})
        res[kind]={'cond':len(pcs),'varying':sum(1 for r in rows if r['varying']),'rows':rows}
    out[O]=res
    print('LEVEL',O,'mul cond',res['mul']['cond'],'vary',res['mul']['varying'],'sqr cond',res['sqr']['cond'],'vary',res['sqr']['varying'])
    for k in ('mul','sqr'):
        for r in res[k]['rows']:
            if r['varying']: print('  ',k,r['pc'],r['op'],'line',r['line'],'col',r['col'],'T',r['taken'],'N',r['not_taken'])
json.dump(out,open(BASE+'/w1864_field_stats.json','w'),indent=1)
