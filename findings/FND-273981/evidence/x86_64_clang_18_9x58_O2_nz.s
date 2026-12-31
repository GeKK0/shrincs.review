// x86_64_clang_18_9x58_O2_nz
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=x86_64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
w1405_probe_nz:                         # @w1405_probe_nz
# %bb.0:
	movq	64(%rdi), %rcx
	movq	%rcx, %r8
	shrq	$57, %r8
	addq	(%rdi), %r8
	movq	%r8, %rax
	shrq	$58, %rax
	addq	8(%rdi), %rax
	movq	%rax, %r9
	shrq	$58, %r9
	addq	16(%rdi), %r9
	movabsq	$144115188075855871, %rdx       # imm = 0x1FFFFFFFFFFFFFF
	movq	%rax, %rsi
	orq	%r8, %rsi
	orq	%r9, %rsi
	andq	%r8, %rax
	andq	%r9, %rax
	shrq	$58, %r9
	addq	24(%rdi), %r9
	orq	%r9, %rsi
	andq	%r9, %rax
	shrq	$58, %r9
	addq	32(%rdi), %r9
	orq	%r9, %rsi
	andq	%r9, %rax
	shrq	$58, %r9
	addq	40(%rdi), %r9
	orq	%r9, %rsi
	andq	%r9, %rax
	shrq	$58, %r9
	addq	48(%rdi), %r9
	andq	%rdx, %rcx
	orq	%r9, %rsi
	andq	%r9, %rax
	shrq	$58, %r9
	addq	56(%rdi), %r9
	orq	%r9, %rsi
	andq	%r9, %rax
	shrq	$58, %r9
	addq	%rcx, %r9
	movabsq	$288230376151711743, %rcx       # imm = 0x3FFFFFFFFFFFFFF
	andq	%rcx, %rsi
	notq	%rax
	orq	%r9, %rsi
	sete	%sil
	andq	%rcx, %rax
	xorq	%rdx, %r9
	orq	%rax, %r9
	sete	%al
	orb	%sil, %al
	movzbl	%al, %eax
	retq
.Lfunc_end2:
	.size	w1405_probe_nz, .Lfunc_end2-w1405_probe_nz
