// x86_64_gcc_13_9x58_O2
// compiler: gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
// cmd: gcc-13 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 p521/src/secp521r1.c (unmodified)
// rc=0
p521_fe_impl_set_bytes_limit:
.LFB121:
	.cfi_startproc
	endbr64
	subq	$88, %rsp
	.cfi_def_cfa_offset 96
	movq	%rdi, %r10
	pxor	%xmm0, %xmm0
	movq	%fs:40, %rax
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %r9
	movq	%r9, %rdi
	call	p521_bytes_to_words
	movq	%r9, %rsi
	movq	%r10, %rdi
	call	p521_fe_unpack_words
	movq	(%r10), %rax
	andq	8(%r10), %rax
	movabsq	$288230376151711743, %rdx
	andq	16(%r10), %rax
	andq	24(%r10), %rax
	movaps	%xmm0, (%rsp)
	andq	32(%r10), %rax
	andq	40(%r10), %rax
	movaps	%xmm0, 16(%rsp)
	andq	48(%r10), %rax
	andq	56(%r10), %rax
	movaps	%xmm0, 32(%rsp)
	cmpq	%rdx, %rax
	movaps	%xmm0, 48(%rsp)
	movabsq	$144115188075855871, %rdx
	sete	%al
	cmpq	%rdx, 64(%r10)
	sete	%dl
	andl	%edx, %eax
	movq	64(%rsp), %rdx
	movq	$0, 64(%rsp)
	shrq	$9, %rdx
	setne	%dl
	orl	%edx, %eax
	xorl	$1, %eax
	movq	72(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L284
	movzbl	%al, %eax
	addq	$88, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 8
	ret
.L284:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE121:
	.size	p521_fe_impl_set_bytes_limit, .-p521_fe_impl_set_bytes_limit
