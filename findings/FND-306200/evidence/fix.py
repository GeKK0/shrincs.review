import re,sys
# hand-encode LX6 instructions the LX106 gas has no name for (RRR format)
OP={'muluh':(10,2),'mulsh':(11,2),'min':(4,3),'max':(5,3),'minu':(6,3),'maxu':(7,3),'sext':(2,3),'quou':(12,2),'quos':(13,2),'remu':(14,2),'rems':(15,2)}
def mulh(m):
    # QEMU's user-mode cores lack MUL32_HIGH: expand muluh/mulsh to a fixed-length, branch-free sequence (same count for all operands)
    d,a,b=m[2],m[3],m[4]; q=['addi sp, sp, -32','s32i %s, sp, 16'%a,'s32i %s, sp, 20'%b]+['s32i a%d, sp, %d'%(12+i,4*i) for i in range(4)]
    q+=['l32i a12, sp, 16','l32i a13, sp, 20','extui a14, a12, 0, 16','extui a15, a13, 0, 16','mull a14, a14, a15','extui a14, a14, 16, 16',
        'extui a12, a12, 16, 16','mull a15, a12, a15','extui a12, a15, 0, 16','add a14, a14, a12','extui a15, a15, 16, 16','s32i a15, sp, 24',
        'l32i a12, sp, 16','extui a12, a12, 0, 16','extui a13, a13, 16, 16','mull a12, a12, a13','extui a15, a12, 0, 16','add a14, a14, a15','extui a14, a14, 16, 16','extui a12, a12, 16, 16','add a14, a14, a12',
        'l32i a12, sp, 24','add a14, a14, a12','l32i a12, sp, 16','extui a12, a12, 16, 16','mull a12, a12, a13','add a14, a14, a12']
    if m[1]=='mulsh': q+=['l32i a12, sp, 16','l32i a13, sp, 20','srai a15, a12, 31','and a15, a15, a13','sub a14, a14, a15','srai a15, a13, 31','and a15, a15, a12','sub a14, a14, a15']
    q+=['s32i a14, sp, 28']+['l32i a%d, sp, %d'%(12+i,4*i) for i in range(4)]+['l32i %s, sp, 28'%d,'addi sp, sp, 32']
    return ''.join('\t%s\n'%x for x in q)
R=lambda x:1 if x=='sp' else int(x[1:])
def enc(m):
    if m[1] in('muluh','mulsh'): return mulh(m)
    o2,o1=OP[m[1]]; r,s=R(m[2]),R(m[3]); t=int(m[4])-7 if m[1]=='sext' else R(m[4])
    w=(o2<<20)|(o1<<16)|(r<<12)|(s<<8)|(t<<4); return '\t.byte %d,%d,%d\n'%(w&255,w>>8&255,w>>16)
s=open(sys.argv[1]).read()
s=re.sub(r'\t(%s)\t(\w+), (\w+), (\w+)\n'%'|'.join(OP),enc,s); open(sys.argv[2],'w').write(s)
