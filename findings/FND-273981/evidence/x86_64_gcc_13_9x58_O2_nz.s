// x86_64_gcc_13_9x58_O2_nz
// compiler: gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
// cmd: gcc-13 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
w1405_probe_nz:
.LFB147:
	.cfi_startproc
	endbr64
	movabsq	$144115188075855871, %rsi
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	movq	%rdi, %rdx
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	movq	64(%rdi), %rax
	movq	%rax, %r8
	shrq	$57, %rax
	addq	(%rdi), %rax
	movq	%rax, %rbp
	andq	%rsi, %r8
	shrq	$58, %rbp
	addq	8(%rdi), %rbp
	movq	%rbp, %rbx
	shrq	$58, %rbx
	addq	16(%rdi), %rbx
	movq	%rbx, %r11
	shrq	$58, %r11
	addq	24(%rdi), %r11
	movq	%r11, %r10
	shrq	$58, %r10
	addq	32(%rdi), %r10
	movq	%r10, %r9
	shrq	$58, %r9
	addq	40(%rdi), %r9
	movq	%r9, %rdi
	shrq	$58, %rdi
	addq	48(%rdx), %rdi
	movq	%rdi, %r12
	shrq	$58, %r12
	addq	56(%rdx), %r12
	movq	%rax, %rdx
	orq	%rbp, %rdx
	andq	%r12, %rax
	movq	%r12, %rcx
	orq	%rbx, %rdx
	andq	%rbp, %rax
	shrq	$58, %rcx
	orq	%r11, %rdx
	andq	%rbx, %rax
	addq	%r8, %rcx
	popq	%rbx
	.cfi_def_cfa_offset 24
	orq	%r10, %rdx
	andq	%r11, %rax
	popq	%rbp
	.cfi_def_cfa_offset 16
	movabsq	$288230376151711743, %r8
	orq	%r9, %rdx
	andq	%r10, %rax
	orq	%rdi, %rdx
	orq	%r12, %rdx
	popq	%r12
	.cfi_def_cfa_offset 8
	andq	%r8, %rdx
	andq	%r9, %rax
	andq	%rdi, %rax
	notq	%rax
	testq	%r8, %rax
	sete	%al
	cmpq	%rsi, %rcx
	sete	%sil
	andl	%esi, %eax
	orq	%rcx, %rdx
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	ret
	.cfi_endproc
.LFE147:
	.size	w1405_probe_nz, .-w1405_probe_nz
