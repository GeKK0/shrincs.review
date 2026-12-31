	.file	"nw.c"
	.section	.text
.Ltext0:
	.cfi_sections	.debug_frame
	.align 4
	.global	w
	.type	w, @function
w:
.LFB92:
.LM1:
	.cfi_startproc
.LVL0:
.LM2:
.LBB4:
.LBB5:
.LM3:
.LBE5:
.LBE4:
.LM4:
	l.addi	r1, r1, -12
	.cfi_def_cfa_offset 12
.LBB9:
.LBB6:
.LM5:
	l.ori	r17, r0, 25
.LM6:
	l.lwz	r15, 64(r3)
.LM7:
	l.srl	r17, r15, r17
.LBE6:
.LBE9:
.LM8:
	l.sw	0(r1), r16
	.cfi_offset 16, -12
.LBB10:
.LBB7:
.LM9:
	l.lwz	r16, 4(r3)
.LM10:
	l.add	r16, r17, r16
.LBE7:
.LBE10:
.LM11:
	l.sw	4(r1), r18
	l.sw	8(r1), r9
	.cfi_offset 18, -8
	.cfi_offset 9, -4
.LBB11:
.LBB8:
.LM12:
	l.sfltu	r16, r17
	l.bf	.L2
	l.ori	r13, r0, 1
	l.movhi	r13, hi(0)
.L2:
.LM13:
	l.lwz	r17, 0(r3)
.LVL1:
.LM14:
	l.ori	r12, r0, 26
.LM15:
	l.add	r13, r13, r17
.LM16:
	l.srl	r17, r13, r12
.LVL2:
.LM17:
	l.lwz	r9, 12(r3)
.LM18:
	l.add	r9, r17, r9
	l.sfltu	r9, r17
	l.bf	.L3
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L3:
.LM19:
	l.lwz	r17, 8(r3)
.LVL3:
.LM20:
	l.add	r31, r31, r17
.LM21:
	l.srl	r17, r31, r12
.LVL4:
.LM22:
	l.lwz	r4, 20(r3)
.LM23:
	l.add	r4, r17, r4
	l.sfltu	r4, r17
	l.bf	.L4
	l.ori	r29, r0, 1
	l.movhi	r29, hi(0)
.L4:
.LM24:
	l.lwz	r17, 16(r3)
.LVL5:
.LM25:
	l.add	r29, r29, r17
.LM26:
	l.srl	r17, r29, r12
.LVL6:
.LM27:
	l.lwz	r5, 28(r3)
.LM28:
	l.add	r5, r17, r5
	l.sfltu	r5, r17
	l.bf	.L5
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L5:
.LM29:
	l.lwz	r17, 24(r3)
.LVL7:
.LM30:
	l.add	r27, r27, r17
.LM31:
	l.srl	r17, r27, r12
.LVL8:
.LM32:
	l.lwz	r6, 36(r3)
.LM33:
	l.add	r6, r17, r6
	l.sfltu	r6, r17
	l.bf	.L6
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L6:
.LM34:
	l.lwz	r17, 32(r3)
.LVL9:
.LM35:
.LM36:
	l.add	r25, r25, r17
.LM37:
	l.srl	r17, r25, r12
.LVL10:
.LM38:
	l.lwz	r7, 44(r3)
.LM39:
	l.add	r7, r17, r7
	l.sfltu	r7, r17
	l.bf	.L7
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L7:
.LM40:
	l.lwz	r17, 40(r3)
.LVL11:
.LM41:
	l.add	r23, r23, r17
.LM42:
	l.srl	r17, r23, r12
.LVL12:
.LM43:
	l.lwz	r8, 52(r3)
.LM44:
	l.add	r8, r17, r8
	l.sfltu	r8, r17
	l.bf	.L8
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L8:
.LM45:
	l.lwz	r17, 48(r3)
.LVL13:
.LM46:
	l.add	r21, r21, r17
.LM47:
	l.srl	r17, r21, r12
.LVL14:
.LM48:
	l.lwz	r11, 60(r3)
.LM49:
	l.add	r11, r17, r11
	l.sfltu	r11, r17
	l.bf	.L9
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L9:
.LM50:
	l.lwz	r17, 56(r3)
.LVL15:
.LM51:
	l.add	r19, r19, r17
.LM52:
	l.srl	r18, r19, r12
.LM53:
	l.lwz	r12, 68(r3)
.LVL16:
.LM54:
.LM55:
.LM56:
	l.add	r12, r18, r12
.LVL17:
.LM57:
	l.movhi	r17, hi(67043328)
.LVL18:
.LM58:
	l.sfltu	r12, r18
.LM59:
	l.movhi	r18, hi(33488896)
.LM60:
	l.ori	r17, r17, 65535
.LM61:
	l.ori	r18, r18, 65535
	l.and	r15, r15, r18
.LVL19:
.LM62:
.LM63:
.LM64:
.LM65:
.LM66:
.LM67:
.LM68:
.LM69:
.LM70:
.LM71:
.LM72:
.LM73:
.LM74:
.LM75:
.LM76:
.LM77:
.LM78:
.LM79:
.LM80:
	l.and	r13, r13, r17
.LVL20:
.LM81:
	l.and	r31, r31, r17
.LVL21:
.LM82:
	l.and	r29, r29, r17
.LVL22:
.LM83:
	l.and	r27, r27, r17
.LVL23:
.LM84:
	l.and	r25, r25, r17
.LVL24:
.LM85:
	l.and	r23, r23, r17
.LVL25:
.LM86:
	l.and	r21, r21, r17
.LVL26:
.LM87:
	l.bf	.L10
	l.ori	r18, r0, 1
	l.movhi	r18, hi(0)
.L10:
.LM88:
	l.and	r19, r19, r17
.LVL27:
.LM89:
	l.add	r17, r18, r15
.LM90:
	l.sw	4(r3), r16
.LM91:
.LM92:
	l.sw	12(r3), r9
.LM93:
.LM94:
	l.sw	0(r3), r13
.LM95:
	l.sw	8(r3), r31
.LM96:
	l.sw	16(r3), r29
	l.sw	20(r3), r4
.LM97:
.LM98:
	l.sw	24(r3), r27
	l.sw	28(r3), r5
.LM99:
.LM100:
	l.sw	32(r3), r25
	l.sw	36(r3), r6
.LM101:
.LM102:
	l.sw	40(r3), r23
	l.sw	44(r3), r7
.LM103:
.LM104:
	l.sw	48(r3), r21
	l.sw	52(r3), r8
.LM105:
.LM106:
	l.sw	56(r3), r19
	l.sw	60(r3), r11
.LM107:
.LM108:
	l.sw	64(r3), r17
.LVL28:
	l.sw	68(r3), r12
.LVL29:
.LBE8:
.LBE11:
.LM109:
	l.lwz	r16, 0(r1)
	l.lwz	r18, 4(r1)
	l.lwz	r9, 8(r1)
	l.jr	r9
	l.addi	r1, r1, 12
	.cfi_def_cfa_offset 0
	.cfi_restore 9
	.cfi_restore 18
	.cfi_restore 16
	.cfi_endproc
.LFE92:
	.size	w, .-w
.Letext0:
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.4byte	0x357
	.2byte	0x5
	.byte	0x1
	.byte	0x4
	.4byte	.Ldebug_abbrev0
	.uleb128 0xe
	.4byte	.LASF26
	.byte	0x1d
	.4byte	.LASF0
	.4byte	.LASF1
	.4byte	.Ltext0
	.4byte	.Letext0-.Ltext0
	.4byte	.Ldebug_line0
	.uleb128 0xf
	.byte	0x4
	.byte	0x5
	.string	"int"
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.4byte	.LASF2
	.uleb128 0x1
	.byte	0x8
	.byte	0x5
	.4byte	.LASF3
	.uleb128 0x1
	.byte	0x8
	.byte	0x4
	.4byte	.LASF4
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.4byte	.LASF5
	.uleb128 0x1
	.byte	0x2
	.byte	0x5
	.4byte	.LASF6
	.uleb128 0x1
	.byte	0x4
	.byte	0x5
	.4byte	.LASF7
	.uleb128 0x4
	.4byte	.LASF11
	.byte	0x3
	.byte	0x2b
	.byte	0x18
	.4byte	0x34
	.uleb128 0x1
	.byte	0x1
	.byte	0x8
	.4byte	.LASF8
	.uleb128 0x1
	.byte	0x2
	.byte	0x7
	.4byte	.LASF9
	.uleb128 0x1
	.byte	0x4
	.byte	0x7
	.4byte	.LASF10
	.uleb128 0x4
	.4byte	.LASF12
	.byte	0x3
	.byte	0x37
	.byte	0x19
	.4byte	0x84
	.uleb128 0x1
	.byte	0x8
	.byte	0x7
	.4byte	.LASF13
	.uleb128 0x10
	.byte	0x4
	.uleb128 0x5
	.byte	0x8
	.byte	0x4
	.byte	0x63
	.4byte	0xae
	.uleb128 0x8
	.string	"fn"
	.byte	0x4
	.byte	0x64
	.byte	0xc
	.4byte	0xcf
	.uleb128 0x9
	.4byte	.LASF14
	.byte	0x4
	.byte	0x65
	.byte	0x11
	.4byte	0xd4
	.byte	0x4
	.byte	0
	.uleb128 0x11
	.4byte	0xbe
	.uleb128 0xa
	.4byte	0xbe
	.uleb128 0xa
	.4byte	0x8b
	.byte	0
	.uleb128 0x6
	.4byte	0xca
	.uleb128 0x1
	.byte	0x1
	.byte	0x6
	.4byte	.LASF15
	.uleb128 0x7
	.4byte	0xc3
	.uleb128 0x6
	.4byte	0xae
	.uleb128 0x6
	.4byte	0xd9
	.uleb128 0x12
	.uleb128 0x4
	.4byte	.LASF16
	.byte	0x4
	.byte	0x66
	.byte	0x3
	.4byte	0x8d
	.uleb128 0x7
	.4byte	0xda
	.uleb128 0xb
	.4byte	.LASF17
	.byte	0x7c
	.4byte	0xe6
	.uleb128 0xb
	.4byte	.LASF18
	.byte	0x81
	.4byte	0xe6
	.uleb128 0x5
	.byte	0x48
	.byte	0x5
	.byte	0x10
	.4byte	0x112
	.uleb128 0x8
	.string	"n"
	.byte	0x5
	.byte	0x11
	.byte	0xe
	.4byte	0x112
	.byte	0
	.uleb128 0xc
	.4byte	0x78
	.4byte	0x121
	.uleb128 0xd
	.4byte	0x2d
	.byte	0
	.uleb128 0x4
	.4byte	.LASF19
	.byte	0x5
	.byte	0x13
	.byte	0x3
	.4byte	0xff
	.uleb128 0x7
	.4byte	0x121
	.uleb128 0x13
	.4byte	.LASF24
	.byte	0x7
	.byte	0x2f
	.byte	0x16
	.4byte	0x12d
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
	.uleb128 0x5
	.byte	0x48
	.byte	0x6
	.byte	0x14
	.4byte	0x19a
	.uleb128 0x8
	.string	"v"
	.byte	0x6
	.byte	0x15
	.byte	0xd
	.4byte	0x19a
	.byte	0
	.uleb128 0xc
	.4byte	0x57
	.4byte	0x1a9
	.uleb128 0xd
	.4byte	0x2d
	.byte	0
	.uleb128 0x4
	.4byte	.LASF20
	.byte	0x6
	.byte	0x16
	.byte	0x3
	.4byte	0x187
	.uleb128 0x5
	.byte	0x50
	.byte	0x6
	.byte	0x18
	.4byte	0x1d8
	.uleb128 0x9
	.4byte	.LASF21
	.byte	0x6
	.byte	0x1b
	.byte	0x1c
	.4byte	0x1a9
	.byte	0
	.uleb128 0x9
	.4byte	.LASF22
	.byte	0x6
	.byte	0x1e
	.byte	0xe
	.4byte	0x78
	.byte	0x48
	.byte	0
	.uleb128 0x4
	.4byte	.LASF23
	.byte	0x6
	.byte	0x1f
	.byte	0x3
	.4byte	0x1b5
	.uleb128 0x7
	.4byte	0x1d8
	.uleb128 0x14
	.4byte	.LASF25
	.byte	0x2
	.2byte	0x191
	.byte	0x24
	.4byte	0x1e4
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
	.4byte	.LFB92
	.4byte	.LFE92-.LFB92
	.uleb128 0x1
	.byte	0x9c
	.4byte	0x2de
	.uleb128 0x16
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.4byte	0x2de
	.uleb128 0x1
	.byte	0x53
	.uleb128 0x17
	.4byte	0x2e3
	.4byte	.LBB4
	.4byte	.LLRL0
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x18
	.4byte	0x2ec
	.4byte	.LLST1
	.uleb128 0x19
	.4byte	.LLRL0
	.uleb128 0x3
	.4byte	0x2f6
	.4byte	.LLST2
	.uleb128 0x3
	.4byte	0x300
	.4byte	.LLST3
	.uleb128 0x3
	.4byte	0x30a
	.4byte	.LLST4
	.uleb128 0x3
	.4byte	0x314
	.4byte	.LLST5
	.uleb128 0x3
	.4byte	0x31e
	.4byte	.LLST6
	.uleb128 0x3
	.4byte	0x328
	.4byte	.LLST7
	.uleb128 0x3
	.4byte	0x332
	.4byte	.LLST8
	.uleb128 0x3
	.4byte	0x33c
	.4byte	.LLST9
	.uleb128 0x3
	.4byte	0x346
	.4byte	.LLST10
	.uleb128 0x1a
	.4byte	0x350
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x6
	.4byte	0x121
	.uleb128 0x1b
	.4byte	.LASF27
	.byte	0x2
	.byte	0x54
	.byte	0xd
	.byte	0x1
	.uleb128 0x1c
	.string	"r"
	.byte	0x2
	.byte	0x54
	.byte	0x32
	.4byte	0x2de
	.uleb128 0x2
	.string	"t0"
	.byte	0x55
	.byte	0xe
	.4byte	0x78
	.uleb128 0x2
	.string	"t1"
	.byte	0x55
	.byte	0x1c
	.4byte	0x78
	.uleb128 0x2
	.string	"t2"
	.byte	0x55
	.byte	0x2a
	.4byte	0x78
	.uleb128 0x2
	.string	"t3"
	.byte	0x55
	.byte	0x38
	.4byte	0x78
	.uleb128 0x2
	.string	"t4"
	.byte	0x55
	.byte	0x46
	.4byte	0x78
	.uleb128 0x2
	.string	"t5"
	.byte	0x56
	.byte	0xe
	.4byte	0x78
	.uleb128 0x2
	.string	"t6"
	.byte	0x56
	.byte	0x1c
	.4byte	0x78
	.uleb128 0x2
	.string	"t7"
	.byte	0x56
	.byte	0x2a
	.4byte	0x78
	.uleb128 0x2
	.string	"t8"
	.byte	0x56
	.byte	0x38
	.4byte	0x78
	.uleb128 0x2
	.string	"x"
	.byte	0x57
	.byte	0xe
	.4byte	0x78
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
	.uleb128 0x26
	.byte	0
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
	.sleb128 4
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
	.uleb128 0x15
	.byte	0x1
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x12
	.uleb128 0x26
	.byte	0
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
	.4byte	.Ldebug_loc3-.Ldebug_loc2
.Ldebug_loc2:
	.2byte	0x5
	.byte	0x4
	.byte	0
	.4byte	0
.Ldebug_loc0:
.LLST1:
	.byte	0x4
	.uleb128 .LVL0-.Ltext0
	.uleb128 .LVL29-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0
.LLST2:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 4
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 0
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 4
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST3:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 12
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 8
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 12
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST4:
	.byte	0x4
	.uleb128 .LVL5-.Ltext0
	.uleb128 .LVL6-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 20
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 16
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 20
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST5:
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL8-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 28
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 24
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 28
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST6:
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL10-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 36
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL10-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 32
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 36
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST7:
	.byte	0x4
	.uleb128 .LVL11-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 44
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL12-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 40
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 44
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST8:
	.byte	0x4
	.uleb128 .LVL13-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 52
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL14-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 48
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 52
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST9:
	.byte	0x4
	.uleb128 .LVL15-.Ltext0
	.uleb128 .LVL18-.Ltext0
	.uleb128 0x7
	.byte	0x61
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 60
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL18-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 56
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 60
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST10:
	.byte	0x4
	.uleb128 .LVL16-.Ltext0
	.uleb128 .LVL17-.Ltext0
	.uleb128 0x6
	.byte	0x5f
	.byte	0x93
	.uleb128 0x4
	.byte	0x5c
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL17-.Ltext0
	.uleb128 .LVL19-.Ltext0
	.uleb128 0x8
	.byte	0x5f
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 68
	.byte	0x93
	.uleb128 0x4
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
.LLRL0:
	.byte	0x4
	.uleb128 .LBB4-.Ltext0
	.uleb128 .LBE4-.Ltext0
	.byte	0x4
	.uleb128 .LBB9-.Ltext0
	.uleb128 .LBE9-.Ltext0
	.byte	0x4
	.uleb128 .LBB10-.Ltext0
	.uleb128 .LBE10-.Ltext0
	.byte	0x4
	.uleb128 .LBB11-.Ltext0
	.uleb128 .LBE11-.Ltext0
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
	.uleb128 0x4
	.4byte	.LASF1
	.4byte	.LASF28
	.4byte	.LASF29
	.4byte	.LASF30
	.byte	0x2
	.uleb128 0x1
	.uleb128 0x1f
	.uleb128 0x2
	.uleb128 0xb
	.uleb128 0x8
	.4byte	.LASF0
	.byte	0
	.4byte	.LASF31
	.byte	0x2
	.4byte	.LASF32
	.byte	0x1
	.4byte	.LASF33
	.byte	0x3
	.4byte	.LASF34
	.byte	0x1
	.4byte	.LASF35
	.byte	0x1
	.4byte	.LASF36
	.byte	0x1
	.4byte	.LASF37
	.byte	0x1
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
	.byte	0x4
	.uleb128 0x2
	.byte	0x69
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM4
	.byte	0x4
	.uleb128 0x1
	.byte	0x6
	.byte	0x3
	.sleb128 -82
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM5
	.byte	0x4
	.uleb128 0x2
	.byte	0x6b
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM6
	.byte	0x16
	.byte	0x5
	.uleb128 0x38
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM7
	.byte	0x18
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM8
	.byte	0x4
	.uleb128 0x1
	.byte	0x3
	.sleb128 -84
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM9
	.byte	0x4
	.uleb128 0x2
	.byte	0x69
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM10
	.byte	0x1b
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM11
	.byte	0x4
	.uleb128 0x1
	.byte	0x3
	.sleb128 -86
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM12
	.byte	0x4
	.uleb128 0x2
	.byte	0x6d
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM13
	.byte	0x13
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM14
	.byte	0x1c
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM15
	.byte	0x16
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM16
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM17
	.byte	0x12
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM18
	.byte	0x1c
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM19
	.byte	0x12
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM20
	.byte	0x1c
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM21
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM22
	.byte	0x11
	.byte	0x5
	.uleb128 0x2a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM23
	.byte	0x1d
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM24
	.byte	0x11
	.byte	0x5
	.uleb128 0x2a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM25
	.byte	0x1d
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM26
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM27
	.byte	0x10
	.byte	0x5
	.uleb128 0x38
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM28
	.byte	0x1e
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM29
	.byte	0x10
	.byte	0x5
	.uleb128 0x38
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM30
	.byte	0x1e
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM31
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM32
	.byte	0xf
	.byte	0x5
	.uleb128 0x46
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM33
	.byte	0x1f
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM34
	.byte	0xf
	.byte	0x5
	.uleb128 0x46
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM35
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM36
	.byte	0x6
	.byte	0x1e
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM37
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM38
	.byte	0xf
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM39
	.byte	0x1f
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM40
	.byte	0xf
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM41
	.byte	0x1f
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM42
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM43
	.byte	0xe
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM44
	.byte	0x20
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM45
	.byte	0xe
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM46
	.byte	0x20
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM47
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM48
	.byte	0xd
	.byte	0x5
	.uleb128 0x2a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM49
	.byte	0x21
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM50
	.byte	0xd
	.byte	0x5
	.uleb128 0x2a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM51
	.byte	0x21
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM52
	.byte	0x18
	.byte	0x5
	.uleb128 0xf
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM53
	.byte	0x3
	.sleb128 -11
	.byte	0x1
	.byte	0x5
	.uleb128 0x38
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM54
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM55
	.byte	0x1
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM56
	.byte	0x6
	.byte	0x21
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM57
	.byte	0x10
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM58
	.byte	0x1e
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM59
	.byte	0xd
	.byte	0x5
	.uleb128 0x1f
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM60
	.byte	0x1a
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM61
	.byte	0x14
	.byte	0x5
	.uleb128 0x1f
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM62
	.byte	0x6
	.byte	0x19
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM63
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM64
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM65
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM66
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM67
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM68
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM69
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM70
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM71
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM72
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM73
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM74
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM75
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM76
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM77
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM78
	.byte	0x1
	.byte	0x5
	.uleb128 0x17
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM79
	.byte	0x19
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM80
	.byte	0x6
	.byte	0xe
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM81
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM82
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM83
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM84
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM85
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM86
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM87
	.byte	0x18
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM88
	.byte	0x1
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM89
	.byte	0x1
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM90
	.byte	0x10
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM91
	.byte	0x6
	.byte	0x20
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM92
	.byte	0x6
	.byte	0xf
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM93
	.byte	0x6
	.byte	0x1f
	.byte	0x5
	.uleb128 0x21
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM94
	.byte	0x6
	.byte	0xe
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM95
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM96
	.byte	0x18
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM97
	.byte	0x6
	.byte	0x1e
	.byte	0x5
	.uleb128 0x2f
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM98
	.byte	0x6
	.byte	0x11
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM99
	.byte	0x6
	.byte	0x1d
	.byte	0x5
	.uleb128 0x3d
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM100
	.byte	0x6
	.byte	0x12
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM101
	.byte	0x6
	.byte	0x1d
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM102
	.byte	0x6
	.byte	0x12
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM103
	.byte	0x6
	.byte	0x1c
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM104
	.byte	0x6
	.byte	0x13
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM105
	.byte	0x6
	.byte	0x1b
	.byte	0x5
	.uleb128 0x21
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM106
	.byte	0x6
	.byte	0x14
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM107
	.byte	0x6
	.byte	0x1a
	.byte	0x5
	.uleb128 0x2f
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM108
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x37
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM109
	.byte	0x4
	.uleb128 0x1
	.byte	0x3
	.sleb128 -97
	.byte	0x1
	.byte	0x5
	.uleb128 0x31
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
	.string	"p521_const_modinfo_fe"
.LASF11:
	.string	"int64_t"
.LASF17:
	.string	"default_illegal_callback"
.LASF21:
	.string	"modulus"
.LASF12:
	.string	"uint64_t"
.LASF22:
	.string	"modulus_inv62"
.LASF14:
	.string	"data"
.LASF8:
	.string	"unsigned char"
.LASF23:
	.string	"p521_modinv64_modinfo"
.LASF10:
	.string	"long unsigned int"
.LASF9:
	.string	"short unsigned int"
.LASF19:
	.string	"p521_fe"
.LASF27:
	.string	"p521_fe_impl_normalize_weak"
.LASF26:
	.string	"GNU C17 13.2.0 -g -O2"
.LASF2:
	.string	"unsigned int"
.LASF13:
	.string	"long long unsigned int"
.LASF18:
	.string	"default_error_callback"
.LASF3:
	.string	"long long int"
.LASF15:
	.string	"char"
.LASF20:
	.string	"p521_modinv64_signed62"
.LASF6:
	.string	"short int"
.LASF7:
	.string	"long int"
.LASF16:
	.string	"secp256k1_callback"
.LASF4:
	.string	"long double"
.LASF5:
	.string	"signed char"
.LASF24:
	.string	"p521_fe_one"
	.section	.debug_line_str,"MS",@progbits,1
.LASF0:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/nw.c"
.LASF34:
	.string	"util.h"
.LASF30:
	.string	"/usr/lib/gcc/or1k-elf/13/include"
.LASF28:
	.string	"/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src"
.LASF33:
	.string	"stdint-gcc.h"
.LASF29:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe"
.LASF31:
	.string	"nw.c"
.LASF36:
	.string	"modinv64.h"
.LASF37:
	.string	"field.h"
.LASF35:
	.string	"field_9x58.h"
.LASF1:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
.LASF32:
	.string	"field_9x58_impl.h"
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
