	.file	"half.c"
	.text
	.text
.Ltext0:
	.cfi_sections	.debug_frame
	.file 1 "/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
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
	.loc 2 444 5
	.loc 2 446 26 is_stmt 0
	mov.l	@(4,r4),r0
	.loc 2 446 14
	clrt
.LBE5:
.LBE4:
	.loc 1 3 20
	mov.l	r8,@-r15
	.cfi_def_cfa_offset 4
	.cfi_offset 8, -4
.LVL1:
.LBB13:
.LBB6:
	.loc 2 452 37
	mov	#0,r5
.LBE6:
.LBE13:
	.loc 1 3 20
	mov.l	r9,@-r15
	.cfi_def_cfa_offset 8
	.cfi_offset 9, -8
	mov.l	r10,@-r15
	.cfi_def_cfa_offset 12
	.cfi_offset 10, -12
.LBB14:
.LBB7:
	.loc 2 446 26
	and	#1,r0
.LBE7:
.LBE14:
	.loc 1 3 20
	mov.l	r11,@-r15
	.cfi_def_cfa_offset 16
	.cfi_offset 11, -16
.LBB15:
.LBB8:
	.loc 2 446 14
	negc	r0,r0
	.loc 2 444 28
	mov.l	@(12,r4),r10
.LVL2:
	.loc 2 445 5 is_stmt 1
	.loc 2 446 5
	.loc 2 446 26 is_stmt 0
	mov	#0,r11
	.loc 2 447 14
	mov.l	.L3,r1
	.loc 2 446 14
	negc	r11,r11
.LVL3:
	.loc 2 447 5 is_stmt 1
	.loc 2 448 19 is_stmt 0
	mov.l	@(8,r4),r6
	clrt
.LBE8:
.LBE15:
	.loc 1 3 20
	mov.l	r12,@-r15
	.cfi_def_cfa_offset 20
	.cfi_offset 12, -20
.LVL4:
.LBB16:
.LBB9:
	.loc 2 448 19
	mov	r10,r7
	.loc 2 447 14
	and	r11,r1
.LVL5:
	.loc 2 448 5 is_stmt 1
	.loc 2 448 16
	.loc 2 448 30 is_stmt 0
	mov.l	@(20,r4),r2
	.loc 2 448 19
	addc	r0,r7
.LBE9:
.LBE16:
	.loc 1 3 20
	mov.l	r13,@-r15
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
.LVL6:
.LBB17:
.LBB10:
	.loc 2 448 30
	mov.l	@(16,r4),r3
	.loc 2 448 19
	addc	r1,r6
.LVL7:
	.loc 2 448 27 is_stmt 1
.LBE10:
.LBE17:
	.loc 1 3 20 is_stmt 0
	mov.l	r14,@-r15
	.cfi_def_cfa_offset 28
	.cfi_offset 14, -28
.LBB18:
.LBB11:
	.loc 2 448 30
	clrt
.LBE11:
.LBE18:
	.loc 1 3 20
	add	#-40,r15
	.cfi_def_cfa_offset 68
.LBB19:
.LBB12:
	.loc 2 449 41
	mov.l	@(60,r4),r13
	.loc 2 448 30
	addc	r0,r2
	.loc 2 449 41
	mov.l	@(56,r4),r12
	.loc 2 448 30
	addc	r1,r3
	mov.l	r2,@(4,r15)
	.loc 2 448 41
	mov.l	@(28,r4),r2
	clrt
	.loc 2 448 30
	mov.l	r3,@r15
.LVL8:
	.loc 2 448 38 is_stmt 1
	.loc 2 448 41 is_stmt 0
	mov.l	@(24,r4),r3
	addc	r0,r2
	.loc 2 450 24
	mov.l	.L4,r10
	.loc 2 448 41
	mov.l	r2,@(12,r15)
	addc	r1,r3
	.loc 2 449 8
	mov.l	@(36,r4),r2
	.loc 2 448 41
	mov.l	r3,@(8,r15)
.LVL9:
	.loc 2 449 5 is_stmt 1
	.loc 2 449 8 is_stmt 0
	clrt
	mov.l	@(32,r4),r3
	.loc 2 450 24
	and	r11,r10
	.loc 2 449 8
	addc	r0,r2
	mov.l	r2,@(20,r15)
	addc	r1,r3
	.loc 2 449 19
	mov.l	@(44,r4),r2
	.loc 2 449 8
	mov.l	r3,@(16,r15)
.LVL10:
	.loc 2 449 16 is_stmt 1
	.loc 2 449 19 is_stmt 0
	clrt
	mov.l	@(40,r4),r3
	addc	r0,r2
	mov.l	r2,@(28,r15)
	addc	r1,r3
	.loc 2 449 30
	mov.l	@(52,r4),r2
	.loc 2 449 19
	mov.l	r3,@(24,r15)
.LVL11:
	.loc 2 449 27 is_stmt 1
	.loc 2 449 30 is_stmt 0
	clrt
	mov.l	@(48,r4),r3
	addc	r0,r2
	mov.l	r2,@(36,r15)
	addc	r1,r3
	.loc 2 449 41
	clrt
	.loc 2 449 30
	mov.l	r3,@(32,r15)
.LVL12:
	.loc 2 449 38 is_stmt 1
	.loc 2 449 41 is_stmt 0
	addc	r0,r13
	.loc 2 450 8
	mov.l	@(68,r4),r9
	.loc 2 449 41
	addc	r1,r12
.LVL13:
	.loc 2 450 5 is_stmt 1
	.loc 2 450 8 is_stmt 0
	mov.l	@(64,r4),r8
	clrt
	.loc 2 448 8
	mov.l	@(4,r4),r3
	.loc 2 450 8
	addc	r0,r9
	.loc 2 448 8
	mov.l	@r4,r2
	.loc 2 450 8
	addc	r10,r8
.LVL14:
	.loc 2 451 32 is_stmt 1
	.loc 2 452 5
	.loc 2 452 37 is_stmt 0
	mov	r7,r10
	.loc 2 448 8
	clrt
	addc	r0,r3
	addc	r1,r2
	.loc 2 452 19
	shlr	r2
	rotcr	r3
	.loc 2 452 37
	mov	#25,r1
.LVL15:
	.loc 2 452 25
	clrt
	.loc 2 452 37
	shld	r1,r10
	movi20s	#33554432,r1
	.loc 2 452 25
	addc	r3,r5
	.loc 2 452 37
	mov	r10,r0
.LVL16:
	and	r1,r0
	.loc 2 452 13
	mov.l	r5,@(4,r4)
	.loc 2 453 5 is_stmt 1
	.loc 2 452 25 is_stmt 0
	addc	r0,r2
	.loc 2 453 37
	mov.l	@(4,r15),r5
	.loc 2 453 19
	shlr	r6
.LVL17:
	.loc 2 452 13
	mov.l	r2,@r4
	.loc 2 453 19
	rotcr	r7
	.loc 2 453 37
	mov	#25,r2
	.loc 2 453 25
	clrt
	.loc 2 453 37
	shld	r2,r5
	mov	#0,r2
	mov	r5,r3
	.loc 2 453 25
	addc	r7,r2
	.loc 2 453 13
	mov.l	r2,@(12,r4)
	.loc 2 454 5 is_stmt 1
	.loc 2 453 37 is_stmt 0
	and	r1,r3
	.loc 2 454 37
	mov.l	@(12,r15),r2
	.loc 2 453 25
	addc	r6,r3
	.loc 2 453 13
	mov.l	r3,@(8,r4)
	.loc 2 454 37
	mov	#25,r3
	mov	#0,r7
	shld	r3,r2
	.loc 2 454 19
	mov.l	@(4,r15),r3
	.loc 2 454 37
	mov	r2,r6
	.loc 2 454 19
	mov.l	@r15,r2
	.loc 2 454 37
	and	r1,r6
	.loc 2 454 19
	shlr	r2
	rotcr	r3
	.loc 2 454 25
	clrt
	addc	r3,r7
	addc	r2,r6
	.loc 2 455 37
	mov.l	@(20,r15),r2
	mov	#25,r3
	.loc 2 454 13
	mov.l	r6,@(16,r4)
	mov.l	r7,@(20,r4)
	.loc 2 455 5 is_stmt 1
	.loc 2 455 37 is_stmt 0
	mov	#0,r7
	shld	r3,r2
	.loc 2 455 19
	mov.l	@(12,r15),r3
	.loc 2 455 37
	mov	r2,r6
	.loc 2 455 19
	mov.l	@(8,r15),r2
	.loc 2 455 37
	and	r1,r6
	.loc 2 455 19
	shlr	r2
	rotcr	r3
	.loc 2 455 25
	clrt
	addc	r3,r7
	addc	r2,r6
	.loc 2 456 37
	mov.l	@(28,r15),r2
	mov	#25,r3
	.loc 2 455 13
	mov.l	r6,@(24,r4)
	mov.l	r7,@(28,r4)
	.loc 2 456 5 is_stmt 1
	.loc 2 456 37 is_stmt 0
	mov	#0,r7
	shld	r3,r2
	.loc 2 456 19
	mov.l	@(20,r15),r3
	.loc 2 456 37
	mov	r2,r6
	.loc 2 456 19
	mov.l	@(16,r15),r2
	.loc 2 456 37
	and	r1,r6
	.loc 2 456 19
	shlr	r2
	rotcr	r3
	.loc 2 456 25
	clrt
	addc	r3,r7
	addc	r2,r6
	.loc 2 457 37
	mov.l	@(36,r15),r2
	mov	#25,r3
	.loc 2 456 13
	mov.l	r6,@(32,r4)
	mov.l	r7,@(36,r4)
	.loc 2 457 5 is_stmt 1
	.loc 2 457 37 is_stmt 0
	mov	#0,r7
	shld	r3,r2
	.loc 2 457 19
	mov.l	@(28,r15),r3
	.loc 2 457 37
	mov	r2,r6
	.loc 2 457 19
	mov.l	@(24,r15),r2
	.loc 2 457 37
	and	r1,r6
	.loc 2 457 19
	shlr	r2
	rotcr	r3
	.loc 2 457 25
	clrt
	addc	r3,r7
	addc	r2,r6
	.loc 2 457 13
	mov.l	r7,@(44,r4)
	.loc 2 458 5 is_stmt 1
	.loc 2 458 37 is_stmt 0
	mov	#25,r2
	.loc 2 457 13
	mov.l	r6,@(40,r4)
	.loc 2 458 37
	mov	r13,r7
	.loc 2 458 19
	mov.l	@(32,r15),r6
	.loc 2 458 37
	shld	r2,r7
	mov	r7,r3
	.loc 2 458 19
	mov.l	@(36,r15),r7
	shlr	r6
	.loc 2 458 37
	mov	#0,r2
	.loc 2 458 19
	rotcr	r7
	.loc 2 458 25
	clrt
	.loc 2 458 37
	and	r1,r3
	.loc 2 458 25
	addc	r7,r2
	addc	r6,r3
	.loc 2 458 13
	mov.l	r3,@(48,r4)
	.loc 2 459 37
	mov	#25,r3
	.loc 2 458 13
	mov.l	r2,@(52,r4)
	.loc 2 459 5 is_stmt 1
	.loc 2 459 37 is_stmt 0
	mov	r9,r2
	shld	r3,r2
	.loc 2 459 19
	mov	r13,r3
	.loc 2 459 37
	mov	r2,r6
	.loc 2 459 19
	mov	r12,r2
	shlr	r2
	rotcr	r3
	.loc 2 459 37
	mov	#0,r7
	.loc 2 459 25
	clrt
	addc	r3,r7
	.loc 2 459 37
	and	r1,r6
	.loc 2 459 13
	mov.l	r7,@(60,r4)
	.loc 2 460 5 is_stmt 1
	.loc 2 459 25 is_stmt 0
	addc	r2,r6
	.loc 2 460 19
	shlr	r8
.LVL18:
	.loc 2 459 13
	mov.l	r6,@(56,r4)
	.loc 2 460 19
	rotcr	r9
	.loc 2 460 13
	mov.l	r8,@(64,r4)
	mov.l	r9,@(68,r4)
.LVL19:
.LBE12:
.LBE19:
	.loc 1 3 39
	add	#40,r15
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
	.long	67108863
.L4:
	.long	33554431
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
	.ualong	0x397
	.uaword	0x5
	.byte	0x1
	.byte	0x4
	.ualong	.Ldebug_abbrev0
	.uleb128 0xe
	.ualong	.LASF27
	.byte	0x1d
	.ualong	.LASF28
	.ualong	.LASF29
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
	.ualong	0x303
	.uleb128 0x16
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.ualong	0x303
	.uleb128 0x1
	.byte	0x54
	.uleb128 0x17
	.ualong	0x308
	.ualong	.LBB4
	.ualong	.LLRL0
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x18
	.ualong	0x312
	.ualong	.LLST1
	.uleb128 0x19
	.ualong	.LLRL0
	.uleb128 0x2
	.ualong	0x31d
	.ualong	.LLST2
	.uleb128 0x2
	.ualong	0x328
	.ualong	.LLST3
	.uleb128 0x2
	.ualong	0x333
	.ualong	.LLST4
	.uleb128 0x2
	.ualong	0x33e
	.ualong	.LLST5
	.uleb128 0x2
	.ualong	0x349
	.ualong	.LLST6
	.uleb128 0x2
	.ualong	0x354
	.ualong	.LLST7
	.uleb128 0x2
	.ualong	0x35f
	.ualong	.LLST8
	.uleb128 0x2
	.ualong	0x36a
	.ualong	.LLST9
	.uleb128 0x2
	.ualong	0x375
	.ualong	.LLST10
	.uleb128 0x2
	.ualong	0x380
	.ualong	.LLST11
	.uleb128 0x2
	.ualong	0x38d
	.ualong	.LLST12
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x6
	.ualong	0x139
	.uleb128 0x1a
	.ualong	.LASF30
	.byte	0x2
	.uaword	0x1bb
	.byte	0xd
	.byte	0x1
	.uleb128 0x1b
	.string	"r"
	.byte	0x2
	.uaword	0x1bb
	.byte	0x28
	.ualong	0x303
	.uleb128 0x3
	.string	"t0"
	.uaword	0x1bc
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x3
	.string	"t1"
	.uaword	0x1bc
	.byte	0x1c
	.ualong	0xb0
	.uleb128 0x3
	.string	"t2"
	.uaword	0x1bc
	.byte	0x2a
	.ualong	0xb0
	.uleb128 0x3
	.string	"t3"
	.uaword	0x1bc
	.byte	0x38
	.ualong	0xb0
	.uleb128 0x3
	.string	"t4"
	.uaword	0x1bc
	.byte	0x46
	.ualong	0xb0
	.uleb128 0x3
	.string	"t5"
	.uaword	0x1bd
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x3
	.string	"t6"
	.uaword	0x1bd
	.byte	0x1c
	.ualong	0xb0
	.uleb128 0x3
	.string	"t7"
	.uaword	0x1bd
	.byte	0x2a
	.ualong	0xb0
	.uleb128 0x3
	.string	"t8"
	.uaword	0x1bd
	.byte	0x38
	.ualong	0xb0
	.uleb128 0x1c
	.ualong	.LASF26
	.byte	0x2
	.uaword	0x1be
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x3
	.string	"one"
	.uaword	0x1bf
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
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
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
	.uleb128 0x1b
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
	.uleb128 0x1c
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
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0
.LLST2:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL1-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 0
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 4
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST3:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x7
	.byte	0x74
	.sleb128 8
	.byte	0x93
	.uleb128 0x4
	.byte	0x5a
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x6
	.byte	0x56
	.byte	0x93
	.uleb128 0x4
	.byte	0x5a
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL17-.Ltext0
	.uleb128 0x6
	.byte	0x56
	.byte	0x93
	.uleb128 0x4
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST4:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 16
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 20
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x2
	.byte	0x7f
	.sleb128 0
	.byte	0
.LLST5:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 24
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 28
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x2
	.byte	0x91
	.sleb128 -60
	.byte	0
.LLST6:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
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
	.uleb128 .LVL10-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x2
	.byte	0x91
	.sleb128 -52
	.byte	0
.LLST7:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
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
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x2
	.byte	0x91
	.sleb128 -44
	.byte	0
.LLST8:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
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
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x2
	.byte	0x91
	.sleb128 -36
	.byte	0
.LLST9:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x8
	.byte	0x74
	.sleb128 56
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 60
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL13-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x6
	.byte	0x5c
	.byte	0x93
	.uleb128 0x4
	.byte	0x5d
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST10:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0xa
	.byte	0x74
	.sleb128 64
	.byte	0x93
	.uleb128 0x4
	.byte	0x74
	.sleb128 68
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL18-.Ltext0
	.uleb128 0x6
	.byte	0x58
	.byte	0x93
	.uleb128 0x4
	.byte	0x59
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST11:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0x6
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0x50
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST12:
	.byte	0x4
	.uleb128 .LVL5-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0x6
	.byte	0x51
	.byte	0x93
	.uleb128 0x4
	.byte	0x50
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
	.uleb128 .LBB13-.Ltext0
	.uleb128 .LBE13-.Ltext0
	.byte	0x4
	.uleb128 .LBB14-.Ltext0
	.uleb128 .LBE14-.Ltext0
	.byte	0x4
	.uleb128 .LBB15-.Ltext0
	.uleb128 .LBE15-.Ltext0
	.byte	0x4
	.uleb128 .LBB16-.Ltext0
	.uleb128 .LBE16-.Ltext0
	.byte	0x4
	.uleb128 .LBB17-.Ltext0
	.uleb128 .LBE17-.Ltext0
	.byte	0x4
	.uleb128 .LBB18-.Ltext0
	.uleb128 .LBE18-.Ltext0
	.byte	0x4
	.uleb128 .LBB19-.Ltext0
	.uleb128 .LBE19-.Ltext0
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
.LASF30:
	.string	"p521_fe_impl_half"
.LASF27:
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
.LASF26:
	.string	"mask"
.LASF0:
	.string	"unsigned int"
.LASF11:
	.string	"long long unsigned int"
.LASF18:
	.string	"default_error_callback"
.LASF20:
	.string	"p521_modinv64_signed62"
.LASF28:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
.LASF2:
	.string	"long long int"
.LASF12:
	.string	"char"
.LASF6:
	.string	"short int"
.LASF29:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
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
