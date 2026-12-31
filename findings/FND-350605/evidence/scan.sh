#!/bin/bash
# Moves 11 and 12: does a compiler lower p521_fe_impl_normalizes_to_zero (field_9x58_impl.h L139-157,
# field_21x25_impl.h L111-130) to conditional branches? Each backend's function is taken verbatim from the pinned
# file by line range into a standalone translation unit (its limb masks and struct as in field_9x58.h /
# field_21x25.h; util.h's memclear as its memset plus the same asm barrier), compiled to assembly by every
# compiler of the image (gcc cross compilers, and clang for the targets it has) at -O2 and -Os, and its conditional
# branches counted. A baseline TU, the same function with its return line replaced by a branch-free XOR of the
# same words, gives the branches the loop and memset bring (counter branches, not secret); a count above the
# baseline means the equality terms of the return line (or the carry chain) were lowered to a branch.
# Writes /work/repro/move12-variants.out (gcc cross compilers) and /work/repro/move11-timing.out (native).
P=/work/pin/p521/src; R=/work/repro; T=/tmp/scan; rm -rf $T; mkdir -p $T
mk() { # $1 backend, $2 out file, $3 baseline?
  if [ $1 = 9x58 ]; then
    { echo '#include <stdint.h>'; echo '#define P521_FE_M 0x03ffffffffffffffULL'; echo '#define P521_FE_TOPM 0x01ffffffffffffffULL'
      echo 'typedef struct { uint64_t n[9]; } p521_fe;'; sed -n 139,157p $P/field_9x58_impl.h
      echo 'int nz_wrap(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero(r); }'; } > $2
    [ "$3" = base ] && sed -i 's/^    return (int)(z0 == 0) | ((int)(z1 == P521_FE_M) \& (int)(t8 == P521_FE_TOPM));/    return (int)(z0 ^ z1 ^ t8);/' $2
  else
    { echo '#include <stdint.h>'; echo '#define P521_FE_M 0x01ffffffUL'; echo '#define P521_FE_TOPM 0x001fffffUL'
      echo 'typedef struct { uint32_t n[21]; } p521_fe;'
      echo 'static void secp256k1_memclear_explicit(void *ptr, unsigned long len) { __builtin_memset(ptr, 0, len); __asm__ __volatile__("" : : "r"(ptr) : "memory"); }'
      sed -n 111,130p $P/field_21x25_impl.h
      echo 'int nz_wrap(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero(r); }'; } > $2
    [ "$3" = base ] && sed -i 's/^        ret = (int)(z0 == 0) | ((int)(z1 == P521_FE_M) \& (int)(t\[20\] == P521_FE_TOPM));/        ret = (int)(z0 ^ z1 ^ t[20]);/' $2
  fi
}
for be in 9x58 21x25; do mk $be $T/$be.c; mk $be $T/$be-base.c base; done
grep -c 'z0 == 0' $T/9x58.c $T/21x25.c $T/9x58-base.c $T/21x25-base.c > $T/sanity.txt
# conditional-branch mnemonics per architecture (unconditional jumps, calls and returns excluded)
brre() { case $1 in
  aarch64*) echo '^\s+(b\.[a-z]+|cbn?z|tbn?z)\s';;
  alpha*) echo '^\s+(beq|bne|blt|ble|bgt|bge|blbc|blbs|fb[a-z]+)\s';;
  arc*) echo '^\s+(b(eq|ne|lt|ge|gt|le|hi|ls|lo|hs|pl|mi|cc|cs|vc|vs|z|nz|p|n)(_s)?(\.d)?|br(eq|ne|lt|ge|lo|hs)(_s)?(\.d)?|bbit[01](\.d)?)\s';;
  arm*|thumb*) echo '^\s+(b(eq|ne|cs|cc|hs|lo|mi|pl|vs|vc|hi|ls|ge|lt|gt|le)(\.[nw])?|cbn?z)\s';;
  avr*) echo '^\s+(br[a-z]+|sbr[cs]|sbi[cs]|cpse)\s';;
  h8300*) echo '^\s+(b(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs|hs|lo)(/s)?)\s';;
  hppa*) echo '^\s+(com[i]?b[a-z,]*|cmp[i]?b[a-z,]*|add[i]?b[a-z,]*|mov[i]?b[a-z,]*|bb[a-z,]*|bvb)\s';;
  i686*|x86_64*) echo '^\s+(j(?!mp)[a-z]+|cmov[a-z]+_IGNORE)\s';;
  m68k*) echo '^\s+(j(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)|b(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)(\.[bswl])?|db[a-z]+)\s';;
  mips*) echo '^\s+(beq|bne|beqz|bnez|bgez|bltz|blez|bgtz|beql|bnel|bc1[tf]|beqzc|bnezc|bgezc|bltzc|blezc|bgtzc|beqc|bnec|bltc|bgec|bltuc|bgeuc|bovc|bnvc)\s';;
  or1k*) echo '^\s+(l\.bn?f)\s';;
  powerpc*) echo '^\s+(b(eq|ne|lt|gt|le|ge|so|ns|dnz|dz)[a-z+-]*|bc[a-z]*)\s';;
  riscv*) echo '^\s+(beq|bne|blt|bge|bltu|bgeu|beqz|bnez|bltz|bgez|blez|bgtz|bgt|ble|bgtu|bleu)\s';;
  s390x*) echo '^\s+(j(e|ne|h|l|he|le|nh|nl|o|no|nhe|nle|z|nz|m|nm|p|np)|br[a-z]+|jg(e|ne|h|l|he|le|nh|nl|o|no)|c[lg]*[ri]*j[a-z]*|c[lg]*[ri]*b[a-z]*)\s';;
  sh*) echo '^\s+(bt|bf|bt/s|bf/s|bt\.s|bf\.s)\s';;
  sparc*) echo '^\s+(b(ne|e|g|le|ge|l|gu|leu|cc|cs|pos|neg|vc|vs|z|nz|lu|geu)(,a)?(,p[nt])?|br(z|lez|lz|nz|gz|gez)[a-z,]*|movr?[a-z]+_IGNORE)\s';;
  xtensa*) echo '^\s+(beq|bne|beqz|bnez|bltz|bgez|blt|bge|bltu|bgeu|beqi|bnei|blti|bgei|bltui|bgeui|bany|bnone|ball|bnall|bbc|bbs|bbci|bbsi|beqz\.n|bnez\.n)\s';;
  msp430*) echo '^\s+(j(eq|ne|z|nz|c|nc|n|ge|l|hs|lo))\s';;
  hexagon*) echo '(if\s*\(!?p[0-3](\.new)?\)\s*jump|jump:[nt]|if\s*\(!?p[0-3]\)\s*jumpr)';;
  lanai*) echo '^\s+(b(eq|ne|lt|ge|gt|le|ult|uge|ugt|ule|cs|cc|mi|pl|hi|ls|vs|vc))\s';;
  loongarch*) echo '^\s+(beq|bne|blt|bge|bltu|bgeu|beqz|bnez)\s';;
  csky*) echo '^\s+(bt|bf|bez|bnez|bhz|blsz|blz|bhsz|jbt|jbf|jbez|jbnez)\s';;
  bpf*) echo '^\s+if\s';;
  ve*) echo '^\s+(b[a-z]+\.[lw]|br[a-z]+\.[lw])\s';;
  xcore*) echo '^\s+(bt|bf)\s';;
  *) echo '^\s+b[a-z]+\s';;
esac; }
cnt() { awk '/^nz_wrap:|^nz_wrap>:|^_nz_wrap:|^p521_fe_impl_normalizes_to_zero/{f=1} /^\s*\.size|^\s*\.end\s|^\s*\.cfi_endproc/{if(f)exit} f' $1 | grep -cP "$2"; }
scan() { # $1 label (target), $2 compiler command; prints one line per backend x opt
  for be in 9x58 21x25; do for o in -O2 -Os; do
    $2 $o -S -w -fno-inline-functions-called-once -o $T/a.s $T/$be.c 2> $T/err.txt && $2 $o -S -w -o $T/b.s $T/$be-base.c 2>> $T/err.txt
    if [ $? -ne 0 ]; then echo "$1 $be $o: compile failed: $(grep -m1 error $T/err.txt | cut -c1-120)"; continue; fi
    re=$(brre $1); a=$(cnt $T/a.s "$re"); b=$(cnt $T/b.s "$re")
    flag=""; [ "$a" -gt "$b" ] && flag="  <== $((a - b)) more conditional branch(es) than the branch-free baseline"
    echo "$1 $be $o: conditional branches $a, baseline $b$flag"
    [ -n "$flag" ] && { grep -nP "$re" $T/a.s | head -6 | sed "s|^|    |"; cp $T/a.s $R/asm/$1-$be$o.s; }
  done; done
}
mkdir -p $R/asm; rm -f $R/asm/*
{ echo "# the function texts used (z0 == 0 lines in original, original, baseline, baseline): $(cat $T/sanity.txt | tr '\n' ' ')"
  echo "# gcc cross compilers of the image ($(ls /usr/bin/*-gcc /opt/*/bin/*-gcc 2>/dev/null | wc -l) found), -O2 and -Os"
  while read c rest; do
    case "$c" in *-gcc) ;; *) continue;; esac
    cc=$(command -v $c); [ -z "$cc" ] && { echo "$c: not found"; continue; }
    tgt=${c%-gcc}; scan "$tgt" "$c -ffreestanding" | sed "s|^|$($c -dumpversion) |"
  done < <(grep -E '^[a-z0-9_-]+-gcc ' /opt/sr-cross/README | awk '{print $1}')
  echo "# clang $(clang -dumpversion) for the targets it has (assembly only, -ffreestanding)"
  for t in aarch64 armv7a-none-eabi thumbv6m-none-eabi thumbv7m-none-eabi i686-linux-gnu x86_64-linux-gnu riscv32 riscv64 mips mipsel mips64 powerpc powerpc64le s390x sparc sparcv9 msp430 hexagon lanai loongarch32 loongarch64 csky avr bpfel m68k xcore ve systemz; do
    clang --target=$t -c -x c /dev/null -o /dev/null 2>/dev/null || { echo "clang $t: target not available"; continue; }
    lab=$t; case $t in systemz) lab=s390x-clang;; esac
    scan "$lab" "clang --target=$t -ffreestanding" | sed "s|^|clang |"
  done
} > $R/move12-variants.out 2>&1
echo "summary: $(grep -c 'conditional branches' $R/move12-variants.out) compiles, $(grep -c '<==' $R/move12-variants.out) above the baseline, $(grep -c 'failed\|not available' $R/move12-variants.out) failed or unavailable" >> $R/move12-variants.out
grep -E '<==|summary|failed|not available' $R/move12-variants.out
