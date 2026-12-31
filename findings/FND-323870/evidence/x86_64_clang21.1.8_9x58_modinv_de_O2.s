// x86_64_clang21.1.8_9x58_modinv_de_O2.s
// compiler: Ubuntu clang 21.1.8 --target=x86_64-linux-gnu
// command:  Ubuntu clang 21.1.8 --target=x86_64-linux-gnu -O2
// full:     clang --target=x86_64-linux-gnu -O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_de_62:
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
	subq	$56, %rsp
	.cfi_def_cfa_offset 112
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	(%rdx), %rbx
	movq	8(%rdx), %r15
	movq	16(%rdx), %rcx
	movq	24(%rdx), %r8
	movq	%r8, -120(%rsp)                 # 8-byte Spill
	movq	(%rdi), %r12
	movq	%rdi, -112(%rsp)                # 8-byte Spill
	movq	64(%rdi), %rax
	sarq	$63, %rax
	movq	64(%rsi), %r13
	sarq	$63, %r13
	movq	%rax, %rdx
	andq	%rbx, %rdx
	movq	%r13, %rbp
	andq	%r15, %rbp
	addq	%rdx, %rbp
	andq	%rcx, %rax
	andq	%r8, %r13
	addq	%rax, %r13
	movl	%ebx, %edi
	movl	%r12d, %edx
	movq	%rdx, %r11
	imulq	%rdi, %r11
	sarq	$32, %r12
	movq	%r12, %rax
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	imulq	%rdi, %rax
	movq	%r11, %rdi
	shrq	$32, %rdi
	movl	%eax, %r8d
	addq	%rdi, %r8
	sarq	$32, %rbx
	movq	%rdx, %r10
	imulq	%rbx, %r10
	movl	%r10d, %r9d
	addq	%r8, %r9
	movq	%r12, %rdi
	movq	%rbx, -8(%rsp)                  # 8-byte Spill
	imulq	%rbx, %rdi
	sarq	$32, %rax
	addq	%rdi, %rax
	movl	%r11d, %r8d
	movq	%r9, %rdi
	shlq	$32, %r9
	orq	%r9, %r8
	movq	%r8, -128(%rsp)                 # 8-byte Spill
	sarq	$32, %r10
	movq	%rsi, -104(%rsp)                # 8-byte Spill
	movq	(%rsi), %r9
	movl	%r9d, %r8d
	sarq	$32, %r9
	movl	%r15d, %esi
	sarq	$32, %r15
	movq	%r9, %r11
	imulq	%r15, %r11
	addq	%r10, %r11
	addq	%rax, %r11
	movq	%r8, %rax
	imulq	%rsi, %rax
	movq	%r9, %rbx
	movq	%rsi, -56(%rsp)                 # 8-byte Spill
	imulq	%rsi, %rbx
	movq	%rax, %r10
	shrq	$32, %r10
	movl	%ebx, %r14d
	addq	%r10, %r14
	movq	%r8, %r10
	movq	%r15, -16(%rsp)                 # 8-byte Spill
	imulq	%r15, %r10
	movl	%r10d, %r15d
	addq	%r14, %r15
	sarq	$32, %rbx
	sarq	$32, %r10
	addq	%rbx, %r10
	addq	%r11, %r10
	shrq	$32, %rdi
	addq	%rdi, %r10
	movl	%eax, %eax
	movq	%r15, %rdi
	shlq	$32, %r15
	orq	%r15, %rax
	movl	%ecx, %esi
	movq	%rdx, %rbx
	imulq	%rsi, %rbx
	movq	%r12, %r11
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	imulq	%rsi, %r11
	movq	%rbx, %r14
	shrq	$32, %r14
	movl	%r11d, %r15d
	addq	%r14, %r15
	sarq	$32, %rcx
	imulq	%rcx, %rdx
	movl	%edx, %r14d
	addq	%r15, %r14
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	imulq	%rcx, %r12
	sarq	$32, %r11
	addq	%r12, %r11
	movl	%ebx, %ebx
	movq	%r14, %rsi
	shlq	$32, %r14
	orq	%r14, %rbx
	sarq	$32, %rdx
	movq	-120(%rsp), %r15                # 8-byte Reload
	movl	%r15d, %ecx
	sarq	$32, %r15
	movq	%r9, %r14
	imulq	%r15, %r9
	movq	%r15, %r12
	addq	%rdx, %r9
	addq	%r11, %r9
	movq	%r8, %rdx
	imulq	%rcx, %rdx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	imulq	%rcx, %r14
	movq	%rdx, %r11
	shrq	$32, %r11
	movl	%r14d, %r15d
	addq	%r11, %r15
	movq	%r12, -120(%rsp)                # 8-byte Spill
	imulq	%r12, %r8
	movl	%r8d, %r12d
	addq	%r15, %r12
	sarq	$32, %r14
	sarq	$32, %r8
	addq	%r14, %r8
	addq	%r9, %r8
	shrq	$32, %rsi
	addq	%rsi, %r8
	movl	%edx, %r11d
	movq	%r12, %rsi
	shlq	$32, %r12
	orq	%r12, %r11
	shrq	$32, %rdi
	shrq	$32, %rsi
	addq	%rbx, %r11
	adcq	%r8, %rsi
	addq	-128(%rsp), %rax                # 8-byte Folded Reload
	adcq	%r10, %rdi
	movq	-96(%rsp), %r9                  # 8-byte Reload
	movq	72(%r9), %r8
	movq	%rax, %rdx
	imulq	%r8, %rdx
	addq	%rbp, %rdx
	movabsq	$4611686018427387903, %rcx      # imm = 0x3FFFFFFFFFFFFFFF
	andq	%rcx, %rdx
	subq	%rdx, %rbp
	imulq	%r11, %r8
	addq	%r13, %r8
	andq	%rcx, %r8
	subq	%r8, %r13
	movl	%ebp, %ebx
	sarq	$32, %rbp
	movq	(%r9), %r9
	movl	%r9d, %ecx
	sarq	$32, %r9
	movq	%rbp, %rdx
	imulq	%r9, %rdx
	addq	%rdi, %rdx
	movq	%rbx, %r14
	imulq	%rcx, %r14
	movq	%rbp, -40(%rsp)                 # 8-byte Spill
	imulq	%rcx, %rbp
	movl	%r14d, %r8d
	shrq	$32, %r14
	movl	%ebp, %r10d
	addq	%r10, %r14
	movq	%rbx, -80(%rsp)                 # 8-byte Spill
	movq	%rbx, %r10
	imulq	%r9, %r10
	movl	%r10d, %ebx
	addq	%rbx, %r14
	sarq	$32, %rbp
	addq	%rdx, %rbp
	sarq	$32, %r10
	addq	%rbp, %r10
	movq	%r14, %rdx
	shlq	$32, %r14
	orq	%r8, %r14
	shrq	$32, %rdx
	addq	%rax, %r14
	adcq	%r10, %rdx
	movl	%r13d, %edi
	sarq	$32, %r13
	movq	%rdi, %rax
	imulq	%r9, %rax
	imulq	%r13, %r9
	addq	%rsi, %r9
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	%rdi, %r8
	imulq	%rcx, %r8
	movq	%r13, -32(%rsp)                 # 8-byte Spill
	imulq	%r13, %rcx
	movl	%r8d, %esi
	shrq	$32, %r8
	movl	%ecx, %edi
	addq	%rdi, %r8
	movl	%eax, %edi
	addq	%rdi, %r8
	sarq	$32, %rcx
	addq	%r9, %rcx
	sarq	$32, %rax
	addq	%rcx, %rax
	movq	%r8, %r13
	shlq	$32, %r8
	orq	%rsi, %r8
	shrq	$32, %r13
	addq	%r11, %r8
	adcq	%rax, %r13
	shrdq	$62, %rdx, %r14
	shrdq	$62, %r13, %r8
	xorl	%eax, %eax
	.p2align	4
.LBB1_1:                                # =>This Inner Loop Header: Depth=1
	movq	%r14, 24(%rsp)                  # 8-byte Spill
	movq	%r8, 48(%rsp)                   # 8-byte Spill
	movq	%rax, -128(%rsp)                # 8-byte Spill
	sarq	$62, %r13
	sarq	$62, %rdx
	movq	-112(%rsp), %rcx                # 8-byte Reload
	movq	8(%rcx,%rax,8), %r15
	movq	-104(%rsp), %rcx                # 8-byte Reload
	movq	8(%rcx,%rax,8), %rbx
	movl	%r15d, %r11d
	movq	%r11, %rsi
	movq	-48(%rsp), %rax                 # 8-byte Reload
	imulq	%rax, %rsi
	sarq	$32, %r15
	movq	%r15, %rcx
	imulq	%rax, %rcx
	movq	%r11, %rax
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	imulq	%rdi, %rax
	movq	%r15, %r8
	imulq	%rdi, %r8
	addq	%rdx, %r8
	movl	%esi, %edi
	shrq	$32, %rsi
	movl	%ecx, %edx
	addq	%rsi, %rdx
	movl	%eax, %esi
	addq	%rdx, %rsi
	sarq	$32, %rcx
	sarq	$32, %rax
	addq	%rcx, %rax
	movq	%rsi, %r10
	shrq	$32, %r10
	shlq	$32, %rsi
	orq	%rsi, %rdi
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	movl	%ebx, %ebp
	movq	%rbp, %r9
	movq	-56(%rsp), %rsi                 # 8-byte Reload
	imulq	%rsi, %r9
	sarq	$32, %rbx
	movq	%rbx, %rcx
	imulq	%rsi, %rcx
	movq	%rbp, %rdx
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	imulq	%rsi, %rdx
	movq	%rdx, %r14
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	%rbx, %rdi
	imulq	%rsi, %rdi
	addq	%r8, %rdi
	addq	%rax, %rdi
	movl	%r9d, %edx
	shrq	$32, %r9
	movl	%ecx, %eax
	addq	%r9, %rax
	movl	%r14d, %r8d
	addq	%rax, %r8
	movq	%r8, %rax
	shrq	$32, %rax
	addq	%r10, %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	shlq	$32, %r8
	orq	%r8, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	%r11, %r8
	movq	-64(%rsp), %rsi                 # 8-byte Reload
	imulq	%rsi, %r8
	movq	%r15, %rax
	imulq	%rsi, %rax
	movq	-24(%rsp), %rsi                 # 8-byte Reload
	imulq	%rsi, %r15
	addq	%r13, %r15
	movq	%r8, %r10
	shrq	$32, %r10
	movl	%eax, %r14d
	addq	%r10, %r14
	imulq	%rsi, %r11
	movl	%r11d, %r10d
	addq	%r14, %r10
	movl	%r8d, %edx
	sarq	$32, %rax
	sarq	$32, %r11
	addq	%rax, %r11
	movq	%r10, %r8
	shlq	$32, %r10
	orq	%r10, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	%rbx, %r12
	movq	-120(%rsp), %rax                # 8-byte Reload
	imulq	%rax, %rbx
	addq	%r15, %rbx
	movq	%rbp, %r15
	movq	-72(%rsp), %rsi                 # 8-byte Reload
	imulq	%rsi, %r15
	imulq	%rsi, %r12
	addq	%r11, %rbx
	movq	%r15, %r10
	shrq	$32, %r10
	movl	%r12d, %r13d
	addq	%r10, %r13
	movq	%rbp, %r9
	imulq	%rax, %r9
	movl	%r9d, %r11d
	addq	%r13, %r11
	shrq	$32, %r8
	movq	%r11, %r13
	shrq	$32, %r13
	addq	%r8, %r13
	sarq	$32, %rcx
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	8(%rax,%rdx,8), %rbp
	movl	%ebp, %esi
	sarq	$32, %rbp
	movq	%rbp, %r8
	movq	-40(%rsp), %rax                 # 8-byte Reload
	imulq	%rax, %r8
	addq	%rcx, %r8
	movq	(%rsp), %rcx                    # 8-byte Reload
	sarq	$32, %rcx
	addq	%rcx, %r8
	addq	%rdi, %r8
	movq	%rsi, %r14
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	imulq	%rdx, %r14
	movq	%rsi, %r10
	imulq	%rax, %r10
	movq	%r14, %rcx
	shrq	$32, %rcx
	movl	%r10d, %eax
	addq	%rcx, %rax
	movq	%rbp, %rdi
	imulq	%rdx, %rdi
	movl	%edi, %ecx
	addq	%rax, %rcx
	sarq	$32, %r10
	sarq	$32, %rdi
	addq	%r10, %rdi
	addq	%r8, %rdi
	addq	8(%rsp), %rdi                   # 8-byte Folded Reload
	sarq	$32, %r12
	movq	%rbp, %r8
	movq	-32(%rsp), %rax                 # 8-byte Reload
	imulq	%rax, %rbp
	addq	%r12, %rbp
	sarq	$32, %r9
	addq	%r9, %rbp
	addq	%rbx, %rbp
	movq	%rsi, %r9
	movq	-88(%rsp), %r10                 # 8-byte Reload
	imulq	%r10, %r9
	imulq	%rax, %rsi
	movq	%r9, %rax
	shrq	$32, %rax
	movl	%esi, %edx
	addq	%rax, %rdx
	imulq	%r10, %r8
	movl	%r8d, %eax
	addq	%rdx, %rax
	sarq	$32, %rsi
	sarq	$32, %r8
	addq	%rsi, %r8
	addq	%rbp, %r8
	movq	%rcx, %r10
	shrq	$32, %r10
	addq	%r13, %r8
	movq	%rax, %r12
	shrq	$32, %r12
	movq	16(%rsp), %rbx                  # 8-byte Reload
	addq	48(%rsp), %rbx                  # 8-byte Folded Reload
	adcq	%r8, %r12
	movq	40(%rsp), %rsi                  # 8-byte Reload
	addq	24(%rsp), %rsi                  # 8-byte Folded Reload
	adcq	%rdi, %r10
	xorl	%edx, %edx
	addq	32(%rsp), %rsi                  # 8-byte Folded Reload
	movq	%rsi, %rdi
	movl	%r15d, %esi
	setb	%dl
	shlq	$32, %r11
	orq	%rsi, %r11
	xorl	%r13d, %r13d
	addq	%rbx, %r11
	movl	%r14d, %esi
	setb	%r13b
	shlq	$32, %rcx
	orq	%rsi, %rcx
	addq	%rdi, %rcx
	adcq	%r10, %rdx
	movl	%r9d, %esi
	shlq	$32, %rax
	orq	%rsi, %rax
	addq	%r11, %rax
	adcq	%r12, %r13
	movq	%rdx, %r14
	shldq	$2, %rcx, %r14
	movabsq	$4611686018427387903, %rsi      # imm = 0x3FFFFFFFFFFFFFFF
	andq	%rsi, %rcx
	movq	-128(%rsp), %rdi                # 8-byte Reload
	movq	-112(%rsp), %r8                 # 8-byte Reload
	movq	%rcx, (%r8,%rdi,8)
	movq	%r13, %r8
	shldq	$2, %rax, %r8
	andq	%rsi, %rax
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	-104(%rsp), %rsi                # 8-byte Reload
	movq	%rax, (%rsi,%rcx,8)
	movq	-128(%rsp), %rax                # 8-byte Reload
	incq	%rax
	cmpq	$8, %rax
	jne	.LBB1_1
# %bb.2:
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	%r14, 64(%rax)
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	%r8, 64(%rax)
	addq	$56, %rsp
	.cfi_def_cfa_offset 56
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
.Lfunc_end1:
	.size	p521_modinv64_update_de_62, .Lfunc_end1-p521_modinv64_update_de_62
	.cfi_endproc
                                        # -- End function
	.globl	w_fg                            # -- Begin function w_fg
	.p2align	4
	.type	w_fg,@function

