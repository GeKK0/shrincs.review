// gcc-13 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - probe.c -O2
// compiler: gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe.c
	.file	"probe.c"
	.text
	.p2align 4
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
.LFB146:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %r9
	movq	%rsi, %r8
	xorl	%ebx, %ebx
	leaq	p521_sc_n(%rip), %r10
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %rcx
	xorl	%edx, %edx
	movq	%rcx, %r11
	subq	$1, %rcx
	negq	%r11
	.p2align 4,,10
	.p2align 3
.L2:
	movq	(%r8,%rdx), %rax
	xorl	%edi, %edi
	movq	%rax, %rsi
	subq	%rbx, %rsi
	sbbq	$0, %rdi
	subq	(%r10,%rdx), %rsi
	sbbq	$0, %rdi
	andq	%rcx, %rax
	andq	%r11, %rsi
	orq	%rsi, %rax
	movq	%rdi, %rbx
	movq	%rax, (%r9,%rdx)
	addq	$8, %rdx
	shrq	$63, %rbx
	cmpq	$72, %rdx
	jne	.L2
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE146:
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.p2align 4
	.globl	w1432_subb
	.type	w1432_subb, @function
w1432_subb:
.LFB185:
	.cfi_startproc
	endbr64
	movq	%rdx, %rax
	xorl	%edx, %edx
	subq	%rcx, %rax
	sbbq	$0, %rdx
	subq	%r8, %rax
	sbbq	$0, %rdx
	movq	%rax, (%rdi)
	movq	%rdx, %rax
	shrq	$63, %rax
	movq	%rax, (%rsi)
	ret
	.cfi_endproc
.LFE185:
	.size	w1432_subb, .-w1432_subb
	.p2align 4
	.globl	w1432_gte
	.type	w1432_gte, @function
w1432_gte:
.LFB186:
	.cfi_startproc
	endbr64
	xorl	%ecx, %ecx
	xorl	%esi, %esi
	leaq	p521_sc_n(%rip), %r8
	.p2align 4,,10
	.p2align 3
.L8:
	movq	(%rdi,%rcx), %rax
	xorl	%edx, %edx
	subq	%rsi, %rax
	sbbq	$0, %rdx
	cmpq	(%r8,%rcx), %rax
	sbbq	$0, %rdx
	addq	$8, %rcx
	movq	%rdx, %rsi
	shrq	$63, %rsi
	cmpq	$72, %rcx
	jne	.L8
	movl	%esi, %eax
	xorl	$1, %eax
	ret
	.cfi_endproc
.LFE186:
	.size	w1432_gte, .-w1432_gte
	.p2align 4
	.globl	w1432_csub
	.type	w1432_csub, @function
w1432_csub:
.LFB187:
	.cfi_startproc
	endbr64
	jmp	p521_sc_csub_n
	.cfi_endproc
.LFE187:
	.size	w1432_csub, .-w1432_csub
	.p2align 4
	.globl	w1432_sadd
	.type	w1432_sadd, @function
w1432_sadd:
.LFB188:
	.cfi_startproc
	endbr64
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movq	%rdx, %r9
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	subq	$88, %rsp
	.cfi_def_cfa_offset 112
	movq	%fs:40, %rax
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rbx
	.p2align 4,,10
	.p2align 3
.L12:
	movq	(%r9,%rcx), %rax
	xorl	%edx, %edx
	addq	(%rsi,%rcx), %rax
	adcq	$0, %rdx
	addq	%r8, %rax
	adcq	$0, %rdx
	movq	%rax, (%rbx,%rcx)
	addq	$8, %rcx
	movq	%rdx, %r8
	cmpq	$72, %rcx
	jne	.L12
	xorl	%ecx, %ecx
	xorl	%esi, %esi
	leaq	p521_sc_n(%rip), %r8
	.p2align 4,,10
	.p2align 3
.L13:
	movq	(%rbx,%rcx), %rax
	xorl	%edx, %edx
	subq	%rsi, %rax
	sbbq	$0, %rdx
	cmpq	(%r8,%rcx), %rax
	sbbq	$0, %rdx
	addq	$8, %rcx
	movq	%rdx, %rsi
	shrq	$63, %rsi
	cmpq	$72, %rcx
	jne	.L13
	movl	%esi, %ebp
	pxor	%xmm0, %xmm0
	movq	%rbx, %rsi
	xorl	$1, %ebp
	movl	%ebp, %edx
	call	p521_sc_csub_n
	movaps	%xmm0, (%rsp)
	movq	$0, 64(%rsp)
	movaps	%xmm0, 16(%rsp)
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movq	72(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L18
	addq	$88, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	movl	%ebp, %eax
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	ret
.L18:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE188:
	.size	w1432_sadd, .-w1432_sadd
	.p2align 4
	.globl	w1432_ishigh
	.type	w1432_ishigh, @function
w1432_ishigh:
.LFB189:
	.cfi_startproc
	endbr64
	movq	%rdi, %rcx
	xorl	%edx, %edx
	leaq	p521_sc_half_n(%rip), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L20:
	movq	(%r8,%rdx), %rsi
	xorl	%edi, %edi
	subq	(%rcx,%rdx), %rsi
	sbbq	$0, %rdi
	cmpq	%rax, %rsi
	sbbq	$0, %rdi
	addq	$8, %rdx
	movq	%rdi, %rax
	shrq	$63, %rax
	cmpq	$72, %rdx
	jne	.L20
	ret
	.cfi_endproc
.LFE189:
	.size	w1432_ishigh, .-w1432_ishigh
	.section	.rodata
	.align 32
	.type	p521_sc_half_n, @object
	.size	p521_sc_half_n, 72
p521_sc_half_n:
	.quad	6753107574710350340
	.quad	2151283406721131479
	.quad	-4619003661374926104
	.quad	2937265881934711605
	.quad	-3
	.quad	-1
	.quad	-1
	.quad	-1
	.quad	255
	.align 32
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.quad	-4940528924288850935
	.quad	4302566813442262958
	.quad	9208736750959699408
	.quad	5874531763869423211
	.quad	-6
	.quad	-1
	.quad	-1
	.quad	-1
	.quad	511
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
