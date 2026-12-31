// x86_64_clang_18_21x25_nz_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=x86_64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1415/probe.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified p521/src/field_*_impl.h via probe.c)
// rc=0
	.text
	.file	"probe.c"
	.globl	w1415_probe_norm                # -- Begin function w1415_probe_norm
	.p2align	4, 0x90
	.type	w1415_probe_norm,@function
w1415_probe_norm:                       # @w1415_probe_norm
# %bb.0:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	movq	64(%rdi), %r12
	movq	%r12, %rdx
	shrq	$57, %rdx
	movabsq	$144115188075855871, %rax       # imm = 0x1FFFFFFFFFFFFFF
	andq	%rax, %r12
	addq	(%rdi), %rdx
	movq	%rdx, %rbx
	shrq	$58, %rbx
	addq	8(%rdi), %rbx
	movq	%rbx, %rsi
	shrq	$58, %rsi
	addq	16(%rdi), %rsi
	movabsq	$288230376151711743, %rcx       # imm = 0x3FFFFFFFFFFFFFF
	movq	%rbx, %r11
	andq	%rcx, %r11
	andq	%rdx, %rbx
	movq	%rsi, %r8
	shrq	$58, %r8
	addq	24(%rdi), %r8
	andq	%rcx, %rdx
	andq	%rsi, %rbx
	andq	%rcx, %rsi
	movq	%r8, %r9
	shrq	$58, %r9
	addq	32(%rdi), %r9
	andq	%r8, %rbx
	movq	%r9, %r10
	shrq	$58, %r10
	addq	40(%rdi), %r10
	andq	%rcx, %r8
	andq	%r9, %rbx
	andq	%rcx, %r9
	movq	%r10, %r14
	shrq	$58, %r14
	addq	48(%rdi), %r14
	andq	%r10, %rbx
	movq	%r14, %r15
	shrq	$58, %r15
	addq	56(%rdi), %r15
	andq	%rcx, %r10
	andq	%r14, %rbx
	andq	%rcx, %r14
	movq	%r15, %rax
	shrq	$58, %rax
	addq	%r12, %rax
	andq	%rcx, %r15
	andq	%r15, %rbx
	movq	%rax, %rbp
	shrq	$57, %rbp
	movq	%rax, %r13
	movabsq	$144115188075855871, %r12       # imm = 0x1FFFFFFFFFFFFFF
	xorq	%r12, %r13
	xorq	%rcx, %rbx
	xorl	%r12d, %r12d
	orq	%r13, %rbx
	sete	%r12b
	orq	%rbp, %r12
	addq	%rdx, %r12
	movq	%r12, %rdx
	shrq	$58, %rdx
	addq	%r11, %rdx
	movq	%rdx, %r11
	shrq	$58, %r11
	addq	%rsi, %r11
	movq	%r11, %rsi
	shrq	$58, %rsi
	addq	%r8, %rsi
	movq	%rsi, %r8
	shrq	$58, %r8
	addq	%r9, %r8
	movq	%r8, %r9
	shrq	$58, %r9
	addq	%r10, %r9
	movq	%r9, %r10
	shrq	$58, %r10
	addq	%r14, %r10
	movq	%r10, %rbx
	shrq	$58, %rbx
	addq	%r15, %rbx
	movq	%rbx, %r14
	shrq	$58, %r14
	addq	%rax, %r14
	andq	%rcx, %r12
	andq	%rcx, %rdx
	andq	%rcx, %r11
	andq	%rcx, %rsi
	andq	%rcx, %r8
	andq	%rcx, %r9
	andq	%rcx, %r10
	andq	%rcx, %rbx
	movabsq	$144115188075855871, %rax       # imm = 0x1FFFFFFFFFFFFFF
	andq	%rax, %r14
	movq	%r12, (%rdi)
	movq	%rdx, 8(%rdi)
	movq	%r11, 16(%rdi)
	movq	%rsi, 24(%rdi)
	movq	%r8, 32(%rdi)
	movq	%r9, 40(%rdi)
	movq	%r10, 48(%rdi)
	movq	%rbx, 56(%rdi)
	movq	%r14, 64(%rdi)
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end0:
	.size	w1415_probe_norm, .Lfunc_end0-w1415_probe_norm
                                        # -- End function
	.globl	w1415_probe_nz                  # -- Begin function w1415_probe_nz
	.p2align	4, 0x90
	.type	w1415_probe_nz,@function
w1415_probe_nz:                         # @w1415_probe_nz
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
.Lfunc_end1:
	.size	w1415_probe_nz, .Lfunc_end1-w1415_probe_nz
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
