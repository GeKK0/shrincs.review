// gcc-13 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
// compiler: gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.file	"scprobe.c"
	.text
	.p2align 4
	.globl	w1432_siszero
	.type	w1432_siszero, @function
w1432_siszero:
.LFB185:
	.cfi_startproc
	endbr64
	leaq	72(%rdi), %rdx
	xorl	%eax, %eax
.L2:
	orq	(%rdi), %rax
	addq	$24, %rdi
	orq	-16(%rdi), %rax
	orq	-8(%rdi), %rax
	cmpq	%rdi, %rdx
	jne	.L2
	movq	%rax, %rdx
	shrq	$32, %rdx
	orl	%eax, %edx
	sete	%al
	movzbl	%al, %eax
	ret
	.cfi_endproc
.LFE185:
	.size	w1432_siszero, .-w1432_siszero
	.p2align 4
	.globl	w1432_feequal
	.type	w1432_feequal, @function
w1432_feequal:
.LFB186:
	.cfi_startproc
	endbr64
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	xorl	%edx, %edx
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	subq	$80, %rsp
	.cfi_def_cfa_offset 112
	movdqa	.LC0(%rip), %xmm1
	movq	%fs:40, %rax
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rax
.L8:
	movdqu	(%rdi,%rdx), %xmm2
	movdqa	%xmm1, %xmm0
	psubq	%xmm2, %xmm0
	movaps	%xmm0, (%rax,%rdx)
	addq	$16, %rdx
	cmpq	$64, %rdx
	jne	.L8
	movabsq	$576460752303423484, %rdx
	subq	64(%rdi), %rdx
	leaq	72(%rsp), %rcx
	movq	%rdx, 64(%rsp)
	.p2align 4,,10
	.p2align 3
.L9:
	movq	(%rsi), %rdx
	addq	%rdx, (%rax)
	addq	$8, %rax
	addq	$8, %rsi
	cmpq	%rcx, %rax
	jne	.L9
	movabsq	$144115188075855871, %rsi
	movq	64(%rsp), %rax
	movabsq	$288230376151711743, %r8
	movq	%rax, %rdx
	shrq	$57, %rax
	addq	(%rsp), %rax
	movq	%rax, %rbp
	andq	%rsi, %rdx
	shrq	$58, %rbp
	addq	8(%rsp), %rbp
	movq	%rbp, %rbx
	shrq	$58, %rbx
	addq	16(%rsp), %rbx
	movq	%rbx, %r11
	shrq	$58, %r11
	addq	24(%rsp), %r11
	movq	%r11, %r10
	shrq	$58, %r10
	addq	32(%rsp), %r10
	movq	%r10, %r9
	shrq	$58, %r9
	addq	40(%rsp), %r9
	movq	%r9, %rdi
	shrq	$58, %rdi
	addq	48(%rsp), %rdi
	movq	%rdi, %r12
	shrq	$58, %r12
	addq	56(%rsp), %r12
	movq	%r12, %rcx
	shrq	$58, %rcx
	addq	%rdx, %rcx
	movq	%rax, %rdx
	andq	%r12, %rax
	orq	%rbp, %rdx
	andq	%rbp, %rax
	orq	%rbx, %rdx
	andq	%rbx, %rax
	orq	%r11, %rdx
	andq	%r11, %rax
	orq	%r10, %rdx
	andq	%r10, %rax
	orq	%r9, %rdx
	orq	%rdi, %rdx
	orq	%r12, %rdx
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
	movq	72(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L14
	addq	$80, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L14:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE186:
	.size	w1432_feequal, .-w1432_feequal
	.p2align 4
	.globl	w1432_scmov
	.type	w1432_scmov, @function
w1432_scmov:
.LFB187:
	.cfi_startproc
	endbr64
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %r8
	xorl	%eax, %eax
	leaq	-1(%r8), %r9
	negq	%r8
	.p2align 4,,10
	.p2align 3
.L16:
	movq	(%rdi,%rax), %rdx
	movq	(%rsi,%rax), %rcx
	andq	%r9, %rdx
	andq	%r8, %rcx
	orq	%rcx, %rdx
	movq	%rdx, (%rdi,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L16
	ret
	.cfi_endproc
.LFE187:
	.size	w1432_scmov, .-w1432_scmov
	.p2align 4
	.globl	w1432_memczero
	.type	w1432_memczero, @function
w1432_memczero:
.LFB188:
	.cfi_startproc
	endbr64
	movl	%edx, -4(%rsp)
	movl	-4(%rsp), %eax
	leaq	(%rdi,%rsi), %rdx
	subl	$1, %eax
	testq	%rsi, %rsi
	je	.L18
	movq	%rdx, %rcx
	subq	%rdi, %rcx
	andl	$1, %ecx
	je	.L20
	andb	%al, (%rdi)
	addq	$1, %rdi
	cmpq	%rdx, %rdi
	je	.L30
	.p2align 4,,10
	.p2align 3
.L20:
	andb	%al, (%rdi)
	andb	%al, 1(%rdi)
	addq	$2, %rdi
	cmpq	%rdx, %rdi
	jne	.L20
.L18:
	ret
.L30:
	ret
	.cfi_endproc
.LFE188:
	.size	w1432_memczero, .-w1432_memczero
	.p2align 4
	.globl	w1432_ok
	.type	w1432_ok, @function
w1432_ok:
.LFB189:
	.cfi_startproc
	endbr64
	orl	%esi, %edi
	leaq	72(%rdx), %rcx
	sete	%sil
	xorl	%eax, %eax
.L32:
	orq	(%rdx), %rax
	addq	$24, %rdx
	orq	-16(%rdx), %rax
	orq	-8(%rdx), %rax
	cmpq	%rdx, %rcx
	jne	.L32
	movq	%rax, %rdx
	shrq	$32, %rdx
	orl	%eax, %edx
	setne	%al
	movzbl	%al, %eax
	andl	%esi, %eax
	ret
	.cfi_endproc
.LFE189:
	.size	w1432_ok, .-w1432_ok
	.p2align 4
	.globl	w1432_r_eq
	.type	w1432_r_eq, @function
w1432_r_eq:
.LFB190:
	.cfi_startproc
	endbr64
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	.p2align 4,,10
	.p2align 3
.L37:
	movzbl	(%rdi,%rax), %edx
	xorb	(%rsi,%rax), %dl
	addq	$1, %rax
	orl	%edx, %ecx
	cmpq	$66, %rax
	jne	.L37
	xorl	%eax, %eax
	testb	%cl, %cl
	sete	%al
	ret
	.cfi_endproc
.LFE190:
	.size	w1432_r_eq, .-w1432_r_eq
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	1152921504606846972
	.quad	1152921504606846972
	.ident	"GCC: (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
