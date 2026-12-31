	.text
	.file	"w1542_probe.c"
	.globl	wscmov                          # -- Begin function wscmov
	.p2align	4, 0x90
	.type	wscmov,@function
wscmov:                                 # @wscmov
	.cfi_startproc
# %bb.0:
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %rax
	leaq	-1(%rax), %rcx
	negq	%rax
	movq	(%rdi), %rdx
	andq	%rcx, %rdx
	movq	(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, (%rdi)
	movq	8(%rdi), %rdx
	andq	%rcx, %rdx
	movq	8(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 8(%rdi)
	movq	16(%rdi), %rdx
	andq	%rcx, %rdx
	movq	16(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 16(%rdi)
	movq	24(%rdi), %rdx
	andq	%rcx, %rdx
	movq	24(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 24(%rdi)
	movq	32(%rdi), %rdx
	andq	%rcx, %rdx
	movq	32(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 32(%rdi)
	movq	40(%rdi), %rdx
	andq	%rcx, %rdx
	movq	40(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 40(%rdi)
	movq	48(%rdi), %rdx
	andq	%rcx, %rdx
	movq	48(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 48(%rdi)
	movq	56(%rdi), %rdx
	andq	%rcx, %rdx
	movq	56(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 56(%rdi)
	andq	64(%rdi), %rcx
	andq	64(%rsi), %rax
	orq	%rcx, %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end0:
	.size	wscmov, .Lfunc_end0-wscmov
	.cfi_endproc
                                        # -- End function
	.globl	wfecmov                         # -- Begin function wfecmov
	.p2align	4, 0x90
	.type	wfecmov,@function
wfecmov:                                # @wfecmov
	.cfi_startproc
# %bb.0:
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %rax
	leaq	-1(%rax), %rcx
	negq	%rax
	movq	(%rdi), %rdx
	andq	%rcx, %rdx
	movq	(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, (%rdi)
	movq	8(%rdi), %rdx
	andq	%rcx, %rdx
	movq	8(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 8(%rdi)
	movq	16(%rdi), %rdx
	andq	%rcx, %rdx
	movq	16(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 16(%rdi)
	movq	24(%rdi), %rdx
	andq	%rcx, %rdx
	movq	24(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 24(%rdi)
	movq	32(%rdi), %rdx
	andq	%rcx, %rdx
	movq	32(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 32(%rdi)
	movq	40(%rdi), %rdx
	andq	%rcx, %rdx
	movq	40(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 40(%rdi)
	movq	48(%rdi), %rdx
	andq	%rcx, %rdx
	movq	48(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 48(%rdi)
	movq	56(%rdi), %rdx
	andq	%rcx, %rdx
	movq	56(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 56(%rdi)
	andq	64(%rdi), %rcx
	andq	64(%rsi), %rax
	orq	%rcx, %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end1:
	.size	wfecmov, .Lfunc_end1-wfecmov
	.cfi_endproc
                                        # -- End function
	.globl	wneg                            # -- Begin function wneg
	.p2align	4, 0x90
	.type	wneg,@function
wneg:                                   # @wneg
	.cfi_startproc
# %bb.0:
                                        # kill: def $edx killed $edx def $rdx
	leal	2(,%rdx,2), %eax
	cltq
	movq	%rax, %rcx
	shlq	$58, %rcx
	subq	%rax, %rcx
	movq	%rcx, %rdx
	subq	(%rsi), %rdx
	movq	%rdx, (%rdi)
	movq	%rcx, %rdx
	subq	8(%rsi), %rdx
	movq	%rdx, 8(%rdi)
	movq	%rcx, %rdx
	subq	16(%rsi), %rdx
	movq	%rdx, 16(%rdi)
	movq	%rcx, %rdx
	subq	24(%rsi), %rdx
	movq	%rdx, 24(%rdi)
	movq	%rcx, %rdx
	subq	32(%rsi), %rdx
	movq	%rdx, 32(%rdi)
	movq	%rcx, %rdx
	subq	40(%rsi), %rdx
	movq	%rdx, 40(%rdi)
	movq	%rcx, %rdx
	subq	48(%rsi), %rdx
	movq	%rdx, 48(%rdi)
	subq	56(%rsi), %rcx
	movq	%rcx, 56(%rdi)
	movq	%rax, %rcx
	shlq	$57, %rcx
	subq	%rax, %rcx
	subq	64(%rsi), %rcx
	movq	%rcx, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end2:
	.size	wneg, .Lfunc_end2-wneg
	.cfi_endproc
                                        # -- End function
	.globl	wsub2                           # -- Begin function wsub2
	.p2align	4, 0x90
	.type	wsub2,@function
wsub2:                                  # @wsub2
	.cfi_startproc
# %bb.0:
	movabsq	$1729382256910270458, %rax      # imm = 0x17FFFFFFFFFFFFFA
	movq	(%rsi), %rcx
	addq	%rax, %rcx
	movq	(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, (%rdi)
	movq	8(%rsi), %rcx
	addq	%rax, %rcx
	movq	8(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 8(%rdi)
	movq	16(%rsi), %rcx
	addq	%rax, %rcx
	movq	16(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 16(%rdi)
	movq	24(%rsi), %rcx
	addq	%rax, %rcx
	movq	24(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 24(%rdi)
	movq	32(%rsi), %rcx
	addq	%rax, %rcx
	movq	32(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 32(%rdi)
	movq	40(%rsi), %rcx
	addq	%rax, %rcx
	movq	40(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 40(%rdi)
	movq	48(%rsi), %rcx
	addq	%rax, %rcx
	movq	48(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 48(%rdi)
	addq	56(%rsi), %rax
	movq	56(%rdx), %rcx
	addq	%rcx, %rcx
	subq	%rcx, %rax
	movq	%rax, 56(%rdi)
	movq	64(%rsi), %rax
	movq	64(%rdx), %rcx
	addq	%rcx, %rcx
	subq	%rcx, %rax
	movabsq	$864691128455135226, %rcx       # imm = 0xBFFFFFFFFFFFFFA
	addq	%rax, %rcx
	movq	%rcx, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end3:
	.size	wsub2, .Lfunc_end3-wsub2
	.cfi_endproc
                                        # -- End function
	.globl	wnormweak                       # -- Begin function wnormweak
	.p2align	4, 0x90
	.type	wnormweak,@function
wnormweak:                              # @wnormweak
	.cfi_startproc
# %bb.0:
	pushq	%r15
	.cfi_def_cfa_offset 16
	pushq	%r14
	.cfi_def_cfa_offset 24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset %rbx, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	64(%rdi), %rcx
	movabsq	$144115188075855871, %rax       # imm = 0x1FFFFFFFFFFFFFF
	andq	%rcx, %rax
	shrq	$57, %rcx
	addq	(%rdi), %rcx
	movq	%rcx, %rdx
	shrq	$58, %rdx
	addq	8(%rdi), %rdx
	movabsq	$288230376151711743, %rsi       # imm = 0x3FFFFFFFFFFFFFF
	andq	%rsi, %rcx
	movq	%rdx, %r8
	shrq	$58, %r8
	addq	16(%rdi), %r8
	movq	%r8, %r9
	shrq	$58, %r9
	addq	24(%rdi), %r9
	andq	%rsi, %rdx
	andq	%rsi, %r8
	movq	%r9, %r10
	shrq	$58, %r10
	addq	32(%rdi), %r10
	andq	%rsi, %r9
	movq	%r10, %r11
	shrq	$58, %r11
	addq	40(%rdi), %r11
	andq	%rsi, %r10
	movq	%r11, %rbx
	shrq	$58, %rbx
	addq	48(%rdi), %rbx
	movq	%rbx, %r14
	shrq	$58, %r14
	addq	56(%rdi), %r14
	andq	%rsi, %r11
	andq	%rsi, %rbx
	movq	%r14, %r15
	shrq	$58, %r15
	addq	%rax, %r15
	andq	%rsi, %r14
	movq	%rcx, (%rdi)
	movq	%rdx, 8(%rdi)
	movq	%r8, 16(%rdi)
	movq	%r9, 24(%rdi)
	movq	%r10, 32(%rdi)
	movq	%r11, 40(%rdi)
	movq	%rbx, 48(%rdi)
	movq	%r14, 56(%rdi)
	movq	%r15, 64(%rdi)
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end4:
	.size	wnormweak, .Lfunc_end4-wnormweak
	.cfi_endproc
                                        # -- End function
	.globl	wmulint                         # -- Begin function wmulint
	.p2align	4, 0x90
	.type	wmulint,@function
wmulint:                                # @wmulint
	.cfi_startproc
# %bb.0:
	movslq	%esi, %rax
	movq	(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, (%rdi)
	movq	8(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 8(%rdi)
	movq	16(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 16(%rdi)
	movq	24(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 24(%rdi)
	movq	32(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 32(%rdi)
	movq	40(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 40(%rdi)
	movq	48(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 48(%rdi)
	movq	56(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 56(%rdi)
	imulq	64(%rdi), %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end5:
	.size	wmulint, .Lfunc_end5-wmulint
	.cfi_endproc
                                        # -- End function
	.globl	wiszero                         # -- Begin function wiszero
	.p2align	4, 0x90
	.type	wiszero,@function
wiszero:                                # @wiszero
	.cfi_startproc
# %bb.0:
	movdqu	(%rdi), %xmm0
	movdqu	16(%rdi), %xmm1
	movdqu	32(%rdi), %xmm2
	por	%xmm0, %xmm2
	movdqu	48(%rdi), %xmm0
	por	%xmm1, %xmm0
	por	%xmm2, %xmm0
	pshufd	$238, %xmm0, %xmm1              # xmm1 = xmm0[2,3,2,3]
	por	%xmm0, %xmm1
	movq	%xmm1, %rcx
	xorl	%eax, %eax
	orq	64(%rdi), %rcx
	sete	%al
	retq
.Lfunc_end6:
	.size	wiszero, .Lfunc_end6-wiszero
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
