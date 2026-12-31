// x86_64_gcc13.3.0_9x58_modinv_de_O2.s
// compiler: gcc-13 (Debian 13.3.0-16, x86-64)
// command:  gcc-13 (Debian 13.3.0-16, x86-64) -O2
// full:     tc-h/usr/bin/gcc-13 -O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_de_62:
.LFB67:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
	movq	%rsi, %r9
	pushq	%r14
	.cfi_def_cfa_offset 24
	.cfi_offset 14, -24
	movq	%rdi, %r14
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
	subq	$24, %rsp
	.cfi_def_cfa_offset 80
	movq	(%rdx), %rax
	movq	16(%rdx), %rbx
	movq	24(%rdx), %r13
	movq	(%r9), %r10
	movq	%rdi, -112(%rsp)
	movq	64(%rdi), %rdi
	movq	%rcx, -48(%rsp)
	movq	%rax, %r8
	movq	%rsi, -104(%rsp)
	movq	8(%rdx), %rsi
	sarq	$63, %rdi
	movq	%rdi, %rcx
	movq	64(%r9), %rdi
	andq	%rcx, %r8
	andq	%rbx, %rcx
	sarq	$63, %rdi
	movq	%rdi, %rdx
	movq	%rsi, %rdi
	andq	%rdx, %rdi
	andq	%r13, %rdx
	leaq	(%r8,%rdi), %r15
	leaq	(%rcx,%rdx), %rdi
	movl	%eax, %edx
	sarq	$32, %rax
	movq	%rdi, -96(%rsp)
	movq	(%r14), %rdi
	movq	%rdx, %rbp
	movq	%rax, %r14
	movq	%rdx, -24(%rsp)
	movl	%edi, %ecx
	sarq	$32, %rdi
	movq	%rax, -80(%rsp)
	imulq	%rcx, %rbp
	imulq	%rdi, %rdx
	imulq	%rcx, %rax
	imulq	%rdi, %r14
	movq	%rbp, %r9
	movl	%ebp, %ebp
	shrq	$32, %r9
	movq	%rdx, %r8
	movl	%edx, %edx
	addq	%r9, %rdx
	sarq	$32, %r8
	movl	%eax, %r9d
	addq	%r9, %rdx
	addq	%r14, %r8
	sarq	$32, %rax
	movl	%esi, %r9d
	addq	%r8, %rax
	movq	%rdx, %r8
	movq	%r9, %r11
	movq	%r9, -16(%rsp)
	shrq	$32, %r8
	sarq	$32, %rsi
	leaq	(%rax,%r8), %r14
	movq	%r10, %r8
	movl	%r10d, %eax
	movq	%rsi, -120(%rsp)
	sarq	$32, %r8
	imulq	%rax, %r11
	salq	$32, %rdx
	imulq	%r8, %r9
	addq	%rbp, %rdx
	imulq	%rax, %rsi
	movq	%r9, %r10
	movq	%r11, %r9
	movl	%r11d, %r11d
	shrq	$32, %r9
	movl	%r10d, %r12d
	addq	%r9, %r12
	movl	%esi, %r9d
	addq	%r12, %r9
	movq	%r9, %rbp
	salq	$32, %rbp
	addq	%r11, %rbp
	movq	-120(%rsp), %r11
	addq	%rdx, %rbp
	setc	%dl
	imulq	%r8, %r11
	sarq	$32, %r10
	sarq	$32, %rsi
	shrq	$32, %r9
	movzbl	%dl, %edx
	addq	%r11, %r10
	addq	%r10, %rsi
	addq	%r9, %rsi
	addq	%rdx, %rsi
	movl	%ebx, %edx
	sarq	$32, %rbx
	addq	%rsi, %r14
	movq	%rdx, %rsi
	movq	%rdx, -32(%rsp)
	imulq	%rcx, %rsi
	movq	%rbx, -88(%rsp)
	imulq	%rdi, %rdx
	imulq	%rbx, %rcx
	movq	%rsi, %r10
	imulq	%rbx, %rdi
	movl	%esi, %esi
	shrq	$32, %r10
	movq	%rdx, %r9
	movl	%edx, %edx
	addq	%r10, %rdx
	movl	%ecx, %r10d
	sarq	$32, %r9
	addq	%r10, %rdx
	addq	%rdi, %r9
	sarq	$32, %rcx
	movq	%rdx, %rdi
	addq	%r9, %rcx
	salq	$32, %rdx
	shrq	$32, %rdi
	addq	%rsi, %rdx
	leaq	(%rcx,%rdi), %r11
	movl	%r13d, %edi
	sarq	$32, %r13
	movq	%rdi, %r9
	movq	%rdi, -8(%rsp)
	imulq	%r8, %rdi
	imulq	%rax, %r9
	movq	%r13, -72(%rsp)
	imulq	%r13, %rax
	movl	%edi, %r10d
	movq	%r9, %rbx
	movl	%r9d, %r9d
	shrq	$32, %rbx
	movl	%eax, %ecx
	addq	%rbx, %r10
	movq	%rdx, %rbx
	addq	%r10, %rcx
	movq	%rcx, %rsi
	salq	$32, %rsi
	addq	%r9, %rsi
	xorl	%edx, %edx
	addq	%rsi, %rbx
	setc	%dl
	imulq	%r13, %r8
	sarq	$32, %rdi
	movabsq	$4611686018427387903, %r13
	sarq	$32, %rax
	shrq	$32, %rcx
	addq	%r8, %rdi
	addq	%rdi, %rax
	addq	%rcx, %rax
	addq	%rdx, %rax
	movq	-48(%rsp), %rdx
	leaq	(%rax,%r11), %r12
	movq	%rbp, %r11
	movq	72(%rdx), %rsi
	movq	(%rdx), %rdi
	movq	%r15, %rdx
	movq	%rsi, %rax
	imulq	%rbx, %rsi
	movl	%edi, %ecx
	movq	%rdi, %r8
	imulq	%rbp, %rax
	sarq	$32, %r8
	movl	$8, %ebp
	movl	%eax, %r9d
	addq	%r15, %rax
	negl	%r9d
	andq	%r13, %rax
	movq	%r9, %r10
	subq	%rax, %rdx
	movq	%r9, %rax
	movq	%r9, 16(%rsp)
	imulq	%rcx, %r10
	sarq	$32, %rdx
	imulq	%r8, %rax
	movq	%rdx, %r15
	movq	%rdx, (%rsp)
	imulq	%rcx, %rdx
	movq	%r10, %r9
	movl	%r10d, %r10d
	shrq	$32, %r9
	movl	%eax, %edi
	addq	%r9, %rdi
	movl	%edx, %r9d
	addq	%r9, %rdi
	movq	%rdi, %r9
	salq	$32, %r9
	addq	%r10, %r9
	addq	%r9, %r11
	setc	%r9b
	imulq	%r8, %r15
	sarq	$32, %rdx
	sarq	$32, %rax
	shrq	$32, %rdi
	movzbl	%r9b, %r9d
	addq	%r15, %rdx
	addq	%rdx, %rax
	addq	%rdi, %rax
	movl	%esi, %edi
	addq	%r9, %rax
	negl	%edi
	leaq	(%rax,%r14), %rdx
	movq	-96(%rsp), %rax
	movq	%rdi, %r9
	movq	%rdi, -40(%rsp)
	imulq	%rcx, %r9
	addq	%rax, %rsi
	andq	%r13, %rsi
	subq	%rsi, %rax
	movq	%r9, %rsi
	movl	%r9d, %r9d
	sarq	$32, %rax
	shrq	$32, %rsi
	imulq	%rax, %rcx
	movq	%rax, %r15
	movq	%rax, 8(%rsp)
	movq	%rdi, %rax
	imulq	%r8, %rax
	movl	%eax, %edi
	addq	%rsi, %rdi
	movl	%ecx, %esi
	addq	%rsi, %rdi
	movq	%rdi, %rsi
	salq	$32, %rsi
	addq	%r9, %rsi
	xorl	%r9d, %r9d
	addq	%rbx, %rsi
	setc	%r9b
	imulq	%r15, %r8
	sarq	$32, %rcx
	sarq	$32, %rax
	shrq	$32, %rdi
	addq	%r8, %rcx
	addq	%rcx, %rax
	addq	%rdi, %rax
	addq	%r9, %rax
	leaq	(%rax,%r12), %rcx
	movq	%r11, %rax
	shrdq	$62, %rcx, %rsi
	shrdq	$62, %rdx, %rax
	sarq	$62, %rcx
	sarq	$62, %rdx
	movq	%rsi, %r15
	movq	%rdx, -96(%rsp)
	movq	%rcx, -64(%rsp)
	.p2align 4,,10
	.p2align 3
.L39:
	movq	-112(%rsp), %rdx
	movq	-104(%rsp), %rsi
	xorl	%r14d, %r14d
	movq	-24(%rsp), %rbx
	movq	-80(%rsp), %rdi
	movq	(%rdx,%rbp), %r8
	movq	(%rsi,%rbp), %r9
	movq	%rbx, %rsi
	movl	%r8d, %ecx
	sarq	$32, %r8
	imulq	%rcx, %rsi
	imulq	%r8, %rbx
	imulq	%rcx, %rdi
	movq	%rsi, %rdx
	movl	%esi, %esi
	shrq	$32, %rdx
	movl	%ebx, %r10d
	addq	%rdx, %r10
	movl	%edi, %edx
	addq	%rdx, %r10
	movq	%r10, %rdx
	salq	$32, %rdx
	addq	%rsi, %rdx
	movq	-16(%rsp), %rsi
	addq	%rdx, %rax
	movl	%r9d, %edx
	setc	%r14b
	sarq	$32, %r9
	movq	%r14, -56(%rsp)
	movq	%rsi, %r14
	imulq	%r9, %rsi
	imulq	%rdx, %r14
	movq	%rsi, %r12
	movq	-120(%rsp), %rsi
	movq	%r14, %r11
	movl	%r14d, %r14d
	imulq	%rdx, %rsi
	shrq	$32, %r11
	movq	%r11, %r13
	movl	%r12d, %r11d
	addq	%r13, %r11
	movl	%esi, %r13d
	addq	%r13, %r11
	movq	%r11, %r13
	salq	$32, %r13
	addq	%r14, %r13
	movq	%rax, %r14
	xorl	%eax, %eax
	addq	%r13, %r14
	movq	-120(%rsp), %r13
	setc	%al
	sarq	$32, %r12
	imulq	%r9, %r13
	sarq	$32, %rsi
	shrq	$32, %r11
	sarq	$32, %rbx
	sarq	$32, %rdi
	shrq	$32, %r10
	addq	%r13, %r12
	xorl	%r13d, %r13d
	addq	%r12, %rsi
	addq	%r11, %rsi
	addq	%rax, %rsi
	movq	-80(%rsp), %rax
	imulq	%r8, %rax
	addq	%rax, %rbx
	movq	-56(%rsp), %rax
	addq	%rbx, %rdi
	addq	%r10, %rdi
	addq	%rax, %rdi
	movq	-32(%rsp), %rax
	addq	%rdi, %rsi
	movq	%rax, %rdi
	imulq	%r8, %rax
	imulq	%rcx, %rdi
	movq	%rax, %r11
	movq	-88(%rsp), %rax
	movq	%rdi, %rbx
	movl	%r11d, %r10d
	movl	%edi, %edi
	imulq	%rax, %rcx
	shrq	$32, %rbx
	addq	%rbx, %r10
	movl	%ecx, %eax
	addq	%rax, %r10
	movq	%r10, %rbx
	salq	$32, %rbx
	movq	%rbx, %rax
	movq	-8(%rsp), %rbx
	addq	%rdi, %rax
	addq	%r15, %rax
	movq	%rbx, %r12
	movq	-72(%rsp), %r15
	setc	%r13b
	imulq	%rdx, %r12
	imulq	%r9, %rbx
	imulq	%r15, %rdx
	movq	%r12, %rdi
	movl	%r12d, %r12d
	shrq	$32, %rdi
	movl	%ebx, %r15d
	addq	%rdi, %r15
	movl	%edx, %edi
	addq	%rdi, %r15
	movq	%r15, %rdi
	salq	$32, %rdi
	addq	%r12, %rdi
	movq	-72(%rsp), %r12
	addq	%rax, %rdi
	setc	%al
	imulq	%r12, %r9
	sarq	$32, %rbx
	sarq	$32, %rdx
	shrq	$32, %r15
	movzbl	%al, %eax
	sarq	$32, %r11
	sarq	$32, %rcx
	addq	%r9, %rbx
	shrq	$32, %r10
	addq	%rbx, %rdx
	addq	%r15, %rdx
	movq	(%rsp), %r15
	addq	%rax, %rdx
	movq	-88(%rsp), %rax
	imulq	%rax, %r8
	movq	-48(%rsp), %rax
	movq	(%rax,%rbp), %r9
	movq	16(%rsp), %rax
	addq	%r8, %r11
	movq	%rax, %rbx
	movl	%r9d, %r8d
	sarq	$32, %r9
	addq	%r11, %rcx
	imulq	%r8, %rbx
	movq	%r15, %r11
	addq	%r10, %rcx
	imulq	%r9, %rax
	addq	%r13, %rcx
	imulq	%r8, %r11
	addq	%rcx, %rdx
	movq	%rax, %rcx
	movq	%rbx, %rax
	movl	%ebx, %ebx
	shrq	$32, %rax
	movl	%r11d, %r10d
	addq	%rax, %r10
	movl	%ecx, %eax
	addq	%rax, %r10
	movq	%r10, %rax
	salq	$32, %rax
	addq	%rbx, %rax
	xorl	%ebx, %ebx
	addq	%r14, %rax
	movq	8(%rsp), %r14
	setc	%bl
	imulq	%r9, %r15
	sarq	$32, %r11
	sarq	$32, %rcx
	shrq	$32, %r10
	addq	%r15, %r11
	addq	%r11, %rcx
	addq	%r10, %rcx
	addq	%rbx, %rcx
	movq	-96(%rsp), %rbx
	addq	%rsi, %rcx
	addq	%rcx, %rbx
	movq	-40(%rsp), %rcx
	movq	%rbx, %rsi
	movq	%rcx, %rbx
	imulq	%r9, %rcx
	imulq	%r8, %rbx
	imulq	%r14, %r8
	movq	%rbx, %r10
	movl	%ebx, %ebx
	shrq	$32, %r10
	movl	%r8d, %r11d
	addq	%r10, %r11
	movl	%ecx, %r10d
	addq	%r10, %r11
	movq	%r11, %r10
	salq	$32, %r10
	addq	%rbx, %r10
	movq	-64(%rsp), %rbx
	addq	%rdi, %r10
	setc	%dil
	imulq	%r14, %r9
	sarq	$32, %r8
	sarq	$32, %rcx
	shrq	$32, %r11
	movzbl	%dil, %edi
	addq	%r9, %r8
	addq	%r8, %rcx
	addq	%r11, %rcx
	addq	%rdi, %rcx
	movq	-112(%rsp), %rdi
	addq	%rdx, %rcx
	movabsq	$4611686018427387903, %rdx
	andq	%rax, %rdx
	shrdq	$62, %rsi, %rax
	addq	%rbx, %rcx
	movq	%rdx, -8(%rdi,%rbp)
	movq	%rsi, %rdx
	movq	-104(%rsp), %rsi
	sarq	$62, %rdx
	movq	%rdx, -96(%rsp)
	movabsq	$4611686018427387903, %rdx
	andq	%r10, %rdx
	shrdq	$62, %rcx, %r10
	movq	%rdx, -8(%rsi,%rbp)
	sarq	$62, %rcx
	addq	$8, %rbp
	movq	%r10, %r15
	movq	%rcx, -64(%rsp)
	cmpq	$72, %rbp
	jne	.L39
	movq	%rax, 64(%rdi)
	movq	-104(%rsp), %rax
	movq	%r10, 64(%rax)
	addq	$24, %rsp
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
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
.LFE67:
	.size	p521_modinv64_update_de_62, .-p521_modinv64_update_de_62
	.p2align 4
	.type	p521_modinv64, @function

