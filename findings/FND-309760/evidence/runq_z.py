import pathlib, re, subprocess, sys, hashlib
sys.path.insert(0, '/home/peder/Projetos/shrincs.review-novo/findings/FND-172010/evidence')
import repro_xtensa_modinv32 as R

OUT = pathlib.Path('/tmp/t994698/build'); OUT.mkdir(exist_ok=True)
SHIM = OUT/'shim32'; R.write_shim(SHIM, 32)
P521_P = R.P521_P

# Load Z values captured from the native ecmult_gen/ge_set_gej harness
groups = {'A': [], 'B': [], 'B0': []}
for line in pathlib.Path('/tmp/t994698/zvals.txt').read_text().splitlines():
    tag, idx, hexz = line.split()
    v = int(hexz, 16)
    assert 0 < v < P521_P, (tag, idx)
    groups[tag].append(v)
# baseline: 50 independent uniform field elements
groups['RND'] = [int.from_bytes(hashlib.shake_256(f"fnd309760-rnd-{i}".encode()).digest(66), "big") % P521_P for i in range(50)]
# dedup-zero guard
all_tags = ['A','B','B0','RND']
flat = [v for t in all_tags for v in groups[t]]
M = len(flat)
fmt = lambda v: "{{"+",".join(str(x) for x in R.to_signed30(v))+"}}"
harness = OUT/'harness.c'
harness.write_text(f'''\
#include <stdint.h>
#include <stddef.h>
#include <limits.h>
#include "util.h"
#include "p521/src/curves/secp521r1.h"
#include "p521/src/modinv32.h"
extern void run_inv_p(p521_modinv32_signed30 *x);
static const p521_modinv32_signed30 IN[{M}] = {{
{chr(10).join('  '+fmt(v)+',' for v in flat)}
}};
static __inline__ void sys_write(const void *buf, uint32_t len) {{
    register uint32_t a2 __asm__("a2") = 13;
    register uint32_t a6 __asm__("a6") = 1;
    register uint32_t a3 __asm__("a3") = (uint32_t)buf;
    register uint32_t a4 __asm__("a4") = len;
    __asm__ volatile("syscall" : "+a"(a2) : "a"(a6), "a"(a3), "a"(a4) : "memory");
}}
static __inline__ void sys_exit(int code) {{
    register uint32_t a2 __asm__("a2") = 118;
    register uint32_t a6 __asm__("a6") = (uint32_t)code;
    __asm__ volatile("syscall" : : "a"(a2), "a"(a6));
    for (;;);
}}
void __attribute__((noinline)) m_s(void) {{ __asm__ volatile(""); }}
void __attribute__((noinline)) m_e(void) {{ __asm__ volatile(""); }}
void _start(void) {{
    p521_modinv32_signed30 x;
    int i;
    for (i = 0; i < {M}; i++) {{
        x = IN[i];
        m_s(); run_inv_p(&x); m_e();
        sys_write(&x, sizeof(x));
    }}
    sys_exit(0);
}}
''')
wrap = OUT/'wrap.c'
wrap.write_text(
 '#include <stdint.h>\n#include <stddef.h>\n#include <limits.h>\n#include "util.h"\n'
 '#include "p521/src/curves/secp521r1.h"\n#include "p521/src/modinv32_impl.h"\n'
 'static const p521_modinv32_modinfo MOD_P = {{P521_MODINV32_P}, P521_MODINV32_P_INV30};\n'
 'void __attribute__((noinline)) run_inv_p(p521_modinv32_signed30 *x) { p521_modinv32(x, &MOD_P); }\n')
rt = OUT/'rt.c'; rt.write_text(R.RT_C)
repo = pathlib.Path('/tmp/t994699/src')
track = {"p521_modinv32","p521_modinv32_update_de_30","p521_modinv32_update_fg_30","run_inv_p"}
import os
os.environ.pop('CPATH', None)
for opt in ['-O2']:
    elf = OUT/f'run_{opt[2:]}.elf'
    cmd = ['xtensa-lx106-elf-gcc','-std=c89','-pedantic','-Wno-long-long','-Wno-unused-function',
           '-ffreestanding','-nostdlib','-e','_start',opt,
           '-nostdinc',f'-isystem{SHIM}',f'-I{repo}',f'-I{repo}/include',f'-I{repo}/src',
           f'-I{repo}/p521/include',f'-I{repo}/p521/src',
           str(harness),str(wrap),str(rt),'-lgcc','-o',str(elf)]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode: raise RuntimeError(f"link {opt}: {r.stderr[:600]}")
    sym, tb_info, pc_idx, carry = R.parse_objdump_insns(elf, track)
    markers = {sym["m_s"]:"s", sym["m_e"]:"e"}
    proc = subprocess.Popen(['qemu-xtensa','-cpu','lx106','-d','exec,nochain',str(elf)],
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    res=[]; st={'on':False,'cur':0,'taken':0,'pend':None}
    pc_re = re.compile(rb"\[[0-9a-f]+/([0-9a-f]+)/")
    def close(np_):
        if st['pend'] is None: return
        info = tb_info.get(st['pend'])
        if info is not None:
            cnt, end_pc, _ = info
            if np_ is not None and st['pend'] < np_ <= end_pc and np_ in pc_idx and st['pend'] in pc_idx:
                st['cur'] += pc_idx[np_]-pc_idx[st['pend']]
            else:
                st['cur'] += cnt
                if end_pc in carry and np_ == carry[end_pc][1]: st['taken'] += 1
        st['pend'] = None
    for raw in proc.stderr:
        m = pc_re.search(raw)
        if not m: continue
        pc = int(m.group(1),16); mk = markers.get(pc)
        if mk is not None:
            if mk=='s': st.update(on=True,cur=0,taken=0,pend=None)
            elif st['on']: close(pc); res.append((st['cur'],st['taken'])); st['on']=False
            continue
        if st['on']: close(pc); st['pend']=pc
    outb = proc.stdout.read(); rc = proc.wait()
    assert rc==0 and len(res)==M and len(outb)==M*72, (len(res), len(outb))
    for i in range(M):
        lp=[int.from_bytes(outb[i*72+4*k:i*72+4*k+4],'little',signed=True) for k in range(18)]
        gp=R.from_signed30(lp)
        assert gp==pow(flat[i],-1,P521_P), f"inv {i}"
    print(f"all {M} inversions EXACT (mod p)")
    off=0
    for t in all_tags:
        n=len(groups[t]); seg=res[off:off+n]; off+=n
        ins=[x[0] for x in seg]; tk=[x[1] for x in seg]
        print(f"{opt} {t:3s} n={n}: insns=[{min(ins):,}..{max(ins):,}] spread={max(ins)-min(ins):,} unique={len(set(ins))} bltu=[{min(tk):,}..{max(tk):,}]")
