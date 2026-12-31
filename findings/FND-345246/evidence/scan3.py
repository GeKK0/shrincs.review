import re,glob,os
BR=re.compile(r'^\s*(b(?:eq|ne|lt|ge|ltu|geu|any|none|all|nall|eqz|nez|ltz|gez|eqi|nei|gei|lti|geui|ltui)\w*|j|b)\b')
for f in sorted(glob.glob('out/*.s')):
    lines=open(f,errors='replace').read().split('\n')
    lastloc=''; cur=None; g=[]; t=[]
    for l in lines:
        m=re.match(r'^([A-Za-z_.$][\w.$]*):',l)
        if m and not m.group(1).startswith('.L'): cur=m.group(1)
        if '.loc' in l: lastloc=l.split('#')[-1].strip(); continue
        if BR.match(l):
            if re.search(r'ecmult_gen_impl\.h:87:\d+$', lastloc): g.append(l.strip())
            if re.search(r'ecmult_const_impl\.h:5[23]:\d+$', lastloc): t.append(l.strip())
    print(os.path.basename(f), 'gen87_direct', len(g), g[:3], '| tg52/53_direct', len(t), t[:3])
