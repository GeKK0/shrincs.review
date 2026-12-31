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
.LFB71:
	.loc 1 3 20
	.cfi_startproc
.LVL0:
	.loc 1 3 22
.LBB13:
.LBB14:
	.file 2 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h"
	.loc 2 407 5
	.loc 2 408 5
	.loc 2 408 31 is_stmt 0
	mov.l	@r4,r0
	.loc 2 409 14
	mov	#20,r1
.LBE14:
.LBE13:
	.loc 1 3 20
	mov.l	r8,@-r15
	.cfi_def_cfa_offset 4
	.cfi_offset 8, -4
	mov	r4,r6
.LBB25:
.LBB21:
	.loc 2 409 14
	mov.l	.L11,r7
	mov	r4,r2
.LBE21:
.LBE25:
	.loc 1 3 20
	mov.l	r9,@-r15
	.cfi_def_cfa_offset 8
	.cfi_offset 9, -8
.LBB26:
.LBB22:
	.loc 2 408 31
	and	#1,r0
.LBE22:
.LBE26:
	.loc 1 3 20
	mov.l	r10,@-r15
	.cfi_def_cfa_offset 12
	.cfi_offset 10, -12
.LBB27:
.LBB23:
	.loc 2 408 14
	neg	r0,r10
.LVL1:
	.loc 2 409 5 is_stmt 1
.LBE23:
.LBE27:
	.loc 1 3 20 is_stmt 0
	add	#-84,r15
	.cfi_def_cfa_offset 96
.LBB28:
.LBB24:
	.loc 2 409 14
	and	r10,r7
.LVL2:
	.loc 2 410 5 is_stmt 1
	.loc 2 411 5
	.loc 2 411 19 discriminator 1
	mov	r15,r5
	.loc 2 409 14 is_stmt 0
	mov	r15,r3
.LVL3:
	.align 2
.L2:
	.loc 2 411 30 is_stmt 1 discriminator 3
	.loc 2 411 41 is_stmt 0 discriminator 3
	mov.l	@r2+,r0
	.loc 2 411 19 discriminator 1
	dt	r1
	.loc 2 411 45 discriminator 3
	add	r7,r0
	.loc 2 411 26 is_stmt 1 discriminator 3
	.loc 2 411 19 discriminator 1
	bf.s	.L2
	mov.l	r0,@r3+
	.loc 2 412 5
	.loc 2 412 38 is_stmt 0
	mov.l	.L12,r1
	mov	r15,r7
.LVL4:
	mov.l	@r15,r3
	add	#4,r7
	.loc 2 415 49
	mov	#20,r2
	movi20s	#16777216,r9
	.loc 2 412 38
	and	r1,r10
.LVL5:
	.loc 2 412 22
	mov.l	@(80,r4),r1
	add	r1,r10
	.loc 2 412 11
	mov.l	r10,@(80,r5)
	.loc 2 413 34 is_stmt 1
	.loc 2 414 5
.LVL6:
	.loc 2 414 19 discriminator 1
	.align 2
.L3:
	.loc 2 415 9
	.loc 2 415 25 is_stmt 0
	mov	r3,r8
	.loc 2 415 36
	mov.l	@r7+,r3
	.loc 2 415 25
	shlr	r8
	.loc 2 414 19 discriminator 1
	dt	r2
	.loc 2 415 49
	mov	r3,r1
	shll16	r1
	shll8	r1
	mov	r1,r0
	and	r9,r0
	.loc 2 415 31
	add	r8,r0
	.loc 2 414 26 is_stmt 1 discriminator 3
	.loc 2 414 19 discriminator 1
	bf.s	.L3
	mov.l	r0,@r6+
	.loc 2 417 5
	.loc 2 417 22 is_stmt 0
	shlr	r10
.LBB15:
.LBB16:
.LBB17:
	.file 3 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/util.h"
	.loc 3 254 5
	mov	r15,r2
.LBE17:
.LBE16:
.LBE15:
	.loc 2 417 14
	mov.l	r10,@(80,r4)
	.loc 2 418 5 is_stmt 1
.LVL7:
.LBB20:
	.loc 3 272 5
.LBB19:
.LBB18:
	.loc 3 254 5
	mov	#0,r0
	mov	#21,r1
.LVL8:
.L5:
	dt	r1
	bf.s	.L5
	mov.l	r0,@r2+
	.loc 3 255 5
.LVL9:
.LBE18:
.LBE19:
.LBE20:
.LBE24:
.LBE28:
	.loc 1 3 39 is_stmt 0
	add	#84,r15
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
.L13:
	.align 2
.L11:
	.long	33554431
.L12:
	.long	2097151
	.cfi_endproc
.LFE71:
	.size	_w, .-_w
.Letext0:
	.file 4 "/usr/lib/gcc/sh-elf/13/include/stddef.h"
	.file 5 "/usr/sh-elf/include/machine/_default_types.h"
	.file 6 "/usr/sh-elf/include/sys/_stdint.h"
	.file 7 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25.h"
	.file 8 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32.h"
	.file 9 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h"
	.file 10 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv32_impl.h"
	.file 11 "/usr/sh-elf/include/string.h"
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.ualong	0x48f
	.uaword	0x5
	.byte	0x1
	.byte	0x4
	.ualong	.Ldebug_abbrev0
	.uleb128 0x14
	.ualong	.LASF33
	.byte	0x1d
	.ualong	.LASF34
	.ualong	.LASF35
	.ualong	.Ltext0
	.ualong	.Letext0-.Ltext0
	.ualong	.Ldebug_line0
	.uleb128 0x15
	.byte	0x4
	.byte	0x5
	.string	"int"
	.uleb128 0x1
	.ualong	.LASF5
	.byte	0x4
	.byte	0xd6
	.byte	0x17
	.ualong	0x39
	.uleb128 0x2
	.byte	0x4
	.byte	0x7
	.ualong	.LASF0
	.uleb128 0x2
	.byte	0x4
	.byte	0x5
	.ualong	.LASF1
	.uleb128 0x2
	.byte	0x8
	.byte	0x5
	.ualong	.LASF2
	.uleb128 0x2
	.byte	0x8
	.byte	0x4
	.ualong	.LASF3
	.uleb128 0x2
	.byte	0x1
	.byte	0x6
	.ualong	.LASF4
	.uleb128 0x1
	.ualong	.LASF6
	.byte	0x5
	.byte	0x2b
	.byte	0x18
	.ualong	0x68
	.uleb128 0x2
	.byte	0x1
	.byte	0x8
	.ualong	.LASF7
	.uleb128 0x2
	.byte	0x2
	.byte	0x5
	.ualong	.LASF8
	.uleb128 0x2
	.byte	0x2
	.byte	0x7
	.ualong	.LASF9
	.uleb128 0x1
	.ualong	.LASF10
	.byte	0x5
	.byte	0x4d
	.byte	0x18
	.ualong	0x40
	.uleb128 0x1
	.ualong	.LASF11
	.byte	0x5
	.byte	0x4f
	.byte	0x19
	.ualong	0x95
	.uleb128 0x2
	.byte	0x4
	.byte	0x7
	.ualong	.LASF12
	.uleb128 0x2
	.byte	0x8
	.byte	0x7
	.ualong	.LASF13
	.uleb128 0x16
	.byte	0x4
	.uleb128 0x2
	.byte	0x1
	.byte	0x6
	.ualong	.LASF14
	.uleb128 0x3
	.ualong	0xa5
	.uleb128 0x6
	.ualong	0xac
	.uleb128 0x6
	.ualong	0xbb
	.uleb128 0x17
	.uleb128 0x1
	.ualong	.LASF15
	.byte	0x6
	.byte	0x18
	.byte	0x13
	.ualong	0x5c
	.uleb128 0x3
	.ualong	0xbc
	.uleb128 0x1
	.ualong	.LASF16
	.byte	0x6
	.byte	0x2c
	.byte	0x13
	.ualong	0x7d
	.uleb128 0x1
	.ualong	.LASF17
	.byte	0x6
	.byte	0x30
	.byte	0x14
	.ualong	0x89
	.uleb128 0x7
	.byte	0x8
	.byte	0x3
	.byte	0x63
	.ualong	0x106
	.uleb128 0x8
	.string	"fn"
	.byte	0x3
	.byte	0x64
	.byte	0xc
	.ualong	0x116
	.uleb128 0x9
	.ualong	.LASF18
	.byte	0x3
	.byte	0x65
	.byte	0x11
	.ualong	0xb6
	.byte	0x4
	.byte	0
	.uleb128 0x18
	.ualong	0x116
	.uleb128 0x4
	.ualong	0xb1
	.uleb128 0x4
	.ualong	0xa3
	.byte	0
	.uleb128 0x6
	.ualong	0x106
	.uleb128 0x1
	.ualong	.LASF19
	.byte	0x3
	.byte	0x66
	.byte	0x3
	.ualong	0xe5
	.uleb128 0x3
	.ualong	0x11b
	.uleb128 0xf
	.ualong	.LASF20
	.byte	0x7c
	.ualong	0x127
	.uleb128 0xf
	.ualong	.LASF21
	.byte	0x81
	.ualong	0x127
	.uleb128 0x7
	.byte	0x54
	.byte	0x7
	.byte	0x10
	.ualong	0x153
	.uleb128 0x8
	.string	"n"
	.byte	0x7
	.byte	0x11
	.byte	0xe
	.ualong	0x153
	.byte	0
	.uleb128 0xa
	.ualong	0xd9
	.ualong	0x163
	.uleb128 0xb
	.ualong	0x39
	.byte	0x14
	.byte	0
	.uleb128 0x1
	.ualong	.LASF22
	.byte	0x7
	.byte	0x13
	.byte	0x3
	.ualong	0x140
	.uleb128 0x3
	.ualong	0x163
	.uleb128 0x10
	.ualong	.LASF27
	.byte	0x9
	.byte	0x2f
	.ualong	0x16f
	.byte	0x54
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
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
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
	.byte	0x10
	.ualong	0x1e7
	.uleb128 0x8
	.string	"v"
	.byte	0x8
	.byte	0x11
	.byte	0xd
	.ualong	0x1e7
	.byte	0
	.uleb128 0xa
	.ualong	0xcd
	.ualong	0x1f7
	.uleb128 0xb
	.ualong	0x39
	.byte	0x11
	.byte	0
	.uleb128 0x1
	.ualong	.LASF23
	.byte	0x8
	.byte	0x12
	.byte	0x3
	.ualong	0x1d4
	.uleb128 0x7
	.byte	0x4c
	.byte	0x8
	.byte	0x14
	.ualong	0x226
	.uleb128 0x9
	.ualong	.LASF24
	.byte	0x8
	.byte	0x17
	.byte	0x1c
	.ualong	0x1f7
	.byte	0
	.uleb128 0x9
	.ualong	.LASF25
	.byte	0x8
	.byte	0x1a
	.byte	0xe
	.ualong	0xd9
	.byte	0x48
	.byte	0
	.uleb128 0x1
	.ualong	.LASF26
	.byte	0x8
	.byte	0x1b
	.byte	0x3
	.ualong	0x203
	.uleb128 0x3
	.ualong	0x226
	.uleb128 0xa
	.ualong	0xc8
	.ualong	0x247
	.uleb128 0xb
	.ualong	0x39
	.byte	0x7f
	.byte	0
	.uleb128 0x3
	.ualong	0x237
	.uleb128 0x10
	.ualong	.LASF28
	.byte	0xa
	.byte	0xab
	.ualong	0x247
	.byte	0x80
	.byte	0xff
	.byte	0x55
	.byte	0x33
	.byte	0x49
	.byte	0xc7
	.byte	0x5d
	.byte	0x3b
	.byte	0x11
	.byte	0xf
	.byte	0xe5
	.byte	0xc3
	.byte	0x59
	.byte	0xd7
	.byte	0xed
	.byte	0xcb
	.byte	0x21
	.byte	0x1f
	.byte	0x75
	.byte	0x53
	.byte	0x69
	.byte	0xe7
	.byte	0x7d
	.byte	0x5b
	.byte	0x31
	.byte	0x2f
	.byte	0x5
	.byte	0xe3
	.byte	0x79
	.byte	0xf7
	.byte	0xd
	.byte	0xeb
	.byte	0x41
	.byte	0x3f
	.byte	0x95
	.byte	0x73
	.byte	0x89
	.byte	0x7
	.byte	0x9d
	.byte	0x7b
	.byte	0x51
	.byte	0x4f
	.byte	0x25
	.byte	0x3
	.byte	0x99
	.byte	0x17
	.byte	0x2d
	.byte	0xb
	.byte	0x61
	.byte	0x5f
	.byte	0xb5
	.byte	0x93
	.byte	0xa9
	.byte	0x27
	.byte	0xbd
	.byte	0x9b
	.byte	0x71
	.byte	0x6f
	.byte	0x45
	.byte	0x23
	.byte	0xb9
	.byte	0x37
	.byte	0x4d
	.byte	0x2b
	.byte	0x81
	.byte	0x7f
	.byte	0xd5
	.byte	0xb3
	.byte	0xc9
	.byte	0x47
	.byte	0xdd
	.byte	0xbb
	.byte	0x91
	.byte	0x8f
	.byte	0x65
	.byte	0x43
	.byte	0xd9
	.byte	0x57
	.byte	0x6d
	.byte	0x4b
	.byte	0xa1
	.byte	0x9f
	.byte	0xf5
	.byte	0xd3
	.byte	0xe9
	.byte	0x67
	.byte	0xfd
	.byte	0xdb
	.byte	0xb1
	.byte	0xaf
	.byte	0x85
	.byte	0x63
	.byte	0xf9
	.byte	0x77
	.byte	0x8d
	.byte	0x6b
	.byte	0xc1
	.byte	0xbf
	.byte	0x15
	.byte	0xf3
	.byte	0x9
	.byte	0x87
	.byte	0x1d
	.byte	0xfb
	.byte	0xd1
	.byte	0xcf
	.byte	0xa5
	.byte	0x83
	.byte	0x19
	.byte	0x97
	.byte	0xad
	.byte	0x8b
	.byte	0xe1
	.byte	0xdf
	.byte	0x35
	.byte	0x13
	.byte	0x29
	.byte	0xa7
	.byte	0x3d
	.byte	0x1b
	.byte	0xf1
	.byte	0xef
	.byte	0xc5
	.byte	0xa3
	.byte	0x39
	.byte	0xb7
	.byte	0xcd
	.byte	0xab
	.byte	0x1
	.uleb128 0x19
	.ualong	.LASF29
	.byte	0x2
	.uaword	0x16c
	.byte	0x24
	.ualong	0x232
	.byte	0x4c
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0
	.byte	0
	.byte	0x7
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.uleb128 0x1a
	.ualong	.LASF36
	.byte	0xb
	.byte	0x21
	.byte	0x9
	.ualong	0xa3
	.ualong	0x352
	.uleb128 0x4
	.ualong	0xa3
	.uleb128 0x4
	.ualong	0x26
	.uleb128 0x4
	.ualong	0x2d
	.byte	0
	.uleb128 0x1b
	.string	"w"
	.byte	0x1
	.byte	0x3
	.byte	0x6
	.ualong	.LFB71
	.ualong	.LFE71-.LFB71
	.uleb128 0x1
	.byte	0x9c
	.ualong	0x3fd
	.uleb128 0x1c
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.ualong	0x3fd
	.uleb128 0x1
	.byte	0x54
	.uleb128 0x1d
	.ualong	0x402
	.ualong	.LBB13
	.ualong	.LLRL0
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x5
	.ualong	0x410
	.ualong	.LLST1
	.uleb128 0x1e
	.ualong	.LLRL0
	.uleb128 0x1f
	.ualong	0x41b
	.uleb128 0x3
	.byte	0x91
	.sleb128 -96
	.uleb128 0xc
	.ualong	0x425
	.ualong	.LLST2
	.uleb128 0xc
	.ualong	0x432
	.ualong	.LLST3
	.uleb128 0xc
	.ualong	0x43e
	.ualong	.LLST4
	.uleb128 0x11
	.ualong	0x449
	.ualong	.LBB15
	.ualong	.LLRL5
	.byte	0x2
	.uaword	0x1a2
	.uleb128 0x5
	.ualong	0x464
	.ualong	.LLST6
	.uleb128 0x5
	.ualong	0x457
	.ualong	.LLST7
	.uleb128 0x11
	.ualong	0x472
	.ualong	.LBB16
	.ualong	.LLRL5
	.byte	0x3
	.uaword	0x110
	.uleb128 0x5
	.ualong	0x486
	.ualong	.LLST6
	.uleb128 0x5
	.ualong	0x47b
	.ualong	.LLST7
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x6
	.ualong	0x163
	.uleb128 0x12
	.ualong	.LASF31
	.byte	0x2
	.uaword	0x196
	.byte	0xd
	.byte	0x1
	.ualong	0x449
	.uleb128 0xd
	.string	"r"
	.byte	0x2
	.uaword	0x196
	.byte	0x28
	.ualong	0x3fd
	.uleb128 0xe
	.string	"t"
	.uaword	0x197
	.byte	0xe
	.ualong	0x153
	.uleb128 0x20
	.ualong	.LASF30
	.byte	0x2
	.uaword	0x198
	.byte	0xe
	.ualong	0xd9
	.uleb128 0xe
	.string	"one"
	.uaword	0x199
	.byte	0xe
	.ualong	0xd9
	.uleb128 0xe
	.string	"i"
	.uaword	0x19a
	.byte	0x9
	.ualong	0x26
	.byte	0
	.uleb128 0x12
	.ualong	.LASF32
	.byte	0x3
	.uaword	0x10e
	.byte	0x1e
	.byte	0x3
	.ualong	0x472
	.uleb128 0xd
	.string	"ptr"
	.byte	0x3
	.uaword	0x10e
	.byte	0x40
	.ualong	0xa3
	.uleb128 0xd
	.string	"len"
	.byte	0x3
	.uaword	0x10e
	.byte	0x4c
	.ualong	0x2d
	.byte	0
	.uleb128 0x21
	.ualong	.LASF37
	.byte	0x3
	.byte	0xee
	.byte	0x1e
	.byte	0x3
	.uleb128 0x13
	.string	"ptr"
	.byte	0xee
	.byte	0x3f
	.ualong	0xa3
	.uleb128 0x13
	.string	"len"
	.byte	0xee
	.byte	0x4b
	.ualong	0x2d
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
	.uleb128 0x3
	.uleb128 0x26
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x4
	.uleb128 0x5
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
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
	.uleb128 0x1
	.byte	0x1
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xb
	.uleb128 0x21
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x2f
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0xc
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0xd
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
	.uleb128 0xe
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
	.uleb128 0xf
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0x21
	.sleb128 3
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0x21
	.sleb128 33
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x10
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0x21
	.sleb128 22
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x11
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
	.uleb128 0x21
	.sleb128 5
	.byte	0
	.byte	0
	.uleb128 0x12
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
	.uleb128 0x13
	.uleb128 0x5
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
	.uleb128 0x14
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
	.uleb128 0x15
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
	.uleb128 0x16
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x17
	.uleb128 0x26
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x18
	.uleb128 0x15
	.byte	0x1
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x19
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
	.uleb128 0x1a
	.uleb128 0x2e
	.byte	0x1
	.uleb128 0x3f
	.uleb128 0x19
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
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x3c
	.uleb128 0x19
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x1b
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
	.uleb128 0x2
	.uleb128 0x18
	.byte	0
	.byte	0
	.uleb128 0x1d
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
	.uleb128 0x1e
	.uleb128 0xb
	.byte	0x1
	.uleb128 0x55
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x1f
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x18
	.byte	0
	.byte	0
	.uleb128 0x20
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
	.uleb128 0x21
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
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x1
	.byte	0x54
	.byte	0
.LLST2:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL5-.Ltext0
	.uleb128 0x1
	.byte	0x5a
	.byte	0
.LLST3:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x1
	.byte	0x57
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL5-.Ltext0
	.uleb128 0x9
	.byte	0x7a
	.sleb128 0
	.byte	0xc
	.ualong	0x1ffffff
	.byte	0x1a
	.byte	0x9f
	.byte	0
.LLST4:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL3-.Ltext0
	.uleb128 0x2
	.byte	0x30
	.byte	0x9f
	.byte	0
.LLST6:
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x3
	.byte	0x8
	.byte	0x54
	.byte	0x9f
	.byte	0
.LLST7:
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x1
	.byte	0x52
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x1
	.byte	0x55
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
	.uleb128 .LBB13-.Ltext0
	.uleb128 .LBE13-.Ltext0
	.byte	0x4
	.uleb128 .LBB25-.Ltext0
	.uleb128 .LBE25-.Ltext0
	.byte	0x4
	.uleb128 .LBB26-.Ltext0
	.uleb128 .LBE26-.Ltext0
	.byte	0x4
	.uleb128 .LBB27-.Ltext0
	.uleb128 .LBE27-.Ltext0
	.byte	0x4
	.uleb128 .LBB28-.Ltext0
	.uleb128 .LBE28-.Ltext0
	.byte	0
.LLRL5:
	.byte	0x4
	.uleb128 .LBB15-.Ltext0
	.uleb128 .LBE15-.Ltext0
	.byte	0x4
	.uleb128 .LBB20-.Ltext0
	.uleb128 .LBE20-.Ltext0
	.byte	0
.Ldebug_ranges3:
	.section	.debug_line,"",@progbits
.Ldebug_line0:
	.section	.debug_str,"MS",@progbits,1
.LASF29:
	.string	"p521_const_modinfo_fe"
.LASF6:
	.string	"__uint8_t"
.LASF20:
	.string	"default_illegal_callback"
.LASF33:
	.string	"GNU C17 13.2.0 -m2a -g -O2"
.LASF24:
	.string	"modulus"
.LASF10:
	.string	"__int32_t"
.LASF9:
	.string	"short unsigned int"
.LASF14:
	.string	"char"
.LASF26:
	.string	"p521_modinv32_modinfo"
.LASF18:
	.string	"data"
.LASF31:
	.string	"p521_fe_impl_half"
.LASF27:
	.string	"p521_fe_one"
.LASF32:
	.string	"secp256k1_memclear_explicit"
.LASF12:
	.string	"long unsigned int"
.LASF5:
	.string	"size_t"
.LASF23:
	.string	"p521_modinv32_signed30"
.LASF7:
	.string	"unsigned char"
.LASF36:
	.string	"memset"
.LASF37:
	.string	"secp256k1_memzero_explicit"
.LASF11:
	.string	"__uint32_t"
.LASF0:
	.string	"unsigned int"
.LASF28:
	.string	"p521_modinv32_inv256"
.LASF13:
	.string	"long long unsigned int"
.LASF15:
	.string	"uint8_t"
.LASF21:
	.string	"default_error_callback"
.LASF25:
	.string	"modulus_inv30"
.LASF16:
	.string	"int32_t"
.LASF34:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
.LASF22:
	.string	"p521_fe"
.LASF2:
	.string	"long long int"
.LASF30:
	.string	"mask"
.LASF8:
	.string	"short int"
.LASF35:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
.LASF17:
	.string	"uint32_t"
.LASF1:
	.string	"long int"
.LASF19:
	.string	"secp256k1_callback"
.LASF3:
	.string	"long double"
.LASF4:
	.string	"signed char"
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
