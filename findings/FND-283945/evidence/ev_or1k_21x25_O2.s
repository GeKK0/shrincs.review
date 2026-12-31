	.file	"half.c"
	.section	.text
.Ltext0:
	.cfi_sections	.debug_frame
	.align 4
	.global	w
	.type	w, @function
w:
.LFB68:
.LM1:
	.cfi_startproc
.LVL0:
.LM2:
.LM3:
	l.addi	r1, r1, -88
	.cfi_def_cfa_offset 88
.LBB13:
.LBB14:
.LM4:
	l.lwz	r31, 0(r3)
.LM5:
	l.movhi	r25, hi(33488896)
.LM6:
	l.andi	r31, r31, 1
.LBE14:
.LBE13:
.LM7:
	l.or	r13, r3, r3
.LVL1:
.LBB20:
.LBB18:
.LM8:
.LM9:
.LM10:
	l.sub	r31, r0, r31
.LVL2:
.LM11:
	l.or	r3, r1, r1
.LVL3:
.LM12:
	l.ori	r25, r25, 65535
.LBE18:
.LBE20:
.LM13:
	l.sw	84(r1), r9
	.cfi_offset 9, -4
.LBB21:
.LBB19:
.LM14:
	l.and	r25, r31, r25
.LVL4:
.LM15:
.LM16:
.LM17:
	l.or	r23, r13, r13
	l.addi	r27, r1, 80
.LM18:
	l.or	r17, r3, r3
	l.or	r21, r13, r13
.LVL5:
.L2:
.LM19:
.LM20:
	l.lwz	r19, 0(r21)
	l.add	r19, r19, r25
.LM21:
	l.sw	0(r17), r19
.LM22:
.LM23:
	l.addi	r17, r17, 4
	l.sfne	r17, r27
	l.bf	.L2
	l.addi	r21, r21, 4
.LM24:
.LM25:
	l.movhi	r17, hi(2031616)
	l.ori	r17, r17, 65535
	l.and	r31, r31, r17
.LVL6:
.LM26:
	l.lwz	r17, 80(r13)
	l.add	r31, r31, r17
.LM27:
	l.sw	80(r1), r31
.LM28:
.LM29:
.LVL7:
.LM30:
	l.addi	r19, r1, 4
	l.addi	r29, r3, 84
.LM31:
	l.movhi	r27, hi(16777216)
	l.lwz	r21, 0(r1)
.LVL8:
.L3:
.LM32:
.LM33:
	l.ori	r17, r0, 1
	l.srl	r25, r21, r17
.LM34:
	l.ori	r17, r0, 24
.LM35:
	l.lwz	r21, 0(r19)
.LM36:
	l.sll	r17, r21, r17
	l.and	r17, r17, r27
.LM37:
	l.add	r17, r17, r25
.LM38:
	l.addi	r19, r19, 4
.LM39:
	l.sw	0(r23), r17
.LM40:
.LM41:
	l.sfne	r19, r29
	l.bf	.L3
	l.addi	r23, r23, 4
.LM42:
.LM43:
	l.ori	r17, r0, 1
	l.srl	r31, r31, r17
.LM44:
	l.sw	80(r13), r31
.LM45:
.LVL9:
.LBB15:
.LM46:
.LBB16:
.LBB17:
.LM47:
	l.ori	r5, r0, 84
	l.jal	memset
.LVL10:
	l.movhi	r4, hi(0)
.LVL11:
.LM48:
.LVL12:
.LBE17:
.LBE16:
.LBE15:
.LBE19:
.LBE21:
.LM49:
	l.lwz	r9, 84(r1)
	l.jr	r9
	l.addi	r1, r1, 88
	.cfi_def_cfa_offset 0
	.cfi_restore 9
	.cfi_endproc
.LFE68:
	.size	w, .-w
.Letext0:
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.4byte	0x491
	.2byte	0x5
	.byte	0x1
	.byte	0x4
	.4byte	.Ldebug_abbrev0
	.uleb128 0x15
	.4byte	.LASF33
	.byte	0x1d
	.4byte	.LASF0
	.4byte	.LASF1
	.4byte	.Ltext0
	.4byte	.Letext0-.Ltext0
	.4byte	.Ldebug_line0
	.uleb128 0x1
	.byte	0x8
	.byte	0x7
	.4byte	.LASF2
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.4byte	.LASF3
	.uleb128 0x16
	.byte	0x4
	.byte	0x5
	.string	"int"
	.uleb128 0x2
	.4byte	.LASF8
	.byte	0x4
	.byte	0xd6
	.byte	0x17
	.4byte	0x2d
	.uleb128 0x1
	.byte	0x8
	.byte	0x5
	.4byte	.LASF4
	.uleb128 0x1
	.byte	0x8
	.byte	0x4
	.4byte	.LASF5
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.4byte	.LASF6
	.uleb128 0x1
	.byte	0x2
	.byte	0x5
	.4byte	.LASF7
	.uleb128 0x2
	.4byte	.LASF9
	.byte	0x5
	.byte	0x28
	.byte	0x18
	.4byte	0x6f
	.uleb128 0x1
	.byte	0x4
	.byte	0x5
	.4byte	.LASF10
	.uleb128 0x2
	.4byte	.LASF11
	.byte	0x5
	.byte	0x2e
	.byte	0x18
	.4byte	0x87
	.uleb128 0x3
	.4byte	0x76
	.uleb128 0x1
	.byte	0x1
	.byte	0x8
	.4byte	.LASF12
	.uleb128 0x1
	.byte	0x2
	.byte	0x7
	.4byte	.LASF13
	.uleb128 0x2
	.4byte	.LASF14
	.byte	0x5
	.byte	0x34
	.byte	0x19
	.4byte	0xa1
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.4byte	.LASF15
	.uleb128 0x17
	.byte	0x4
	.uleb128 0x6
	.byte	0x8
	.byte	0x3
	.byte	0x63
	.4byte	0xcb
	.uleb128 0x8
	.string	"fn"
	.byte	0x3
	.byte	0x64
	.byte	0xc
	.4byte	0xec
	.uleb128 0x9
	.4byte	.LASF16
	.byte	0x3
	.byte	0x65
	.byte	0x11
	.4byte	0xf1
	.byte	0x4
	.byte	0
	.uleb128 0x18
	.4byte	0xdb
	.uleb128 0x4
	.4byte	0xdb
	.uleb128 0x4
	.4byte	0xa8
	.byte	0
	.uleb128 0x7
	.4byte	0xe7
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.4byte	.LASF17
	.uleb128 0x3
	.4byte	0xe0
	.uleb128 0x7
	.4byte	0xcb
	.uleb128 0x7
	.4byte	0xf6
	.uleb128 0x19
	.uleb128 0x2
	.4byte	.LASF18
	.byte	0x3
	.byte	0x66
	.byte	0x3
	.4byte	0xaa
	.uleb128 0x3
	.4byte	0xf7
	.uleb128 0xf
	.4byte	.LASF19
	.byte	0x7c
	.4byte	0x103
	.uleb128 0xf
	.4byte	.LASF20
	.byte	0x81
	.4byte	0x103
	.uleb128 0x6
	.byte	0x54
	.byte	0x6
	.byte	0x10
	.4byte	0x12f
	.uleb128 0x8
	.string	"n"
	.byte	0x6
	.byte	0x11
	.byte	0xe
	.4byte	0x12f
	.byte	0
	.uleb128 0xa
	.4byte	0x95
	.4byte	0x13f
	.uleb128 0xb
	.4byte	0x2d
	.byte	0x14
	.byte	0
	.uleb128 0x2
	.4byte	.LASF21
	.byte	0x6
	.byte	0x13
	.byte	0x3
	.4byte	0x11c
	.uleb128 0x3
	.4byte	0x13f
	.uleb128 0x10
	.4byte	.LASF26
	.byte	0x8
	.byte	0x2f
	.4byte	0x14b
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
	.uleb128 0x6
	.byte	0x48
	.byte	0x7
	.byte	0x10
	.4byte	0x1c3
	.uleb128 0x8
	.string	"v"
	.byte	0x7
	.byte	0x11
	.byte	0xd
	.4byte	0x1c3
	.byte	0
	.uleb128 0xa
	.4byte	0x63
	.4byte	0x1d3
	.uleb128 0xb
	.4byte	0x2d
	.byte	0x11
	.byte	0
	.uleb128 0x2
	.4byte	.LASF22
	.byte	0x7
	.byte	0x12
	.byte	0x3
	.4byte	0x1b0
	.uleb128 0x6
	.byte	0x4c
	.byte	0x7
	.byte	0x14
	.4byte	0x202
	.uleb128 0x9
	.4byte	.LASF23
	.byte	0x7
	.byte	0x17
	.byte	0x1c
	.4byte	0x1d3
	.byte	0
	.uleb128 0x9
	.4byte	.LASF24
	.byte	0x7
	.byte	0x1a
	.byte	0xe
	.4byte	0x95
	.byte	0x48
	.byte	0
	.uleb128 0x2
	.4byte	.LASF25
	.byte	0x7
	.byte	0x1b
	.byte	0x3
	.4byte	0x1df
	.uleb128 0x3
	.4byte	0x202
	.uleb128 0xa
	.4byte	0x82
	.4byte	0x223
	.uleb128 0xb
	.4byte	0x2d
	.byte	0x7f
	.byte	0
	.uleb128 0x3
	.4byte	0x213
	.uleb128 0x10
	.4byte	.LASF27
	.byte	0x9
	.byte	0xab
	.4byte	0x223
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
	.uleb128 0x1a
	.4byte	.LASF28
	.byte	0x2
	.2byte	0x16c
	.byte	0x24
	.4byte	0x20e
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
	.uleb128 0x1b
	.4byte	.LASF34
	.byte	0xa
	.byte	0x2
	.byte	0x7
	.4byte	0xa8
	.4byte	0x32e
	.uleb128 0x4
	.4byte	0xa8
	.uleb128 0x4
	.4byte	0x34
	.uleb128 0x4
	.4byte	0x3b
	.byte	0
	.uleb128 0x1c
	.string	"w"
	.byte	0x1
	.byte	0x3
	.byte	0x6
	.4byte	.LFB68
	.4byte	.LFE68-.LFB68
	.uleb128 0x1
	.byte	0x9c
	.4byte	0x3f0
	.uleb128 0x1d
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.4byte	0x3f0
	.4byte	.LLST0
	.uleb128 0x1e
	.4byte	0x3f5
	.4byte	.LBB13
	.4byte	.LLRL1
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x5
	.4byte	0x403
	.4byte	.LLST2
	.uleb128 0x1f
	.4byte	.LLRL1
	.uleb128 0x20
	.4byte	0x40e
	.uleb128 0x3
	.byte	0x91
	.sleb128 -88
	.uleb128 0xc
	.4byte	0x418
	.4byte	.LLST3
	.uleb128 0xc
	.4byte	0x425
	.4byte	.LLST4
	.uleb128 0xc
	.4byte	0x431
	.4byte	.LLST5
	.uleb128 0x11
	.4byte	0x43c
	.4byte	.LBB15
	.4byte	.LBE15-.LBB15
	.byte	0x2
	.2byte	0x1a2
	.uleb128 0x5
	.4byte	0x457
	.4byte	.LLST6
	.uleb128 0x5
	.4byte	0x44a
	.4byte	.LLST7
	.uleb128 0x11
	.4byte	0x465
	.4byte	.LBB16
	.4byte	.LBE16-.LBB16
	.byte	0x3
	.2byte	0x110
	.uleb128 0x5
	.4byte	0x47d
	.4byte	.LLST6
	.uleb128 0x5
	.4byte	0x472
	.4byte	.LLST7
	.uleb128 0x21
	.4byte	.LVL10
	.4byte	0x489
	.uleb128 0x12
	.uleb128 0x1
	.byte	0x54
	.uleb128 0x1
	.byte	0x30
	.uleb128 0x12
	.uleb128 0x1
	.byte	0x55
	.uleb128 0x2
	.byte	0x8
	.byte	0x54
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x7
	.4byte	0x13f
	.uleb128 0x13
	.4byte	.LASF30
	.byte	0x2
	.2byte	0x196
	.byte	0xd
	.byte	0x1
	.4byte	0x43c
	.uleb128 0xd
	.string	"r"
	.byte	0x2
	.2byte	0x196
	.byte	0x28
	.4byte	0x3f0
	.uleb128 0xe
	.string	"t"
	.2byte	0x197
	.byte	0xe
	.4byte	0x12f
	.uleb128 0x22
	.4byte	.LASF29
	.byte	0x2
	.2byte	0x198
	.byte	0xe
	.4byte	0x95
	.uleb128 0xe
	.string	"one"
	.2byte	0x199
	.byte	0xe
	.4byte	0x95
	.uleb128 0xe
	.string	"i"
	.2byte	0x19a
	.byte	0x9
	.4byte	0x34
	.byte	0
	.uleb128 0x13
	.4byte	.LASF31
	.byte	0x3
	.2byte	0x10e
	.byte	0x1e
	.byte	0x3
	.4byte	0x465
	.uleb128 0xd
	.string	"ptr"
	.byte	0x3
	.2byte	0x10e
	.byte	0x40
	.4byte	0xa8
	.uleb128 0xd
	.string	"len"
	.byte	0x3
	.2byte	0x10e
	.byte	0x4c
	.4byte	0x3b
	.byte	0
	.uleb128 0x23
	.4byte	.LASF32
	.byte	0x3
	.byte	0xee
	.byte	0x1e
	.byte	0x3
	.4byte	0x489
	.uleb128 0x14
	.string	"ptr"
	.byte	0xee
	.byte	0x3f
	.4byte	0xa8
	.uleb128 0x14
	.string	"len"
	.byte	0xee
	.byte	0x4b
	.4byte	0x3b
	.byte	0
	.uleb128 0x24
	.4byte	.LASF34
	.4byte	.LASF35
	.byte	0xb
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
	.uleb128 0x7
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0x21
	.sleb128 4
	.uleb128 0x49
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
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x6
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
	.uleb128 0x49
	.byte	0
	.uleb128 0x2
	.uleb128 0x18
	.uleb128 0x7e
	.uleb128 0x18
	.byte	0
	.byte	0
	.uleb128 0x13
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
	.uleb128 0x14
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
	.uleb128 0x15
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
	.uleb128 0x6
	.uleb128 0x10
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x16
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
	.uleb128 0x17
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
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
	.uleb128 0x26
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x1a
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
	.uleb128 0x1b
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
	.uleb128 0x1c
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
	.uleb128 0x1d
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
	.uleb128 0xb
	.byte	0x1
	.uleb128 0x55
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x20
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x18
	.byte	0
	.byte	0
	.uleb128 0x21
	.uleb128 0x48
	.byte	0x1
	.uleb128 0x7d
	.uleb128 0x1
	.uleb128 0x7f
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x22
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
	.uleb128 0x23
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
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x24
	.uleb128 0x2e
	.byte	0
	.uleb128 0x3f
	.uleb128 0x19
	.uleb128 0x3c
	.uleb128 0x19
	.uleb128 0x6e
	.uleb128 0xe
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.byte	0
	.byte	0
	.byte	0
	.section	.debug_loclists,"",@progbits
	.4byte	.Ldebug_loc3-.Ldebug_loc2
.Ldebug_loc2:
	.2byte	0x5
	.byte	0x4
	.byte	0
	.4byte	0
.Ldebug_loc0:
.LLST0:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL3-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL11-1-.Ltext0
	.uleb128 0x1
	.byte	0x5d
	.byte	0x4
	.uleb128 .LVL11-1-.Ltext0
	.uleb128 .LFE68-.Ltext0
	.uleb128 0xa
	.byte	0xa3
	.uleb128 0x3
	.byte	0xa5
	.uleb128 0x3
	.uleb128 0x26
	.byte	0xa8
	.uleb128 0x2d
	.byte	0xa8
	.uleb128 0
	.byte	0x9f
	.byte	0
.LLST2:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL3-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL11-1-.Ltext0
	.uleb128 0x1
	.byte	0x5d
	.byte	0x4
	.uleb128 .LVL11-1-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0xa
	.byte	0xa3
	.uleb128 0x3
	.byte	0xa5
	.uleb128 0x3
	.uleb128 0x26
	.byte	0xa8
	.uleb128 0x2d
	.byte	0xa8
	.uleb128 0
	.byte	0x9f
	.byte	0
.LLST3:
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x1
	.byte	0x6f
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x7
	.byte	0x7d
	.sleb128 0
	.byte	0x6
	.byte	0x31
	.byte	0x1a
	.byte	0x1f
	.byte	0x9f
	.byte	0
.LLST4:
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x1
	.byte	0x69
	.byte	0
.LLST5:
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL5-.Ltext0
	.uleb128 0x2
	.byte	0x30
	.byte	0x9f
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x2
	.byte	0x30
	.byte	0x9f
	.byte	0
.LLST6:
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x3
	.byte	0x8
	.byte	0x54
	.byte	0x9f
	.byte	0
.LLST7:
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x1
	.byte	0x51
	.byte	0
.Ldebug_loc3:
	.section	.debug_aranges,"",@progbits
	.4byte	0x1c
	.2byte	0x2
	.4byte	.Ldebug_info0
	.byte	0x4
	.byte	0
	.2byte	0
	.2byte	0
	.4byte	.Ltext0
	.4byte	.Letext0-.Ltext0
	.4byte	0
	.4byte	0
	.section	.debug_rnglists,"",@progbits
.Ldebug_ranges0:
	.4byte	.Ldebug_ranges3-.Ldebug_ranges2
.Ldebug_ranges2:
	.2byte	0x5
	.byte	0x4
	.byte	0
	.4byte	0
.LLRL1:
	.byte	0x4
	.uleb128 .LBB13-.Ltext0
	.uleb128 .LBE13-.Ltext0
	.byte	0x4
	.uleb128 .LBB20-.Ltext0
	.uleb128 .LBE20-.Ltext0
	.byte	0x4
	.uleb128 .LBB21-.Ltext0
	.uleb128 .LBE21-.Ltext0
	.byte	0
.Ldebug_ranges3:
	.section	.debug_line,"",@progbits
.Ldebug_line0:
	.4byte	.LELT0-.LSLT0
.LSLT0:
	.2byte	0x5
	.byte	0x4
	.byte	0
	.4byte	.LELTP0-.LASLTP0
.LASLTP0:
	.byte	0x1
	.byte	0x1
	.byte	0x1
	.byte	0xf6
	.byte	0xf2
	.byte	0xd
	.byte	0
	.byte	0x1
	.byte	0x1
	.byte	0x1
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0x1
	.byte	0x1
	.uleb128 0x1
	.uleb128 0x1f
	.uleb128 0x5
	.4byte	.LASF1
	.4byte	.LASF36
	.4byte	.LASF37
	.4byte	.LASF38
	.4byte	.LASF39
	.byte	0x2
	.uleb128 0x1
	.uleb128 0x1f
	.uleb128 0x2
	.uleb128 0xb
	.uleb128 0xc
	.4byte	.LASF0
	.byte	0
	.4byte	.LASF40
	.byte	0x2
	.4byte	.LASF41
	.byte	0x1
	.4byte	.LASF42
	.byte	0x1
	.4byte	.LASF43
	.byte	0x4
	.4byte	.LASF44
	.byte	0x4
	.4byte	.LASF45
	.byte	0x1
	.4byte	.LASF46
	.byte	0x1
	.4byte	.LASF47
	.byte	0x1
	.4byte	.LASF48
	.byte	0x1
	.4byte	.LASF49
	.byte	0x3
	.4byte	.LASF50
	.byte	0
.LELTP0:
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM1
	.byte	0x19
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM2
	.byte	0x1
	.byte	0x5
	.uleb128 0x16
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM3
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM4
	.byte	0x4
	.uleb128 0x2
	.byte	0x3
	.sleb128 405
	.byte	0x1
	.byte	0x5
	.uleb128 0x1f
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM5
	.byte	0x18
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM6
	.byte	0x16
	.byte	0x5
	.uleb128 0x1f
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM7
	.byte	0x4
	.uleb128 0x1
	.byte	0x3
	.sleb128 -405
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM8
	.byte	0x4
	.uleb128 0x2
	.byte	0x6
	.byte	0x3
	.sleb128 404
	.byte	0x1
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM9
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM10
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM11
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM12
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM13
	.byte	0x4
	.uleb128 0x1
	.byte	0x3
	.sleb128 -406
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM14
	.byte	0x4
	.uleb128 0x2
	.byte	0x3
	.sleb128 406
	.byte	0x1
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM15
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM16
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM17
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0x1
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM18
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0
	.byte	0x6
	.byte	0x15
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM19
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0x3
	.byte	0x6
	.byte	0x19
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM20
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x2d
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM21
	.byte	0x1
	.byte	0x5
	.uleb128 0x23
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM22
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM23
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0x1
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM24
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM25
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x26
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM26
	.byte	0x1
	.byte	0x5
	.uleb128 0x16
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM27
	.byte	0x1
	.byte	0x5
	.uleb128 0xb
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM28
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x22
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM29
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM30
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0x1
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM31
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x31
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM32
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x9
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM33
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM34
	.byte	0x1
	.byte	0x5
	.uleb128 0x31
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM35
	.byte	0x1
	.byte	0x5
	.uleb128 0x24
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM36
	.byte	0x1
	.byte	0x5
	.uleb128 0x31
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM37
	.byte	0x1
	.byte	0x5
	.uleb128 0x1f
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM38
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0x1
	.byte	0x16
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM39
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0
	.byte	0x18
	.byte	0x5
	.uleb128 0x11
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM40
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0x3
	.byte	0x6
	.byte	0x16
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM41
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0x1
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM42
	.byte	0
	.uleb128 0x2
	.byte	0x4
	.uleb128 0
	.byte	0x1a
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM43
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x16
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM44
	.byte	0x1
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM45
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM46
	.byte	0x4
	.uleb128 0x3
	.byte	0x3
	.sleb128 -146
	.byte	0x1
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM47
	.byte	0x3
	.sleb128 -18
	.byte	0x1
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM48
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM49
	.byte	0x4
	.uleb128 0x1
	.byte	0x6
	.byte	0x3
	.sleb128 -252
	.byte	0x1
	.byte	0x5
	.uleb128 0x27
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.Letext0
	.byte	0
	.uleb128 0x1
	.byte	0x1
.LELT0:
	.section	.debug_str,"MS",@progbits,1
.LASF25:
	.string	"p521_modinv32_modinfo"
.LASF8:
	.string	"size_t"
.LASF19:
	.string	"default_illegal_callback"
.LASF23:
	.string	"modulus"
.LASF29:
	.string	"mask"
.LASF16:
	.string	"data"
.LASF30:
	.string	"p521_fe_impl_half"
.LASF12:
	.string	"unsigned char"
.LASF31:
	.string	"secp256k1_memclear_explicit"
.LASF35:
	.string	"__builtin_memset"
.LASF15:
	.string	"long unsigned int"
.LASF13:
	.string	"short unsigned int"
.LASF21:
	.string	"p521_fe"
.LASF22:
	.string	"p521_modinv32_signed30"
.LASF28:
	.string	"p521_const_modinfo_fe"
.LASF34:
	.string	"memset"
.LASF32:
	.string	"secp256k1_memzero_explicit"
.LASF33:
	.string	"GNU C17 13.2.0 -g -O2"
.LASF3:
	.string	"unsigned int"
.LASF27:
	.string	"p521_modinv32_inv256"
.LASF2:
	.string	"long long unsigned int"
.LASF11:
	.string	"uint8_t"
.LASF20:
	.string	"default_error_callback"
.LASF24:
	.string	"modulus_inv30"
.LASF9:
	.string	"int32_t"
.LASF4:
	.string	"long long int"
.LASF17:
	.string	"char"
.LASF7:
	.string	"short int"
.LASF14:
	.string	"uint32_t"
.LASF10:
	.string	"long int"
.LASF18:
	.string	"secp256k1_callback"
.LASF5:
	.string	"long double"
.LASF6:
	.string	"signed char"
.LASF26:
	.string	"p521_fe_one"
	.section	.debug_line_str,"MS",@progbits,1
.LASF48:
	.string	"modinv32_impl.h"
.LASF49:
	.string	"string.h"
.LASF44:
	.string	"stdint-gcc.h"
.LASF0:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
.LASF42:
	.string	"util.h"
.LASF40:
	.string	"half.c"
.LASF39:
	.string	"/usr/lib/gcc/or1k-elf/13/include"
.LASF36:
	.string	"/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src"
.LASF38:
	.string	"/home/marian/.hermes/cache/scratch/w1502/shim"
.LASF37:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe"
.LASF41:
	.string	"field_21x25_impl.h"
.LASF45:
	.string	"field_21x25.h"
.LASF43:
	.string	"stddef.h"
.LASF50:
	.string	"<built-in>"
.LASF46:
	.string	"modinv32.h"
.LASF47:
	.string	"field.h"
.LASF1:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
