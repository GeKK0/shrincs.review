	.file	"gejneg.c"
	.text
	.text
.Ltext0:
	.cfi_sections	.debug_frame
	.file 1 "/home/marian/.hermes/cache/scratch/w1502/probe/gejneg.c"
	.align 1
	.align 2
	.global	_w
	.type	_w, @function
_w:
.LFB208:
	.loc 1 5 40
	.cfi_startproc
.LVL0:
	.loc 1 5 42
.LBB12:
	.file 2 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h"
	.loc 2 445 5
	.loc 2 445 5
	.loc 2 446 5
.LBB13:
.LBB14:
	.loc 2 437 5
.LBE14:
.LBE13:
.LBE12:
	.loc 1 5 40 is_stmt 0
	mov.l	r8,@-r15
	.cfi_def_cfa_offset 4
	.cfi_offset 8, -4
	mov	r4,r2
	mov.l	r9,@-r15
	.cfi_def_cfa_offset 8
	.cfi_offset 9, -8
	mov	r5,r3
	mov.l	r10,@-r15
	.cfi_def_cfa_offset 12
	.cfi_offset 10, -12
.LBB41:
.LBB37:
.LBB33:
	.loc 2 438 10
	mov	#14,r6
.LBE33:
.LBE37:
.LBE41:
	.loc 1 5 40
	mov.l	r11,@-r15
	.cfi_def_cfa_offset 16
	.cfi_offset 11, -16
	mov.l	r12,@-r15
	.cfi_def_cfa_offset 20
	.cfi_offset 12, -20
	mov.l	r13,@-r15
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
	mov.l	r14,@-r15
	.cfi_def_cfa_offset 28
	.cfi_offset 14, -28
	sts.l	pr,@-r15
	.cfi_def_cfa_offset 32
	.cfi_offset 17, -32
.LBB42:
.LBB38:
.LBB34:
	.loc 2 438 10
	mov.l	.L5,r7
.LBE34:
.LBE38:
.LBE42:
	.loc 1 5 40
	add	#-36,r15
	.cfi_def_cfa_offset 68
.LBB43:
.LBB39:
.LBB35:
	.loc 2 437 20
	mov.l	@(216,r5),r1
	.loc 2 437 17
	mov.l	r1,@(216,r4)
	.loc 2 438 5 is_stmt 1
	.loc 2 438 10 is_stmt 0
	jsr	@r7
	mov	r2,r1
.LVL1:
	.loc 2 439 5 is_stmt 1
	.loc 2 439 10 is_stmt 0
	add	#72,r1
.LVL2:
	mov	r3,r5
	mov	#14,r6
	mov	r1,r4
	jsr	@r7
	add	#72,r5
	.loc 2 440 5 is_stmt 1
	.loc 2 440 10 is_stmt 0
	mov	#14,r6
	movi20	#144,r4
	movi20	#144,r5
	add	r2,r4
	jsr	@r7
	add	r3,r5
	.loc 2 441 5 is_stmt 1
.LVL3:
.LBB15:
.LBB16:
	.file 3 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h"
	.loc 3 85 5
	.loc 3 86 56 is_stmt 0
	mov.l	@(136,r2),r3
.LVL4:
	.loc 3 87 14
	mov	#-25,r7
	.loc 3 85 14
	mov.l	@(4,r1),r14
	.loc 3 89 8
	clrt
	.loc 3 85 14
	mov.l	@r1,r13
.LVL5:
	.loc 3 87 14
	mov	r3,r8
	shld	r7,r8
	.loc 3 89 8
	addc	r14,r8
	.loc 3 85 28
	mov.l	@(12,r1),r12
	.loc 3 87 14
	mov	#0,r7
	.loc 3 85 28
	mov.l	@(8,r1),r11
.LVL6:
	.loc 3 89 8
	addc	r7,r13
.LVL7:
	mov.l	r8,@(16,r15)
	.loc 3 90 15
	mov	#-26,r7
	mov	r13,r8
	.loc 3 90 8
	clrt
	.loc 3 90 15
	shld	r7,r8
	.loc 3 90 8
	addc	r12,r8
	.loc 3 85 42
	mov.l	@(20,r1),r10
	.loc 3 90 15
	mov	#0,r7
	.loc 3 90 8
	mov.l	r8,@(20,r15)
	addc	r11,r7
	.loc 3 85 42
	mov.l	@(16,r1),r9
.LVL8:
	.loc 3 90 8
	mov.l	r7,@(8,r15)
	.loc 3 91 15
	mov	#-26,r7
	mov.l	@(8,r15),r8
	.loc 3 91 8
	clrt
	.loc 3 85 56
	mov.l	@(24,r1),r4
	.loc 3 97 15
	mov	#0,r12
.LVL9:
	.loc 3 85 56
	mov.l	@(28,r1),r0
.LVL10:
	.loc 3 91 15
	shld	r7,r8
	.loc 3 85 70
	mov.l	@(32,r1),r6
	.loc 3 91 8
	addc	r10,r8
	.loc 3 85 70
	mov.l	@(36,r1),r5
.LVL11:
	.loc 3 86 5 is_stmt 1
	.loc 3 87 5
	.loc 3 87 28
	.loc 3 89 5
	.loc 3 90 5
	.loc 3 90 23
	.loc 3 91 5
	.loc 3 91 15 is_stmt 0
	mov	#0,r7
	.loc 3 91 8
	mov.l	r8,@(24,r15)
	addc	r9,r7
	mov.l	r7,@(12,r15)
.LVL12:
	.loc 3 91 23 is_stmt 1
	.loc 3 92 5
	.loc 3 92 15 is_stmt 0
	mov	#-26,r8
.LVL13:
	mov.l	@(12,r15),r7
	.loc 3 92 8
	clrt
	.loc 3 93 15
	mov	#-26,r9
	.loc 3 87 31
	mov.l	@(140,r2),r14
	.loc 3 92 15
	shld	r8,r7
.LVL14:
	.loc 3 92 8
	addc	r0,r7
	.loc 3 92 15
	mov	#0,r8
	.loc 3 92 8
	mov.l	r7,@(28,r15)
	addc	r4,r8
.LVL15:
	.loc 3 92 23 is_stmt 1
	.loc 3 93 5
	.loc 3 93 15 is_stmt 0
	mov	r8,r7
.LVL16:
	.loc 3 93 8
	clrt
	.loc 3 93 15
	shld	r9,r7
	.loc 3 93 8
	addc	r5,r7
	.loc 3 93 15
	mov	#0,r0
	.loc 3 93 8
	mov.l	r7,@(32,r15)
	addc	r6,r0
.LVL17:
	.loc 3 93 23 is_stmt 1
	.loc 3 94 5
	.loc 3 94 8 is_stmt 0
	mov.l	@(44,r1),r6
	.loc 3 94 15
	mov	r0,r7
.LVL18:
	.loc 3 94 8
	clrt
	.loc 3 94 15
	shld	r9,r7
	.loc 3 94 8
	addc	r7,r6
	mov.l	@(40,r1),r7
	.loc 3 94 15
	mov	#0,r4
	.loc 3 94 8
	mov.l	r6,@(4,r15)
	.loc 3 95 8
	mov.l	@(48,r1),r6
	.loc 3 95 15
	mov	#0,r5
	.loc 3 94 8
	addc	r7,r4
.LVL19:
	.loc 3 94 23 is_stmt 1
	.loc 3 95 5
	.loc 3 95 15 is_stmt 0
	mov	r4,r11
	shld	r9,r11
	.loc 3 95 8
	mov.l	@(52,r1),r9
	clrt
	.loc 3 96 15
	mov	#-26,r7
	.loc 3 95 8
	addc	r9,r11
	.loc 3 96 8
	mov.l	@(60,r1),r9
	.loc 3 95 8
	addc	r6,r5
.LVL20:
	.loc 3 95 23 is_stmt 1
	.loc 3 96 5
	.loc 3 96 15 is_stmt 0
	mov	r5,r10
	shld	r7,r10
	.loc 3 96 8
	mov.l	@(56,r1),r7
	clrt
	addc	r9,r10
	.loc 3 96 15
	mov	#0,r6
	.loc 3 96 8
	addc	r7,r6
.LVL21:
	.loc 3 96 23 is_stmt 1
	.loc 3 97 5
	.loc 3 97 15 is_stmt 0
	mov	#-26,r9
	mov	r6,r7
	shld	r9,r7
	.loc 3 87 31
	mov.l	.L6,r9
	.loc 3 97 15
	mov.l	r7,@r15
	clrt
	mov.l	.L7,r7
	.loc 3 87 31
	and	r3,r9
	mov	#-4,r3
.LVL22:
	subc	r14,r3
	.loc 3 90 26
	mov	r13,r14
	subc	r9,r7
.LVL23:
	.loc 3 97 23 is_stmt 1
	.loc 3 99 5
	.loc 3 90 26 is_stmt 0
	mov.l	@(16,r15),r13
.LVL24:
	mov.l	.L8,r9
	mov.l	r13,@(4,r1)
	.loc 3 99 19 is_stmt 1
	.loc 3 90 26 is_stmt 0
	and	r9,r14
.LVL25:
	.loc 3 91 26
	mov.l	@(20,r15),r13
	.loc 3 90 26
	mov.l	r14,@r1
	.loc 3 93 26
	and	r9,r8
.LVL26:
	.loc 3 91 26
	mov.l	@(8,r15),r14
	.loc 3 94 26
	and	r9,r0
.LVL27:
	.loc 3 91 26
	mov.l	r13,@(12,r1)
	.loc 3 99 33 is_stmt 1
	.loc 3 95 26 is_stmt 0
	and	r9,r4
.LVL28:
	.loc 3 92 26
	mov.l	@(24,r15),r13
	.loc 3 97 26
	and	r9,r6
.LVL29:
	.loc 3 91 26
	and	r9,r14
	.loc 3 93 26
	mov.l	r8,@(24,r1)
.LVL30:
	.loc 3 91 26
	mov.l	r14,@(8,r1)
	.loc 3 96 26
	and	r9,r5
.LVL31:
	.loc 3 93 26
	mov.l	@(28,r15),r8
	.loc 3 92 26
	mov.l	@(12,r15),r14
	mov.l	r13,@(20,r1)
	.loc 3 99 47 is_stmt 1
	.loc 3 94 26 is_stmt 0
	mov.l	r0,@(32,r1)
	mov.l	@(32,r15),r13
	.loc 3 92 26
	and	r9,r14
	.loc 3 95 26
	mov.l	@(4,r15),r0
	.loc 3 93 26
	mov.l	r8,@(28,r1)
	.loc 3 99 61 is_stmt 1
.LBE16:
.LBE15:
.LBB20:
.LBB21:
	.loc 3 291 21 is_stmt 0
	mov.l	.L9,r8
.LBE21:
.LBE20:
.LBB26:
.LBB17:
	.loc 3 95 26
	mov.l	r0,@(44,r1)
.LBE17:
.LBE26:
.LBB27:
.LBB22:
	.loc 3 291 21
	mov	#-4,r0
.LBE22:
.LBE27:
.LBB28:
.LBB18:
	.loc 3 92 26
	mov.l	r14,@(16,r1)
	.loc 3 94 26
	mov.l	r13,@(36,r1)
	.loc 3 100 5 is_stmt 1
	.loc 3 100 19
	.loc 3 95 26 is_stmt 0
	mov.l	r4,@(40,r1)
	.loc 3 96 26
	mov.l	r5,@(48,r1)
	.loc 3 97 26
	mov.l	r6,@(56,r1)
.LBE18:
.LBE28:
.LBB29:
.LBB23:
	.loc 3 291 21
	mov	#8,r6
.LBE23:
.LBE29:
.LBB30:
.LBB19:
	.loc 3 96 26
	mov.l	r11,@(52,r1)
	.loc 3 100 33 is_stmt 1
	.loc 3 97 26 is_stmt 0
	mov.l	r10,@(60,r1)
	.loc 3 100 47 is_stmt 1
.LVL32:
.LBE19:
.LBE30:
	.loc 2 442 5
	.loc 2 442 5
	.loc 2 442 5 discriminator 3
	.loc 2 442 5 discriminator 3
.LBB31:
.LBB24:
	.loc 3 287 5
	.loc 3 288 5
	.loc 3 289 5
	.loc 3 290 5
	.loc 3 290 19 discriminator 1
	.align 2
.L2:
	.loc 3 291 9
	.loc 3 291 27 is_stmt 0
	mov.l	@r1+,r4
	mov.l	@r1+,r5
	.loc 3 291 21
	clrt
	mov	r0,r10
	.loc 3 291 17
	mov	r1,r9
	.loc 3 291 21
	subc	r5,r10
	mov	r8,r5
	.loc 3 291 17
	add	#-8,r9
	.loc 3 291 21
	subc	r4,r5
	.loc 3 291 17
	mov.l	r10,@(4,r9)
	.loc 3 290 25 is_stmt 1 discriminator 3
	.loc 3 290 19 discriminator 1
	dt	r6
	bf.s	.L2
	mov.l	r5,@r9
	.loc 3 293 5
	.loc 3 293 32 is_stmt 0
	mov.l	@r15,r1
	clrt
	subc	r1,r3
	subc	r12,r7
	.loc 3 293 13
	mov.l	r3,@(140,r2)
.LVL33:
.LBE24:
.LBE31:
	.loc 2 442 5 is_stmt 1 discriminator 1
.LBE35:
.LBE39:
	.loc 2 447 5
	.loc 2 447 5
.LBB40:
.LBB36:
.LBB32:
.LBB25:
	.loc 3 293 13 is_stmt 0
	mov.l	r7,@(136,r2)
.LBE25:
.LBE32:
.LBE36:
.LBE40:
.LBE43:
	.loc 1 5 62
	add	#36,r15
	.cfi_def_cfa_offset 32
	lds.l	@r15+,pr
	.cfi_restore 17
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
.L10:
	.align 2
.L5:
	.long	___movmem
.L6:
	.long	33554431
.L7:
	.long	134217727
.L8:
	.long	67108863
.L9:
	.long	268435455
	.cfi_endproc
.LFE208:
	.size	_w, .-_w
.Letext0:
	.file 4 "/usr/sh-elf/include/machine/_default_types.h"
	.file 5 "/usr/sh-elf/include/sys/_stdint.h"
	.file 6 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/util.h"
	.file 7 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h"
	.file 8 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64.h"
	.file 9 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h"
	.file 10 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h"
	.file 11 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h"
	.file 12 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group.h"
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.ualong	0x869
	.uaword	0x5
	.byte	0x1
	.byte	0x4
	.ualong	.Ldebug_abbrev0
	.uleb128 0x18
	.ualong	.LASF41
	.byte	0x1d
	.ualong	.LASF42
	.ualong	.LASF43
	.ualong	.Ltext0
	.ualong	.Letext0-.Ltext0
	.ualong	.Ldebug_line0
	.uleb128 0x1
	.byte	0x8
	.byte	0x7
	.ualong	.LASF0
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.ualong	.LASF1
	.uleb128 0x19
	.byte	0x4
	.byte	0x5
	.string	"int"
	.uleb128 0x1
	.byte	0x4
	.byte	0x5
	.ualong	.LASF2
	.uleb128 0x1
	.byte	0x8
	.byte	0x5
	.ualong	.LASF3
	.uleb128 0x1
	.byte	0x8
	.byte	0x4
	.ualong	.LASF4
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.ualong	.LASF5
	.uleb128 0x1
	.byte	0x1
	.byte	0x8
	.ualong	.LASF6
	.uleb128 0x1
	.byte	0x2
	.byte	0x5
	.ualong	.LASF7
	.uleb128 0x1
	.byte	0x2
	.byte	0x7
	.ualong	.LASF8
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.ualong	.LASF9
	.uleb128 0x2
	.ualong	.LASF10
	.byte	0x4
	.byte	0x67
	.byte	0x18
	.ualong	0x42
	.uleb128 0x2
	.ualong	.LASF11
	.byte	0x4
	.byte	0x69
	.byte	0x19
	.ualong	0x26
	.uleb128 0x1a
	.byte	0x4
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.ualong	.LASF12
	.uleb128 0x3
	.ualong	0x8d
	.uleb128 0x9
	.ualong	0x94
	.uleb128 0x9
	.ualong	0xa3
	.uleb128 0x1b
	.uleb128 0x2
	.ualong	.LASF13
	.byte	0x5
	.byte	0x38
	.byte	0x13
	.ualong	0x73
	.uleb128 0x2
	.ualong	.LASF14
	.byte	0x5
	.byte	0x3c
	.byte	0x14
	.ualong	0x7f
	.uleb128 0x3
	.ualong	0xb0
	.uleb128 0xa
	.byte	0x8
	.byte	0x6
	.byte	0x63
	.ualong	0xe3
	.uleb128 0x6
	.string	"fn"
	.byte	0x6
	.byte	0x64
	.byte	0xc
	.ualong	0xf3
	.byte	0
	.uleb128 0xc
	.ualong	.LASF15
	.byte	0x6
	.byte	0x65
	.byte	0x11
	.ualong	0x9e
	.byte	0x4
	.byte	0
	.uleb128 0x1c
	.ualong	0xf3
	.uleb128 0x12
	.ualong	0x99
	.uleb128 0x12
	.ualong	0x8b
	.byte	0
	.uleb128 0x9
	.ualong	0xe3
	.uleb128 0x2
	.ualong	.LASF16
	.byte	0x6
	.byte	0x66
	.byte	0x3
	.ualong	0xc1
	.uleb128 0x3
	.ualong	0xf8
	.uleb128 0x13
	.ualong	.LASF17
	.byte	0x7c
	.ualong	0x104
	.uleb128 0x13
	.ualong	.LASF18
	.byte	0x81
	.ualong	0x104
	.uleb128 0xa
	.byte	0x48
	.byte	0x7
	.byte	0x10
	.ualong	0x131
	.uleb128 0x6
	.string	"n"
	.byte	0x7
	.byte	0x11
	.byte	0xe
	.ualong	0x131
	.byte	0
	.byte	0
	.uleb128 0xd
	.ualong	0xb0
	.ualong	0x141
	.uleb128 0xe
	.ualong	0x2d
	.byte	0x8
	.byte	0
	.uleb128 0x2
	.ualong	.LASF19
	.byte	0x7
	.byte	0x13
	.byte	0x3
	.ualong	0x11d
	.uleb128 0x3
	.ualong	0x141
	.uleb128 0x7
	.ualong	.LASF24
	.byte	0x9
	.byte	0x2f
	.byte	0x16
	.ualong	0x14d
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
	.uleb128 0xa
	.byte	0x48
	.byte	0x8
	.byte	0x14
	.ualong	0x1bb
	.uleb128 0x6
	.string	"v"
	.byte	0x8
	.byte	0x15
	.byte	0xd
	.ualong	0x1bb
	.byte	0
	.byte	0
	.uleb128 0xd
	.ualong	0xa4
	.ualong	0x1cb
	.uleb128 0xe
	.ualong	0x2d
	.byte	0x8
	.byte	0
	.uleb128 0x2
	.ualong	.LASF20
	.byte	0x8
	.byte	0x16
	.byte	0x3
	.ualong	0x1a7
	.uleb128 0xa
	.byte	0x50
	.byte	0x8
	.byte	0x18
	.ualong	0x1fa
	.uleb128 0xc
	.ualong	.LASF21
	.byte	0x8
	.byte	0x1b
	.byte	0x1c
	.ualong	0x1cb
	.byte	0
	.uleb128 0xc
	.ualong	.LASF22
	.byte	0x8
	.byte	0x1e
	.byte	0xe
	.ualong	0xb0
	.byte	0x48
	.byte	0
	.uleb128 0x2
	.ualong	.LASF23
	.byte	0x8
	.byte	0x1f
	.byte	0x3
	.ualong	0x1d7
	.uleb128 0x3
	.ualong	0x1fa
	.uleb128 0x14
	.ualong	.LASF25
	.byte	0x3
	.uaword	0x191
	.ualong	0x206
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
	.uleb128 0xa
	.byte	0x48
	.byte	0xa
	.byte	0x12
	.ualong	0x27c
	.uleb128 0x6
	.string	"d"
	.byte	0xa
	.byte	0x13
	.byte	0xe
	.ualong	0x131
	.byte	0
	.byte	0
	.uleb128 0x2
	.ualong	.LASF26
	.byte	0xa
	.byte	0x14
	.byte	0x3
	.ualong	0x268
	.uleb128 0x3
	.ualong	0x27c
	.uleb128 0x7
	.ualong	.LASF27
	.byte	0xa
	.byte	0x16
	.byte	0x1a
	.ualong	0x288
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
	.ualong	.LASF28
	.byte	0xa
	.byte	0x17
	.byte	0x1a
	.ualong	0x288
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
	.ualong	0xbc
	.ualong	0x347
	.uleb128 0xe
	.ualong	0x2d
	.byte	0x8
	.byte	0
	.uleb128 0x3
	.ualong	0x337
	.uleb128 0x7
	.ualong	.LASF29
	.byte	0xb
	.byte	0x18
	.byte	0x17
	.ualong	0x347
	.byte	0x48
	.byte	0xbb
	.byte	0x6f
	.byte	0xb7
	.byte	0x1e
	.byte	0x91
	.byte	0x38
	.byte	0x64
	.byte	0x9
	.byte	0x3b
	.byte	0xb5
	.byte	0xc9
	.byte	0xb8
	.byte	0x89
	.byte	0x9c
	.byte	0x47
	.byte	0xae
	.byte	0x7f
	.byte	0xcc
	.byte	0x1
	.byte	0x48
	.byte	0xf7
	.byte	0x9
	.byte	0xa5
	.byte	0xd0
	.byte	0x51
	.byte	0x86
	.byte	0x87
	.byte	0x83
	.byte	0xbf
	.byte	0x2f
	.byte	0x96
	.byte	0x6b
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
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
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0x1
	.byte	0xff
	.uleb128 0xd
	.ualong	0xbc
	.ualong	0x3b1
	.uleb128 0xe
	.ualong	0x2d
	.byte	0x4
	.byte	0
	.uleb128 0x3
	.ualong	0x3a1
	.uleb128 0x7
	.ualong	.LASF30
	.byte	0xb
	.byte	0x19
	.byte	0x17
	.ualong	0x3b1
	.byte	0x28
	.byte	0x44
	.byte	0x90
	.byte	0x48
	.byte	0xe1
	.byte	0x6e
	.byte	0xc7
	.byte	0x9b
	.byte	0xf7
	.byte	0xc4
	.byte	0x4a
	.byte	0x36
	.byte	0x47
	.byte	0x76
	.byte	0x63
	.byte	0xb8
	.byte	0x51
	.byte	0x80
	.byte	0x33
	.byte	0xfe
	.byte	0xb7
	.byte	0x8
	.byte	0xf6
	.byte	0x5a
	.byte	0x2f
	.byte	0xae
	.byte	0x79
	.byte	0x78
	.byte	0x7c
	.byte	0x40
	.byte	0xd0
	.byte	0x69
	.byte	0x94
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0x5
	.uleb128 0x7
	.ualong	.LASF31
	.byte	0xb
	.byte	0x1a
	.byte	0x17
	.ualong	0x347
	.byte	0x48
	.byte	0x5d
	.byte	0xb7
	.byte	0xdb
	.byte	0x8f
	.byte	0x48
	.byte	0x9c
	.byte	0x32
	.byte	0x4
	.byte	0x1d
	.byte	0xda
	.byte	0xe4
	.byte	0xdc
	.byte	0x44
	.byte	0xce
	.byte	0x23
	.byte	0xd7
	.byte	0xbf
	.byte	0xe6
	.byte	0
	.byte	0xa4
	.byte	0x7b
	.byte	0x84
	.byte	0xd2
	.byte	0xe8
	.byte	0x28
	.byte	0xc3
	.byte	0x43
	.byte	0xc1
	.byte	0xdf
	.byte	0x97
	.byte	0xcb
	.byte	0x35
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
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
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0xff
	.uleb128 0x14
	.ualong	.LASF32
	.byte	0xb
	.uaword	0x15d
	.ualong	0x206
	.byte	0x50
	.byte	0x3b
	.byte	0x6f
	.byte	0xb7
	.byte	0x1e
	.byte	0x91
	.byte	0x38
	.byte	0x64
	.byte	0x9
	.byte	0x2e
	.byte	0xd7
	.byte	0x26
	.byte	0xe2
	.byte	0x26
	.byte	0x71
	.byte	0x1e
	.byte	0xba
	.byte	0x3c
	.byte	0xc0
	.byte	0x14
	.byte	0x8f
	.byte	0x70
	.byte	0x9a
	.byte	0x5d
	.byte	0x3
	.byte	0x21
	.byte	0xa1
	.byte	0xe0
	.byte	0xef
	.byte	0xcb
	.byte	0xe5
	.byte	0x9a
	.byte	0xdf
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xfa
	.byte	0x51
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
	.byte	0x22
	.byte	0xd0
	.byte	0xa3
	.byte	0x32
	.byte	0x86
	.byte	0x56
	.byte	0x6a
	.byte	0x39
	.uleb128 0xa
	.byte	0x94
	.byte	0xc
	.byte	0xd
	.ualong	0x4c9
	.uleb128 0x6
	.string	"x"
	.byte	0xc
	.byte	0xe
	.byte	0xd
	.ualong	0x141
	.byte	0
	.uleb128 0x6
	.string	"y"
	.byte	0xc
	.byte	0xf
	.byte	0xd
	.ualong	0x141
	.byte	0x48
	.uleb128 0xc
	.ualong	.LASF33
	.byte	0xc
	.byte	0x10
	.byte	0x9
	.ualong	0x34
	.byte	0x90
	.byte	0
	.uleb128 0x2
	.ualong	.LASF34
	.byte	0xc
	.byte	0x11
	.byte	0x3
	.ualong	0x49d
	.uleb128 0x3
	.ualong	0x4c9
	.uleb128 0xa
	.byte	0xdc
	.byte	0xc
	.byte	0x14
	.ualong	0x511
	.uleb128 0x6
	.string	"x"
	.byte	0xc
	.byte	0x15
	.byte	0xd
	.ualong	0x141
	.byte	0
	.uleb128 0x6
	.string	"y"
	.byte	0xc
	.byte	0x16
	.byte	0xd
	.ualong	0x141
	.byte	0x48
	.uleb128 0x6
	.string	"z"
	.byte	0xc
	.byte	0x17
	.byte	0xd
	.ualong	0x141
	.byte	0x90
	.uleb128 0xc
	.ualong	.LASF33
	.byte	0xc
	.byte	0x18
	.byte	0x9
	.ualong	0x34
	.byte	0xd8
	.byte	0
	.uleb128 0x2
	.ualong	.LASF35
	.byte	0xc
	.byte	0x19
	.byte	0x3
	.ualong	0x4da
	.uleb128 0x3
	.ualong	0x511
	.uleb128 0x7
	.ualong	.LASF36
	.byte	0x2
	.byte	0x19
	.byte	0x16
	.ualong	0x14d
	.byte	0x48
	.byte	0x3
	.byte	0x45
	.byte	0x1f
	.byte	0xd4
	.byte	0x6b
	.byte	0x50
	.byte	0x3f
	.byte	0
	.byte	0
	.byte	0xf7
	.byte	0xe2
	.byte	0xf
	.byte	0x4b
	.byte	0xd
	.byte	0x3c
	.byte	0x7b
	.byte	0
	.byte	0xb
	.byte	0xd3
	.byte	0xbb
	.byte	0x1b
	.byte	0xf0
	.byte	0x73
	.byte	0x57
	.byte	0x1
	.byte	0x47
	.byte	0xb1
	.byte	0xfa
	.byte	0x4d
	.byte	0xec
	.byte	0x59
	.byte	0x4b
	.byte	0x1
	.byte	0x8e
	.byte	0xf1
	.byte	0x9
	.byte	0xe1
	.byte	0x56
	.byte	0x19
	.byte	0x39
	.byte	0x2
	.byte	0x6c
	.byte	0xc5
	.byte	0x7c
	.byte	0xee
	.byte	0x2d
	.byte	0x22
	.byte	0x64
	.byte	0
	.byte	0x54
	.byte	0xe
	.byte	0xea
	.byte	0x2d
	.byte	0xa7
	.byte	0x25
	.byte	0xb9
	.byte	0x2
	.byte	0x68
	.byte	0x7e
	.byte	0x4a
	.byte	0x68
	.byte	0x86
	.byte	0x82
	.byte	0xda
	.byte	0
	.byte	0x51
	.byte	0x95
	.byte	0x3e
	.byte	0xb9
	.byte	0x61
	.byte	0x8e
	.byte	0x1c
	.uleb128 0x7
	.ualong	.LASF37
	.byte	0x2
	.byte	0x1a
	.byte	0x16
	.ualong	0x4d5
	.byte	0x94
	.byte	0x1
	.byte	0x7e
	.byte	0x7e
	.byte	0x31
	.byte	0xc2
	.byte	0xe5
	.byte	0xbd
	.byte	0x66
	.byte	0x2
	.byte	0x2c
	.byte	0xf0
	.byte	0x61
	.byte	0x5a
	.byte	0x90
	.byte	0xa6
	.byte	0xfe
	.byte	0
	.byte	0x12
	.byte	0x7a
	.byte	0x2f
	.byte	0xfa
	.byte	0x8d
	.byte	0xe3
	.byte	0x34
	.byte	0x1
	.byte	0xdf
	.byte	0xbf
	.byte	0x9d
	.byte	0x64
	.byte	0xa3
	.byte	0xf8
	.byte	0x77
	.byte	0
	.byte	0x6b
	.byte	0x4d
	.byte	0x3d
	.byte	0xba
	.byte	0xa1
	.byte	0x4b
	.byte	0x5e
	.byte	0x1
	.byte	0x4f
	.byte	0xed
	.byte	0x48
	.byte	0x7e
	.byte	0xa
	.byte	0x2b
	.byte	0xd8
	.byte	0x1
	.byte	0x5b
	.byte	0x44
	.byte	0x29
	.byte	0xc6
	.byte	0x48
	.byte	0x13
	.byte	0x90
	.byte	0x3
	.byte	0xa7
	.byte	0x36
	.byte	0x78
	.byte	0xfb
	.byte	0x2d
	.byte	0x98
	.byte	0x8e
	.byte	0
	.byte	0xc6
	.byte	0x85
	.byte	0x8e
	.byte	0x6
	.byte	0xb7
	.byte	0x4
	.byte	0x4
	.byte	0
	.byte	0xbe
	.byte	0x94
	.byte	0x76
	.byte	0x9f
	.byte	0xd1
	.byte	0x66
	.byte	0x50
	.byte	0x3
	.byte	0x1c
	.byte	0x21
	.byte	0xa8
	.byte	0x9c
	.byte	0xb0
	.byte	0x90
	.byte	0x22
	.byte	0x3
	.byte	0x90
	.byte	0x13
	.byte	0xfa
	.byte	0xd0
	.byte	0x76
	.byte	0x13
	.byte	0x53
	.byte	0x2
	.byte	0x65
	.byte	0x7b
	.byte	0xd0
	.byte	0x99
	.byte	0x3
	.byte	0x15
	.byte	0x42
	.byte	0x3
	.byte	0x27
	.byte	0x3e
	.byte	0x66
	.byte	0x2c
	.byte	0x97
	.byte	0xee
	.byte	0x72
	.byte	0x1
	.byte	0xe6
	.byte	0xd1
	.byte	0x1a
	.byte	0x5
	.byte	0xeb
	.byte	0xef
	.byte	0x45
	.byte	0x3
	.byte	0xd1
	.byte	0xbd
	.byte	0x99
	.byte	0x8f
	.byte	0x54
	.byte	0x44
	.byte	0x95
	.byte	0x3
	.byte	0
	.byte	0x11
	.byte	0x72
	.byte	0x29
	.byte	0x7e
	.byte	0xd0
	.byte	0xb1
	.byte	0x1
	.byte	0x18
	.byte	0x39
	.byte	0x29
	.byte	0x6a
	.byte	0x78
	.byte	0x9a
	.byte	0x3b
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x1d
	.string	"w"
	.byte	0x1
	.byte	0x5
	.byte	0x6
	.ualong	.LFB208
	.ualong	.LFE208-.LFB208
	.uleb128 0x1
	.byte	0x9c
	.ualong	0x749
	.uleb128 0x15
	.string	"r"
	.byte	0x12
	.ualong	0x749
	.ualong	.LLST0
	.uleb128 0x15
	.string	"a"
	.byte	0x25
	.ualong	0x74e
	.ualong	.LLST1
	.uleb128 0x1e
	.ualong	0x753
	.ualong	.LBB12
	.ualong	.LLRL2
	.byte	0x1
	.byte	0x5
	.byte	0x2a
	.uleb128 0x8
	.ualong	0x76c
	.ualong	.LLST3
	.uleb128 0x8
	.ualong	0x761
	.ualong	.LLST4
	.uleb128 0x16
	.ualong	0x778
	.ualong	.LBB13
	.ualong	.LLRL5
	.uaword	0x1be
	.uleb128 0x8
	.ualong	0x791
	.ualong	.LLST6
	.uleb128 0x8
	.ualong	0x786
	.ualong	.LLST4
	.uleb128 0x1f
	.ualong	0x7f5
	.ualong	.LBB15
	.ualong	.LLRL8
	.byte	0x2
	.uaword	0x1b9
	.byte	0x5
	.ualong	0x6fe
	.uleb128 0x8
	.ualong	0x7fe
	.ualong	.LLST9
	.uleb128 0x17
	.ualong	.LLRL8
	.uleb128 0x4
	.ualong	0x808
	.ualong	.LLST10
	.uleb128 0x4
	.ualong	0x812
	.ualong	.LLST11
	.uleb128 0x4
	.ualong	0x81c
	.ualong	.LLST12
	.uleb128 0x4
	.ualong	0x826
	.ualong	.LLST13
	.uleb128 0x4
	.ualong	0x830
	.ualong	.LLST14
	.uleb128 0x4
	.ualong	0x83a
	.ualong	.LLST15
	.uleb128 0x4
	.ualong	0x844
	.ualong	.LLST16
	.uleb128 0x4
	.ualong	0x84e
	.ualong	.LLST17
	.uleb128 0xf
	.ualong	0x858
	.uleb128 0xf
	.ualong	0x862
	.byte	0
	.byte	0
	.uleb128 0x16
	.ualong	0x79d
	.ualong	.LBB20
	.ualong	.LLRL18
	.uaword	0x1ba
	.uleb128 0x8
	.ualong	0x7c1
	.ualong	.LLST19
	.uleb128 0x8
	.ualong	0x7b6
	.ualong	.LLST20
	.uleb128 0x8
	.ualong	0x7ab
	.ualong	.LLST20
	.uleb128 0x17
	.ualong	.LLRL18
	.uleb128 0x4
	.ualong	0x7cc
	.ualong	.LLST22
	.uleb128 0x4
	.ualong	0x7d6
	.ualong	.LLST23
	.uleb128 0xf
	.ualong	0x7e0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x9
	.ualong	0x511
	.uleb128 0x9
	.ualong	0x51d
	.uleb128 0x10
	.ualong	.LASF38
	.byte	0x2
	.uaword	0x1bc
	.byte	0xd
	.byte	0x1
	.ualong	0x778
	.uleb128 0xb
	.string	"r"
	.byte	0x2
	.uaword	0x1bc
	.byte	0x24
	.ualong	0x749
	.uleb128 0xb
	.string	"a"
	.byte	0x2
	.uaword	0x1bc
	.byte	0x37
	.ualong	0x74e
	.byte	0
	.uleb128 0x10
	.ualong	.LASF39
	.byte	0x2
	.uaword	0x1b4
	.byte	0x1e
	.byte	0x3
	.ualong	0x79d
	.uleb128 0xb
	.string	"r"
	.byte	0x2
	.uaword	0x1b4
	.byte	0x3a
	.ualong	0x749
	.uleb128 0xb
	.string	"a"
	.byte	0x2
	.uaword	0x1b4
	.byte	0x4d
	.ualong	0x74e
	.byte	0
	.uleb128 0x10
	.ualong	.LASF40
	.byte	0x3
	.uaword	0x11e
	.byte	0x1e
	.byte	0x3
	.ualong	0x7eb
	.uleb128 0xb
	.string	"r"
	.byte	0x3
	.uaword	0x11e
	.byte	0x45
	.ualong	0x7eb
	.uleb128 0xb
	.string	"a"
	.byte	0x3
	.uaword	0x11e
	.byte	0x57
	.ualong	0x7f0
	.uleb128 0xb
	.string	"m"
	.byte	0x3
	.uaword	0x11e
	.byte	0x5e
	.ualong	0x34
	.uleb128 0x11
	.string	"k"
	.uaword	0x11f
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x11
	.string	"c"
	.uaword	0x120
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x11
	.string	"i"
	.uaword	0x121
	.byte	0x9
	.ualong	0x34
	.byte	0
	.uleb128 0x9
	.ualong	0x141
	.uleb128 0x9
	.ualong	0x14d
	.uleb128 0x20
	.ualong	.LASF44
	.byte	0x3
	.byte	0x54
	.byte	0xd
	.byte	0x1
	.uleb128 0x21
	.string	"r"
	.byte	0x3
	.byte	0x54
	.byte	0x32
	.ualong	0x7eb
	.uleb128 0x5
	.string	"t0"
	.byte	0x55
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x5
	.string	"t1"
	.byte	0x55
	.byte	0x1c
	.ualong	0xb0
	.uleb128 0x5
	.string	"t2"
	.byte	0x55
	.byte	0x2a
	.ualong	0xb0
	.uleb128 0x5
	.string	"t3"
	.byte	0x55
	.byte	0x38
	.ualong	0xb0
	.uleb128 0x5
	.string	"t4"
	.byte	0x55
	.byte	0x46
	.ualong	0xb0
	.uleb128 0x5
	.string	"t5"
	.byte	0x56
	.byte	0xe
	.ualong	0xb0
	.uleb128 0x5
	.string	"t6"
	.byte	0x56
	.byte	0x1c
	.ualong	0xb0
	.uleb128 0x5
	.string	"t7"
	.byte	0x56
	.byte	0x2a
	.ualong	0xb0
	.uleb128 0x5
	.string	"t8"
	.byte	0x56
	.byte	0x38
	.ualong	0xb0
	.uleb128 0x5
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
	.uleb128 0x3
	.uleb128 0x26
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x4
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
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
	.byte	0
	.byte	0
	.uleb128 0x9
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0x21
	.sleb128 4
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
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x10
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
	.uleb128 0x11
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
	.uleb128 0x12
	.uleb128 0x5
	.byte	0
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
	.uleb128 0x21
	.sleb128 36
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x15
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
	.byte	0
	.byte	0
	.uleb128 0x16
	.uleb128 0x1d
	.byte	0x1
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x52
	.uleb128 0x1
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
	.uleb128 0x17
	.uleb128 0xb
	.byte	0x1
	.uleb128 0x55
	.uleb128 0x17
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
	.uleb128 0x6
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
	.ualong	.Ldebug_loc3-.Ldebug_loc2
.Ldebug_loc2:
	.uaword	0x5
	.byte	0x4
	.byte	0
	.ualong	0
.Ldebug_loc0:
.LLST0:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL1-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LFE208-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0
.LLST1:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL1-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LFE208-.Ltext0
	.uleb128 0xa
	.byte	0xa3
	.uleb128 0x3
	.byte	0xa5
	.uleb128 0x5
	.uleb128 0x26
	.byte	0xa8
	.uleb128 0x2d
	.byte	0xa8
	.uleb128 0
	.byte	0x9f
	.byte	0
.LLST3:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL1-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL33-.Ltext0
	.uleb128 0xa
	.byte	0xa3
	.uleb128 0x3
	.byte	0xa5
	.uleb128 0x5
	.uleb128 0x26
	.byte	0xa8
	.uleb128 0x2d
	.byte	0xa8
	.uleb128 0
	.byte	0x9f
	.byte	0
.LLST4:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL1-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL33-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0
.LLST6:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL1-.Ltext0
	.uleb128 0x1
	.byte	0x55
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL33-.Ltext0
	.uleb128 0xa
	.byte	0xa3
	.uleb128 0x3
	.byte	0xa5
	.uleb128 0x5
	.uleb128 0x26
	.byte	0xa8
	.uleb128 0x2d
	.byte	0xa8
	.uleb128 0
	.byte	0x9f
	.byte	0
.LLST9:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL32-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0
.LLST10:
	.byte	0x4
	.uleb128 .LVL5-.Ltext0
	.uleb128 .LVL7-.Ltext0
	.uleb128 0x6
	.byte	0x5d
	.byte	0x93
	.uleb128 0x4
	.byte	0x5e
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL11-.Ltext0
	.uleb128 0x7
	.byte	0x71
	.sleb128 0
	.byte	0x93
	.uleb128 0x4
	.byte	0x5e
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST11:
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x6
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0x5c
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL11-.Ltext0
	.uleb128 0x7
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0x71
	.sleb128 12
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x8
	.byte	0x91
	.sleb128 -60
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -48
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST12:
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x6
	.byte	0x59
	.byte	0x93
	.uleb128 0x4
	.byte	0x5a
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL13-.Ltext0
	.uleb128 0x6
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0x58
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL13-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x7
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -44
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0x8
	.byte	0x91
	.sleb128 -56
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -44
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST13:
	.byte	0x4
	.uleb128 .LVL10-.Ltext0
	.uleb128 .LVL15-.Ltext0
	.uleb128 0x6
	.byte	0x54
	.byte	0x93
	.uleb128 0x4
	.byte	0x50
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL15-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0x6
	.byte	0x58
	.byte	0x93
	.uleb128 0x4
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL16-.Ltext0
	.uleb128 .LVL17-.Ltext0
	.uleb128 0x7
	.byte	0x58
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -40
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST14:
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL17-.Ltext0
	.uleb128 0x6
	.byte	0x56
	.byte	0x93
	.uleb128 0x4
	.byte	0x55
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL17-.Ltext0
	.uleb128 .LVL18-.Ltext0
	.uleb128 0x6
	.byte	0x50
	.byte	0x93
	.uleb128 0x4
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL18-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x7
	.byte	0x50
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -36
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST15:
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x71
	.sleb128 40
	.byte	0x93
	.uleb128 0x4
	.byte	0x71
	.sleb128 44
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL19-.Ltext0
	.uleb128 .LVL20-.Ltext0
	.uleb128 0x7
	.byte	0x54
	.byte	0x93
	.uleb128 0x4
	.byte	0x91
	.sleb128 -64
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST16:
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL20-.Ltext0
	.uleb128 0x8
	.byte	0x71
	.sleb128 48
	.byte	0x93
	.uleb128 0x4
	.byte	0x71
	.sleb128 52
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL20-.Ltext0
	.uleb128 .LVL21-.Ltext0
	.uleb128 0x6
	.byte	0x55
	.byte	0x93
	.uleb128 0x4
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST17:
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL21-.Ltext0
	.uleb128 0x8
	.byte	0x71
	.sleb128 56
	.byte	0x93
	.uleb128 0x4
	.byte	0x71
	.sleb128 60
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL21-.Ltext0
	.uleb128 .LVL23-.Ltext0
	.uleb128 0x6
	.byte	0x56
	.byte	0x93
	.uleb128 0x4
	.byte	0x5a
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST19:
	.byte	0x4
	.uleb128 .LVL32-.Ltext0
	.uleb128 .LVL33-.Ltext0
	.uleb128 0x2
	.byte	0x31
	.byte	0x9f
	.byte	0
.LLST20:
	.byte	0x4
	.uleb128 .LVL32-.Ltext0
	.uleb128 .LVL33-.Ltext0
	.uleb128 0x4
	.byte	0x72
	.sleb128 72
	.byte	0x9f
	.byte	0
.LLST22:
	.byte	0x4
	.uleb128 .LVL32-.Ltext0
	.uleb128 .LVL33-.Ltext0
	.uleb128 0xa
	.byte	0x9e
	.uleb128 0x8
	.8byte	0x4
	.byte	0
.LLST23:
	.byte	0x4
	.uleb128 .LVL32-.Ltext0
	.uleb128 .LVL33-.Ltext0
	.uleb128 0xa
	.byte	0x9e
	.uleb128 0x8
	.8byte	0xffffffffffffffc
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
.LLRL2:
	.byte	0x4
	.uleb128 .LBB12-.Ltext0
	.uleb128 .LBE12-.Ltext0
	.byte	0x4
	.uleb128 .LBB41-.Ltext0
	.uleb128 .LBE41-.Ltext0
	.byte	0x4
	.uleb128 .LBB42-.Ltext0
	.uleb128 .LBE42-.Ltext0
	.byte	0x4
	.uleb128 .LBB43-.Ltext0
	.uleb128 .LBE43-.Ltext0
	.byte	0
.LLRL5:
	.byte	0x4
	.uleb128 .LBB13-.Ltext0
	.uleb128 .LBE13-.Ltext0
	.byte	0x4
	.uleb128 .LBB37-.Ltext0
	.uleb128 .LBE37-.Ltext0
	.byte	0x4
	.uleb128 .LBB38-.Ltext0
	.uleb128 .LBE38-.Ltext0
	.byte	0x4
	.uleb128 .LBB39-.Ltext0
	.uleb128 .LBE39-.Ltext0
	.byte	0x4
	.uleb128 .LBB40-.Ltext0
	.uleb128 .LBE40-.Ltext0
	.byte	0
.LLRL8:
	.byte	0x4
	.uleb128 .LBB15-.Ltext0
	.uleb128 .LBE15-.Ltext0
	.byte	0x4
	.uleb128 .LBB26-.Ltext0
	.uleb128 .LBE26-.Ltext0
	.byte	0x4
	.uleb128 .LBB28-.Ltext0
	.uleb128 .LBE28-.Ltext0
	.byte	0x4
	.uleb128 .LBB30-.Ltext0
	.uleb128 .LBE30-.Ltext0
	.byte	0
.LLRL18:
	.byte	0x4
	.uleb128 .LBB20-.Ltext0
	.uleb128 .LBE20-.Ltext0
	.byte	0x4
	.uleb128 .LBB27-.Ltext0
	.uleb128 .LBE27-.Ltext0
	.byte	0x4
	.uleb128 .LBB29-.Ltext0
	.uleb128 .LBE29-.Ltext0
	.byte	0x4
	.uleb128 .LBB31-.Ltext0
	.uleb128 .LBE31-.Ltext0
	.byte	0x4
	.uleb128 .LBB32-.Ltext0
	.uleb128 .LBE32-.Ltext0
	.byte	0
.Ldebug_ranges3:
	.section	.debug_line,"",@progbits
.Ldebug_line0:
	.section	.debug_str,"MS",@progbits,1
.LASF14:
	.string	"uint64_t"
.LASF35:
	.string	"p521_gej"
.LASF0:
	.string	"long long unsigned int"
.LASF10:
	.string	"__int64_t"
.LASF27:
	.string	"p521_scalar_one"
.LASF32:
	.string	"p521_const_modinfo_scalar"
.LASF3:
	.string	"long long int"
.LASF5:
	.string	"signed char"
.LASF33:
	.string	"infinity"
.LASF2:
	.string	"long int"
.LASF21:
	.string	"modulus"
.LASF39:
	.string	"p521_gej_impl_neg"
.LASF38:
	.string	"p521_gej_neg"
.LASF1:
	.string	"unsigned int"
.LASF19:
	.string	"p521_fe"
.LASF9:
	.string	"long unsigned int"
.LASF36:
	.string	"p521_const_b"
.LASF15:
	.string	"data"
.LASF8:
	.string	"short unsigned int"
.LASF28:
	.string	"p521_scalar_zero"
.LASF43:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
.LASF16:
	.string	"secp256k1_callback"
.LASF41:
	.string	"GNU C17 13.2.0 -m2a -g -O2"
.LASF25:
	.string	"p521_const_modinfo_fe"
.LASF30:
	.string	"p521_sc_nc"
.LASF34:
	.string	"p521_ge"
.LASF4:
	.string	"long double"
.LASF22:
	.string	"modulus_inv62"
.LASF11:
	.string	"__uint64_t"
.LASF24:
	.string	"p521_fe_one"
.LASF6:
	.string	"unsigned char"
.LASF18:
	.string	"default_error_callback"
.LASF7:
	.string	"short int"
.LASF44:
	.string	"p521_fe_impl_normalize_weak"
.LASF29:
	.string	"p521_sc_n"
.LASF42:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/gejneg.c"
.LASF40:
	.string	"p521_fe_impl_negate_unchecked"
.LASF12:
	.string	"char"
.LASF26:
	.string	"p521_scalar"
.LASF31:
	.string	"p521_sc_half_n"
.LASF23:
	.string	"p521_modinv64_modinfo"
.LASF17:
	.string	"default_illegal_callback"
.LASF13:
	.string	"int64_t"
.LASF37:
	.string	"p521_ge_const_g"
.LASF20:
	.string	"p521_modinv64_signed62"
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
