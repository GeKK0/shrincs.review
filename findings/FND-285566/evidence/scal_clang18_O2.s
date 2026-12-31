	.text
	.file	"scal.c"
	.globl	wcmov                           # -- Begin function wcmov
	.p2align	4, 0x90
	.type	wcmov,@function
wcmov:                                  # @wcmov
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
	.size	wcmov, .Lfunc_end0-wcmov
	.cfi_endproc
                                        # -- End function
	.globl	whigh                           # -- Begin function whigh
	.p2align	4, 0x90
	.type	whigh,@function
whigh:                                  # @whigh
	.cfi_startproc
# %bb.0:
	movabsq	$6753107574710350340, %rax      # imm = 0x5DB7DB8F489C3204
	xorl	%ecx, %ecx
	cmpq	%rax, (%rdi)
	seta	%cl
	xorl	%edx, %edx
	addq	8(%rdi), %rcx
	setb	%dl
	xorl	%eax, %eax
	movabsq	$2151283406721131479, %rsi      # imm = 0x1DDAE4DC44CE23D7
	cmpq	%rcx, %rsi
	movl	$0, %ecx
	sbbq	%rdx, %rcx
	setb	%cl
	movzbl	%cl, %ecx
	xorl	%edx, %edx
	addq	16(%rdi), %rcx
	setb	%dl
	movabsq	$-4619003661374926104, %rsi     # imm = 0xBFE600A47B84D2E8
	cmpq	%rcx, %rsi
	movl	$0, %ecx
	sbbq	%rdx, %rcx
	setb	%cl
	movzbl	%cl, %ecx
	xorl	%edx, %edx
	addq	24(%rdi), %rcx
	setb	%dl
	movabsq	$2937265881934711605, %rsi      # imm = 0x28C343C1DF97CB35
	cmpq	%rcx, %rsi
	movl	$0, %ecx
	sbbq	%rdx, %rcx
	setb	%cl
	movzbl	%cl, %ecx
	xorl	%edx, %edx
	addq	32(%rdi), %rcx
	setb	%dl
	movq	$-3, %rsi
	cmpq	%rcx, %rsi
	movl	$0, %ecx
	sbbq	%rdx, %rcx
	setb	%cl
	movzbl	%cl, %ecx
	xorl	%edx, %edx
	addq	40(%rdi), %rcx
	setb	%dl
	xorl	%ecx, %ecx
	addq	48(%rdi), %rdx
	setb	%cl
	xorl	%edx, %edx
	addq	56(%rdi), %rcx
	setb	%dl
	xorl	%ecx, %ecx
	addq	64(%rdi), %rdx
	setb	%cl
	movl	$255, %esi
	cmpq	%rdx, %rsi
	sbbq	%rcx, %rax
	setb	%al
	movzbl	%al, %eax
	retq
.Lfunc_end1:
	.size	whigh, .Lfunc_end1-whigh
	.cfi_endproc
                                        # -- End function
	.globl	wzero                           # -- Begin function wzero
	.p2align	4, 0x90
	.type	wzero,@function
wzero:                                  # @wzero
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
	movq	%xmm1, %rax
	orq	64(%rdi), %rax
	movl	%eax, %ecx
	movq	%rax, %rdx
	shrq	$32, %rdx
	xorl	%eax, %eax
	orq	%rdx, %rcx
	sete	%al
	retq
.Lfunc_end2:
	.size	wzero, .Lfunc_end2-wzero
	.cfi_endproc
                                        # -- End function
	.globl	wneg                            # -- Begin function wneg
	.p2align	4, 0x90
	.type	wneg,@function
wneg:                                   # @wneg
	.cfi_startproc
# %bb.0:
	movq	(%rsi), %rdx
	movdqu	40(%rsi), %xmm0
	movdqu	8(%rsi), %xmm1
	por	%xmm0, %xmm1
	movdqu	56(%rsi), %xmm0
	movdqu	24(%rsi), %xmm2
	por	%xmm0, %xmm2
	por	%xmm1, %xmm2
	pshufd	$238, %xmm2, %xmm0              # xmm0 = xmm2[2,3,2,3]
	por	%xmm2, %xmm0
	movq	%xmm0, %rax
	orq	%rdx, %rax
	movl	%eax, %ecx
	shrq	$32, %rax
	xorl	%r8d, %r8d
	orq	%rax, %rcx
	setne	%r8b
	movl	%r8d, -4(%rsp)
	movslq	-4(%rsp), %rax
	negq	%rax
	xorl	%ecx, %ecx
	movabsq	$-4940528924288850935, %r8      # imm = 0xBB6FB71E91386409
	subq	%rdx, %r8
	sbbq	%rcx, %rcx
	sarq	$63, %rcx
	andq	%rax, %r8
	movq	%r8, (%rdi)
	movq	%rcx, %rdx
	subq	8(%rsi), %rdx
	sbbq	$0, %rcx
	movabsq	$4302566813442262958, %r8       # imm = 0x3BB5C9B8899C47AE
	addq	%rdx, %r8
	adcq	$0, %rcx
	sarq	$63, %rcx
	andq	%rax, %r8
	movq	%r8, 8(%rdi)
	movq	%rcx, %rdx
	subq	16(%rsi), %rdx
	sbbq	$0, %rcx
	movabsq	$9208736750959699408, %r8       # imm = 0x7FCC0148F709A5D0
	addq	%rdx, %r8
	adcq	$0, %rcx
	sarq	$63, %rcx
	andq	%rax, %r8
	movq	%r8, 16(%rdi)
	movq	%rcx, %rdx
	subq	24(%rsi), %rdx
	sbbq	$0, %rcx
	movabsq	$5874531763869423211, %r8       # imm = 0x51868783BF2F966B
	addq	%rdx, %r8
	adcq	$0, %rcx
	sarq	$63, %rcx
	andq	%rax, %r8
	movq	%r8, 24(%rdi)
	movq	%rcx, %rdx
	subq	32(%rsi), %rdx
	sbbq	$0, %rcx
	addq	$-6, %rdx
	adcq	$0, %rcx
	sarq	$63, %rcx
	andq	%rax, %rdx
	movq	%rdx, 32(%rdi)
	movq	40(%rsi), %rdx
	notq	%rdx
	addq	%rcx, %rdx
	adcq	$0, %rcx
	sarq	$63, %rcx
	andq	%rax, %rdx
	movq	%rdx, 40(%rdi)
	movq	48(%rsi), %rdx
	notq	%rdx
	addq	%rcx, %rdx
	adcq	$0, %rcx
	sarq	$63, %rcx
	andq	%rax, %rdx
	movq	%rdx, 48(%rdi)
	movq	56(%rsi), %rdx
	notq	%rdx
	addq	%rcx, %rdx
	adcq	$0, %rcx
	sarq	$63, %rcx
	andq	%rax, %rdx
	movq	%rdx, 56(%rdi)
	subq	64(%rsi), %rcx
	addq	$511, %rcx                      # imm = 0x1FF
	andq	%rax, %rcx
	movq	%rcx, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end3:
	.size	wneg, .Lfunc_end3-wneg
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
