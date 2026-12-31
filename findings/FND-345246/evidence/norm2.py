import re,sys
out=[]
for l in open(sys.argv[1],errors='replace'):
    s=l.split('#')[0].strip()
    if not s or s.startswith('.'): continue
    s=re.sub(r'\.L\w+','L',s)
    out.append(s)
print('\n'.join(out))
