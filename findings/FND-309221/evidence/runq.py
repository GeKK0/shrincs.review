import pathlib, re, subprocess, sys, hashlib
sys.path.insert(0, '/home/peder/Projetos/shrincs.review-novo/findings/FND-172010/evidence')
import repro_xtensa_modinv32 as R

OUT = pathlib.Path('/tmp/t994699/build')
SHIM = OUT/'shim32'; R.write_shim(SHIM, 32)
N = 30
P521_P, P521_N = R.P521_P, R.P521_N
p_vals = [0, 1] + [int.from_bytes(hashlib.shake_256(f"fnd172010-p-{i}".encode()).digest(66), "big") % (P521_P-2) + 2 for i in range(N)]
n_vals = [0, 1] + [int.from_bytes(hashlib.shake_256(f"fnd172010-n-{i}".encode()).digest(66), "big") % (P521_N-2) + 2 for i in range(N)]
p_all, n_all = p_vals + [p_vals[2]], n_vals + [n_vals[2]]
M = len(p_all)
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
extern void run_inv_n(p521_modinv32_signed30 *x);
static const p521_modinv32_signed30 IN_P[{M}] = {{
{chr(10).join('  '+fmt(v)+',' for v in p_all)}
}};
static const p521_modinv32_signed30 IN_N[{M}] = {{
{chr(10).join('  '+fmt(v)+',' for v in n_all)}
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
void __attribute__((noinline)) m_p_s(void) {{ __asm__ volatile(""); }}
void __attribute__((noinline)) m_p_e(void) {{ __asm__ volatile(""); }}
void __attribute__((noinline)) m_n_s(void) {{ __asm__ volatile(""); }}
void __attribute__((noinline)) m_n_e(void) {{ __asm__ volatile(""); }}
void _start(void) {{
    p521_modinv32_signed30 xp, xn;
    int i;
    for (i = 0; i < {M}; i++) {{
        xp = IN_P[i]; xn = IN_N[i];
        m_p_s(); run_inv_p(&xp); m_p_e();
        m_n_s(); run_inv_n(&xn); m_n_e();
        sys_write(&xp, sizeof(xp));
        sys_write(&xn, sizeof(xn));
    }}
    sys_exit(0);
}}
''')
wrap = OUT/'wrap.c'
rt = OUT/'rt.c'; rt.write_text(R.RT_C)
track = {"p521_modinv32","p521_modinv32_update_de_30","p521_modinv32_update_fg_30","run_inv_p","run_inv_n"}
for tag, repo in [('orig', pathlib.Path('/tmp/t994699/src')), ('cm', pathlib.Path('/tmp/t994699/src_patched'))]:
    for opt in ['-O1','-O2','-O3','-Os']:
        elf = OUT/f'run_{tag}_{opt[2:]}.elf'
        cmd = ['xtensa-lx106-elf-gcc','-std=c89','-pedantic','-Wno-long-long','-Wno-unused-function',
               '-ffreestanding','-nostdlib','-e','_start',opt,
               '-nostdinc',f'-isystem{SHIM}',f'-I{repo}',f'-I{repo}/include',f'-I{repo}/src',
               f'-I{repo}/p521/include',f'-I{repo}/p521/src',
               str(harness),str(wrap),str(rt),'-lgcc','-o',str(elf)]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode: raise RuntimeError(f"link {tag}{opt}: {r.stderr[:500]}")
        sym, tb_info, pc_idx, carry = R.parse_objdump_insns(elf, track)
        markers = {sym["m_p_s"]:("s","p"),sym["m_p_e"]:("e","p"),sym["m_n_s"]:("s","n"),sym["m_n_e"]:("e","n")}
        proc = subprocess.Popen(['qemu-xtensa','-cpu','lx106','-d','exec,nochain',str(elf)],
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        res={'p':[],'n':[]}; st={'mode':None,'cur':0,'taken':0,'pend':None}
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
                if mk[0]=='s': st.update(mode=mk[1],cur=0,taken=0,pend=None)
                elif st['mode']==mk[1]: close(pc); res[mk[1]].append((st['cur'],st['taken'])); st['mode']=None
                continue
            if st['mode'] is not None: close(pc); st['pend']=pc
        outb = proc.stdout.read(); rc = proc.wait()
        assert rc==0
        assert len(outb)==M*144
        for i in range(M):
            lp=[int.from_bytes(outb[i*144+4*k:i*144+4*k+4],'little',signed=True) for k in range(18)]
            ln=[int.from_bytes(outb[i*144+72+4*k:i*144+72+4*k+4],'little',signed=True) for k in range(18)]
            gp,gn=R.from_signed30(lp),R.from_signed30(ln)
            assert gp==(0 if p_all[i]==0 else pow(p_all[i],-1,P521_P)), f"{tag} inv_p {i}"
            assert gn==(0 if n_all[i]==0 else pow(n_all[i],-1,P521_N)), f"{tag} inv_n {i}"
        pi=[x[0] for x in res['p']]; pt=[x[1] for x in res['p']]
        ni=[x[0] for x in res['n']]; nt=[x[1] for x in res['n']]
        print(f"{tag} {opt}: EXACT 2x{M} | inv_p insns=[{min(pi):,}..{max(pi):,}] unique={len(set(pi))} bltu={min(pt)}..{max(pt)} | "
              f"inv_n insns=[{min(ni):,}..{max(ni):,}] unique={len(set(ni))} bltu={min(nt)}..{max(nt)}")
