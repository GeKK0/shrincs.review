	.file	"half.c"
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
	l.addi	r1, r1, -72
	.cfi_def_cfa_offset 72
	l.sw	64(r1), r2
.LBB8:
.LBB6:
.LM5:
	l.lwz	r27, 4(r3)
	.cfi_offset 2, -8
.LM6:
	l.movhi	r2, hi(0)
	l.andi	r25, r27, 1
.LBE6:
.LBE8:
.LM7:
	l.sw	28(r1), r14
	l.sw	32(r1), r16
	l.sw	36(r1), r18
	l.sw	40(r1), r20
	l.sw	44(r1), r22
	l.sw	48(r1), r24
	l.sw	52(r1), r26
	l.sw	56(r1), r28
	l.sw	60(r1), r30
	l.sw	68(r1), r9
	.cfi_offset 14, -44
	.cfi_offset 16, -40
	.cfi_offset 18, -36
	.cfi_offset 20, -32
	.cfi_offset 22, -28
	.cfi_offset 24, -24
	.cfi_offset 26, -20
	.cfi_offset 28, -16
	.cfi_offset 30, -12
	.cfi_offset 9, -4
.LBB9:
.LBB7:
.LM8:
	l.sfne	r2, r25
.LM9:
	l.lwz	r19, 12(r3)
	l.ori	r5, r0, 1
.LM10:
	l.sub	r8, r19, r25
.LM11:
	l.bf	.L2
	l.lwz	r17, 20(r3)
	l.movhi	r5, hi(0)
.L2:
.LM12:
	l.sfltu	r8, r19
.LM13:
	l.sub	r11, r17, r25
.LM14:
	l.ori	r30, r0, 1
	l.bf	.L3
	l.lwz	r19, 28(r3)
	l.movhi	r30, hi(0)
.L3:
.LM15:
	l.sfltu	r11, r17
.LM16:
	l.sub	r12, r19, r25
.LM17:
	l.ori	r26, r0, 1
	l.bf	.L4
	l.lwz	r17, 36(r3)
	l.movhi	r26, hi(0)
.L4:
.LM18:
	l.sfltu	r12, r19
.LM19:
	l.sub	r15, r17, r25
.LM20:
	l.ori	r23, r0, 1
	l.bf	.L5
	l.lwz	r19, 44(r3)
	l.movhi	r23, hi(0)
.L5:
.LM21:
	l.sfltu	r15, r17
.LM22:
	l.sub	r13, r19, r25
.LM23:
	l.ori	r21, r0, 1
	l.bf	.L6
	l.lwz	r17, 52(r3)
	l.movhi	r21, hi(0)
.L6:
.LM24:
	l.sfltu	r13, r19
.LM25:
	l.sub	r31, r17, r25
.LM26:
	l.ori	r19, r0, 1
	l.bf	.L7
	l.lwz	r6, 60(r3)
	l.movhi	r19, hi(0)
.L7:
.LM27:
	l.sfltu	r31, r17
.LM28:
	l.sub	r29, r6, r25
.LM29:
	l.sub	r7, r2, r25
.LM30:
	l.bf	.L8
	l.ori	r4, r0, 1
	l.movhi	r4, hi(0)
.L8:
.LM31:
	l.sfltu	r29, r6
.LM32:
	l.lwz	r17, 68(r3)
.LM33:
	l.sub	r2, r2, r5
.LM34:
	l.sub	r17, r17, r25
.LM35:
	l.bf	.L9
	l.ori	r6, r0, 1
	l.movhi	r6, hi(0)
.L9:
.LM36:
	l.movhi	r16, hi(67043328)
.LM37:
	l.sfltu	r17, r7
.LM38:
	l.ori	r16, r16, 65535
.LM39:
	l.add	r5, r27, r7
.LM40:
	l.and	r16, r2, r16
.LM41:
	l.bf	.L10
	l.ori	r7, r0, 1
	l.movhi	r7, hi(0)
.L10:
.LM42:
	l.movhi	r25, hi(33488896)
	l.ori	r25, r25, 65535
.LM43:
	l.sfltu	r5, r27
.LM44:
	l.and	r2, r2, r25
.LM45:
	l.lwz	r9, 8(r3)
.LM46:
	l.lwz	r14, 16(r3)
.LM47:
	l.lwz	r28, 24(r3)
.LM48:
	l.lwz	r24, 32(r3)
.LM49:
	l.lwz	r22, 40(r3)
.LM50:
	l.lwz	r20, 48(r3)
.LM51:
	l.add	r9, r9, r16
.LM52:
	l.add	r14, r14, r16
.LM53:
	l.add	r28, r28, r16
.LM54:
	l.add	r24, r24, r16
.LM55:
	l.add	r22, r22, r16
.LM56:
	l.add	r20, r20, r16
.LM57:
	l.ori	r25, r0, 1
.LVL1:
.LM58:
.LM59:
	l.bf	.L11
	l.lwz	r18, 0(r3)
	l.movhi	r25, hi(0)
.L11:
	l.add	r18, r18, r16
.LVL2:
	l.add	r25, r25, r18
.LM60:
	l.lwz	r18, 64(r3)
.LM61:
	l.add	r2, r2, r18
.LM62:
	l.add	r30, r30, r9
.LM63:
	l.add	r7, r7, r2
.LM64:
	l.lwz	r9, 56(r3)
.LVL3:
.LM65:
.LM66:
.LM67:
.LM68:
.LM69:
.LM70:
	l.ori	r2, r0, 31
.LM71:
	l.add	r9, r9, r16
.LVL4:
	l.add	r6, r6, r9
.LM72:
	l.sll	r9, r25, r2
.LM73:
	l.sll	r2, r30, r2
	l.sw	4(r1), r2
.LM74:
	l.add	r26, r26, r14
.LVL5:
.LM75:
.LM76:
	l.ori	r2, r0, 31
	l.sll	r2, r26, r2
	l.sw	8(r1), r2
.LM77:
	l.add	r23, r23, r28
.LVL6:
.LM78:
.LM79:
	l.ori	r2, r0, 31
	l.sll	r2, r23, r2
	l.sw	12(r1), r2
.LM80:
	l.add	r21, r21, r24
.LVL7:
.LM81:
.LM82:
	l.ori	r2, r0, 31
	l.sll	r2, r21, r2
	l.sw	16(r1), r2
.LM83:
	l.add	r19, r19, r22
.LVL8:
.LM84:
.LM85:
	l.ori	r2, r0, 31
	l.sll	r2, r19, r2
	l.sw	20(r1), r2
.LM86:
	l.add	r4, r4, r20
.LVL9:
.LM87:
.LM88:
.LM89:
.LM90:
.LM91:
	l.ori	r2, r0, 31
.LM92:
	l.ori	r16, r0, 25
.LVL10:
.LM93:
	l.sll	r2, r4, r2
.LM94:
	l.movhi	r27, hi(33554432)
.LM95:
	l.sw	0(r1), r9
.LM96:
	l.sw	24(r1), r2
.LM97:
	l.ori	r9, r0, 1
.LM98:
	l.sll	r18, r31, r16
.LM99:
	l.ori	r2, r0, 25
.LM100:
	l.sll	r22, r8, r16
.LM101:
	l.sll	r14, r11, r16
.LM102:
	l.sll	r28, r12, r16
.LM103:
	l.sll	r24, r15, r16
.LM104:
	l.sll	r20, r13, r16
.LM105:
	l.srl	r30, r30, r9
.LVL11:
.LM106:
	l.srl	r26, r26, r9
.LVL12:
.LM107:
	l.and	r18, r18, r27
.LM108:
	l.srl	r4, r4, r9
.LVL13:
.LM109:
	l.sll	r16, r29, r16
.LM110:
	l.srl	r5, r5, r9
	l.srl	r25, r25, r9
.LM111:
	l.srl	r8, r8, r9
.LM112:
	l.srl	r11, r11, r9
.LM113:
	l.srl	r12, r12, r9
.LVL14:
	l.srl	r23, r23, r9
.LVL15:
.LM114:
	l.srl	r15, r15, r9
.LVL16:
	l.srl	r21, r21, r9
.LVL17:
.LM115:
	l.srl	r13, r13, r9
.LVL18:
	l.srl	r19, r19, r9
.LVL19:
.LM116:
	l.srl	r31, r31, r9
.LM117:
	l.sll	r9, r17, r2
.LM118:
	l.and	r22, r22, r27
.LM119:
	l.and	r14, r14, r27
.LM120:
	l.and	r28, r28, r27
.LM121:
	l.and	r24, r24, r27
.LM122:
	l.and	r20, r20, r27
.LM123:
	l.and	r16, r16, r27
.LM124:
	l.add	r19, r18, r19
.LM125:
	l.and	r9, r9, r27
.LM126:
	l.ori	r18, r0, 1
	l.ori	r27, r0, 31
.LM127:
	l.add	r16, r16, r4
.LM128:
	l.add	r25, r25, r22
.LM129:
	l.sll	r4, r6, r27
.LM130:
	l.lwz	r22, 4(r1)
.LM131:
	l.add	r21, r20, r21
.LM132:
	l.srl	r29, r29, r18
.LVL20:
.LM133:
	l.lwz	r20, 20(r1)
.LM134:
	l.srl	r6, r6, r18
.LVL21:
.LM135:
	l.lwz	r2, 0(r1)
.LM136:
	l.or	r8, r22, r8
.LM137:
	l.or	r5, r2, r5
.LM138:
	l.add	r22, r14, r30
.LM139:
	l.add	r23, r24, r23
.LM140:
	l.add	r14, r28, r26
.LM141:
	l.lwz	r30, 8(r1)
.LM142:
	l.lwz	r26, 12(r1)
.LM143:
	l.lwz	r24, 16(r1)
.LM144:
	l.or	r11, r30, r11
.LM145:
	l.or	r12, r26, r12
.LM146:
	l.or	r15, r24, r15
.LM147:
	l.or	r13, r20, r13
.LM148:
	l.sll	r27, r7, r27
.LM149:
	l.lwz	r20, 24(r1)
.LM150:
	l.srl	r17, r17, r18
.LVL22:
.LM151:
	l.or	r31, r20, r31
.LM152:
	l.add	r9, r9, r6
.LM153:
	l.or	r29, r4, r29
.LM154:
	l.sw	8(r3), r22
.LM155:
	l.sw	16(r3), r14
.LM156:
	l.sw	48(r3), r16
.LM157:
	l.srl	r7, r7, r18
.LVL23:
.LM158:
	l.sw	56(r3), r9
.LM159:
	l.sw	0(r3), r25
	l.sw	4(r3), r5
.LM160:
.LM161:
	l.sw	12(r3), r8
.LM162:
.LM163:
	l.sw	20(r3), r11
.LM164:
.LM165:
	l.sw	24(r3), r23
	l.sw	28(r3), r12
.LM166:
.LM167:
	l.sw	32(r3), r21
	l.sw	36(r3), r15
.LM168:
.LM169:
	l.sw	40(r3), r19
	l.sw	44(r3), r13
.LM170:
.LM171:
	l.sw	52(r3), r31
.LM172:
.LM173:
	l.or	r17, r17, r27
.LM174:
	l.sw	60(r3), r29
.LM175:
.LM176:
	l.sw	68(r3), r17
	l.sw	64(r3), r7
.LVL24:
.LBE7:
.LBE9:
.LM177:
	l.lwz	r14, 28(r1)
	l.lwz	r16, 32(r1)
	l.lwz	r18, 36(r1)
	l.lwz	r20, 40(r1)
	l.lwz	r22, 44(r1)
	l.lwz	r24, 48(r1)
	l.lwz	r26, 52(r1)
	l.lwz	r28, 56(r1)
	l.lwz	r30, 60(r1)
	l.lwz	r2, 64(r1)
	l.lwz	r9, 68(r1)
	l.jr	r9
	l.addi	r1, r1, 72
	.cfi_def_cfa_offset 0
	.cfi_restore 9
	.cfi_restore 2
	.cfi_restore 30
	.cfi_restore 28
	.cfi_restore 26
	.cfi_restore 24
	.cfi_restore 22
	.cfi_restore 20
	.cfi_restore 18
	.cfi_restore 16
	.cfi_restore 14
	.cfi_endproc
.LFE92:
	.size	w, .-w
.Letext0:
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.4byte	0x377
	.2byte	0x5
	.byte	0x1
	.byte	0x4
	.4byte	.Ldebug_abbrev0
	.uleb128 0xf
	.4byte	.LASF27
	.byte	0x1d
	.4byte	.LASF0
	.4byte	.LASF1
	.4byte	.Ltext0
	.4byte	.Letext0-.Ltext0
	.4byte	.Ldebug_line0
	.uleb128 0x10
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
	.uleb128 0x11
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
	.uleb128 0x12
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
	.uleb128 0x13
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
	.uleb128 0x14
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
	.uleb128 0x15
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
	.uleb128 0x16
	.string	"w"
	.byte	0x1
	.byte	0x3
	.byte	0x6
	.4byte	.LFB92
	.4byte	.LFE92-.LFB92
	.uleb128 0x1
	.byte	0x9c
	.4byte	0x2e3
	.uleb128 0x17
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.4byte	0x2e3
	.uleb128 0x1
	.byte	0x53
	.uleb128 0x18
	.4byte	0x2e8
	.4byte	.LBB4
	.4byte	.LLRL0
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x19
	.4byte	0x2f2
	.4byte	.LLST1
	.uleb128 0x1a
	.4byte	.LLRL0
	.uleb128 0x3
	.4byte	0x2fd
	.4byte	.LLST2
	.uleb128 0x3
	.4byte	0x308
	.4byte	.LLST3
	.uleb128 0x3
	.4byte	0x313
	.4byte	.LLST4
	.uleb128 0x3
	.4byte	0x31e
	.4byte	.LLST5
	.uleb128 0x3
	.4byte	0x329
	.4byte	.LLST6
	.uleb128 0x3
	.4byte	0x334
	.4byte	.LLST7
	.uleb128 0x3
	.4byte	0x33f
	.4byte	.LLST8
	.uleb128 0x3
	.4byte	0x34a
	.4byte	.LLST9
	.uleb128 0x3
	.4byte	0x355
	.4byte	.LLST10
	.uleb128 0xe
	.4byte	0x360
	.uleb128 0xe
	.4byte	0x36d
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x6
	.4byte	0x121
	.uleb128 0x1b
	.4byte	.LASF28
	.byte	0x2
	.2byte	0x1bb
	.byte	0xd
	.byte	0x1
	.uleb128 0x1c
	.string	"r"
	.byte	0x2
	.2byte	0x1bb
	.byte	0x28
	.4byte	0x2e3
	.uleb128 0x2
	.string	"t0"
	.2byte	0x1bc
	.byte	0xe
	.4byte	0x78
	.uleb128 0x2
	.string	"t1"
	.2byte	0x1bc
	.byte	0x1c
	.4byte	0x78
	.uleb128 0x2
	.string	"t2"
	.2byte	0x1bc
	.byte	0x2a
	.4byte	0x78
	.uleb128 0x2
	.string	"t3"
	.2byte	0x1bc
	.byte	0x38
	.4byte	0x78
	.uleb128 0x2
	.string	"t4"
	.2byte	0x1bc
	.byte	0x46
	.4byte	0x78
	.uleb128 0x2
	.string	"t5"
	.2byte	0x1bd
	.byte	0xe
	.4byte	0x78
	.uleb128 0x2
	.string	"t6"
	.2byte	0x1bd
	.byte	0x1c
	.4byte	0x78
	.uleb128 0x2
	.string	"t7"
	.2byte	0x1bd
	.byte	0x2a
	.4byte	0x78
	.uleb128 0x2
	.string	"t8"
	.2byte	0x1bd
	.byte	0x38
	.4byte	0x78
	.uleb128 0x1d
	.4byte	.LASF26
	.byte	0x2
	.2byte	0x1be
	.byte	0xe
	.4byte	0x78
	.uleb128 0x2
	.string	"one"
	.2byte	0x1bf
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
	.uleb128 0x5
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
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xf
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
	.uleb128 0x10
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
	.uleb128 0x11
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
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
	.uleb128 0x26
	.byte	0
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
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x15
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
	.uleb128 0x16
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
	.uleb128 0x17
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
	.uleb128 0x18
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
	.uleb128 0x19
	.uleb128 0x5
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x1a
	.uleb128 0xb
	.byte	0x1
	.uleb128 0x55
	.uleb128 0x17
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
	.uleb128 0x5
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
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x1d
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
	.uleb128 .LVL24-.Ltext0
	.uleb128 0x1
	.byte	0x53
	.byte	0
.LLST2:
	.byte	0x4
	.uleb128 .LVL1-.Ltext0
	.uleb128 .LVL2-.Ltext0
	.uleb128 0x6
	.byte	0x62
	.byte	0x93
	.uleb128 0x4
	.byte	0x6b
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL2-.Ltext0
	.uleb128 .LVL3-.Ltext0
	.uleb128 0x7
	.byte	0x73
	.sleb128 0
	.byte	0x93
	.uleb128 0x4
	.byte	0x6b
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST3:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL11-.Ltext0
	.uleb128 0x6
	.byte	0x6e
	.byte	0x93
	.uleb128 0x4
	.byte	0x58
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST4:
	.byte	0x4
	.uleb128 .LVL5-.Ltext0
	.uleb128 .LVL12-.Ltext0
	.uleb128 0x6
	.byte	0x6a
	.byte	0x93
	.uleb128 0x4
	.byte	0x5b
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST5:
	.byte	0x4
	.uleb128 .LVL6-.Ltext0
	.uleb128 .LVL14-.Ltext0
	.uleb128 0x6
	.byte	0x67
	.byte	0x93
	.uleb128 0x4
	.byte	0x5c
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST6:
	.byte	0x4
	.uleb128 .LVL7-.Ltext0
	.uleb128 .LVL16-.Ltext0
	.uleb128 0x6
	.byte	0x65
	.byte	0x93
	.uleb128 0x4
	.byte	0x5f
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST7:
	.byte	0x4
	.uleb128 .LVL8-.Ltext0
	.uleb128 .LVL18-.Ltext0
	.uleb128 0x6
	.byte	0x63
	.byte	0x93
	.uleb128 0x4
	.byte	0x5d
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST8:
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL13-.Ltext0
	.uleb128 0x6
	.byte	0x54
	.byte	0x93
	.uleb128 0x4
	.byte	0x6f
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST9:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL4-.Ltext0
	.uleb128 0x7
	.byte	0x59
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 60
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL4-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x8
	.byte	0x73
	.sleb128 56
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 60
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL20-.Ltext0
	.uleb128 0x6
	.byte	0x56
	.byte	0x93
	.uleb128 0x4
	.byte	0x6d
	.byte	0x93
	.uleb128 0x4
	.byte	0
.LLST10:
	.byte	0x4
	.uleb128 .LVL3-.Ltext0
	.uleb128 .LVL9-.Ltext0
	.uleb128 0x8
	.byte	0x62
	.byte	0x93
	.uleb128 0x4
	.byte	0x73
	.sleb128 68
	.byte	0x93
	.uleb128 0x4
	.byte	0x4
	.uleb128 .LVL9-.Ltext0
	.uleb128 .LVL22-.Ltext0
	.uleb128 0x6
	.byte	0x57
	.byte	0x93
	.uleb128 0x4
	.byte	0x61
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
	.uleb128 .LBB8-.Ltext0
	.uleb128 .LBE8-.Ltext0
	.byte	0x4
	.uleb128 .LBB9-.Ltext0
	.uleb128 .LBE9-.Ltext0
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
	.4byte	.LASF29
	.4byte	.LASF30
	.4byte	.LASF31
	.byte	0x2
	.uleb128 0x1
	.uleb128 0x1f
	.uleb128 0x2
	.uleb128 0xb
	.uleb128 0x8
	.4byte	.LASF0
	.byte	0
	.4byte	.LASF32
	.byte	0x2
	.4byte	.LASF33
	.byte	0x1
	.4byte	.LASF34
	.byte	0x3
	.4byte	.LASF35
	.byte	0x1
	.4byte	.LASF36
	.byte	0x1
	.4byte	.LASF37
	.byte	0x1
	.4byte	.LASF38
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
	.byte	0x3
	.sleb128 441
	.byte	0x1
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
	.sleb128 -441
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM5
	.byte	0x4
	.uleb128 0x2
	.byte	0x3
	.sleb128 441
	.byte	0x1
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM6
	.byte	0x19
	.byte	0x5
	.uleb128 0x1a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM7
	.byte	0x4
	.uleb128 0x1
	.byte	0x3
	.sleb128 -443
	.byte	0x1
	.byte	0x5
	.uleb128 0x14
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM8
	.byte	0x4
	.uleb128 0x2
	.byte	0x3
	.sleb128 443
	.byte	0x1
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM9
	.byte	0x15
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM10
	.byte	0x1b
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM11
	.byte	0x15
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM12
	.byte	0x19
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM13
	.byte	0x1
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM14
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM15
	.byte	0x1
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM16
	.byte	0x1
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM17
	.byte	0x1
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM18
	.byte	0x1
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM19
	.byte	0x18
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM20
	.byte	0x16
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM21
	.byte	0x18
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM22
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM23
	.byte	0x1
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM24
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM25
	.byte	0x1
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM26
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM27
	.byte	0x1
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM28
	.byte	0x1
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM29
	.byte	0x14
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM30
	.byte	0x1a
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM31
	.byte	0x1
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM32
	.byte	0x13
	.byte	0x5
	.uleb128 0x38
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM33
	.byte	0x18
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM34
	.byte	0x1b
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM35
	.byte	0x16
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM36
	.byte	0x15
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM37
	.byte	0x1a
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM38
	.byte	0x14
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM39
	.byte	0x18
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM40
	.byte	0x16
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM41
	.byte	0x1a
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM42
	.byte	0x1
	.byte	0x5
	.uleb128 0x18
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM43
	.byte	0x15
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM44
	.byte	0x19
	.byte	0x5
	.uleb128 0x18
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM45
	.byte	0x11
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM46
	.byte	0x1
	.byte	0x5
	.uleb128 0x2a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM47
	.byte	0x1
	.byte	0x5
	.uleb128 0x38
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM48
	.byte	0x1
	.byte	0x5
	.uleb128 0x46
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM49
	.byte	0x18
	.byte	0x5
	.uleb128 0xe
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM50
	.byte	0x1
	.byte	0x5
	.uleb128 0x1c
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM51
	.byte	0x1a
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM52
	.byte	0x1
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM53
	.byte	0x1
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM54
	.byte	0x18
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM55
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM56
	.byte	0x1
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM57
	.byte	0x16
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM58
	.byte	0x6
	.byte	0x14
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM59
	.byte	0x6
	.byte	0x1a
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM60
	.byte	0x14
	.byte	0x5
	.uleb128 0x38
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM61
	.byte	0x1c
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM62
	.byte	0x15
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM63
	.byte	0x19
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM64
	.byte	0x12
	.byte	0x5
	.uleb128 0x2a
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM65
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM66
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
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
	.uleb128 0x10
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM69
	.byte	0x1
	.byte	0x5
	.uleb128 0x1b
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM70
	.byte	0x6
	.byte	0x1b
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM71
	.byte	0x14
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM72
	.byte	0x1a
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM73
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM74
	.byte	0x12
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM75
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x26
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM76
	.byte	0x6
	.byte	0x1d
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM77
	.byte	0x11
	.byte	0x5
	.uleb128 0x29
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM78
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM79
	.byte	0x6
	.byte	0x1d
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM80
	.byte	0x11
	.byte	0x5
	.uleb128 0x8
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM81
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x10
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM82
	.byte	0x6
	.byte	0x1e
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM83
	.byte	0x10
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM84
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x1b
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM85
	.byte	0x6
	.byte	0x1f
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM86
	.byte	0xf
	.byte	0x5
	.uleb128 0x1e
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM87
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x26
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM88
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM89
	.byte	0x18
	.byte	0x5
	.uleb128 0x20
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM90
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM91
	.byte	0x6
	.byte	0x1d
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM92
	.byte	0x11
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM93
	.byte	0x1d
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM94
	.byte	0x11
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM95
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM96
	.byte	0x1d
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM97
	.byte	0x11
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM98
	.byte	0x1c
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM99
	.byte	0x19
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM100
	.byte	0x10
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM101
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM102
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM103
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM104
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM105
	.byte	0x14
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM106
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM107
	.byte	0x1a
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM108
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM109
	.byte	0x1
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM110
	.byte	0x11
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM111
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM112
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM113
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM114
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM115
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM116
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM117
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM118
	.byte	0x10
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM119
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM120
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM121
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM122
	.byte	0x18
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM123
	.byte	0x19
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM124
	.byte	0x16
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM125
	.byte	0x19
	.byte	0x5
	.uleb128 0x25
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM126
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM127
	.byte	0x16
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM128
	.byte	0x11
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM129
	.byte	0x1e
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM130
	.byte	0x11
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM131
	.byte	0x1a
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM132
	.byte	0x1a
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM133
	.byte	0x15
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM134
	.byte	0x19
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM135
	.byte	0x10
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM136
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM137
	.byte	0x16
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM138
	.byte	0x18
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM139
	.byte	0x19
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM140
	.byte	0x16
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM141
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM142
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM143
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM144
	.byte	0x15
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM145
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM146
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM147
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM148
	.byte	0x1a
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM149
	.byte	0x15
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM150
	.byte	0x19
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM151
	.byte	0x15
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM152
	.byte	0x18
	.byte	0x5
	.uleb128 0x19
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM153
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM154
	.byte	0x11
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM155
	.byte	0x18
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM156
	.byte	0x1b
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM157
	.byte	0x19
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM158
	.byte	0x16
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM159
	.byte	0x10
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM160
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM161
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM162
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM163
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM164
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM165
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM166
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM167
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM168
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM169
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM170
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM171
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM172
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM173
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM174
	.byte	0x16
	.byte	0x5
	.uleb128 0xd
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM175
	.byte	0x6
	.byte	0x18
	.byte	0x5
	.uleb128 0x5
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM176
	.byte	0x6
	.byte	0x1
	.byte	0x5
	.uleb128 0x13
	.byte	0
	.uleb128 0x5
	.byte	0x2
	.4byte	.LM177
	.byte	0x4
	.uleb128 0x1
	.byte	0x3
	.sleb128 -457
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
.LASF26:
	.string	"mask"
.LASF28:
	.string	"p521_fe_impl_half"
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
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
.LASF35:
	.string	"util.h"
.LASF32:
	.string	"half.c"
.LASF31:
	.string	"/usr/lib/gcc/or1k-elf/13/include"
.LASF29:
	.string	"/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src"
.LASF34:
	.string	"stdint-gcc.h"
.LASF30:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe"
.LASF37:
	.string	"modinv64.h"
.LASF38:
	.string	"field.h"
.LASF36:
	.string	"field_9x58.h"
.LASF1:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
.LASF33:
	.string	"field_9x58_impl.h"
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
