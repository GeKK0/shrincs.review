import pathlib, re, subprocess, sys, hashlib, shutil
sys.path.insert(0, '/home/peder/Projetos/shrincs.review-novo/findings/FND-172010/evidence')
import repro_xtensa_modinv32 as R

REPOS = {'orig': pathlib.Path('/tmp/t994699/src'), 'cm': pathlib.Path('/tmp/t994699/src_patched')}
OUT = pathlib.Path('/tmp/t994699/build'); OUT.mkdir(exist_ok=True)
SHIM = OUT/'shim32'; R.write_shim(SHIM, 32)

def compile_s(repo, cfile, out_s, extra):
    cmd = ['xtensa-lx106-elf-gcc','-std=c89','-pedantic','-Wno-long-long','-Wno-unused-function',
           '-ffreestanding','-g','-S','-nostdinc',f'-isystem{SHIM}',
           f'-I{repo}',f'-I{repo}/include',f'-I{repo}/src',
           f'-I{repo}/p521/include',f'-I{repo}/p521/src']+list(extra)+[str(cfile),'-o',str(out_s)]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode: raise RuntimeError(r.stderr[:600])
    return out_s.read_text()

wrap_c = OUT/'wrap.c'
wrap_c.write_text(
 '#include <stdint.h>\n#include <stddef.h>\n#include <limits.h>\n#include "util.h"\n'
 '#include "p521/src/curves/secp521r1.h"\n#include "p521/src/modinv32_impl.h"\n'
 'static const p521_modinv32_modinfo MOD_P = {{P521_MODINV32_P}, P521_MODINV32_P_INV30};\n'
 'static const p521_modinv32_modinfo MOD_N = {{P521_MODINV32_N}, P521_MODINV32_N_INV30};\n'
 'void __attribute__((noinline)) run_inv_p(p521_modinv32_signed30 *x) { p521_modinv32(x, &MOD_P); }\n'
 'void __attribute__((noinline)) run_inv_n(p521_modinv32_signed30 *x) { p521_modinv32(x, &MOD_N); }\n')

fns = ['p521_modinv32_update_de_30','p521_modinv32_update_fg_30','p521_modinv32_update_fg_30_var','p521_modinv32']
for tag, repo in REPOS.items():
    for opt in ['-O1','-O2','-O3','-Os']:
        txt = compile_s(repo, wrap_c, OUT/f'{tag}_{opt[2:]}.s', [opt])
        counts = {f: R.count_xtensa_bltu(txt, f)[0] for f in fns}
        print(f"{tag} {opt}: " + " | ".join(f"{f.split('p521_modinv32_')[-1]}={c}" for f,c in counts.items()))
