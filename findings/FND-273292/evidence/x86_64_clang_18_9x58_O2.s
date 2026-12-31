// x86_64_clang_18_9x58_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=x86_64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
w1392_probe_sbl:                        # @w1392_probe_sbl
# %bb.0:
	pushq	%rbp
	pushq	%r14
	pushq	%rbx
	subq	$80, %rsp
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB0_1:                                # =>This Inner Loop Header: Depth=1
	movq	%rax, %rcx
	xorq	$56, %rcx
	movq	2(%rdi,%rcx), %rcx
	bswapq	%rcx
	movq	%rcx, (%rsp,%rax)
	addq	$8, %rax
	cmpq	$64, %rax
	jne	.LBB0_1
# %bb.2:
	movzwl	(%rdi), %eax
	rolw	$8, %ax
	movzwl	%ax, %eax
	movq	%rax, 64(%rsp)
	movq	(%rsp), %rdx
	movabsq	$288230376151711743, %rcx       # imm = 0x3FFFFFFFFFFFFFF
	movq	%rdx, %rdi
	andq	%rcx, %rdi
	movq	%rdi, (%rsi)
	movq	8(%rsp), %rdi
	movq	%rdi, %r8
	shldq	$6, %rdx, %r8
	movq	%r8, %r9
	andq	%rcx, %r9
	movq	%r9, 8(%rsi)
	movq	16(%rsp), %r9
	shrdq	$52, %r9, %rdi
	movq	%rdi, %r10
	andq	%rcx, %r10
	movq	%r10, 16(%rsi)
	movq	24(%rsp), %rbx
	shrdq	$46, %rbx, %r9
	movq	%r9, %r10
	andq	%rcx, %r10
	movq	%r10, 24(%rsi)
	movq	32(%rsp), %r10
	shrdq	$40, %r10, %rbx
	movq	%rbx, %r11
	andq	%rcx, %r11
	movq	%r11, 32(%rsi)
	movq	40(%rsp), %r14
	shrdq	$34, %r14, %r10
	movq	%r10, %r11
	andq	%rcx, %r11
	movq	%r11, 40(%rsi)
	movq	48(%rsp), %r11
	shrdq	$28, %r11, %r14
	andq	%rbx, %r10
	andq	%r14, %r10
	andq	%rcx, %r14
	movq	%r14, 48(%rsi)
	movq	56(%rsp), %rbx
	shrdq	$22, %rbx, %r11
	andq	%rcx, %r11
	movq	%r11, 56(%rsi)
	shrdq	$16, %rax, %rbx
	movabsq	$144115188075855871, %r14       # imm = 0x1FFFFFFFFFFFFFF
	andq	%r14, %rbx
	movq	%rbx, 64(%rsi)
	andq	%rdx, %r8
	andq	%rdi, %r9
	andq	%r8, %r9
	andq	%r9, %r10
	andq	%r11, %r10
	cmpl	$512, %eax                      # imm = 0x200
	setb	%bpl
	xorq	%rcx, %r10
	xorq	%r14, %rbx
	orq	%r10, %rbx
	setne	%r14b
	movq	%rsp, %rbx
	movl	$72, %edx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	callq	memset@PLT
	#APP
	#NO_APP
	andb	%bpl, %r14b
	movzbl	%r14b, %eax
	addq	$80, %rsp
	popq	%rbx
	popq	%r14
	popq	%rbp
	retq
.Lfunc_end0:
	.size	w1392_probe_sbl, .Lfunc_end0-w1392_probe_sbl
