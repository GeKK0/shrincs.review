#!/usr/bin/env bash
# usage: build.sh  -> assembly only (-S), no linking, no execution of target code
set -u
D=(-DENABLE_MODULE_SCHNORRSIG=1 -DENABLE_MODULE_EXTRAKEYS=1)
I=(-I src/src -I src/p521/src -I src/p521/include)
for OPT in -O1 -O2 -O3 -Os -Oz; do
 for MODE in 21x25 9x58; do
  M=(); [ $MODE = 9x58 ] && M=(-DUSE_FORCE_WIDEMUL_INT128_STRUCT=1)
  for G in -g1 -g0; do
   clang-22 --target=xtensa-unknown-elf -ffreestanding -isystem stubs $OPT $G -S "${I[@]}" "${D[@]}" "${M[@]}" src/p521/src/secp521r1.c -o out/xtensa_clang22_${OPT#-}_${MODE}${G}.s || echo FAIL xtensa $OPT $MODE $G
  done
  clang-22 $OPT -g1 -S "${I[@]}" "${D[@]}" "${M[@]}" src/p521/src/secp521r1.c -o out/x86_64_clang22_${OPT#-}_${MODE}.s || echo FAIL x86_64 clang
  gcc $OPT -g1 -S "${I[@]}" "${D[@]}" "${M[@]}" src/p521/src/secp521r1.c -o out/x86_64_gcc_${OPT#-}_${MODE}.s || echo FAIL gcc $OPT $MODE
  clang-22 --target=aarch64-unknown-linux-gnu -ffreestanding -isystem stubs $OPT -g1 -S "${I[@]}" "${D[@]}" "${M[@]}" src/p521/src/secp521r1.c -o out/aarch64_clang22_${OPT#-}_${MODE}.s || echo FAIL aarch64 $OPT $MODE
  clang-22 --target=riscv32-unknown-elf -ffreestanding -isystem stubs $OPT -g1 -S "${I[@]}" "${D[@]}" "${M[@]}" src/p521/src/secp521r1.c -o out/riscv32_clang22_${OPT#-}_${MODE}.s || echo FAIL rv32 $OPT $MODE
 done
done
