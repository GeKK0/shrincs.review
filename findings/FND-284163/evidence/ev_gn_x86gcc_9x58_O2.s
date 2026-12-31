	.file	"gejneg.c"
	.text
.Ltext0:
	.file 0 "/home/marian/.hermes/cache/scratch/w1502" "/home/marian/.hermes/cache/scratch/w1502/probe/gejneg.c"
	.p2align 4
	.globl	w
	.type	w, @function
w:
.LVL0:
.LFB258:
	.file 1 "/home/marian/.hermes/cache/scratch/w1502/probe/gejneg.c"
	.loc 1 5 40 view -0
	.cfi_startproc
	.loc 1 5 40 is_stmt 0 view .LVU1
	endbr64
	.loc 1 5 42 is_stmt 1 view .LVU2
.LVL1:
.LBB14:
.LBI14:
	.file 2 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h"
	.loc 2 444 13 view .LVU3
	.loc 2 445 5 view .LVU4
	.loc 2 445 5 view .LVU5
	.loc 2 446 5 view .LVU6
.LBB15:
.LBI15:
	.loc 2 436 30 view .LVU7
.LBB16:
	.loc 2 437 5 view .LVU8
.LBE16:
.LBE15:
.LBE14:
	.loc 1 5 40 is_stmt 0 view .LVU9
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	movq	%rdi, %rax
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
.LBB47:
.LBB44:
.LBB41:
.LBB17:
.LBB18:
	.file 3 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h"
	.loc 3 87 31 view .LVU10
	movabsq	$144115188075855871, %rbp
.LBE18:
.LBE17:
.LBE41:
.LBE44:
.LBE47:
	.loc 1 5 40 view .LVU11
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
.LBB48:
.LBB45:
.LBB42:
	.loc 2 438 10 view .LVU12
	movdqu	(%rsi), %xmm3
	.loc 2 437 20 view .LVU13
	movl	216(%rsi), %edx
	.loc 2 439 10 view .LVU14
	movdqu	72(%rsi), %xmm7
	.loc 2 438 10 view .LVU15
	movups	%xmm3, (%rdi)
	movdqu	16(%rsi), %xmm4
	.loc 2 437 17 view .LVU16
	movl	%edx, 216(%rdi)
	.loc 2 438 5 is_stmt 1 view .LVU17
	.loc 2 438 10 is_stmt 0 view .LVU18
	movups	%xmm4, 16(%rdi)
	movdqu	32(%rsi), %xmm5
	movups	%xmm5, 32(%rdi)
	movdqu	48(%rsi), %xmm6
	movups	%xmm6, 48(%rdi)
	movq	64(%rsi), %rdx
	.loc 2 440 10 view .LVU19
	movdqu	144(%rsi), %xmm6
	.loc 2 439 10 view .LVU20
	movups	%xmm7, 72(%rdi)
	movdqu	88(%rsi), %xmm3
	.loc 2 438 10 view .LVU21
	movq	%rdx, 64(%rdi)
	.loc 2 439 5 is_stmt 1 view .LVU22
	.loc 2 439 10 is_stmt 0 view .LVU23
	movups	%xmm3, 88(%rdi)
	movdqu	104(%rsi), %xmm4
	movups	%xmm4, 104(%rdi)
	movdqu	120(%rsi), %xmm5
	movups	%xmm5, 120(%rdi)
	movq	136(%rsi), %rdx
	.loc 2 440 10 view .LVU24
	movups	%xmm6, 144(%rdi)
	movdqu	160(%rsi), %xmm7
.LBB28:
.LBB19:
	.loc 3 87 14 view .LVU25
	movq	%rdx, %rbx
.LBE19:
.LBE28:
	.loc 2 439 10 view .LVU26
	movq	%rdx, 136(%rdi)
	.loc 2 440 5 is_stmt 1 view .LVU27
.LBB29:
.LBB20:
	.loc 3 87 31 is_stmt 0 view .LVU28
	andq	%rbp, %rdx
	movabsq	$576460752303423484, %rbp
.LBE20:
.LBE29:
	.loc 2 440 10 view .LVU29
	movups	%xmm7, 160(%rdi)
.LBB30:
.LBB21:
	.loc 3 87 14 view .LVU30
	shrq	$57, %rbx
	subq	%rdx, %rbp
.LBE21:
.LBE30:
	.loc 2 440 10 view .LVU31
	movdqu	176(%rsi), %xmm3
.LBB31:
.LBB22:
	.loc 3 89 8 view .LVU32
	addq	72(%rdi), %rbx
	movdqa	.LC0(%rip), %xmm1
	.loc 3 90 26 view .LVU33
	movabsq	$288230376151711743, %rdx
	.loc 3 90 15 view .LVU34
	movq	%rbx, %r11
.LBE22:
.LBE31:
	.loc 2 440 10 view .LVU35
	movups	%xmm3, 176(%rdi)
.LBB32:
.LBB23:
	.loc 3 90 26 view .LVU36
	andq	%rdx, %rbx
.LBE23:
.LBE32:
	.loc 2 440 10 view .LVU37
	movdqu	192(%rsi), %xmm4
.LBB33:
.LBB24:
	.loc 3 90 15 view .LVU38
	shrq	$58, %r11
	.loc 3 90 8 view .LVU39
	addq	80(%rdi), %r11
	.loc 3 91 15 view .LVU40
	movq	%r11, %r10
.LBE24:
.LBE33:
	.loc 2 440 10 view .LVU41
	movups	%xmm4, 192(%rdi)
.LBB34:
.LBB25:
	.loc 3 91 26 view .LVU42
	andq	%rdx, %r11
.LBE25:
.LBE34:
	.loc 2 440 10 view .LVU43
	movq	208(%rsi), %rcx
.LBB35:
.LBB26:
	.loc 3 91 15 view .LVU44
	shrq	$58, %r10
	.loc 3 91 8 view .LVU45
	addq	88(%rdi), %r10
	.loc 3 92 15 view .LVU46
	movq	%r10, %r9
.LBE26:
.LBE35:
	.loc 2 440 10 view .LVU47
	movq	%rcx, 208(%rdi)
	.loc 2 441 5 is_stmt 1 view .LVU48
.LVL2:
.LBB36:
.LBI17:
	.loc 3 84 13 view .LVU49
.LBB27:
	.loc 3 85 5 view .LVU50
	.loc 3 86 5 view .LVU51
	.loc 3 87 5 view .LVU52
	.loc 3 87 28 view .LVU53
	.loc 3 89 5 view .LVU54
	.loc 3 90 5 view .LVU55
	.loc 3 90 23 view .LVU56
	.loc 3 91 5 view .LVU57
	.loc 3 91 23 view .LVU58
	.loc 3 92 5 view .LVU59
	.loc 3 92 26 is_stmt 0 view .LVU60
	andq	%rdx, %r10
	.loc 3 92 15 view .LVU61
	shrq	$58, %r9
.LVL3:
	.loc 3 92 8 view .LVU62
	addq	96(%rdi), %r9
.LVL4:
	.loc 3 92 23 is_stmt 1 view .LVU63
	.loc 3 93 5 view .LVU64
	.loc 3 93 15 is_stmt 0 view .LVU65
	movq	%r9, %r8
	.loc 3 93 26 view .LVU66
	andq	%rdx, %r9
.LVL5:
	.loc 3 93 15 view .LVU67
	shrq	$58, %r8
.LVL6:
	.loc 3 93 8 view .LVU68
	addq	104(%rdi), %r8
.LVL7:
	.loc 3 93 23 is_stmt 1 view .LVU69
	.loc 3 94 5 view .LVU70
	.loc 3 90 26 is_stmt 0 view .LVU71
	movq	%rbx, 72(%rax)
	.loc 3 94 15 view .LVU72
	movq	%r8, %rdi
.LVL8:
	.loc 3 94 26 view .LVU73
	andq	%rdx, %r8
.LVL9:
	.loc 3 91 26 view .LVU74
	movq	%r11, 80(%rax)
	.loc 3 94 15 view .LVU75
	shrq	$58, %rdi
.LVL10:
	.loc 3 94 8 view .LVU76
	addq	112(%rax), %rdi
.LVL11:
	.loc 3 94 23 is_stmt 1 view .LVU77
	.loc 3 95 5 view .LVU78
	.loc 3 92 26 is_stmt 0 view .LVU79
	movq	%r10, 88(%rax)
	.loc 3 95 15 view .LVU80
	movq	%rdi, %rsi
.LVL12:
	.loc 3 95 26 view .LVU81
	andq	%rdx, %rdi
.LVL13:
	.loc 3 93 26 view .LVU82
	movq	%r9, 96(%rax)
	.loc 3 95 15 view .LVU83
	shrq	$58, %rsi
.LVL14:
	.loc 3 95 8 view .LVU84
	addq	120(%rax), %rsi
.LVL15:
	.loc 3 95 23 is_stmt 1 view .LVU85
	.loc 3 96 5 view .LVU86
	.loc 3 94 26 is_stmt 0 view .LVU87
	movq	%r8, 104(%rax)
	.loc 3 96 15 view .LVU88
	movq	%rsi, %rcx
	.loc 3 96 26 view .LVU89
	andq	%rdx, %rsi
.LVL16:
	.loc 3 95 26 view .LVU90
	movq	%rdi, 112(%rax)
	.loc 3 96 15 view .LVU91
	shrq	$58, %rcx
.LVL17:
	.loc 3 96 26 view .LVU92
	movq	%rsi, 120(%rax)
	.loc 3 96 8 view .LVU93
	addq	128(%rax), %rcx
.LVL18:
	.loc 3 96 23 is_stmt 1 view .LVU94
	.loc 3 97 5 view .LVU95
	.loc 3 97 15 is_stmt 0 view .LVU96
	movq	%rcx, %r12
	.loc 3 97 26 view .LVU97
	andq	%rdx, %rcx
.LVL19:
	.loc 3 97 26 view .LVU98
	leaq	72(%rax), %rdx
.LVL20:
	.loc 3 97 26 view .LVU99
	movq	%rcx, 128(%rax)
	.loc 3 97 15 view .LVU100
	shrq	$58, %r12
.LVL21:
	.loc 3 97 23 is_stmt 1 view .LVU101
	.loc 3 99 5 view .LVU102
	.loc 3 99 19 view .LVU103
	.loc 3 99 33 view .LVU104
	.loc 3 99 47 view .LVU105
	.loc 3 99 61 view .LVU106
	.loc 3 100 5 view .LVU107
	.loc 3 100 19 view .LVU108
	.loc 3 100 33 view .LVU109
	.loc 3 100 47 view .LVU110
	.loc 3 100 47 is_stmt 0 view .LVU111
.LBE27:
.LBE36:
	.loc 2 442 5 is_stmt 1 view .LVU112
	.loc 2 442 5 view .LVU113
	.loc 2 442 5 discriminator 3 view .LVU114
	.loc 2 442 5 discriminator 3 view .LVU115
.LBB37:
.LBI37:
	.loc 3 286 30 view .LVU116
.LBB38:
	.loc 3 287 5 view .LVU117
	.loc 3 288 5 view .LVU118
	.loc 3 289 5 view .LVU119
	.loc 3 290 5 view .LVU120
	.loc 3 290 19 discriminator 1 view .LVU121
	leaq	136(%rax), %rcx
.LVL22:
.L2:
	.loc 3 291 9 view .LVU122
	.loc 3 291 21 is_stmt 0 view .LVU123
	movdqu	(%rdx), %xmm2
	movdqa	%xmm1, %xmm0
	addq	$16, %rdx
	psubq	%xmm2, %xmm0
	.loc 3 291 17 view .LVU124
	movups	%xmm0, -16(%rdx)
	.loc 3 290 25 is_stmt 1 discriminator 3 view .LVU125
	.loc 3 290 19 discriminator 1 view .LVU126
	cmpq	%rcx, %rdx
	jne	.L2
	.loc 3 293 5 view .LVU127
	.loc 3 293 32 is_stmt 0 view .LVU128
	subq	%r12, %rbp
.LBE38:
.LBE37:
.LBE42:
.LBE45:
.LBE48:
	.loc 1 5 62 view .LVU129
	popq	%rbx
	.cfi_def_cfa_offset 24
.LBB49:
.LBB46:
.LBB43:
.LBB40:
.LBB39:
	.loc 3 293 32 view .LVU130
	movq	%rbp, 136(%rax)
.LVL23:
	.loc 3 293 32 view .LVU131
.LBE39:
.LBE40:
	.loc 2 442 5 is_stmt 1 discriminator 1 view .LVU132
	.loc 2 442 5 is_stmt 0 discriminator 1 view .LVU133
.LBE43:
.LBE46:
	.loc 2 447 5 is_stmt 1 view .LVU134
	.loc 2 447 5 view .LVU135
	.loc 2 447 5 is_stmt 0 view .LVU136
.LBE49:
	.loc 1 5 62 view .LVU137
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE258:
	.size	w, .-w
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	1152921504606846972
	.quad	1152921504606846972
	.text
.Letext0:
	.file 4 "/usr/include/x86_64-linux-gnu/bits/types.h"
	.file 5 "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h"
	.file 6 "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h"
	.file 7 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/util.h"
	.file 8 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h"
	.file 9 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64.h"
	.file 10 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h"
	.file 11 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h"
	.file 12 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h"
	.file 13 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group.h"
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.long	0x8e2
	.value	0x5
	.byte	0x1
	.byte	0x8
	.long	.Ldebug_abbrev0
	.uleb128 0x18
	.long	.LASF42
	.byte	0x1d
	.long	.LASF0
	.long	.LASF1
	.quad	.Ltext0
	.quad	.Letext0-.Ltext0
	.long	.Ldebug_line0
	.uleb128 0x3
	.byte	0x8
	.byte	0x7
	.long	.LASF2
	.uleb128 0x3
	.byte	0x2
	.byte	0x7
	.long	.LASF3
	.uleb128 0x19
	.byte	0x4
	.byte	0x5
	.string	"int"
	.uleb128 0x9
	.long	0x4f
	.uleb128 0x3
	.byte	0x1
	.byte	0x6
	.long	.LASF4
	.uleb128 0x4
	.long	0x48
	.uleb128 0x3
	.byte	0x8
	.byte	0x5
	.long	.LASF5
	.uleb128 0x3
	.byte	0x8
	.byte	0x5
	.long	.LASF6
	.uleb128 0x3
	.byte	0x1
	.byte	0x8
	.long	.LASF7
	.uleb128 0x3
	.byte	0x4
	.byte	0x7
	.long	.LASF8
	.uleb128 0x3
	.byte	0x1
	.byte	0x6
	.long	.LASF9
	.uleb128 0x3
	.byte	0x2
	.byte	0x5
	.long	.LASF10
	.uleb128 0x1
	.long	.LASF11
	.byte	0x4
	.byte	0x2c
	.byte	0x19
	.long	0x54
	.uleb128 0x1
	.long	.LASF12
	.byte	0x4
	.byte	0x2d
	.byte	0x1b
	.long	0x2e
	.uleb128 0x1a
	.byte	0x8
	.uleb128 0x1
	.long	.LASF13
	.byte	0x5
	.byte	0x1b
	.byte	0x13
	.long	0x7e
	.uleb128 0x3
	.byte	0x8
	.byte	0x7
	.long	.LASF14
	.uleb128 0x9
	.long	0xb0
	.uleb128 0x1b
	.uleb128 0x1
	.long	.LASF15
	.byte	0x6
	.byte	0x1b
	.byte	0x14
	.long	0x8a
	.uleb128 0x4
	.long	0xb1
	.uleb128 0xa
	.byte	0x10
	.byte	0x7
	.byte	0x63
	.long	0xe4
	.uleb128 0x6
	.string	"fn"
	.byte	0x7
	.byte	0x64
	.byte	0xc
	.long	0xf4
	.byte	0
	.uleb128 0xc
	.long	.LASF16
	.byte	0x7
	.byte	0x65
	.byte	0x11
	.long	0xab
	.byte	0x8
	.byte	0
	.uleb128 0x1c
	.long	0xf4
	.uleb128 0x11
	.long	0x43
	.uleb128 0x11
	.long	0x96
	.byte	0
	.uleb128 0x9
	.long	0xe4
	.uleb128 0x1
	.long	.LASF17
	.byte	0x7
	.byte	0x66
	.byte	0x3
	.long	0xc2
	.uleb128 0x4
	.long	0xf9
	.uleb128 0x12
	.long	.LASF18
	.byte	0x7c
	.long	0x105
	.uleb128 0x12
	.long	.LASF19
	.byte	0x81
	.long	0x105
	.uleb128 0xa
	.byte	0x48
	.byte	0x8
	.byte	0x10
	.long	0x132
	.uleb128 0x6
	.string	"n"
	.byte	0x8
	.byte	0x11
	.byte	0xe
	.long	0x132
	.byte	0
	.byte	0
	.uleb128 0xd
	.long	0xb1
	.long	0x142
	.uleb128 0xe
	.long	0x2e
	.byte	0x8
	.byte	0
	.uleb128 0x1
	.long	.LASF20
	.byte	0x8
	.byte	0x13
	.byte	0x3
	.long	0x11e
	.uleb128 0x4
	.long	0x142
	.uleb128 0x7
	.long	.LASF25
	.byte	0xa
	.byte	0x2f
	.byte	0x16
	.long	0x14e
	.byte	0x48
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0xa
	.byte	0x48
	.byte	0x9
	.byte	0x14
	.long	0x1bc
	.uleb128 0x6
	.string	"v"
	.byte	0x9
	.byte	0x15
	.byte	0xd
	.long	0x1bc
	.byte	0
	.byte	0
	.uleb128 0xd
	.long	0x98
	.long	0x1cc
	.uleb128 0xe
	.long	0x2e
	.byte	0x8
	.byte	0
	.uleb128 0x1
	.long	.LASF21
	.byte	0x9
	.byte	0x16
	.byte	0x3
	.long	0x1a8
	.uleb128 0xa
	.byte	0x50
	.byte	0x9
	.byte	0x18
	.long	0x1fb
	.uleb128 0xc
	.long	.LASF22
	.byte	0x9
	.byte	0x1b
	.byte	0x1c
	.long	0x1cc
	.byte	0
	.uleb128 0xc
	.long	.LASF23
	.byte	0x9
	.byte	0x1e
	.byte	0xe
	.long	0xb1
	.byte	0x48
	.byte	0
	.uleb128 0x1
	.long	.LASF24
	.byte	0x9
	.byte	0x1f
	.byte	0x3
	.long	0x1d8
	.uleb128 0x4
	.long	0x1fb
	.uleb128 0x13
	.long	.LASF26
	.byte	0x3
	.value	0x191
	.long	0x207
	.byte	0x50
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.uleb128 0xa
	.byte	0x48
	.byte	0xb
	.byte	0x12
	.long	0x27d
	.uleb128 0x6
	.string	"d"
	.byte	0xb
	.byte	0x13
	.byte	0xe
	.long	0x132
	.byte	0
	.byte	0
	.uleb128 0x1
	.long	.LASF27
	.byte	0xb
	.byte	0x14
	.byte	0x3
	.long	0x269
	.uleb128 0x4
	.long	0x27d
	.uleb128 0x7
	.long	.LASF28
	.byte	0xb
	.byte	0x16
	.byte	0x1a
	.long	0x289
	.byte	0x48
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x7
	.long	.LASF29
	.byte	0xb
	.byte	0x17
	.byte	0x1a
	.long	0x289
	.byte	0x48
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0xd
	.long	0xbd
	.long	0x348
	.uleb128 0xe
	.long	0x2e
	.byte	0x8
	.byte	0
	.uleb128 0x4
	.long	0x338
	.uleb128 0x7
	.long	.LASF30
	.byte	0xc
	.byte	0x18
	.byte	0x17
	.long	0x348
	.byte	0x48
	.byte	0x9
	.byte	0x64
	.byte	0x38
	.byte	0x91
	.byte	0x1e
	.byte	0xb7
	.byte	0x6f
	.byte	0xbb
	.byte	0xae
	.byte	0x47
	.byte	0x9c
	.byte	0x89
	.byte	0xb8
	.byte	0xc9
	.byte	0xb5
	.byte	0x3b
	.byte	0xd0
	.byte	0xa5
	.byte	0x9
	.byte	0xf7
	.byte	0x48
	.byte	0x1
	.byte	0xcc
	.byte	0x7f
	.byte	0x6b
	.byte	0x96
	.byte	0x2f
	.byte	0xbf
	.byte	0x83
	.byte	0x87
	.byte	0x86
	.byte	0x51
	.byte	0xfa
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0xd
	.long	0xbd
	.long	0x3b2
	.uleb128 0xe
	.long	0x2e
	.byte	0x4
	.byte	0
	.uleb128 0x4
	.long	0x3a2
	.uleb128 0x7
	.long	.LASF31
	.byte	0xc
	.byte	0x19
	.byte	0x17
	.long	0x3b2
	.byte	0x28
	.byte	0xf7
	.byte	0x9b
	.byte	0xc7
	.byte	0x6e
	.byte	0xe1
	.byte	0x48
	.byte	0x90
	.byte	0x44
	.byte	0x51
	.byte	0xb8
	.byte	0x63
	.byte	0x76
	.byte	0x47
	.byte	0x36
	.byte	0x4a
	.byte	0xc4
	.byte	0x2f
	.byte	0x5a
	.byte	0xf6
	.byte	0x8
	.byte	0xb7
	.byte	0xfe
	.byte	0x33
	.byte	0x80
	.byte	0x94
	.byte	0x69
	.byte	0xd0
	.byte	0x40
	.byte	0x7c
	.byte	0x78
	.byte	0x79
	.byte	0xae
	.byte	0x5
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x7
	.long	.LASF32
	.byte	0xc
	.byte	0x1a
	.byte	0x17
	.long	0x348
	.byte	0x48
	.byte	0x4
	.byte	0x32
	.byte	0x9c
	.byte	0x48
	.byte	0x8f
	.byte	0xdb
	.byte	0xb7
	.byte	0x5d
	.byte	0xd7
	.byte	0x23
	.byte	0xce
	.byte	0x44
	.byte	0xdc
	.byte	0xe4
	.byte	0xda
	.byte	0x1d
	.byte	0xe8
	.byte	0xd2
	.byte	0x84
	.byte	0x7b
	.byte	0xa4
	.byte	0
	.byte	0xe6
	.byte	0xbf
	.byte	0x35
	.byte	0xcb
	.byte	0x97
	.byte	0xdf
	.byte	0xc1
	.byte	0x43
	.byte	0xc3
	.byte	0x28
	.byte	0xfd
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x13
	.long	.LASF33
	.byte	0xc
	.value	0x15d
	.long	0x207
	.byte	0x50
	.byte	0x9
	.byte	0x64
	.byte	0x38
	.byte	0x91
	.byte	0x1e
	.byte	0xb7
	.byte	0x6f
	.byte	0x3b
	.byte	0xba
	.byte	0x1e
	.byte	0x71
	.byte	0x26
	.byte	0xe2
	.byte	0x26
	.byte	0xd7
	.byte	0x2e
	.byte	0x3
	.byte	0x5d
	.byte	0x9a
	.byte	0x70
	.byte	0x8f
	.byte	0x14
	.byte	0xc0
	.byte	0x3c
	.byte	0xdf
	.byte	0x9a
	.byte	0xe5
	.byte	0xcb
	.byte	0xef
	.byte	0xe0
	.byte	0xa1
	.byte	0x21
	.byte	0x51
	.byte	0xfa
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0x39
	.byte	0x6a
	.byte	0x56
	.byte	0x86
	.byte	0x32
	.byte	0xa3
	.byte	0xd0
	.byte	0x22
	.uleb128 0xa
	.byte	0x98
	.byte	0xd
	.byte	0xd
	.long	0x4ca
	.uleb128 0x6
	.string	"x"
	.byte	0xd
	.byte	0xe
	.byte	0xd
	.long	0x142
	.byte	0
	.uleb128 0x6
	.string	"y"
	.byte	0xd
	.byte	0xf
	.byte	0xd
	.long	0x142
	.byte	0x48
	.uleb128 0xc
	.long	.LASF34
	.byte	0xd
	.byte	0x10
	.byte	0x9
	.long	0x3c
	.byte	0x90
	.byte	0
	.uleb128 0x1
	.long	.LASF35
	.byte	0xd
	.byte	0x11
	.byte	0x3
	.long	0x49e
	.uleb128 0x4
	.long	0x4ca
	.uleb128 0xa
	.byte	0xe0
	.byte	0xd
	.byte	0x14
	.long	0x512
	.uleb128 0x6
	.string	"x"
	.byte	0xd
	.byte	0x15
	.byte	0xd
	.long	0x142
	.byte	0
	.uleb128 0x6
	.string	"y"
	.byte	0xd
	.byte	0x16
	.byte	0xd
	.long	0x142
	.byte	0x48
	.uleb128 0x6
	.string	"z"
	.byte	0xd
	.byte	0x17
	.byte	0xd
	.long	0x142
	.byte	0x90
	.uleb128 0xc
	.long	.LASF34
	.byte	0xd
	.byte	0x18
	.byte	0x9
	.long	0x3c
	.byte	0xd8
	.byte	0
	.uleb128 0x1
	.long	.LASF36
	.byte	0xd
	.byte	0x19
	.byte	0x3
	.long	0x4db
	.uleb128 0x4
	.long	0x512
	.uleb128 0x7
	.long	.LASF37
	.byte	0x2
	.byte	0x19
	.byte	0x16
	.long	0x14e
	.byte	0x48
	.byte	0
	.byte	0x3f
	.byte	0x50
	.byte	0x6b
	.byte	0xd4
	.byte	0x1f
	.byte	0x45
	.byte	0x3
	.byte	0x7b
	.byte	0x3c
	.byte	0xd
	.byte	0x4b
	.byte	0xf
	.byte	0xe2
	.byte	0xf7
	.byte	0
	.byte	0x57
	.byte	0x73
	.byte	0xf0
	.byte	0x1b
	.byte	0xbb
	.byte	0xd3
	.byte	0xb
	.byte	0
	.byte	0x4b
	.byte	0x59
	.byte	0xec
	.byte	0x4d
	.byte	0xfa
	.byte	0xb1
	.byte	0x47
	.byte	0x1
	.byte	0x39
	.byte	0x19
	.byte	0x56
	.byte	0xe1
	.byte	0x9
	.byte	0xf1
	.byte	0x8e
	.byte	0x1
	.byte	0x64
	.byte	0x22
	.byte	0x2d
	.byte	0xee
	.byte	0x7c
	.byte	0xc5
	.byte	0x6c
	.byte	0x2
	.byte	0xb9
	.byte	0x25
	.byte	0xa7
	.byte	0x2d
	.byte	0xea
	.byte	0xe
	.byte	0x54
	.byte	0
	.byte	0xda
	.byte	0x82
	.byte	0x86
	.byte	0x68
	.byte	0x4a
	.byte	0x7e
	.byte	0x68
	.byte	0x2
	.byte	0x1c
	.byte	0x8e
	.byte	0x61
	.byte	0xb9
	.byte	0x3e
	.byte	0x95
	.byte	0x51
	.byte	0
	.uleb128 0x7
	.long	.LASF38
	.byte	0x2
	.byte	0x1a
	.byte	0x16
	.long	0x4d6
	.byte	0x98
	.byte	0x66
	.byte	0xbd
	.byte	0xe5
	.byte	0xc2
	.byte	0x31
	.byte	0x7e
	.byte	0x7e
	.byte	0x1
	.byte	0xfe
	.byte	0xa6
	.byte	0x90
	.byte	0x5a
	.byte	0x61
	.byte	0xf0
	.byte	0x2c
	.byte	0x2
	.byte	0x34
	.byte	0xe3
	.byte	0x8d
	.byte	0xfa
	.byte	0x2f
	.byte	0x7a
	.byte	0x12
	.byte	0
	.byte	0x77
	.byte	0xf8
	.byte	0xa3
	.byte	0x64
	.byte	0x9d
	.byte	0xbf
	.byte	0xdf
	.byte	0x1
	.byte	0x5e
	.byte	0x4b
	.byte	0xa1
	.byte	0xba
	.byte	0x3d
	.byte	0x4d
	.byte	0x6b
	.byte	0
	.byte	0xd8
	.byte	0x2b
	.byte	0xa
	.byte	0x7e
	.byte	0x48
	.byte	0xed
	.byte	0x4f
	.byte	0x1
	.byte	0x90
	.byte	0x13
	.byte	0x48
	.byte	0xc6
	.byte	0x29
	.byte	0x44
	.byte	0x5b
	.byte	0x1
	.byte	0x8e
	.byte	0x98
	.byte	0x2d
	.byte	0xfb
	.byte	0x78
	.byte	0x36
	.byte	0xa7
	.byte	0x3
	.byte	0x4
	.byte	0x4
	.byte	0xb7
	.byte	0x6
	.byte	0x8e
	.byte	0x85
	.byte	0xc6
	.byte	0
	.byte	0x50
	.byte	0x66
	.byte	0xd1
	.byte	0x9f
	.byte	0x76
	.byte	0x94
	.byte	0xbe
	.byte	0
	.byte	0x22
	.byte	0x90
	.byte	0xb0
	.byte	0x9c
	.byte	0xa8
	.byte	0x21
	.byte	0x1c
	.byte	0x3
	.byte	0x53
	.byte	0x13
	.byte	0x76
	.byte	0xd0
	.byte	0xfa
	.byte	0x13
	.byte	0x90
	.byte	0x3
	.byte	0x42
	.byte	0x15
	.byte	0x3
	.byte	0x99
	.byte	0xd0
	.byte	0x7b
	.byte	0x65
	.byte	0x2
	.byte	0x72
	.byte	0xee
	.byte	0x97
	.byte	0x2c
	.byte	0x66
	.byte	0x3e
	.byte	0x27
	.byte	0x3
	.byte	0x45
	.byte	0xef
	.byte	0xeb
	.byte	0x5
	.byte	0x1a
	.byte	0xd1
	.byte	0xe6
	.byte	0x1
	.byte	0x95
	.byte	0x44
	.byte	0x54
	.byte	0x8f
	.byte	0x99
	.byte	0xbd
	.byte	0xd1
	.byte	0x3
	.byte	0xb1
	.byte	0xd0
	.byte	0x7e
	.byte	0x29
	.byte	0x72
	.byte	0x11
	.byte	0
	.byte	0x3
	.byte	0x3b
	.byte	0x9a
	.byte	0x78
	.byte	0x6a
	.byte	0x29
	.byte	0x39
	.byte	0x18
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x1d
	.string	"w"
	.byte	0x1
	.byte	0x5
	.byte	0x6
	.quad	.LFB258
	.quad	.LFE258-.LFB258
	.uleb128 0x1
	.byte	0x9c
	.long	0x7c2
	.uleb128 0x14
	.string	"r"
	.byte	0x12
	.long	0x7c2
	.long	.LLST0
	.long	.LVUS0
	.uleb128 0x14
	.string	"a"
	.byte	0x25
	.long	0x7c7
	.long	.LLST1
	.long	.LVUS1
	.uleb128 0x1e
	.long	0x7cc
	.quad	.LBI14
	.byte	.LVU3
	.long	.LLRL2
	.byte	0x1
	.byte	0x5
	.byte	0x2a
	.uleb128 0x8
	.long	0x7e5
	.long	.LLST3
	.long	.LVUS3
	.uleb128 0x8
	.long	0x7da
	.long	.LLST4
	.long	.LVUS4
	.uleb128 0x15
	.long	0x7f1
	.quad	.LBI15
	.byte	.LVU7
	.long	.LLRL2
	.value	0x1be
	.uleb128 0x8
	.long	0x80a
	.long	.LLST5
	.long	.LVUS5
	.uleb128 0x8
	.long	0x7ff
	.long	.LLST6
	.long	.LVUS6
	.uleb128 0x1f
	.long	0x86e
	.quad	.LBI17
	.byte	.LVU49
	.long	.LLRL7
	.byte	0x2
	.value	0x1b9
	.byte	0x5
	.long	0x756
	.uleb128 0x8
	.long	0x877
	.long	.LLST8
	.long	.LVUS8
	.uleb128 0x16
	.long	.LLRL7
	.uleb128 0x2
	.long	0x881
	.long	.LLST9
	.long	.LVUS9
	.uleb128 0x2
	.long	0x88b
	.long	.LLST10
	.long	.LVUS10
	.uleb128 0x2
	.long	0x895
	.long	.LLST11
	.long	.LVUS11
	.uleb128 0x2
	.long	0x89f
	.long	.LLST12
	.long	.LVUS12
	.uleb128 0x2
	.long	0x8a9
	.long	.LLST13
	.long	.LVUS13
	.uleb128 0x2
	.long	0x8b3
	.long	.LLST14
	.long	.LVUS14
	.uleb128 0x2
	.long	0x8bd
	.long	.LLST15
	.long	.LVUS15
	.uleb128 0x2
	.long	0x8c7
	.long	.LLST16
	.long	.LVUS16
	.uleb128 0x17
	.long	0x8d1
	.uleb128 0x17
	.long	0x8db
	.byte	0
	.byte	0
	.uleb128 0x15
	.long	0x816
	.quad	.LBI37
	.byte	.LVU116
	.long	.LLRL17
	.value	0x1ba
	.uleb128 0x8
	.long	0x83a
	.long	.LLST18
	.long	.LVUS18
	.uleb128 0x8
	.long	0x82f
	.long	.LLST19
	.long	.LVUS19
	.uleb128 0x8
	.long	0x824
	.long	.LLST19
	.long	.LVUS19
	.uleb128 0x16
	.long	.LLRL17
	.uleb128 0x2
	.long	0x845
	.long	.LLST21
	.long	.LVUS21
	.uleb128 0x2
	.long	0x84f
	.long	.LLST22
	.long	.LVUS22
	.uleb128 0x2
	.long	0x859
	.long	.LLST23
	.long	.LVUS23
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x9
	.long	0x512
	.uleb128 0x9
	.long	0x51e
	.uleb128 0xf
	.long	.LASF39
	.byte	0x2
	.value	0x1bc
	.byte	0xd
	.byte	0x1
	.long	0x7f1
	.uleb128 0xb
	.string	"r"
	.byte	0x2
	.value	0x1bc
	.byte	0x24
	.long	0x7c2
	.uleb128 0xb
	.string	"a"
	.byte	0x2
	.value	0x1bc
	.byte	0x37
	.long	0x7c7
	.byte	0
	.uleb128 0xf
	.long	.LASF40
	.byte	0x2
	.value	0x1b4
	.byte	0x1e
	.byte	0x3
	.long	0x816
	.uleb128 0xb
	.string	"r"
	.byte	0x2
	.value	0x1b4
	.byte	0x3a
	.long	0x7c2
	.uleb128 0xb
	.string	"a"
	.byte	0x2
	.value	0x1b4
	.byte	0x4d
	.long	0x7c7
	.byte	0
	.uleb128 0xf
	.long	.LASF41
	.byte	0x3
	.value	0x11e
	.byte	0x1e
	.byte	0x3
	.long	0x864
	.uleb128 0xb
	.string	"r"
	.byte	0x3
	.value	0x11e
	.byte	0x45
	.long	0x864
	.uleb128 0xb
	.string	"a"
	.byte	0x3
	.value	0x11e
	.byte	0x57
	.long	0x869
	.uleb128 0xb
	.string	"m"
	.byte	0x3
	.value	0x11e
	.byte	0x5e
	.long	0x3c
	.uleb128 0x10
	.string	"k"
	.value	0x11f
	.byte	0xe
	.long	0xb1
	.uleb128 0x10
	.string	"c"
	.value	0x120
	.byte	0xe
	.long	0xb1
	.uleb128 0x10
	.string	"i"
	.value	0x121
	.byte	0x9
	.long	0x3c
	.byte	0
	.uleb128 0x9
	.long	0x142
	.uleb128 0x9
	.long	0x14e
	.uleb128 0x20
	.long	.LASF43
	.byte	0x3
	.byte	0x54
	.byte	0xd
	.byte	0x1
	.uleb128 0x21
	.string	"r"
	.byte	0x3
	.byte	0x54
	.byte	0x32
	.long	0x864
	.uleb128 0x5
	.string	"t0"
	.byte	0x55
	.byte	0xe
	.long	0xb1
	.uleb128 0x5
	.string	"t1"
	.byte	0x55
	.byte	0x1c
	.long	0xb1
	.uleb128 0x5
	.string	"t2"
	.byte	0x55
	.byte	0x2a
	.long	0xb1
	.uleb128 0x5
	.string	"t3"
	.byte	0x55
	.byte	0x38
	.long	0xb1
	.uleb128 0x5
	.string	"t4"
	.byte	0x55
	.byte	0x46
	.long	0xb1
	.uleb128 0x5
	.string	"t5"
	.byte	0x56
	.byte	0xe
	.long	0xb1
	.uleb128 0x5
	.string	"t6"
	.byte	0x56
	.byte	0x1c
	.long	0xb1
	.uleb128 0x5
	.string	"t7"
	.byte	0x56
	.byte	0x2a
	.long	0xb1
	.uleb128 0x5
	.string	"t8"
	.byte	0x56
	.byte	0x38
	.long	0xb1
	.uleb128 0x5
	.string	"x"
	.byte	0x57
	.byte	0xe
	.long	0xb1
	.byte	0
	.byte	0
	.section	.debug_abbrev,"",@progbits
.Ldebug_abbrev0:
	.uleb128 0x1
	.uleb128 0x16
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x2
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.uleb128 0x2137
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x3
	.uleb128 0x24
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3e
	.uleb128 0xb
	.uleb128 0x3
	.uleb128 0xe
	.byte	0
	.byte	0
	.uleb128 0x4
	.uleb128 0x26
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x5
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0x21
	.sleb128 3
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x6
	.uleb128 0xd
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x38
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x7
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x8
	.uleb128 0x5
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.uleb128 0x2137
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x9
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0x21
	.sleb128 8
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xa
	.uleb128 0x13
	.byte	0x1
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0x21
	.sleb128 9
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xb
	.uleb128 0x5
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xc
	.uleb128 0xd
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x38
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0xd
	.uleb128 0x1
	.byte	0x1
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xe
	.uleb128 0x21
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x2f
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0xf
	.uleb128 0x2e
	.byte	0x1
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x20
	.uleb128 0xb
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x10
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0x21
	.sleb128 3
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x11
	.uleb128 0x5
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x12
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0x21
	.sleb128 7
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0x21
	.sleb128 33
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x13
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0x21
	.sleb128 36
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x14
	.uleb128 0x5
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0x21
	.sleb128 1
	.uleb128 0x3b
	.uleb128 0x21
	.sleb128 5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.uleb128 0x2137
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x15
	.uleb128 0x1d
	.byte	0x1
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x52
	.uleb128 0x1
	.uleb128 0x2138
	.uleb128 0xb
	.uleb128 0x55
	.uleb128 0x17
	.uleb128 0x58
	.uleb128 0x21
	.sleb128 2
	.uleb128 0x59
	.uleb128 0x5
	.uleb128 0x57
	.uleb128 0x21
	.sleb128 5
	.byte	0
	.byte	0
	.uleb128 0x16
	.uleb128 0xb
	.byte	0x1
	.uleb128 0x55
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x17
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x18
	.uleb128 0x11
	.byte	0x1
	.uleb128 0x25
	.uleb128 0xe
	.uleb128 0x13
	.uleb128 0xb
	.uleb128 0x3
	.uleb128 0x1f
	.uleb128 0x1b
	.uleb128 0x1f
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x7
	.uleb128 0x10
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x19
	.uleb128 0x24
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3e
	.uleb128 0xb
	.uleb128 0x3
	.uleb128 0x8
	.byte	0
	.byte	0
	.uleb128 0x1a
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x1b
	.uleb128 0x26
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x1c
	.uleb128 0x15
	.byte	0x1
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x1d
	.uleb128 0x2e
	.byte	0x1
	.uleb128 0x3f
	.uleb128 0x19
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x7
	.uleb128 0x40
	.uleb128 0x18
	.uleb128 0x7a
	.uleb128 0x19
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x1e
	.uleb128 0x1d
	.byte	0x1
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x52
	.uleb128 0x1
	.uleb128 0x2138
	.uleb128 0xb
	.uleb128 0x55
	.uleb128 0x17
	.uleb128 0x58
	.uleb128 0xb
	.uleb128 0x59
	.uleb128 0xb
	.uleb128 0x57
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x1f
	.uleb128 0x1d
	.byte	0x1
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x52
	.uleb128 0x1
	.uleb128 0x2138
	.uleb128 0xb
	.uleb128 0x55
	.uleb128 0x17
	.uleb128 0x58
	.uleb128 0xb
	.uleb128 0x59
	.uleb128 0x5
	.uleb128 0x57
	.uleb128 0xb
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x20
	.uleb128 0x2e
	.byte	0x1
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x20
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x21
	.uleb128 0x5
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.byte	0
	.section	.debug_loclists,"",@progbits
	.long	.Ldebug_loc3-.Ldebug_loc2
.Ldebug_loc2:
	.value	0x5
	.byte	0x8
	.byte	0
	.long	0
.Ldebug_loc0:
.LVUS0:
	.uleb128 0
	.uleb128 .LVU73
	.uleb128 .LVU73
	.uleb128 0
.LLST0:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LFE258-.Ltext0
	.uleb128 0x1
	.byte	0x50
	.byte	0
.LVUS1:
	.uleb128 0
	.uleb128 .LVU81
	.uleb128 .LVU81
	.uleb128 0
.LLST1:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LFE258-.Ltext0
	.uleb128 0x4
	.byte	0xa3
	.uleb128 0x1
	.byte	0x54
	.byte	0x9f
	.byte	0
.LVUS3:
	.uleb128 .LVU3
	.uleb128 .LVU81
	.uleb128 .LVU81
	.uleb128 .LVU136
.LLST3:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x4
	.byte	0xa3
	.uleb128 0x1
	.byte	0x54
	.byte	0x9f
	.byte	0
.LVUS4:
	.uleb128 .LVU3
	.uleb128 .LVU73
	.uleb128 .LVU73
	.uleb128 .LVU136
.LLST4:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x1
	.byte	0x50
	.byte	0
.LVUS5:
	.uleb128 .LVU7
	.uleb128 .LVU81
	.uleb128 .LVU81
	.uleb128 .LVU133
.LLST5:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x4
	.byte	0xa3
	.uleb128 0x1
	.byte	0x54
	.byte	0x9f
	.byte	0
.LVUS6:
	.uleb128 .LVU7
	.uleb128 .LVU73
	.uleb128 .LVU73
	.uleb128 .LVU133
.LLST6:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x1
	.byte	0x50
	.byte	0
.LVUS8:
	.uleb128 .LVU49
	.uleb128 .LVU73
	.uleb128 .LVU73
	.uleb128 .LVU99
	.uleb128 .LVU99
	.uleb128 .LVU111
.LLST8:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x4
	.byte	0x75
	.sleb128 72
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL20-.Ltext0
	.uleb128 0x4
	.byte	0x70
	.sleb128 72
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL20-.Ltext0
	.uleb128 .LVL21-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0
.LVUS9:
	.uleb128 .LVU51
	.uleb128 .LVU55
.LLST9:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 72
	.byte	0
.LVUS10:
	.uleb128 .LVU51
	.uleb128 .LVU56
.LLST10:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 80
	.byte	0
.LVUS11:
	.uleb128 .LVU51
	.uleb128 .LVU58
	.uleb128 .LVU58
	.uleb128 .LVU62
	.uleb128 .LVU62
	.uleb128 .LVU64
.LLST11:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 88
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL3-.Ltext0
	.uleb128 0x1
	.byte	0x59
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x1d
	.byte	0x75
	.sleb128 136
	.byte	0x6
	.byte	0x8
	.byte	0x39
	.byte	0x25
	.byte	0x75
	.sleb128 72
	.byte	0x6
	.byte	0x22
	.byte	0x8
	.byte	0x3a
	.byte	0x25
	.byte	0x75
	.sleb128 80
	.byte	0x6
	.byte	0x22
	.byte	0x8
	.byte	0x3a
	.byte	0x25
	.byte	0x75
	.sleb128 88
	.byte	0x6
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS12:
	.uleb128 .LVU51
	.uleb128 .LVU63
	.uleb128 .LVU63
	.uleb128 .LVU67
	.uleb128 .LVU67
	.uleb128 .LVU68
	.uleb128 .LVU68
	.uleb128 .LVU70
.LLST12:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 96
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL5-.Ltext0
	.uleb128 0x1
	.byte	0x59
	.byte	0x4
	.uleb128 .LVL5-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x1
	.byte	0x58
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x25
	.byte	0x75
	.sleb128 136
	.byte	0x6
	.byte	0x8
	.byte	0x39
	.byte	0x25
	.byte	0x75
	.sleb128 72
	.byte	0x6
	.byte	0x22
	.byte	0x8
	.byte	0x3a
	.byte	0x25
	.byte	0x75
	.sleb128 80
	.byte	0x6
	.byte	0x22
	.byte	0x8
	.byte	0x3a
	.byte	0x25
	.byte	0x75
	.sleb128 88
	.byte	0x6
	.byte	0x22
	.byte	0x8
	.byte	0x3a
	.byte	0x25
	.byte	0x75
	.sleb128 96
	.byte	0x6
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS13:
	.uleb128 .LVU51
	.uleb128 .LVU69
	.uleb128 .LVU69
	.uleb128 .LVU74
	.uleb128 .LVU74
	.uleb128 .LVU76
.LLST13:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 104
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x1
	.byte	0x58
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL10-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0
.LVUS14:
	.uleb128 .LVU52
	.uleb128 .LVU73
	.uleb128 .LVU73
	.uleb128 .LVU77
	.uleb128 .LVU77
	.uleb128 .LVU82
	.uleb128 .LVU82
	.uleb128 .LVU84
.LLST14:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 112
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL11-.Ltext0
	.uleb128 0x3
	.byte	0x70
	.sleb128 112
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL13-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL13-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0
.LVUS15:
	.uleb128 .LVU52
	.uleb128 .LVU73
	.uleb128 .LVU73
	.uleb128 .LVU85
	.uleb128 .LVU85
	.uleb128 .LVU90
	.uleb128 .LVU90
	.uleb128 .LVU92
.LLST15:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 120
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0x3
	.byte	0x70
	.sleb128 120
	.byte	0x4
	.uleb128 .LVL15-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0x4
	.uleb128 .LVL16-.Ltext0
	.uleb128 .LVL17-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0
.LVUS16:
	.uleb128 .LVU52
	.uleb128 .LVU73
	.uleb128 .LVU73
	.uleb128 .LVU94
	.uleb128 .LVU94
	.uleb128 .LVU98
	.uleb128 .LVU98
	.uleb128 .LVU101
.LLST16:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 128
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL18-.Ltext0
	.uleb128 0x3
	.byte	0x70
	.sleb128 128
	.byte	0x4
	.uleb128 .LVL18-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0x4
	.uleb128 .LVL19-.Ltext0
	.uleb128 .LVL21-.Ltext0
	.uleb128 0x1
	.byte	0x5c
	.byte	0
.LVUS18:
	.uleb128 .LVU116
	.uleb128 .LVU131
.LLST18:
	.byte	0x4
	.uleb128 .LVL21-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x2
	.byte	0x31
	.byte	0x9f
	.byte	0
.LVUS19:
	.uleb128 .LVU116
	.uleb128 .LVU122
	.uleb128 .LVU122
	.uleb128 .LVU131
.LLST19:
	.byte	0x4
	.uleb128 .LVL21-.Ltext0
	.uleb128 .LVL22-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0x4
	.uleb128 .LVL22-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x4
	.byte	0x70
	.sleb128 72
	.byte	0x9f
	.byte	0
.LVUS21:
	.uleb128 .LVU118
	.uleb128 .LVU131
.LLST21:
	.byte	0x4
	.uleb128 .LVL21-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x2
	.byte	0x34
	.byte	0x9f
	.byte	0
.LVUS22:
	.uleb128 .LVU119
	.uleb128 .LVU131
.LLST22:
	.byte	0x4
	.uleb128 .LVL21-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0xa
	.byte	0x9e
	.uleb128 0x8
	.quad	0xffffffffffffffc
	.byte	0
.LVUS23:
	.uleb128 .LVU121
	.uleb128 .LVU122
.LLST23:
	.byte	0x4
	.uleb128 .LVL21-.Ltext0
	.uleb128 .LVL22-.Ltext0
	.uleb128 0x2
	.byte	0x30
	.byte	0x9f
	.byte	0
.Ldebug_loc3:
	.section	.debug_aranges,"",@progbits
	.long	0x2c
	.value	0x2
	.long	.Ldebug_info0
	.byte	0x8
	.byte	0
	.value	0
	.value	0
	.quad	.Ltext0
	.quad	.Letext0-.Ltext0
	.quad	0
	.quad	0
	.section	.debug_rnglists,"",@progbits
.Ldebug_ranges0:
	.long	.Ldebug_ranges3-.Ldebug_ranges2
.Ldebug_ranges2:
	.value	0x5
	.byte	0x8
	.byte	0
	.long	0
.LLRL2:
	.byte	0x4
	.uleb128 .LBB14-.Ltext0
	.uleb128 .LBE14-.Ltext0
	.byte	0x4
	.uleb128 .LBB47-.Ltext0
	.uleb128 .LBE47-.Ltext0
	.byte	0x4
	.uleb128 .LBB48-.Ltext0
	.uleb128 .LBE48-.Ltext0
	.byte	0x4
	.uleb128 .LBB49-.Ltext0
	.uleb128 .LBE49-.Ltext0
	.byte	0
.LLRL7:
	.byte	0x4
	.uleb128 .LBB17-.Ltext0
	.uleb128 .LBE17-.Ltext0
	.byte	0x4
	.uleb128 .LBB28-.Ltext0
	.uleb128 .LBE28-.Ltext0
	.byte	0x4
	.uleb128 .LBB29-.Ltext0
	.uleb128 .LBE29-.Ltext0
	.byte	0x4
	.uleb128 .LBB30-.Ltext0
	.uleb128 .LBE30-.Ltext0
	.byte	0x4
	.uleb128 .LBB31-.Ltext0
	.uleb128 .LBE31-.Ltext0
	.byte	0x4
	.uleb128 .LBB32-.Ltext0
	.uleb128 .LBE32-.Ltext0
	.byte	0x4
	.uleb128 .LBB33-.Ltext0
	.uleb128 .LBE33-.Ltext0
	.byte	0x4
	.uleb128 .LBB34-.Ltext0
	.uleb128 .LBE34-.Ltext0
	.byte	0x4
	.uleb128 .LBB35-.Ltext0
	.uleb128 .LBE35-.Ltext0
	.byte	0x4
	.uleb128 .LBB36-.Ltext0
	.uleb128 .LBE36-.Ltext0
	.byte	0
.LLRL17:
	.byte	0x4
	.uleb128 .LBB37-.Ltext0
	.uleb128 .LBE37-.Ltext0
	.byte	0x4
	.uleb128 .LBB40-.Ltext0
	.uleb128 .LBE40-.Ltext0
	.byte	0
.Ldebug_ranges3:
	.section	.debug_line,"",@progbits
.Ldebug_line0:
	.section	.debug_str,"MS",@progbits,1
.LASF15:
	.string	"uint64_t"
.LASF36:
	.string	"p521_gej"
.LASF14:
	.string	"long long unsigned int"
.LASF11:
	.string	"__int64_t"
.LASF28:
	.string	"p521_scalar_one"
.LASF33:
	.string	"p521_const_modinfo_scalar"
.LASF6:
	.string	"long long int"
.LASF9:
	.string	"signed char"
.LASF34:
	.string	"infinity"
.LASF5:
	.string	"long int"
.LASF22:
	.string	"modulus"
.LASF40:
	.string	"p521_gej_impl_neg"
.LASF39:
	.string	"p521_gej_neg"
.LASF8:
	.string	"unsigned int"
.LASF20:
	.string	"p521_fe"
.LASF2:
	.string	"long unsigned int"
.LASF37:
	.string	"p521_const_b"
.LASF16:
	.string	"data"
.LASF3:
	.string	"short unsigned int"
.LASF29:
	.string	"p521_scalar_zero"
.LASF17:
	.string	"secp256k1_callback"
.LASF26:
	.string	"p521_const_modinfo_fe"
.LASF31:
	.string	"p521_sc_nc"
.LASF35:
	.string	"p521_ge"
.LASF42:
	.string	"GNU C17 13.3.0 -mtune=generic -march=x86-64 -g -O2 -fasynchronous-unwind-tables -fstack-protector-strong -fstack-clash-protection -fcf-protection"
.LASF23:
	.string	"modulus_inv62"
.LASF12:
	.string	"__uint64_t"
.LASF25:
	.string	"p521_fe_one"
.LASF7:
	.string	"unsigned char"
.LASF19:
	.string	"default_error_callback"
.LASF10:
	.string	"short int"
.LASF43:
	.string	"p521_fe_impl_normalize_weak"
.LASF30:
	.string	"p521_sc_n"
.LASF41:
	.string	"p521_fe_impl_negate_unchecked"
.LASF4:
	.string	"char"
.LASF27:
	.string	"p521_scalar"
.LASF32:
	.string	"p521_sc_half_n"
.LASF24:
	.string	"p521_modinv64_modinfo"
.LASF18:
	.string	"default_illegal_callback"
.LASF13:
	.string	"int64_t"
.LASF38:
	.string	"p521_ge_const_g"
.LASF21:
	.string	"p521_modinv64_signed62"
	.section	.debug_line_str,"MS",@progbits,1
.LASF0:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/gejneg.c"
.LASF1:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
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
