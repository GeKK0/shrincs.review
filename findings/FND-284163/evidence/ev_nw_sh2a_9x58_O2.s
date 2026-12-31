	.file	"nw.c"
	.text
	.text
.Ltext0:
	.cfi_sections	.debug_frame
	.file 1 "/home/marian/.hermes/cache/scratch/w1502/probe/nw.c"
	.align 1
	.align 2
	.global	_w
	.type	_w, @function
_w:
.LFB95:
	.loc 1 3 20
	.cfi_startproc
.LVL0:
	.loc 1 3 22
.LBB4:
.LBB5:
	.file 2 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h"
	.loc 2 85 5
.LBE5:
.LBE4:
	.loc 1 3 20 is_stmt 0
	mov.l	r8,@-r15
	.cfi_def_cfa_offset 4
	.cfi_offset 8, -4
.LBB10:
.LBB6:
	.loc 2 87 14
	mov	#-25,r8
.LBE6:
.LBE10:
	.loc 1 3 20
	mov.l	r9,@-r15
	.cfi_def_cfa_offset 8
	.cfi_offset 9, -8
.LBB11:
.LBB7:
	.loc 2 89 8
	clrt
.LBE7:
.LBE11:
	.loc 1 3 20
	mov.l	r10,@-r15
	.cfi_def_cfa_offset 12
	.cfi_offset 10, -12
	mov.l	r11,@-r15
	.cfi_def_cfa_offset 16
	.cfi_offset 11, -16
	mov.l	r12,@-r15
	.cfi_def_cfa_offset 20
	.cfi_offset 12, -20
.LBB12:
.LBB8:
	.loc 2 87 31
	mov.l	.L3,r1
	.loc 2 86 56
	mov.l	@(64,r4),r12
.LBE8:
.LBE12:
	.loc 1 3 20
	mov.l	r13,@-r15
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
	mov.l	r14,@-r15
	.cfi_def_cfa_offset 28
	.cfi_offset 14, -28
	add	#-20,r15
	.cfi_def_cfa_offset 48
.LBB13:
.LBB9:
	.loc 2 85 14
	mov.l	@(4,r4),r11
	.loc 2 87 31
	and	r12,r1
	.loc 2 85 14
	mov.l	@r4,r0
.LVL1:
	.loc 2 87 31
	mov.l	r1,@r15
	mov.l	@(68,r4),r1
	.loc 2 85 28
	mov.l	@(12,r4),r10
	mov.l	@(8,r4),r5
.LVL2:
	.loc 2 87 31
	mov.l	r1,@(4,r15)
	.loc 2 87 14
	mov	r12,r1
	shld	r8,r1
	.loc 2 85 42
	mov.l	@(20,r4),r9
	.loc 2 89 8
	addc	r11,r1
	.loc 2 85 42
	mov.l	@(16,r4),r6
.LVL3:
	.loc 2 87 14
	mov	#0,r8
	.loc 2 89 8
	mov.l	r1,@(8,r15)
	addc	r0,r8
	.loc 2 85 56
	mov.l	@(28,r4),r7
	.loc 2 90 15
	mov	#-26,r0
.LVL4:
	mov	r8,r1
	.loc 2 90 8
	clrt
	.loc 2 90 15
	shld	r0,r1
	.loc 2 90 8
	addc	r10,r1
	.loc 2 85 56
	mov.l	@(24,r4),r3
.LVL5:
	.loc 2 90 15
	mov	#0,r0
	.loc 2 90 8
	mov.l	r1,@(12,r15)
	addc	r5,r0
	.loc 2 85 70
	mov.l	@(36,r4),r2
.LVL6:
	.loc 2 86 5 is_stmt 1
	.loc 2 87 5
	.loc 2 87 28
	.loc 2 89 5
	.loc 2 90 5
	.loc 2 90 23
	.loc 2 91 5
	.loc 2 91 15 is_stmt 0
	mov	#-26,r5
	mov	r0,r1
.LVL7:
	.loc 2 91 8
	clrt
	.loc 2 91 15
	shld	r5,r1
	.loc 2 91 8
	addc	r9,r1
	.loc 2 91 15
	mov	#0,r5
	.loc 2 91 8
	mov.l	r1,@(16,r15)
	addc	r6,r5
.LVL8:
	.loc 2 91 23 is_stmt 1
	.loc 2 92 5
	.loc 2 92 15 is_stmt 0
	mov	#-26,r1
.LVL9:
	mov	r5,r14
	.loc 2 92 8
	clrt
	.loc 2 92 15
	shld	r1,r14
	.loc 2 92 8
	addc	r7,r14
	.loc 2 92 15
	mov	#0,r6
	.loc 2 92 8
	addc	r3,r6
.LVL10:
	.loc 2 92 23 is_stmt 1
	.loc 2 93 5
	.loc 2 93 15 is_stmt 0
	mov	r6,r13
	.loc 2 93 8
	clrt
	.loc 2 93 15
	shld	r1,r13
	.loc 2 93 8
	addc	r2,r13
	mov.l	@(32,r4),r2
.LVL11:
	.loc 2 93 15
	mov	#0,r7
	.loc 2 94 15
	mov	#0,r3
	.loc 2 93 8
	addc	r2,r7
.LVL12:
	.loc 2 93 23 is_stmt 1
	.loc 2 94 5
	.loc 2 94 8 is_stmt 0
	mov.l	@(40,r4),r2
	.loc 2 94 15
	mov	r7,r12
.LVL13:
	shld	r1,r12
	.loc 2 94 8
	mov.l	@(44,r4),r1
	clrt
	.loc 2 96 15
	mov	#0,r9
	.loc 2 94 8
	addc	r1,r12
	addc	r2,r3
.LVL14:
	.loc 2 94 23 is_stmt 1
	.loc 2 95 5
	.loc 2 95 15 is_stmt 0
	mov	#-26,r1
	mov	r3,r11
	shld	r1,r11
	.loc 2 95 8
	mov.l	@(52,r4),r1
	clrt
	.loc 2 95 15
	mov	#0,r2
	.loc 2 95 8
	addc	r1,r11
	mov.l	@(48,r4),r1
	addc	r1,r2
.LVL15:
	.loc 2 95 23 is_stmt 1
	.loc 2 96 5
	.loc 2 96 15 is_stmt 0
	mov	#-26,r1
	mov	r2,r10
	shld	r1,r10
	.loc 2 96 8
	mov.l	@(60,r4),r1
	clrt
	addc	r1,r10
	mov.l	@(56,r4),r1
	addc	r1,r9
.LVL16:
	.loc 2 96 23 is_stmt 1
	.loc 2 97 5
	.loc 2 97 23
	.loc 2 99 5
	.loc 2 90 26 is_stmt 0
	mov.l	.L4,r1
	.loc 2 97 8
	clrt
	.loc 2 90 26
	and	r1,r8
.LVL17:
	mov.l	r8,@r4
	.loc 2 91 26
	and	r1,r0
.LVL18:
	.loc 2 90 26
	mov.l	@(8,r15),r8
	.loc 2 95 26
	and	r1,r3
.LVL19:
	.loc 2 92 26
	and	r1,r5
.LVL20:
	.loc 2 93 26
	and	r1,r6
.LVL21:
	.loc 2 90 26
	mov.l	r8,@(4,r4)
	.loc 2 99 19 is_stmt 1
	.loc 2 94 26 is_stmt 0
	and	r1,r7
.LVL22:
	.loc 2 91 26
	mov.l	r0,@(8,r4)
	.loc 2 96 26
	and	r1,r2
.LVL23:
	.loc 2 91 26
	mov.l	@(12,r15),r0
	.loc 2 97 26
	and	r9,r1
	.loc 2 95 26
	mov.l	r3,@(40,r4)
	.loc 2 97 15
	mov	#-26,r8
	.loc 2 97 8
	mov.l	@r15,r3
	.loc 2 91 26
	mov.l	r0,@(12,r4)
	.loc 2 99 33 is_stmt 1
	.loc 2 97 8 is_stmt 0
	mov.l	@(4,r15),r0
	.loc 2 92 26
	mov.l	r5,@(16,r4)
	.loc 2 97 26
	mov.l	r1,@(56,r4)
	.loc 2 97 15
	mov	r9,r1
	.loc 2 92 26
	mov.l	@(16,r15),r5
	.loc 2 97 15
	shld	r8,r1
	.loc 2 97 8
	addc	r0,r1
	.loc 2 96 26
	mov.l	r2,@(48,r4)
	.loc 2 97 15
	mov	#0,r2
	.loc 2 93 26
	mov.l	r6,@(24,r4)
	.loc 2 97 8
	addc	r3,r2
	.loc 2 92 26
	mov.l	r5,@(20,r4)
	.loc 2 99 47 is_stmt 1
	.loc 2 93 26 is_stmt 0
	mov.l	r14,@(28,r4)
	.loc 2 99 61 is_stmt 1
	.loc 2 94 26 is_stmt 0
	mov.l	r7,@(32,r4)
	mov.l	r13,@(36,r4)
	.loc 2 100 5 is_stmt 1
	.loc 2 95 26 is_stmt 0
	mov.l	r12,@(44,r4)
	.loc 2 100 19 is_stmt 1
	.loc 2 96 26 is_stmt 0
	mov.l	r11,@(52,r4)
	.loc 2 100 33 is_stmt 1
	.loc 2 97 26 is_stmt 0
	mov.l	r10,@(60,r4)
	.loc 2 100 47 is_stmt 1
	.loc 2 100 55 is_stmt 0
	mov.l	r2,@(64,r4)
	mov.l	r1,@(68,r4)
.LVL24:
.LBE9:
.LBE13:
	.loc 1 3 49
	add	#20,r15
	.cfi_def_cfa_offset 28
	mov.l	@r15+,r14
	.cfi_restore 14
	.cfi_def_cfa_offset 24
	mov.l	@r15+,r13
	.cfi_restore 13
	.cfi_def_cfa_offset 20
	mov.l	@r15+,r12
	.cfi_restore 12
	.cfi_def_cfa_offset 16
	mov.l	@r15+,r11
	.cfi_restore 11
	.cfi_def_cfa_offset 12
	mov.l	@r15+,r10
	.cfi_restore 10
	.cfi_def_cfa_offset 8
	mov.l	@r15+,r9
	.cfi_restore 9
	.cfi_def_cfa_offset 4
	rts	
	mov.l	@r15+,r8
	.cfi_def_cfa_offset 0
	.cfi_restore 8
.L5:
	.align 2
.L3:
	.long	33554431
.L4:
	.long	67108863
	.cfi_endproc
.LFE95:
	.size	_w, .-_w
.Letext0:
	.file 3 "/usr/sh-elf/include/machine/_default_types.h"
	.file 4 "/usr/sh-elf/include/sys/_stdint.h"
	.file 5 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/util.h"
	.file 6 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h"
	.file 7 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64.h"
	.file 8 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h"
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.ualong	0x36f
	.uaword	0x5
	.byte	0x1
	.byte	0x4
	.ualong	.Ldebug_abbrev0
	.uleb128 0xe
	.ualong	.LASF26
	.byte	0x1d
	.ualong	.LASF27
	.ualong	.LASF28
	.ualong	.Ltext0
	.ualong	.Letext0-.Ltext0
	.ualong	.Ldebug_line0
	.uleb128 0xf
	.byte	0x4
	.byte	0x5
	.string	"int"
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.ualong	.LASF0
	.uleb128 0x1
	.byte	0x4
	.byte	0x5
	.ualong	.LASF1
	.uleb128 0x1
	.byte	0x8
	.byte	0x5
	.ualong	.LASF2
	.uleb128 0x1
	.byte	0x8
	.byte	0x4
	.ualong	.LASF3
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.ualong	.LASF4
	.uleb128 0x1
	.byte	0x1
	.byte	0x8
	.ualong	.LASF5
	.uleb128 0x1
	.byte	0x2
	.byte	0x5
	.ualong	.LASF6
	.uleb128 0x1
	.byte	0x2
	.byte	0x7
	.ualong	.LASF7
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.ualong	.LASF8
	.uleb128 0x4
	.ualong	.LASF9
	.byte	0x3
	.byte	0x67
	.byte	0x18
	.ualong	0x3b
	.uleb128 0x4
	.ualong	.LASF10
	.byte	0x3
	.byte	0x69
	.byte	0x19
	.ualong	0x84
	.uleb128 0x1
	.byte	0x8
	.byte	0x7
	.ualong	.LASF11
	.uleb128 0x10
	.byte	0x4
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.ualong	.LASF12
	.uleb128 0x5
	.ualong	0x8d
	.uleb128 0x6
	.ualong	0x94
	.uleb128 0x6
	.ualong	0xa3
	.uleb128 0x11
	.uleb128 0x4
	.ualong	.LASF13
	.byte	0x4
	.byte	0x38
	.byte	0x13
	.ualong	0x6c
	.uleb128 0x4
	.ualong	.LASF14
	.byte	0x4
	.byte	0x3c
	.byte	0x14
	.ualong	0x78
	.uleb128 0x7
	.byte	0x8
	.byte	0x5
	.byte	0x63
	.ualong	0xdd
	.uleb128 0x8
	.string	"fn"
	.byte	0x5
	.byte	0x64
	.byte	0xc
	.ualong	0xed
	.uleb128 0x9
	.ualong	.LASF15
	.byte	0x5
	.byte	0x65
	.byte	0x11
	.ualong	0x9e
	.byte	0x4
	.byte	0
	.uleb128 0x12
	.ualong	0xed
	.uleb128 0xa
	.ualong	0x99
	.uleb128 0xa
	.ualong	0x8b
	.byte	0
	.uleb128 0x6
	.ualong	0xdd
	.uleb128 0x4
	.ualong	.LASF16
	.byte	0x5
	.byte	0x66
	.byte	0x3
	.ualong	0xbc
	.uleb128 0x5
	.ualong	0xf2
	.uleb128 0xb
	.ualong	.LASF17
	.byte	0x7c
	.ualong	0xfe
	.uleb128 0xb
	.ualong	.LASF18
	.byte	0x81
	.ualong	0xfe
	.uleb128 0x7
	.byte	0x48
	.byte	0x6
	.byte	0x10
	.ualong	0x12a
	.uleb128 0x8
	.string	"n"
	.byte	0x6
	.byte	0x11
	.byte	0xe
	.ualong	0x12a
	.byte	0
	.uleb128 0xc
	.ualong	0xb0
	.ualong	0x139
	.uleb128 0xd
	.ualong	0x2d
	.byte	0
	.uleb128 0x4
	.ualong	.LASF19
	.byte	0x6
	.byte	0x13
	.byte	0x3
	.ualong	0x117
	.uleb128 0x5
	.ualong	0x139
	.uleb128 0x13
	.ualong	.LASF24
	.byte	0x8
	.byte	0x2f
	.byte	0x16
	.ualong	0x145
	.byte	0x48
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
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
	.uleb128 0x7
	.byte	0x48
	.byte	0x7
	.byte	0x14
	.ualong	0x1b2
	.uleb128 0x8
	.string	"v"
	.byte	0x7
	.byte	0x15
	.byte	0xd
	.ualong	0x1b2
	.byte	0
	.uleb128 0xc
	.ualong	0xa4
	.ualong	0x1c1
	.uleb128 0xd
	.ualong	0x2d
	.byte	0
	.uleb128 0x4
	.ualong	.LASF20
	.byte	0x7
	.byte	0x16
	.byte	0x3
	.ualong	0x19f
	.uleb128 0x7
	.byte	0x50
	.byte	0x7
	.byte	0x18
	.ualong	0x1f0
	.uleb128 0x9
	.ualong	.LASF21
	.byte	0x7
	.byte	0x1b
	.byte	0x1c
	.ualong	0x1c1
	.byte	0
	.uleb128 0x9
	.ualong	.LASF22
	.byte	0x7
	.byte	0x1e
	.byte	0xe
	.ualong	0xb0
	.byte	0x48
	.byte	0
	.uleb128 0x4
	.ualong	.LASF23
	.byte	0x7
	.byte	0x1f
	.byte	0x3
	.ualong	0x1cd
	.uleb128 0x5
	.ualong	0x1f0
	.uleb128 0x14
	.ualong	.LASF25
	.byte	0x2
	.uaword	0x191
	.byte	0x24
	.ualong	0x1fc
	.byte	0x50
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
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0x1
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
	.uleb128 0x15
	.string	"w"
	.byte	0x1
	.byte	0x3
	.byte	0x6
	.ualong	.LFB95
	.ualong	.LFE95-.LFB95
	.uleb128 0x1
	.byte	0x9c
	.ualong	0x2f6
	.uleb128 0x16
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.ualong	0x2f6
	.uleb128 0x1
	.byte	0x54
	.uleb128 0x17
	.ualong	0x2fb
	.ualong	.LBB4
	.ualong	.LLRL0
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x18
	.ualong	0x304
	.ualong	.LLST1
	.uleb128 0x19
	.ualong	.LLRL0
	.uleb128 0x3
	.ualong	0x30e
	.ualong	.LLST2
	.uleb128 0x3
	.ualong	0x318
	.ualong	.LLST3
	.uleb128 0x3
	.ualong	0x322
	.ualong	.LLST4
	.uleb128 0x3
	.ualong	0x32c
	.ualong	.LLST5
	.uleb128 0x3
	.ualong	0x336
	.ualong	.LLST6
	.uleb128 0x3
	.ualong	0x340
	.ualong	.LLST7
	.uleb128 0x3
	.ualong	0x34a
	.ualong	.LLST8
	.uleb128 0x3
	.ualong	0x354
	.ualong	.LLST9
	.uleb128 0x3
	.ualong	0x35e
	.ualong	.LLST10
	.uleb128 0x1a
	.ualong	0x368
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x6
	.ualong	0x139
	.uleb128 0x1b
	.ualong	.LASF29
	.byte	0x2
	.byte	0x54
	.byte	0xd
	.byte	0x1
	.uleb128 0x1c
	.string	"r"
	.byte	0x2
	.byte	0x54
	.byte	0x32
	.ualong	0x2f6
	.uleb128 0x2
	.string	"t0"
	.byte	0x55
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x2
	.string	"t1"
	.byte	0x55
	.byte	0x1c
	.ualong	0xb0
	.uleb128 0x2
	.string	"t2"
	.byte	0x55
	.byte	0x2a
	.ualong	0xb0
	.uleb128 0x2
	.string	"t3"
	.byte	0x55
	.byte	0x38
	.ualong	0xb0
	.uleb128 0x2
	.string	"t4"
	.byte	0x55
	.byte	0x46
	.ualong	0xb0
	.uleb128 0x2
	.string	"t5"
	.byte	0x56
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x2
	.string	"t6"
	.byte	0x56
	.byte	0x1c
	.ualong	0xb0
	.uleb128 0x2
	.string	"t7"
	.byte	0x56
	.byte	0x2a
	.ualong	0xb0
	.uleb128 0x2
	.string	"t8"
	.byte	0x56
	.byte	0x38
	.ualong	0xb0
	.uleb128 0x2
	.string	"x"
	.byte	0x57
	.byte	0xe
	.ualong	0xb0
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
	.uleb128 0x3
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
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
	.uleb128 0x26
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x6
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0x21
	.sleb128 4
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
	.sleb128 5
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
	.uleb128 0xe
	.uleb128 0x1b
	.uleb128 0xe
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x6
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
	.uleb128 0x6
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
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x1b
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
	.uleb128 0x1c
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
	.ualong	.Ldebug_loc3-.Ldebug_loc2
.Ldebug_loc2:
	.uaword	0x5
	.byte	0x4
	.byte	0
	.ualong	0
.Ldebug_loc0:
.LLST1:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL24-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0
.LLST2:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x6
	.byte	0x50
	.byte	0x93
	.uleb128 0x4
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x7
	.byte	0x74
	.sleb128 0
	.byte	0x93
	.uleb128 0x4
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST3:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x6
	.byte	0x55
	.byte	0x93
	.uleb128 0x4
	.byte	0x5a
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x6
	.byte	0x50
	.byte	0x93
	.uleb128 0x4
	.byte	0x51
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x7
	.byte	0x50
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -36
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST4:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x6
	.byte	0x56
	.byte	0x93
	.uleb128 0x4
	.byte	0x59
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x6
	.byte	0x55
	.byte	0x93
	.uleb128 0x4
	.byte	0x51
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL10-.Ltext0
	.uleb128 0x7
	.byte	0x55
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -32
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST5:
	.byte	0x4
	.uleb128 .LVL5-.Ltext0
	.uleb128 .LVL10-.Ltext0
	.uleb128 0x6
	.byte	0x53
	.byte	0x93
	.uleb128 0x4
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL10-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x6
	.byte	0x56
	.byte	0x93
	.uleb128 0x4
	.byte	0x5e
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST6:
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL11-.Ltext0
	.uleb128 0x7
	.byte	0x74
	.sleb128 32
	.byte	0x93
	.uleb128 0x4
	.byte	0x52
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 32
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 36
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x6
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0x5d
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST7:
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 40
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 44
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0x6
	.byte	0x53
	.byte	0x93
	.uleb128 0x4
	.byte	0x5c
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST8:
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 48
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 52
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL15-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0x6
	.byte	0x52
	.byte	0x93
	.uleb128 0x4
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST9:
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 56
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 60
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST10:
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0x9
	.byte	0x7f
	.sleb128 0
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 68
	.byte	0x93
	.uleb128 0x4
	.byte	0
.Ldebug_loc3:
	.section	.debug_aranges,"",@progbits
	.ualong	0x1c
	.uaword	0x2
	.ualong	.Ldebug_info0
	.byte	0x4
	.byte	0
	.uaword	0
	.uaword	0
	.ualong	.Ltext0
	.ualong	.Letext0-.Ltext0
	.ualong	0
	.ualong	0
	.section	.debug_rnglists,"",@progbits
.Ldebug_ranges0:
	.ualong	.Ldebug_ranges3-.Ldebug_ranges2
.Ldebug_ranges2:
	.uaword	0x5
	.byte	0x4
	.byte	0
	.ualong	0
.LLRL0:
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
.LASF25:
	.string	"p521_const_modinfo_fe"
.LASF13:
	.string	"int64_t"
.LASF17:
	.string	"default_illegal_callback"
.LASF21:
	.string	"modulus"
.LASF14:
	.string	"uint64_t"
.LASF15:
	.string	"data"
.LASF26:
	.string	"GNU C17 13.2.0 -m2a -g -O2"
.LASF22:
	.string	"modulus_inv62"
.LASF23:
	.string	"p521_modinv64_modinfo"
.LASF8:
	.string	"long unsigned int"
.LASF7:
	.string	"short unsigned int"
.LASF19:
	.string	"p521_fe"
.LASF5:
	.string	"unsigned char"
.LASF9:
	.string	"__int64_t"
.LASF29:
	.string	"p521_fe_impl_normalize_weak"
.LASF0:
	.string	"unsigned int"
.LASF11:
	.string	"long long unsigned int"
.LASF18:
	.string	"default_error_callback"
.LASF2:
	.string	"long long int"
.LASF12:
	.string	"char"
.LASF20:
	.string	"p521_modinv64_signed62"
.LASF6:
	.string	"short int"
.LASF28:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
.LASF27:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/nw.c"
.LASF1:
	.string	"long int"
.LASF16:
	.string	"secp256k1_callback"
.LASF10:
	.string	"__uint64_t"
.LASF3:
	.string	"long double"
.LASF4:
	.string	"signed char"
.LASF24:
	.string	"p521_fe_one"
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
