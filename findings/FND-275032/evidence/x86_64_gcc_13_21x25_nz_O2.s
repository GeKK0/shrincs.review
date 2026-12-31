// x86_64_gcc_13_21x25_nz_O2
// compiler: gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
// cmd: gcc-13 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1415/probe.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified p521/src/field_*_impl.h via probe.c)
// rc=0
	.file	"probe.c"
	.text
	.p2align 4
	.globl	w1415_probe_norm
	.type	w1415_probe_norm, @function
w1415_probe_norm:
.LFB142:
	.cfi_startproc
	endbr64
	movabsq	$288230376151711743, %rdx
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movq	%rdi, %rax
	movabsq	$144115188075855871, %r8
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	pushq	%r13
	.cfi_def_cfa_offset 32
	.cfi_offset 13, -32
	pushq	%r12
	.cfi_def_cfa_offset 40
	.cfi_offset 12, -40
	pushq	%rbp
	.cfi_def_cfa_offset 48
	.cfi_offset 6, -48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	.cfi_offset 3, -56
	movq	64(%rdi), %rcx
	movq	%rcx, %rsi
	shrq	$57, %rcx
	addq	(%rdi), %rcx
	movq	%rcx, %r10
	andq	%r8, %rsi
	shrq	$58, %r10
	addq	8(%rdi), %r10
	movq	%rcx, %rdi
	movq	%r10, %r9
	andq	%rdx, %rdi
	andq	%rdx, %r10
	shrq	$58, %r9
	addq	16(%rax), %r9
	movq	%rdi, %rcx
	movq	%r9, %r11
	andq	%r10, %rcx
	andq	%rdx, %r9
	shrq	$58, %r11
	addq	24(%rax), %r11
	andq	%r9, %rcx
	movq	%r11, %rbx
	andq	%rdx, %r11
	shrq	$58, %rbx
	addq	32(%rax), %rbx
	andq	%r11, %rcx
	movq	%rbx, %rbp
	andq	%rdx, %rbx
	shrq	$58, %rbp
	addq	40(%rax), %rbp
	andq	%rbx, %rcx
	movq	%rbp, %r12
	andq	%rdx, %rbp
	shrq	$58, %r12
	addq	48(%rax), %r12
	andq	%rbp, %rcx
	movq	%r12, %r14
	andq	%rdx, %r12
	shrq	$58, %r14
	addq	56(%rax), %r14
	andq	%r12, %rcx
	movq	%r14, %r13
	shrq	$58, %r13
	addq	%rsi, %r13
	andq	%rdx, %r14
	andq	%r14, %rcx
	cmpq	%rdx, %rcx
	sete	%cl
	xorl	%esi, %esi
	cmpq	%r8, %r13
	sete	%sil
	andq	%rcx, %rsi
	movq	%r13, %rcx
	shrq	$57, %rcx
	orq	%rcx, %rsi
	leaq	(%rsi,%rdi), %rcx
	movq	%rcx, %rsi
	andq	%rdx, %rcx
	shrq	$58, %rsi
	movq	%rcx, (%rax)
	addq	%rsi, %r10
	movq	%r10, %r15
	andq	%rdx, %r10
	shrq	$58, %r15
	movq	%r10, 8(%rax)
	addq	%r9, %r15
	movq	%r15, %rsi
	andq	%rdx, %r15
	shrq	$58, %rsi
	movq	%r15, 16(%rax)
	addq	%rsi, %r11
	movq	%r11, %rsi
	andq	%rdx, %r11
	shrq	$58, %rsi
	movq	%r11, 24(%rax)
	addq	%rsi, %rbx
	movq	%rbx, %rsi
	andq	%rdx, %rbx
	shrq	$58, %rsi
	movq	%rbx, 32(%rax)
	popq	%rbx
	.cfi_def_cfa_offset 48
	addq	%rsi, %rbp
	movq	%rbp, %r9
	andq	%rdx, %rbp
	shrq	$58, %r9
	movq	%rbp, 40(%rax)
	addq	%r12, %r9
	movq	%r9, %rsi
	andq	%rdx, %r9
	shrq	$58, %rsi
	movq	%r9, 48(%rax)
	addq	%r14, %rsi
	movq	%rsi, %rdi
	andq	%rdx, %rsi
	shrq	$58, %rdi
	movq	%rsi, 56(%rax)
	addq	%r13, %rdi
	andq	%r8, %rdi
	movq	%rdi, 64(%rax)
	popq	%rbp
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE142:
	.size	w1415_probe_norm, .-w1415_probe_norm
	.p2align 4
	.globl	w1415_probe_nz
	.type	w1415_probe_nz, @function
w1415_probe_nz:
.LFB143:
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
.LFE143:
	.size	w1415_probe_nz, .-w1415_probe_nz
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
