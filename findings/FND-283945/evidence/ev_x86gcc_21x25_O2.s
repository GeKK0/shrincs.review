	.file	"half.c"
	.text
.Ltext0:
	.file 0 "/home/marian/.hermes/cache/scratch/w1502" "/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
	.p2align 4
	.globl	w
	.type	w, @function
w:
.LVL0:
.LFB142:
	.file 1 "/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
	.loc 1 3 20 view -0
	.cfi_startproc
	.loc 1 3 20 is_stmt 0 view .LVU1
	endbr64
	.loc 1 3 22 is_stmt 1 view .LVU2
.LVL1:
.LBB4:
.LBI4:
	.file 2 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h"
	.loc 2 443 13 view .LVU3
.LBB5:
	.loc 2 444 5 view .LVU4
	.loc 2 445 5 view .LVU5
	.loc 2 446 5 view .LVU6
	.loc 2 446 26 is_stmt 0 view .LVU7
	movq	(%rdi), %rax
	.loc 2 448 19 view .LVU8
	movdqu	56(%rdi), %xmm5
	.loc 2 447 14 view .LVU9
	movabsq	$288230376151711743, %rdx
	.loc 2 448 19 view .LVU10
	movdqu	24(%rdi), %xmm2
	.loc 2 452 37 view .LVU11
	movdqa	.LC1(%rip), %xmm6
	.loc 2 446 26 view .LVU12
	andl	$1, %eax
	.loc 2 448 8 view .LVU13
	movdqu	32(%rdi), %xmm3
	movdqu	48(%rdi), %xmm4
	.loc 2 446 14 view .LVU14
	negq	%rax
	.loc 2 448 8 view .LVU15
	movdqu	(%rdi), %xmm7
	.loc 2 447 14 view .LVU16
	movq	%rax, %xmm1
	andq	%rax, %rdx
	punpcklqdq	%xmm1, %xmm1
	pand	.LC0(%rip), %xmm1
	movq	%rdx, %xmm0
	punpcklqdq	%xmm0, %xmm0
	.loc 2 448 19 view .LVU17
	paddq	%xmm1, %xmm5
.LVL2:
	.loc 2 447 5 is_stmt 1 view .LVU18
	.loc 2 448 8 is_stmt 0 view .LVU19
	movdqu	16(%rdi), %xmm1
	.loc 2 448 19 view .LVU20
	paddq	%xmm0, %xmm2
	.loc 2 452 37 view .LVU21
	psllq	$57, %xmm2
	.loc 2 448 8 view .LVU22
	paddq	%xmm0, %xmm3
	paddq	%xmm0, %xmm4
	paddq	%xmm0, %xmm1
	.loc 2 452 19 view .LVU23
	psrlq	$1, %xmm3
	.loc 2 452 37 view .LVU24
	pand	%xmm6, %xmm2
	.loc 2 452 19 view .LVU25
	psrlq	$1, %xmm1
	psrlq	$1, %xmm4
	.loc 2 452 25 view .LVU26
	paddq	%xmm1, %xmm2
	.loc 2 448 19 view .LVU27
	movdqu	40(%rdi), %xmm1
	paddq	%xmm0, %xmm1
	.loc 2 452 37 view .LVU28
	psllq	$57, %xmm1
	pand	%xmm6, %xmm1
	.loc 2 452 25 view .LVU29
	paddq	%xmm3, %xmm1
	.loc 2 452 37 view .LVU30
	movdqa	%xmm5, %xmm3
	psllq	$57, %xmm3
	.loc 2 460 19 view .LVU31
	psrldq	$8, %xmm5
	.loc 2 452 13 view .LVU32
	movups	%xmm1, 32(%rdi)
.LVL3:
	.loc 2 452 37 view .LVU33
	pand	%xmm6, %xmm3
	.loc 2 460 19 view .LVU34
	psrlq	$1, %xmm5
	.loc 2 452 25 view .LVU35
	paddq	%xmm3, %xmm4
.LVL4:
	.loc 2 448 5 is_stmt 1 view .LVU36
	.loc 2 448 16 view .LVU37
	.loc 2 448 27 view .LVU38
	.loc 2 448 38 view .LVU39
	.loc 2 449 5 view .LVU40
	.loc 2 449 16 view .LVU41
	.loc 2 449 27 view .LVU42
	.loc 2 449 38 view .LVU43
	.loc 2 450 5 view .LVU44
	.loc 2 451 32 view .LVU45
	.loc 2 452 5 view .LVU46
	.loc 2 453 5 view .LVU47
	.loc 2 454 5 view .LVU48
	.loc 2 455 5 view .LVU49
	.loc 2 456 5 view .LVU50
	.loc 2 457 5 view .LVU51
	.loc 2 458 5 view .LVU52
	.loc 2 459 5 view .LVU53
	.loc 2 448 19 is_stmt 0 view .LVU54
	movdqu	8(%rdi), %xmm3
	.loc 2 460 19 view .LVU55
	movq	%xmm5, 64(%rdi)
.LVL5:
	.loc 2 452 13 view .LVU56
	movups	%xmm2, 16(%rdi)
.LVL6:
	.loc 2 448 19 view .LVU57
	paddq	%xmm0, %xmm3
	.loc 2 448 8 view .LVU58
	paddq	%xmm7, %xmm0
	.loc 2 452 13 view .LVU59
	movups	%xmm4, 48(%rdi)
.LVL7:
	.loc 2 460 5 is_stmt 1 view .LVU60
	.loc 2 452 37 is_stmt 0 view .LVU61
	psllq	$57, %xmm3
	.loc 2 452 19 view .LVU62
	psrlq	$1, %xmm0
	.loc 2 452 37 view .LVU63
	pand	%xmm6, %xmm3
	.loc 2 452 25 view .LVU64
	paddq	%xmm3, %xmm0
	.loc 2 452 13 view .LVU65
	movups	%xmm0, (%rdi)
.LBE5:
.LBE4:
	.loc 1 3 39 view .LVU66
	ret
	.cfi_endproc
.LFE142:
	.size	w, .-w
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	288230376151711743
	.quad	144115188075855871
	.align 16
.LC1:
	.quad	144115188075855872
	.quad	144115188075855872
	.text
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
	.long	0x3e9
	.value	0x5
	.byte	0x1
	.byte	0x8
	.long	.Ldebug_abbrev0
	.uleb128 0xe
	.long	.LASF30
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
	.long	.LASF27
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
	.uleb128 0x1
	.byte	0x10
	.byte	0x7
	.long	.LASF21
	.uleb128 0x1
	.byte	0x10
	.byte	0x5
	.long	.LASF22
	.uleb128 0x7
	.byte	0x48
	.byte	0x8
	.byte	0x14
	.long	0x1c1
	.uleb128 0x8
	.string	"v"
	.byte	0x8
	.byte	0x15
	.byte	0xd
	.long	0x1c1
	.byte	0
	.uleb128 0xc
	.long	0x98
	.long	0x1d0
	.uleb128 0xd
	.long	0x2e
	.byte	0
	.uleb128 0x4
	.long	.LASF23
	.byte	0x8
	.byte	0x16
	.byte	0x3
	.long	0x1ae
	.uleb128 0x7
	.byte	0x50
	.byte	0x8
	.byte	0x18
	.long	0x1ff
	.uleb128 0x9
	.long	.LASF24
	.byte	0x8
	.byte	0x1b
	.byte	0x1c
	.long	0x1d0
	.byte	0
	.uleb128 0x9
	.long	.LASF25
	.byte	0x8
	.byte	0x1e
	.byte	0xe
	.long	0xb1
	.byte	0x48
	.byte	0
	.uleb128 0x4
	.long	.LASF26
	.byte	0x8
	.byte	0x1f
	.byte	0x3
	.long	0x1dc
	.uleb128 0x6
	.long	0x1ff
	.uleb128 0x14
	.long	.LASF28
	.byte	0x2
	.value	0x191
	.byte	0x24
	.long	0x20b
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
	.quad	.LFB142
	.quad	.LFE142-.LFB142
	.uleb128 0x1
	.byte	0x9c
	.long	0x355
	.uleb128 0x16
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.long	0x355
	.uleb128 0x1
	.byte	0x55
	.uleb128 0x17
	.long	0x35a
	.quad	.LBI4
	.byte	.LVU3
	.quad	.LBB4
	.quad	.LBE4-.LBB4
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x18
	.long	0x364
	.long	.LLST0
	.long	.LVUS0
	.uleb128 0x2
	.long	0x36f
	.long	.LLST1
	.long	.LVUS1
	.uleb128 0x2
	.long	0x37a
	.long	.LLST2
	.long	.LVUS2
	.uleb128 0x2
	.long	0x385
	.long	.LLST3
	.long	.LVUS3
	.uleb128 0x2
	.long	0x390
	.long	.LLST4
	.long	.LVUS4
	.uleb128 0x2
	.long	0x39b
	.long	.LLST5
	.long	.LVUS5
	.uleb128 0x2
	.long	0x3a6
	.long	.LLST6
	.long	.LVUS6
	.uleb128 0x2
	.long	0x3b1
	.long	.LLST7
	.long	.LVUS7
	.uleb128 0x2
	.long	0x3bc
	.long	.LLST8
	.long	.LVUS8
	.uleb128 0x2
	.long	0x3c7
	.long	.LLST9
	.long	.LVUS9
	.uleb128 0x2
	.long	0x3d2
	.long	.LLST10
	.long	.LVUS10
	.uleb128 0x2
	.long	0x3df
	.long	.LLST11
	.long	.LVUS11
	.byte	0
	.byte	0
	.uleb128 0x5
	.long	0x13a
	.uleb128 0x19
	.long	.LASF31
	.byte	0x2
	.value	0x1bb
	.byte	0xd
	.byte	0x1
	.uleb128 0x1a
	.string	"r"
	.byte	0x2
	.value	0x1bb
	.byte	0x28
	.long	0x355
	.uleb128 0x3
	.string	"t0"
	.value	0x1bc
	.byte	0xe
	.long	0xb1
	.uleb128 0x3
	.string	"t1"
	.value	0x1bc
	.byte	0x1c
	.long	0xb1
	.uleb128 0x3
	.string	"t2"
	.value	0x1bc
	.byte	0x2a
	.long	0xb1
	.uleb128 0x3
	.string	"t3"
	.value	0x1bc
	.byte	0x38
	.long	0xb1
	.uleb128 0x3
	.string	"t4"
	.value	0x1bc
	.byte	0x46
	.long	0xb1
	.uleb128 0x3
	.string	"t5"
	.value	0x1bd
	.byte	0xe
	.long	0xb1
	.uleb128 0x3
	.string	"t6"
	.value	0x1bd
	.byte	0x1c
	.long	0xb1
	.uleb128 0x3
	.string	"t7"
	.value	0x1bd
	.byte	0x2a
	.long	0xb1
	.uleb128 0x3
	.string	"t8"
	.value	0x1bd
	.byte	0x38
	.long	0xb1
	.uleb128 0x1b
	.long	.LASF29
	.byte	0x2
	.value	0x1be
	.byte	0xe
	.long	0xb1
	.uleb128 0x3
	.string	"one"
	.value	0x1bf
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
	.uleb128 0x5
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
	.uleb128 0x18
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
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x7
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
	.byte	0
	.byte	0
	.uleb128 0x1a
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
	.uleb128 0x1b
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
	.uleb128 .LVU3
	.uleb128 .LVU61
.LLST0:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0
.LVUS1:
	.uleb128 .LVU5
	.uleb128 .LVU37
	.uleb128 .LVU37
	.uleb128 .LVU61
.LLST1:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 0
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x7
	.byte	0x75
	.sleb128 0
	.byte	0x6
	.byte	0x71
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS2:
	.uleb128 .LVU5
	.uleb128 .LVU38
	.uleb128 .LVU38
	.uleb128 .LVU61
.LLST2:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 8
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x7
	.byte	0x75
	.sleb128 8
	.byte	0x6
	.byte	0x71
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS3:
	.uleb128 .LVU5
	.uleb128 .LVU39
	.uleb128 .LVU39
	.uleb128 .LVU57
.LLST3:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 16
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x7
	.byte	0x75
	.sleb128 16
	.byte	0x6
	.byte	0x71
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS4:
	.uleb128 .LVU5
	.uleb128 .LVU40
	.uleb128 .LVU40
	.uleb128 .LVU57
.LLST4:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 24
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x7
	.byte	0x75
	.sleb128 24
	.byte	0x6
	.byte	0x71
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS5:
	.uleb128 .LVU5
	.uleb128 .LVU33
.LLST5:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL3-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 32
	.byte	0
.LVUS6:
	.uleb128 .LVU6
	.uleb128 .LVU33
.LLST6:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL3-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 40
	.byte	0
.LVUS7:
	.uleb128 .LVU6
	.uleb128 .LVU43
	.uleb128 .LVU43
	.uleb128 .LVU60
.LLST7:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 48
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x7
	.byte	0x75
	.sleb128 48
	.byte	0x6
	.byte	0x71
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS8:
	.uleb128 .LVU6
	.uleb128 .LVU44
	.uleb128 .LVU44
	.uleb128 .LVU60
.LLST8:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x2
	.byte	0x75
	.sleb128 56
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x7
	.byte	0x75
	.sleb128 56
	.byte	0x6
	.byte	0x71
	.sleb128 0
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS9:
	.uleb128 .LVU6
	.uleb128 .LVU45
	.uleb128 .LVU45
	.uleb128 .LVU56
.LLST9:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x3
	.byte	0x75
	.sleb128 64
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL5-.Ltext0
	.uleb128 0x13
	.byte	0x70
	.sleb128 0
	.byte	0x10
	.uleb128 0x1ffffffffffffff
	.byte	0x1a
	.byte	0x75
	.sleb128 64
	.byte	0x6
	.byte	0x22
	.byte	0x9f
	.byte	0
.LVUS10:
	.uleb128 .LVU18
	.uleb128 .LVU61
.LLST10:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x1
	.byte	0x50
	.byte	0
.LVUS11:
	.uleb128 .LVU36
	.uleb128 .LVU61
.LLST11:
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x1
	.byte	0x51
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
	.section	.debug_line,"",@progbits
.Ldebug_line0:
	.section	.debug_str,"MS",@progbits,1
.LASF28:
	.string	"p521_const_modinfo_fe"
.LASF21:
	.string	"__int128 unsigned"
.LASF18:
	.string	"default_illegal_callback"
.LASF24:
	.string	"modulus"
.LASF30:
	.string	"GNU C17 13.3.0 -mtune=generic -march=x86-64 -g -O2 -fasynchronous-unwind-tables -fstack-protector-strong -fstack-clash-protection -fcf-protection"
.LASF15:
	.string	"uint64_t"
.LASF16:
	.string	"data"
.LASF31:
	.string	"p521_fe_impl_half"
.LASF27:
	.string	"p521_fe_one"
.LASF25:
	.string	"modulus_inv62"
.LASF26:
	.string	"p521_modinv64_modinfo"
.LASF2:
	.string	"long unsigned int"
.LASF3:
	.string	"short unsigned int"
.LASF20:
	.string	"p521_fe"
.LASF22:
	.string	"__int128"
.LASF7:
	.string	"unsigned char"
.LASF11:
	.string	"__int64_t"
.LASF29:
	.string	"mask"
.LASF8:
	.string	"unsigned int"
.LASF14:
	.string	"long long unsigned int"
.LASF19:
	.string	"default_error_callback"
.LASF23:
	.string	"p521_modinv64_signed62"
.LASF13:
	.string	"int64_t"
.LASF6:
	.string	"long long int"
.LASF4:
	.string	"char"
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
.LASF1:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
.LASF0:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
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
