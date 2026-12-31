	.text
	.file	"probe_tg.c"
	.globl	w1625_tg                        # -- Begin function w1625_tg
	.p2align	4, 0x90
	.type	w1625_tg,@function
w1625_tg:                               # @w1625_tg
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r13
	.cfi_def_cfa_offset 40
	pushq	%r12
	.cfi_def_cfa_offset 48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movl	%edx, %eax
	shrl	$4, %eax
	xorl	$1, %eax
	movl	%eax, -76(%rsp)
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	subl	-76(%rsp), %ecx
	xorl	%edx, %ecx
	andl	$15, %ecx
	movl	$0, 144(%rdi)
	movups	(%rsi), %xmm0
	movups	16(%rsi), %xmm1
	movups	32(%rsi), %xmm2
	movups	48(%rsi), %xmm3
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movups	%xmm2, 32(%rdi)
	movups	%xmm3, 48(%rdi)
	movq	64(%rsi), %rdx
	movq	%rdx, 64(%rdi)
	movups	72(%rsi), %xmm0
	movups	88(%rsi), %xmm1
	movups	104(%rsi), %xmm2
	movups	120(%rsi), %xmm3
	movups	%xmm0, 72(%rdi)
	movups	%xmm1, 88(%rdi)
	movups	%xmm2, 104(%rdi)
	movups	%xmm3, 120(%rdi)
	movq	136(%rsi), %rdx
	movq	%rdx, 136(%rdi)
	imulq	$152, %rcx, %rdx
	addq	$-152, %rdx
	.p2align	4, 0x90
.LBB0_1:                                # =>This Inner Loop Header: Depth=1
	xorl	%ecx, %ecx
	cmpq	%rax, %rdx
	sete	%cl
	movl	%ecx, -72(%rsp)
	movslq	-72(%rsp), %r8
	leaq	-1(%r8), %r9
	negq	%r8
	movq	(%rdi), %r10
	andq	%r9, %r10
	movq	152(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, (%rdi)
	movq	8(%rdi), %r10
	andq	%r9, %r10
	movq	160(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, 8(%rdi)
	movq	16(%rdi), %r10
	andq	%r9, %r10
	movq	168(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, 16(%rdi)
	movq	24(%rdi), %r10
	andq	%r9, %r10
	movq	176(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, 24(%rdi)
	movq	32(%rdi), %r10
	andq	%r9, %r10
	movq	184(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, 32(%rdi)
	movq	40(%rdi), %r10
	andq	%r9, %r10
	movq	192(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, 40(%rdi)
	movq	48(%rdi), %r10
	andq	%r9, %r10
	movq	200(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, 48(%rdi)
	movq	56(%rdi), %r10
	andq	%r9, %r10
	movq	208(%rsi,%rax), %r11
	andq	%r8, %r11
	orq	%r10, %r11
	movq	%r11, 56(%rdi)
	andq	64(%rdi), %r9
	andq	216(%rsi,%rax), %r8
	orq	%r9, %r8
	movq	%r8, 64(%rdi)
	movl	%ecx, -72(%rsp)
	movslq	-72(%rsp), %rcx
	leaq	-1(%rcx), %r13
	negq	%rcx
	movq	72(%rdi), %r9
	andq	%r13, %r9
	movq	224(%rsi,%rax), %r8
	andq	%rcx, %r8
	orq	%r9, %r8
	movq	%r8, 72(%rdi)
	movq	80(%rdi), %r10
	andq	%r13, %r10
	movq	232(%rsi,%rax), %r9
	andq	%rcx, %r9
	orq	%r10, %r9
	movq	%r9, 80(%rdi)
	movq	88(%rdi), %r11
	andq	%r13, %r11
	movq	240(%rsi,%rax), %r10
	andq	%rcx, %r10
	orq	%r11, %r10
	movq	%r10, 88(%rdi)
	movq	96(%rdi), %rbx
	andq	%r13, %rbx
	movq	248(%rsi,%rax), %r11
	andq	%rcx, %r11
	orq	%rbx, %r11
	movq	%r11, 96(%rdi)
	movq	104(%rdi), %r14
	andq	%r13, %r14
	movq	256(%rsi,%rax), %rbx
	andq	%rcx, %rbx
	orq	%r14, %rbx
	movq	%rbx, 104(%rdi)
	movq	112(%rdi), %r15
	andq	%r13, %r15
	movq	264(%rsi,%rax), %r14
	andq	%rcx, %r14
	orq	%r15, %r14
	movq	%r14, 112(%rdi)
	movq	120(%rdi), %r12
	andq	%r13, %r12
	movq	272(%rsi,%rax), %r15
	andq	%rcx, %r15
	orq	%r12, %r15
	movq	%r15, 120(%rdi)
	movq	128(%rdi), %rbp
	andq	%r13, %rbp
	movq	280(%rsi,%rax), %r12
	andq	%rcx, %r12
	orq	%rbp, %r12
	movq	%r12, 128(%rdi)
	andq	136(%rdi), %r13
	andq	288(%rsi,%rax), %rcx
	orq	%r13, %rcx
	movq	%rcx, 136(%rdi)
	addq	$152, %rax
	cmpq	$2280, %rax                     # imm = 0x8E8
	jne	.LBB0_1
# %bb.2:
	movabsq	$1152921504606846972, %rax      # imm = 0xFFFFFFFFFFFFFFC
	movq	%rax, %r13
	subq	%r8, %r13
	movl	-76(%rsp), %edx
	movl	%edx, -72(%rsp)
	movslq	-72(%rsp), %rdx
	leaq	-1(%rdx), %rsi
	negq	%rdx
	andq	%rsi, %r8
	andq	%rdx, %r13
	orq	%r8, %r13
	movq	%r13, 72(%rdi)
	movq	%rax, %r8
	subq	%r9, %r8
	andq	%rsi, %r9
	andq	%rdx, %r8
	orq	%r9, %r8
	movq	%r8, 80(%rdi)
	movq	%rax, %r8
	subq	%r10, %r8
	andq	%rsi, %r10
	andq	%rdx, %r8
	orq	%r10, %r8
	movq	%r8, 88(%rdi)
	movq	%rax, %r8
	subq	%r11, %r8
	andq	%rsi, %r11
	andq	%rdx, %r8
	orq	%r11, %r8
	movq	%r8, 96(%rdi)
	movq	%rax, %r8
	subq	%rbx, %r8
	andq	%rsi, %rbx
	andq	%rdx, %r8
	orq	%rbx, %r8
	movq	%r8, 104(%rdi)
	movq	%rax, %r8
	subq	%r14, %r8
	andq	%rsi, %r14
	andq	%rdx, %r8
	orq	%r14, %r8
	movq	%r8, 112(%rdi)
	movq	%rax, %r8
	subq	%r15, %r8
	andq	%rsi, %r15
	andq	%rdx, %r8
	orq	%r15, %r8
	movq	%r8, 120(%rdi)
	subq	%r12, %rax
	andq	%rsi, %r12
	andq	%rdx, %rax
	orq	%r12, %rax
	movq	%rax, 128(%rdi)
	movabsq	$576460752303423484, %rax       # imm = 0x7FFFFFFFFFFFFFC
	subq	%rcx, %rax
	andq	%rcx, %rsi
	andq	%rax, %rdx
	orq	%rsi, %rdx
	movq	%rdx, 136(%rdi)
	xorps	%xmm0, %xmm0
	movaps	%xmm0, -72(%rsp)
	movaps	%xmm0, -56(%rsp)
	movaps	%xmm0, -40(%rsp)
	movaps	%xmm0, -24(%rsp)
	movq	$0, -8(%rsp)
	leaq	-72(%rsp), %rax
	#APP
	#NO_APP
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%r12
	.cfi_def_cfa_offset 40
	popq	%r13
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	w1625_tg, .Lfunc_end0-w1625_tg
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
