	.file	"nw.c"
	.text
.Ltext0:
	.file 0 "/home/marian/.hermes/cache/scratch/w1502" "/home/marian/.hermes/cache/scratch/w1502/probe/nw.c"
	.p2align 4
	.globl	w
	.type	w, @function
w:
.LVL0:
.LFB145:
	.file 1 "/home/marian/.hermes/cache/scratch/w1502/probe/nw.c"
	.loc 1 3 20 view -0
	.cfi_startproc
	.loc 1 3 20 is_stmt 0 view .LVU1
	endbr64
	.loc 1 3 22 is_stmt 1 view .LVU2
.LVL1:
.LBB4:
.LBI4:
	.file 2 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h"
	.loc 2 84 13 view .LVU3
.LBB5:
	.loc 2 85 5 view .LVU4
	.loc 2 86 5 view .LVU5
	.loc 2 86 5 is_stmt 0 view .LVU6
.LBE5:
.LBE4:
	.loc 1 3 20 view .LVU7
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
.LVL2:
	.loc 1 3 20 view .LVU8
	movq	%rdi, %rax
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
.LBB10:
.LBB6:
	.loc 2 86 56 view .LVU9
	movq	64(%rdi), %rcx
.LVL3:
	.loc 2 87 5 is_stmt 1 view .LVU10
	.loc 2 87 28 view .LVU11
	.loc 2 87 31 is_stmt 0 view .LVU12
	movabsq	$144115188075855871, %rbx
	andq	%rcx, %rbx
.LVL4:
	.loc 2 89 5 is_stmt 1 view .LVU13
	.loc 2 87 14 is_stmt 0 view .LVU14
	shrq	$57, %rcx
.LVL5:
	.loc 2 89 8 view .LVU15
	addq	(%rdi), %rcx
.LVL6:
	.loc 2 90 5 is_stmt 1 view .LVU16
	.loc 2 90 15 is_stmt 0 view .LVU17
	movq	%rcx, %r10
	shrq	$58, %r10
	.loc 2 90 8 view .LVU18
	addq	8(%rdi), %r10
.LVL7:
	.loc 2 90 23 is_stmt 1 view .LVU19
	.loc 2 91 5 view .LVU20
	.loc 2 91 15 is_stmt 0 view .LVU21
	movq	%r10, %r9
	shrq	$58, %r9
	.loc 2 91 8 view .LVU22
	addq	16(%rdi), %r9
.LVL8:
	.loc 2 91 23 is_stmt 1 view .LVU23
	.loc 2 92 5 view .LVU24
	.loc 2 92 15 is_stmt 0 view .LVU25
	movq	%r9, %r8
	shrq	$58, %r8
	.loc 2 92 8 view .LVU26
	addq	24(%rdi), %r8
.LVL9:
	.loc 2 92 23 is_stmt 1 view .LVU27
	.loc 2 93 5 view .LVU28
	.loc 2 93 15 is_stmt 0 view .LVU29
	movq	%r8, %rdi
.LVL10:
	.loc 2 93 15 view .LVU30
	shrq	$58, %rdi
	.loc 2 93 8 view .LVU31
	addq	32(%rax), %rdi
.LVL11:
	.loc 2 93 23 is_stmt 1 view .LVU32
	.loc 2 94 5 view .LVU33
	.loc 2 94 15 is_stmt 0 view .LVU34
	movq	%rdi, %rsi
	shrq	$58, %rsi
	.loc 2 94 8 view .LVU35
	addq	40(%rax), %rsi
.LVL12:
	.loc 2 94 23 is_stmt 1 view .LVU36
	.loc 2 95 5 view .LVU37
	.loc 2 95 15 is_stmt 0 view .LVU38
	movq	%rsi, %r12
	shrq	$58, %r12
	.loc 2 95 8 view .LVU39
	addq	48(%rax), %r12
.LVL13:
	.loc 2 95 23 is_stmt 1 view .LVU40
	.loc 2 96 5 view .LVU41
	.loc 2 96 15 is_stmt 0 view .LVU42
	movq	%r12, %rdx
	shrq	$58, %rdx
	.loc 2 96 8 view .LVU43
	addq	56(%rax), %rdx
	movq	%rdx, %rbp
.LVL14:
	.loc 2 96 23 is_stmt 1 view .LVU44
	.loc 2 97 5 view .LVU45
	.loc 2 97 23 view .LVU46
	.loc 2 99 5 view .LVU47
	.loc 2 90 26 is_stmt 0 view .LVU48
	movabsq	$288230376151711743, %rdx
.LVL15:
	.loc 2 90 26 view .LVU49
	andq	%rdx, %rcx
.LVL16:
	.loc 2 91 26 view .LVU50
	andq	%rdx, %r10
.LVL17:
	.loc 2 92 26 view .LVU51
	andq	%rdx, %r9
.LVL18:
	.loc 2 93 26 view .LVU52
	andq	%rdx, %r8
.LVL19:
	.loc 2 90 26 view .LVU53
	movq	%rcx, (%rax)
	.loc 2 99 19 is_stmt 1 view .LVU54
	.loc 2 96 26 is_stmt 0 view .LVU55
	movq	%r12, %rcx
.LVL20:
	.loc 2 94 26 view .LVU56
	andq	%rdx, %rdi
.LVL21:
	.loc 2 95 26 view .LVU57
	andq	%rdx, %rsi
.LVL22:
	.loc 2 96 26 view .LVU58
	andq	%rdx, %rcx
.LVL23:
	.loc 2 97 26 view .LVU59
	andq	%rbp, %rdx
.LVL24:
	.loc 2 91 26 view .LVU60
	movq	%r10, 8(%rax)
	.loc 2 99 33 is_stmt 1 view .LVU61
	.loc 2 97 26 is_stmt 0 view .LVU62
	movq	%rdx, 56(%rax)
	.loc 2 97 15 view .LVU63
	movq	%rbp, %rdx
.LVL25:
	.loc 2 97 15 view .LVU64
	shrq	$58, %rdx
	.loc 2 92 26 view .LVU65
	movq	%r9, 16(%rax)
	.loc 2 99 47 is_stmt 1 view .LVU66
	.loc 2 97 8 is_stmt 0 view .LVU67
	addq	%rbx, %rdx
.LVL26:
	.loc 2 93 26 view .LVU68
	movq	%r8, 24(%rax)
	.loc 2 99 61 is_stmt 1 view .LVU69
.LBE6:
.LBE10:
	.loc 1 3 49 is_stmt 0 view .LVU70
	popq	%rbx
	.cfi_def_cfa_offset 24
.LBB11:
.LBB7:
	.loc 2 94 26 view .LVU71
	movq	%rdi, 32(%rax)
	.loc 2 100 5 is_stmt 1 view .LVU72
.LBE7:
.LBE11:
	.loc 1 3 49 is_stmt 0 view .LVU73
	popq	%rbp
	.cfi_def_cfa_offset 16
.LBB12:
.LBB8:
	.loc 2 95 26 view .LVU74
	movq	%rsi, 40(%rax)
	.loc 2 100 19 is_stmt 1 view .LVU75
.LBE8:
.LBE12:
	.loc 1 3 49 is_stmt 0 view .LVU76
	popq	%r12
	.cfi_def_cfa_offset 8
.LBB13:
.LBB9:
	.loc 2 96 26 view .LVU77
	movq	%rcx, 48(%rax)
	.loc 2 100 33 is_stmt 1 view .LVU78
	.loc 2 100 47 view .LVU79
	.loc 2 97 8 is_stmt 0 view .LVU80
	movq	%rdx, 64(%rax)
.LVL27:
	.loc 2 97 8 view .LVU81
.LBE9:
.LBE13:
	.loc 1 3 49 view .LVU82
	ret
	.cfi_endproc
.LFE145:
	.size	w, .-w
.Letext0:
	.file 3 "/usr/include/x86_64-linux-gnu/bits/types.h"
	.file 4 "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h"
	.file 5 "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h"
	.file 6 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/util.h"
	.file 7 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h"
	.file 8 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64.h"
	.file 9 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h"
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.long	0x3b3
	.value	0x5
	.byte	0x1
	.byte	0x8
	.long	.Ldebug_abbrev0
	.uleb128 0xe
	.long	.LASF27
	.byte	0x1d
	.long	.LASF0
	.long	.LASF1
	.quad	.Ltext0
	.quad	.Letext0-.Ltext0
	.long	.Ldebug_line0
	.uleb128 0x1
	.byte	0x8
	.byte	0x7
	.long	.LASF2
	.uleb128 0x1
	.byte	0x2
	.byte	0x7
	.long	.LASF3
	.uleb128 0xf
	.byte	0x4
	.byte	0x5
	.string	"int"
	.uleb128 0x5
	.long	0x4f
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.long	.LASF4
	.uleb128 0x6
	.long	0x48
	.uleb128 0x1
	.byte	0x8
	.byte	0x5
	.long	.LASF5
	.uleb128 0x1
	.byte	0x8
	.byte	0x5
	.long	.LASF6
	.uleb128 0x1
	.byte	0x1
	.byte	0x8
	.long	.LASF7
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.long	.LASF8
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.long	.LASF9
	.uleb128 0x1
	.byte	0x2
	.byte	0x5
	.long	.LASF10
	.uleb128 0x4
	.long	.LASF11
	.byte	0x3
	.byte	0x2c
	.byte	0x19
	.long	0x54
	.uleb128 0x4
	.long	.LASF12
	.byte	0x3
	.byte	0x2d
	.byte	0x1b
	.long	0x2e
	.uleb128 0x10
	.byte	0x8
	.uleb128 0x4
	.long	.LASF13
	.byte	0x4
	.byte	0x1b
	.byte	0x13
	.long	0x7e
	.uleb128 0x1
	.byte	0x8
	.byte	0x7
	.long	.LASF14
	.uleb128 0x5
	.long	0xb0
	.uleb128 0x11
	.uleb128 0x4
	.long	.LASF15
	.byte	0x5
	.byte	0x1b
	.byte	0x14
	.long	0x8a
	.uleb128 0x7
	.byte	0x10
	.byte	0x6
	.byte	0x63
	.long	0xde
	.uleb128 0x8
	.string	"fn"
	.byte	0x6
	.byte	0x64
	.byte	0xc
	.long	0xee
	.uleb128 0x9
	.long	.LASF16
	.byte	0x6
	.byte	0x65
	.byte	0x11
	.long	0xab
	.byte	0x8
	.byte	0
	.uleb128 0x12
	.long	0xee
	.uleb128 0xa
	.long	0x43
	.uleb128 0xa
	.long	0x96
	.byte	0
	.uleb128 0x5
	.long	0xde
	.uleb128 0x4
	.long	.LASF17
	.byte	0x6
	.byte	0x66
	.byte	0x3
	.long	0xbd
	.uleb128 0x6
	.long	0xf3
	.uleb128 0xb
	.long	.LASF18
	.byte	0x7c
	.long	0xff
	.uleb128 0xb
	.long	.LASF19
	.byte	0x81
	.long	0xff
	.uleb128 0x7
	.byte	0x48
	.byte	0x7
	.byte	0x10
	.long	0x12b
	.uleb128 0x8
	.string	"n"
	.byte	0x7
	.byte	0x11
	.byte	0xe
	.long	0x12b
	.byte	0
	.uleb128 0xc
	.long	0xb1
	.long	0x13a
	.uleb128 0xd
	.long	0x2e
	.byte	0
	.uleb128 0x4
	.long	.LASF20
	.byte	0x7
	.byte	0x13
	.byte	0x3
	.long	0x118
	.uleb128 0x6
	.long	0x13a
	.uleb128 0x13
	.long	.LASF25
	.byte	0x9
	.byte	0x2f
	.byte	0x16
	.long	0x146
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
	.byte	0x48
	.byte	0x8
	.byte	0x14
	.long	0x1b3
	.uleb128 0x8
	.string	"v"
	.byte	0x8
	.byte	0x15
	.byte	0xd
	.long	0x1b3
	.byte	0
	.uleb128 0xc
	.long	0x98
	.long	0x1c2
	.uleb128 0xd
	.long	0x2e
	.byte	0
	.uleb128 0x4
	.long	.LASF21
	.byte	0x8
	.byte	0x16
	.byte	0x3
	.long	0x1a0
	.uleb128 0x7
	.byte	0x50
	.byte	0x8
	.byte	0x18
	.long	0x1f1
	.uleb128 0x9
	.long	.LASF22
	.byte	0x8
	.byte	0x1b
	.byte	0x1c
	.long	0x1c2
	.byte	0
	.uleb128 0x9
	.long	.LASF23
	.byte	0x8
	.byte	0x1e
	.byte	0xe
	.long	0xb1
	.byte	0x48
	.byte	0
	.uleb128 0x4
	.long	.LASF24
	.byte	0x8
	.byte	0x1f
	.byte	0x3
	.long	0x1ce
	.uleb128 0x6
	.long	0x1f1
	.uleb128 0x14
	.long	.LASF26
	.byte	0x2
	.value	0x191
	.byte	0x24
	.long	0x1fd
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
	.uleb128 0x15
	.string	"w"
	.byte	0x1
	.byte	0x3
	.byte	0x6
	.quad	.LFB145
	.quad	.LFE145-.LFB145
	.uleb128 0x1
	.byte	0x9c
	.long	0x33a
	.uleb128 0x16
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.long	0x33a
	.long	.LLST0
	.long	.LVUS0
	.uleb128 0x17
	.long	0x33f
	.quad	.LBI4
	.byte	.LVU3
	.long	.LLRL1
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x18
	.long	0x348
	.long	.LLST2
	.long	.LVUS2
	.uleb128 0x19
	.long	.LLRL1
	.uleb128 0x2
	.long	0x352
	.long	.LLST3
	.long	.LVUS3
	.uleb128 0x2
	.long	0x35c
	.long	.LLST4
	.long	.LVUS4
	.uleb128 0x2
	.long	0x366
	.long	.LLST5
	.long	.LVUS5
	.uleb128 0x2
	.long	0x370
	.long	.LLST6
	.long	.LVUS6
	.uleb128 0x2
	.long	0x37a
	.long	.LLST7
	.long	.LVUS7
	.uleb128 0x2
	.long	0x384
	.long	.LLST8
	.long	.LVUS8
	.uleb128 0x2
	.long	0x38e
	.long	.LLST9
	.long	.LVUS9
	.uleb128 0x2
	.long	0x398
	.long	.LLST10
	.long	.LVUS10
	.uleb128 0x2
	.long	0x3a2
	.long	.LLST11
	.long	.LVUS11
	.uleb128 0x2
	.long	0x3ac
	.long	.LLST12
	.long	.LVUS12
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x5
	.long	0x13a
	.uleb128 0x1a
	.long	.LASF28
	.byte	0x2
	.byte	0x54
	.byte	0xd
	.byte	0x1
	.uleb128 0x1b
	.string	"r"
	.byte	0x2
	.byte	0x54
	.byte	0x32
	.long	0x33a
	.uleb128 0x3
	.string	"t0"
	.byte	0x55
	.byte	0xe
	.long	0xb1
	.uleb128 0x3
	.string	"t1"
	.byte	0x55
	.byte	0x1c
	.long	0xb1
	.uleb128 0x3
	.string	"t2"
	.byte	0x55
	.byte	0x2a
	.long	0xb1
	.uleb128 0x3
	.string	"t3"
	.byte	0x55
	.byte	0x38
	.long	0xb1
	.uleb128 0x3
	.string	"t4"
	.byte	0x55
	.byte	0x46
	.long	0xb1
	.uleb128 0x3
	.string	"t5"
	.byte	0x56
	.byte	0xe
	.long	0xb1
	.uleb128 0x3
	.string	"t6"
	.byte	0x56
	.byte	0x1c
	.long	0xb1
	.uleb128 0x3
	.string	"t7"
	.byte	0x56
	.byte	0x2a
	.long	0xb1
	.uleb128 0x3
	.string	"t8"
	.byte	0x56
	.byte	0x38
	.long	0xb1
	.uleb128 0x3
	.string	"x"
	.byte	0x57
	.byte	0xe
	.long	0xb1
	.byte	0
	.byte	0
	.section	.debug_abbrev,"",@progbits
.Ldebug_abbrev0:
	.uleb128 0x1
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
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0x21
	.sleb128 2
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x4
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
	.uleb128 0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0x21
	.sleb128 8
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x6
	.uleb128 0x26
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x7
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
	.uleb128 0x8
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
	.uleb128 0x21
	.sleb128 0
	.byte	0
	.byte	0
	.uleb128 0x9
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
	.uleb128 0xa
	.uleb128 0x5
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xb
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0x21
	.sleb128 6
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0x21
	.sleb128 33
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xc
	.uleb128 0x1
	.byte	0x1
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xd
	.uleb128 0x21
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x2f
	.uleb128 0x21
	.sleb128 8
	.byte	0
	.byte	0
	.uleb128 0xe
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
	.uleb128 0xf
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
	.uleb128 0x10
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x11
	.uleb128 0x26
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x12
	.uleb128 0x15
	.byte	0x1
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x1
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
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x14
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x15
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
	.uleb128 0x16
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
	.uleb128 0x2
	.uleb128 0x17
	.uleb128 0x2137
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x17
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
	.uleb128 0x18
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
	.uleb128 0x19
	.uleb128 0xb
	.byte	0x1
	.uleb128 0x55
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x1a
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
	.uleb128 0x1b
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
	.uleb128 .LVU30
	.uleb128 .LVU30
	.uleb128 0
.LLST0:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL10-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL10-.Ltext0
	.uleb128 .LFE145-.Ltext0
	.uleb128 0x1
	.byte	0x50
	.byte	0
.LVUS2:
	.uleb128 .LVU3
	.uleb128 .LVU30
	.uleb128 .LVU30
	.uleb128 .LVU81
.LLST2:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL10-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL10-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x50
	.byte	0
.LVUS3:
	.uleb128 .LVU5
	.uleb128 .LVU8
	.uleb128 .LVU16
	.uleb128 .LVU20
	.uleb128 .LVU20
	.uleb128 .LVU50
	.uleb128 .LVU50
	.uleb128 .LVU56
	.uleb128 .LVU56
	.uleb128 .LVU81
.LLST3:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 0
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0xe
	.byte	0x72
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL16-.Ltext0
	.uleb128 .LVL20-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0x4
	.uleb128 .LVL20-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x2
	.byte	0x70
	.sleb128 0
	.byte	0
.LVUS4:
	.uleb128 .LVU5
	.uleb128 .LVU8
	.uleb128 .LVU19
	.uleb128 .LVU24
	.uleb128 .LVU24
	.uleb128 .LVU51
	.uleb128 .LVU51
	.uleb128 .LVU81
.LLST4:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 8
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x1
	.byte	0x5a
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL17-.Ltext0
	.uleb128 0xe
	.byte	0x7a
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL17-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x5a
	.byte	0
.LVUS5:
	.uleb128 .LVU5
	.uleb128 .LVU8
	.uleb128 .LVU23
	.uleb128 .LVU28
	.uleb128 .LVU28
	.uleb128 .LVU52
	.uleb128 .LVU52
	.uleb128 .LVU81
.LLST5:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 16
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x1
	.byte	0x59
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL18-.Ltext0
	.uleb128 0xe
	.byte	0x79
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL18-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x59
	.byte	0
.LVUS6:
	.uleb128 .LVU5
	.uleb128 .LVU8
	.uleb128 .LVU27
	.uleb128 .LVU33
	.uleb128 .LVU33
	.uleb128 .LVU53
	.uleb128 .LVU53
	.uleb128 .LVU81
.LLST6:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 24
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL11-.Ltext0
	.uleb128 0x1
	.byte	0x58
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0xe
	.byte	0x78
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL19-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x58
	.byte	0
.LVUS7:
	.uleb128 .LVU5
	.uleb128 .LVU8
	.uleb128 .LVU32
	.uleb128 .LVU37
	.uleb128 .LVU37
	.uleb128 .LVU57
	.uleb128 .LVU57
	.uleb128 .LVU81
.LLST7:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 32
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL21-.Ltext0
	.uleb128 0xe
	.byte	0x75
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL21-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0
.LVUS8:
	.uleb128 .LVU6
	.uleb128 .LVU8
	.uleb128 .LVU36
	.uleb128 .LVU41
	.uleb128 .LVU41
	.uleb128 .LVU58
	.uleb128 .LVU58
	.uleb128 .LVU81
.LLST8:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 40
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL13-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0x4
	.uleb128 .LVL13-.Ltext0
	.uleb128 .LVL22-.Ltext0
	.uleb128 0xe
	.byte	0x74
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL22-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0
.LVUS9:
	.uleb128 .LVU6
	.uleb128 .LVU8
	.uleb128 .LVU40
	.uleb128 .LVU45
	.uleb128 .LVU45
	.uleb128 .LVU59
	.uleb128 .LVU59
	.uleb128 .LVU81
.LLST9:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 48
	.byte	0x4
	.uleb128 .LVL13-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x1
	.byte	0x5c
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0xe
	.byte	0x7c
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL23-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0
.LVUS10:
	.uleb128 .LVU6
	.uleb128 .LVU8
	.uleb128 .LVU44
	.uleb128 .LVU47
	.uleb128 .LVU47
	.uleb128 .LVU49
	.uleb128 .LVU49
	.uleb128 .LVU60
	.uleb128 .LVU60
	.uleb128 .LVU64
	.uleb128 .LVU64
	.uleb128 .LVU81
.LLST10:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 56
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0xe
	.byte	0x71
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL15-.Ltext0
	.uleb128 .LVL24-.Ltext0
	.uleb128 0xe
	.byte	0x76
	.sleb128 0
	.byte	0x10
	.uleb128 0x3ffffffffffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL24-.Ltext0
	.uleb128 .LVL25-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0x4
	.uleb128 .LVL25-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x2
	.byte	0x70
	.sleb128 56
	.byte	0
.LVUS11:
	.uleb128 .LVU10
	.uleb128 .LVU13
	.uleb128 .LVU13
	.uleb128 .LVU46
	.uleb128 .LVU46
	.uleb128 .LVU49
	.uleb128 .LVU49
	.uleb128 .LVU68
	.uleb128 .LVU68
	.uleb128 .LVU81
.LLST11:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0x9
	.byte	0x71
	.sleb128 0
	.byte	0x8
	.byte	0x3a
	.byte	0x25
	.byte	0x73
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL15-.Ltext0
	.uleb128 .LVL26-.Ltext0
	.uleb128 0x9
	.byte	0x76
	.sleb128 0
	.byte	0x8
	.byte	0x3a
	.byte	0x25
	.byte	0x73
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL26-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0
.LVUS12:
	.uleb128 .LVU11
	.uleb128 .LVU15
	.uleb128 .LVU15
	.uleb128 .LVU16
	.uleb128 .LVU16
	.uleb128 .LVU30
	.uleb128 .LVU30
	.uleb128 .LVU81
.LLST12:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL5-.Ltext0
	.uleb128 0x6
	.byte	0x72
	.sleb128 0
	.byte	0x8
	.byte	0x39
	.byte	0x25
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL5-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL10-.Ltext0
	.uleb128 0x8
	.byte	0x75
	.sleb128 64
	.byte	0x6
	.byte	0x8
	.byte	0x39
	.byte	0x25
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL10-.Ltext0
	.uleb128 .LVL27-.Ltext0
	.uleb128 0x8
	.byte	0x70
	.sleb128 64
	.byte	0x6
	.byte	0x8
	.byte	0x39
	.byte	0x25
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
.LLRL1:
	.byte	0x4
	.uleb128 .LBB4-.Ltext0
	.uleb128 .LBE4-.Ltext0
	.byte	0x4
	.uleb128 .LBB10-.Ltext0
	.uleb128 .LBE10-.Ltext0
	.byte	0x4
	.uleb128 .LBB11-.Ltext0
	.uleb128 .LBE11-.Ltext0
	.byte	0x4
	.uleb128 .LBB12-.Ltext0
	.uleb128 .LBE12-.Ltext0
	.byte	0x4
	.uleb128 .LBB13-.Ltext0
	.uleb128 .LBE13-.Ltext0
	.byte	0
.Ldebug_ranges3:
	.section	.debug_line,"",@progbits
.Ldebug_line0:
	.section	.debug_str,"MS",@progbits,1
.LASF26:
	.string	"p521_const_modinfo_fe"
.LASF13:
	.string	"int64_t"
.LASF18:
	.string	"default_illegal_callback"
.LASF22:
	.string	"modulus"
.LASF27:
	.string	"GNU C17 13.3.0 -mtune=generic -march=x86-64 -g -O2 -fasynchronous-unwind-tables -fstack-protector-strong -fstack-clash-protection -fcf-protection"
.LASF15:
	.string	"uint64_t"
.LASF16:
	.string	"data"
.LASF25:
	.string	"p521_fe_one"
.LASF23:
	.string	"modulus_inv62"
.LASF24:
	.string	"p521_modinv64_modinfo"
.LASF2:
	.string	"long unsigned int"
.LASF3:
	.string	"short unsigned int"
.LASF20:
	.string	"p521_fe"
.LASF7:
	.string	"unsigned char"
.LASF11:
	.string	"__int64_t"
.LASF28:
	.string	"p521_fe_impl_normalize_weak"
.LASF8:
	.string	"unsigned int"
.LASF14:
	.string	"long long unsigned int"
.LASF19:
	.string	"default_error_callback"
.LASF6:
	.string	"long long int"
.LASF4:
	.string	"char"
.LASF21:
	.string	"p521_modinv64_signed62"
.LASF10:
	.string	"short int"
.LASF12:
	.string	"__uint64_t"
.LASF5:
	.string	"long int"
.LASF17:
	.string	"secp256k1_callback"
.LASF9:
	.string	"signed char"
	.section	.debug_line_str,"MS",@progbits,1
.LASF0:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/nw.c"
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
