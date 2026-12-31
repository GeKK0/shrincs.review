// x86_64_gcc13.3.0_9x58_accum_mul_Os.s
// compiler: gcc-13 (Debian 13.3.0-16, x86-64)
// command:  gcc-13 (Debian 13.3.0-16, x86-64) -Os
// full:     tc-h/usr/bin/gcc-13 -Os -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

secp256k1_i128_accum_mul:
.LFB38:
	.cfi_startproc
	subq	$16, %rsp
	.cfi_def_cfa_offset 24
	movq	%rdi, %r11
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	leaq	8(%rsp), %rdx
	call	secp256k1_mul128
	addq	%rax, (%r11)
	movq	8(%rsp), %rax
	adcq	$0, %rax
	addq	%rax, 8(%r11)
	addq	$16, %rsp
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE38:
	.size	secp256k1_i128_accum_mul, .-secp256k1_i128_accum_mul
	.type	secp256k1_memzero_explicit, @function

