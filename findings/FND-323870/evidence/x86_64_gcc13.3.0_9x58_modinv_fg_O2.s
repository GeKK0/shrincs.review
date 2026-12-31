// x86_64_gcc13.3.0_9x58_modinv_fg_O2.s
// compiler: gcc-13 (Debian 13.3.0-16, x86-64)
// command:  gcc-13 (Debian 13.3.0-16, x86-64) -O2
// full:     tc-h/usr/bin/gcc-13 -O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_fg_62:
.LFB69:
	.cfi_startproc
	pushq	%r15
	.cfi_def_cfa_offset 16
	.cfi_offset 15, -16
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
	movq	(%rdx), %rax
	movq	%rsi, %rbx
	movq	(%rbx), %r8
	movq	16(%rdx), %rbp
	movl	%eax, %ebx
	sarq	$32, %rax
	movq	24(%rdx), %r14
	movq	%rdi, -104(%rsp)
	movq	(%rdi), %rdi
	movq	%rbx, %r11
	movq	%rax, %r9
	movq	%rbx, -24(%rsp)
	movl	%edi, %ecx
	sarq	$32, %rdi
	movq	%rsi, -96(%rsp)
	movq	8(%rdx), %rsi
	imulq	%rcx, %r11
	movq	%rax, -72(%rsp)
	imulq	%rdi, %rbx
	imulq	%rcx, %r9
	movq	%r11, %rdx
	movl	%r11d, %r11d
	movq	%rbx, %r10
	shrq	$32, %rdx
	movq	%rax, %rbx
	movl	%r10d, %eax
	sarq	$32, %r10
	addq	%rax, %rdx
	movl	%r9d, %eax
	sarq	$32, %r9
	addq	%rax, %rdx
	movq	%rbx, %rax
	movl	%esi, %ebx
	sarq	$32, %rsi
	imulq	%rdi, %rax
	movq	%rbx, -16(%rsp)
	movq	%rsi, %r15
	movq	%rsi, -64(%rsp)
	addq	%r10, %rax
	movq	%rbx, %r10
	addq	%r9, %rax
	movq	%rdx, %r9
	salq	$32, %rdx
	shrq	$32, %r9
	addq	%r11, %rdx
	leaq	(%rax,%r9), %r13
	movl	%r8d, %eax
	sarq	$32, %r8
	imulq	%rax, %r10
	movq	%r8, %r12
	imulq	%r8, %rbx
	imulq	%rax, %rsi
	movq	%r10, %r8
	movl	%r10d, %r10d
	shrq	$32, %r8
	movq	%rbx, %r9
	movl	%ebx, %ebx
	addq	%r8, %rbx
	movl	%esi, %r8d
	addq	%rbx, %r8
	movq	%rdx, %rbx
	xorl	%edx, %edx
	movq	%r8, %r11
	salq	$32, %r11
	addq	%r10, %r11
	movq	%r15, %r10
	addq	%r11, %rbx
	setc	%dl
	imulq	%r12, %r10
	sarq	$32, %r9
	sarq	$32, %rsi
	shrq	$32, %r8
	addq	%r10, %r9
	addq	%r9, %rsi
	addq	%r8, %rsi
	addq	%rdx, %rsi
	leaq	(%rsi,%r13), %r10
	movl	%ebp, %esi
	sarq	$32, %rbp
	movq	%rsi, %r9
	movq	%rsi, -32(%rsp)
	imulq	%rdi, %rsi
	imulq	%rcx, %r9
	movq	%rbp, -80(%rsp)
	imulq	%rbp, %rcx
	imulq	%rbp, %rdi
	movl	%esi, %edx
	sarq	$32, %rsi
	movq	%r9, %r8
	shrq	$32, %r8
	addq	%r8, %rdx
	movl	%ecx, %r8d
	addq	%rdi, %rsi
	sarq	$32, %rcx
	addq	%r8, %rdx
	addq	%rsi, %rcx
	movl	%r14d, %edi
	sarq	$32, %r14
	movq	%rdx, %rsi
	movq	%rdi, -8(%rsp)
	salq	$32, %rdx
	shrq	$32, %rsi
	movq	%r14, -56(%rsp)
	leaq	(%rcx,%rsi), %r11
	movq	%rdi, %rsi
	imulq	%rax, %rsi
	imulq	%r12, %rdi
	imulq	%r14, %rax
	movq	%rsi, %r8
	movl	%esi, %esi
	shrq	$32, %r8
	movq	%rdi, %rcx
	movl	%edi, %edi
	addq	%r8, %rdi
	movl	%eax, %r8d
	addq	%r8, %rdi
	movl	%r9d, %r8d
	addq	%r8, %rdx
	movq	%rdi, %r8
	salq	$32, %r8
	addq	%rsi, %r8
	xorl	%esi, %esi
	addq	%r8, %rdx
	movq	%r14, %r8
	setc	%sil
	imulq	%r12, %r8
	sarq	$32, %rcx
	sarq	$32, %rax
	shrq	$32, %rdi
	addq	%r8, %rcx
	addq	%rcx, %rax
	addq	%rdi, %rax
	addq	%rsi, %rax
	leaq	(%rax,%r11), %rcx
	movq	%rbx, %rax
	xorl	%ebx, %ebx
	shrdq	$62, %rcx, %rdx
	shrdq	$62, %r10, %rax
	sarq	$62, %rcx
	sarq	$62, %r10
	movq	%rdx, %r13
	movq	%r10, -88(%rsp)
	movq	%rcx, -48(%rsp)
	.p2align 4,,10
	.p2align 3
.L14:
	movq	-104(%rsp), %rsi
	movq	-96(%rsp), %rdi
	movq	8(%rsi,%rbx), %r8
	movq	8(%rdi,%rbx), %r9
	movq	-24(%rsp), %rdi
	movl	%r8d, %esi
	sarq	$32, %r8
	movq	%rdi, %rcx
	imulq	%r8, %rdi
	imulq	%rsi, %rcx
	movq	%rdi, %rbp
	movq	-72(%rsp), %rdi
	movq	%rcx, %rdx
	movl	%ebp, %r10d
	movl	%ecx, %ecx
	imulq	%rsi, %rdi
	shrq	$32, %rdx
	addq	%rdx, %r10
	movl	%edi, %edx
	addq	%rdx, %r10
	movq	%r10, %rdx
	salq	$32, %rdx
	addq	%rcx, %rdx
	movq	-16(%rsp), %rcx
	addq	%rdx, %rax
	setc	%dl
	movq	%rcx, %r15
	movzbl	%dl, %edx
	movq	%rdx, -40(%rsp)
	movl	%r9d, %edx
	sarq	$32, %r9
	imulq	%r9, %rcx
	imulq	%rdx, %r15
	movq	%rcx, %r12
	movq	-64(%rsp), %rcx
	movq	%r15, %r14
	movl	%r12d, %r11d
	movl	%r15d, %r15d
	imulq	%rdx, %rcx
	shrq	$32, %r14
	addq	%r14, %r11
	movl	%ecx, %r14d
	addq	%r14, %r11
	movq	%r11, %r14
	salq	$32, %r14
	addq	%r15, %r14
	movq	-64(%rsp), %r15
	addq	%r14, %rax
	setc	%r14b
	imulq	%r9, %r15
	sarq	$32, %r12
	sarq	$32, %rcx
	shrq	$32, %r11
	movzbl	%r14b, %r14d
	sarq	$32, %rbp
	sarq	$32, %rdi
	addq	%r15, %r12
	shrq	$32, %r10
	movq	-40(%rsp), %r15
	addq	%r12, %rcx
	addq	%r11, %rcx
	movq	-72(%rsp), %r11
	addq	%r14, %rcx
	movq	-32(%rsp), %r14
	imulq	%r8, %r11
	addq	%r11, %rbp
	addq	%rbp, %rdi
	addq	%r10, %rdi
	movq	-80(%rsp), %r10
	addq	%r15, %rdi
	movq	-88(%rsp), %r15
	addq	%rdi, %rcx
	addq	%rcx, %r15
	movq	%r14, %rcx
	imulq	%rsi, %rcx
	movq	%r15, %rdi
	imulq	%r8, %r14
	imulq	%r10, %rsi
	movq	%rcx, %r11
	movl	%ecx, %ecx
	shrq	$32, %r11
	movq	%r14, %rbp
	movq	%r11, %r10
	movl	%r14d, %r11d
	addq	%r10, %r11
	movl	%esi, %r10d
	addq	%r10, %r11
	movq	%r11, %r14
	salq	$32, %r14
	movq	%r14, %r10
	xorl	%r14d, %r14d
	addq	%rcx, %r10
	movq	-8(%rsp), %rcx
	addq	%r13, %r10
	setc	%r14b
	movq	%rcx, %r13
	imulq	%r9, %rcx
	imulq	%rdx, %r13
	movq	%rcx, %r12
	movq	-56(%rsp), %rcx
	movl	%r12d, %r15d
	imulq	%rcx, %rdx
	movq	%r13, %rcx
	movl	%r13d, %r13d
	shrq	$32, %rcx
	addq	%rcx, %r15
	movl	%edx, %ecx
	addq	%rcx, %r15
	movq	%r15, %rcx
	salq	$32, %rcx
	addq	%r13, %rcx
	movq	-56(%rsp), %r13
	addq	%r10, %rcx
	setc	%r10b
	imulq	%r13, %r9
	sarq	$32, %r12
	sarq	$32, %rdx
	shrq	$32, %r15
	movzbl	%r10b, %r10d
	sarq	$32, %rbp
	sarq	$32, %rsi
	addq	%r9, %r12
	shrq	$32, %r11
	movq	-104(%rsp), %r9
	addq	%r12, %rdx
	addq	%r15, %rdx
	addq	%r10, %rdx
	movq	-80(%rsp), %r10
	imulq	%r10, %r8
	addq	%r8, %rbp
	movq	-48(%rsp), %r8
	addq	%rbp, %rsi
	addq	%r11, %rsi
	addq	%r14, %rsi
	addq	%rsi, %rdx
	movabsq	$4611686018427387903, %rsi
	andq	%rax, %rsi
	shrdq	$62, %rdi, %rax
	addq	%r8, %rdx
	movq	%rsi, (%r9,%rbx)
	movq	%rdi, %rsi
	movq	-96(%rsp), %rdi
	sarq	$62, %rsi
	movq	%rsi, -88(%rsp)
	movabsq	$4611686018427387903, %rsi
	andq	%rcx, %rsi
	shrdq	$62, %rdx, %rcx
	movq	%rsi, (%rdi,%rbx)
	sarq	$62, %rdx
	addq	$8, %rbx
	movq	%rcx, %r13
	movq	%rdx, -48(%rsp)
	cmpq	$64, %rbx
	jne	.L14
	movq	%rax, 64(%r9)
	movq	%rcx, 64(%rdi)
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
.LFE69:
	.size	p521_modinv64_update_fg_62, .-p521_modinv64_update_fg_62
	.p2align 4
	.type	p521_modinv64_update_de_62, @function

