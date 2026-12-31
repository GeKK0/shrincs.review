# Excerpts of full assembly. Each excerpt gives the source line, its nearest preceding .loc directive,
# and the surrounding assembly. Full files can be regenerated with evidence/build.sh.

```

## xtensa_clang22_O1_21x25-g1.s, assembly line 26353
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a9, a15, 136                    # 4-byte Folded Reload
	beq	a7, a9, .LBB60_11
# %bb.10:                               #   in Loop: Header=BB60_9 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	or	a6, a10, a10
.LBB60_11:                              #   in Loop: Header=BB60_9 Depth=3
.Ltmp1525:
	.loc	11 314 18 is_stmt 1             # src/p521/src/field_21x25_impl.h:314:18 @[ src/p521/src/group_impl.h:859:5 @[ src/p521/src/ecmult_gen_impl.h:87:17 ] ]

## xtensa_clang22_O1_21x25-g1.s, assembly line 59787
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a8, a15, 8                      # 4-byte Folded Reload
	beq	a7, a8, .LBB105_3
# %bb.2:                                #   in Loop: Header=BB105_1 Depth=1
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a6, a15, 20                     # 4-byte Folded Reload
.LBB105_3:                              #   in Loop: Header=BB105_1 Depth=1
.Ltmp3084:
	.loc	11 264 18 is_stmt 1             # src/p521/src/field_21x25_impl.h:264:18 @[ src/p521/src/ecmult_const_impl.h:52:9 ]

## xtensa_clang22_O1_9x58-g1.s, assembly line 24079
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a8, a15, 64                     # 4-byte Folded Reload
	beq	a5, a8, .LBB59_11
# %bb.10:                               #   in Loop: Header=BB59_9 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	or	a9, a13, a13
.LBB59_11:                              #   in Loop: Header=BB59_9 Depth=3
.Ltmp1461:
	.loc	11 361 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:361:18 @[ src/p521/src/group_impl.h:859:5 @[ src/p521/src/ecmult_gen_impl.h:87:17 ] ]

## xtensa_clang22_O1_9x58-g1.s, assembly line 91467
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a11, a15, 0                     # 4-byte Folded Reload
	beq	a7, a11, .LBB103_3
# %bb.2:                                #   in Loop: Header=BB103_1 Depth=1
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	or	a6, a9, a9
.LBB103_3:                              #   in Loop: Header=BB103_1 Depth=1
.Ltmp6763:
	.loc	11 341 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:341:18 @[ src/p521/src/ecmult_const_impl.h:52:9 ]

## xtensa_clang22_O2_21x25-g1.s, assembly line 26789
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	beq	a11, a9, .LBB60_9
# %bb.8:                                #   in Loop: Header=BB60_7 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	l32i	a7, a15, 80                     # 4-byte Folded Reload
.LBB60_9:                               #   in Loop: Header=BB60_7 Depth=3
.Ltmp1607:
	.loc	11 314 18 is_stmt 1             # src/p521/src/field_21x25_impl.h:314:18 @[ src/p521/src/group_impl.h:859:5 @[ src/p521/src/ecmult_gen_impl.h:87:17 ] ]

## xtensa_clang22_O2_21x25-g1.s, assembly line 65390
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a8, a15, 8                      # 4-byte Folded Reload
	beq	a7, a8, .LBB111_3
# %bb.2:                                #   in Loop: Header=BB111_1 Depth=1
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a6, a15, 20                     # 4-byte Folded Reload
.LBB111_3:                              #   in Loop: Header=BB111_1 Depth=1
.Ltmp3406:
	.loc	11 264 18 is_stmt 1             # src/p521/src/field_21x25_impl.h:264:18 @[ src/p521/src/ecmult_const_impl.h:52:9 ]

## xtensa_clang22_O2_9x58-g1.s, assembly line 31344
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a9, a15, 68                     # 4-byte Folded Reload
	beq	a9, a3, .LBB59_10
# %bb.9:                                #   in Loop: Header=BB59_8 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	or	a8, a10, a10
.LBB59_10:                              #   in Loop: Header=BB59_8 Depth=3
.Ltmp1952:
	.loc	11 361 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:361:18 @[ src/p521/src/group_impl.h:859:5 @[ src/p521/src/ecmult_gen_impl.h:87:17 ] ]

## xtensa_clang22_O2_9x58-g1.s, assembly line 114809
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 64                     # 4-byte Folded Reload
	beq	a9, a5, .LBB104_4
# %bb.3:                                #   in Loop: Header=BB104_2 Depth=1
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	or	a8, a13, a13
.LBB104_4:                              #   in Loop: Header=BB104_2 Depth=1
.Ltmp9053:
	.loc	11 341 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:341:18 @[ src/p521/src/ecmult_const_impl.h:52:9 ]

## xtensa_clang22_O3_21x25-g1.s, assembly line 28419
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a7, a15, 72                     # 4-byte Folded Reload
	bne	a7, a10, .LBB61_5
	j	.LBB61_3
.LBB61_5:                               #   in Loop: Header=BB61_4 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	l32i	a11, a15, 68                    # 4-byte Folded Reload
	j	.LBB61_3
.LBB61_6:                               #   in Loop: Header=BB61_2 Depth=2

## xtensa_clang22_O3_21x25-g1.s, assembly line 28420
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	bne	a7, a10, .LBB61_5
	j	.LBB61_3
.LBB61_5:                               #   in Loop: Header=BB61_4 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	l32i	a11, a15, 68                    # 4-byte Folded Reload
	j	.LBB61_3
.LBB61_6:                               #   in Loop: Header=BB61_2 Depth=2
.Ltmp1689:

## xtensa_clang22_O3_21x25-g1.s, assembly line 77405
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	beq	a8, a13, .LBB114_2
# %bb.1:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_2:
	movi	a8, 172
	l32i	a13, a15, 12                    # 4-byte Folded Reload

## xtensa_clang22_O3_21x25-g1.s, assembly line 77434
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_4
# %bb.3:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_4:
	movi	a8, 344
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77463
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_6
# %bb.5:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_6:
	movi	a8, 516
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77492
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_8
# %bb.7:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_8:
	movi	a8, 688
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77521
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_10
# %bb.9:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_10:
	movi	a8, 860
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77550
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_12
# %bb.11:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_12:
	movi	a8, 1032
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77579
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_14
# %bb.13:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_14:
	movi	a8, 1204
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77608
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_16
# %bb.15:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_16:
	movi	a8, 1376
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77637
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_18
# %bb.17:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_18:
	movi	a8, 1548
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77666
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_20
# %bb.19:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_20:
	movi	a8, 1720
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77695
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_22
# %bb.21:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_22:
	movi	a8, 1892
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77724
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_24
# %bb.23:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_24:
	l32r	a8, .LCPI114_24
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77753
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_26
# %bb.25:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_26:
	l32r	a8, .LCPI114_28
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77782
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_28
# %bb.27:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a12, a15, 16                    # 4-byte Folded Reload
.LBB114_28:
	l32r	a8, .LCPI114_32
	.loc	14 52 30 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:30

## xtensa_clang22_O3_21x25-g1.s, assembly line 77809
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 20                     # 4-byte Folded Reload
	beq	a9, a8, .LBB114_30
# %bb.29:
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a8, a15, 16                     # 4-byte Folded Reload
	s32i	a8, a15, 24                     # 4-byte Folded Spill
.LBB114_30:
	l32r	a8, .LCPI114_36

## xtensa_clang22_O3_9x58-g1.s, assembly line 34481
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a9, a15, 68                     # 4-byte Folded Reload
	beq	a9, a3, .LBB60_6
# %bb.5:                                #   in Loop: Header=BB60_4 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	or	a8, a10, a10
.LBB60_6:                               #   in Loop: Header=BB60_4 Depth=3
.Ltmp2217:
	.loc	11 361 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:361:18 @[ src/p521/src/group_impl.h:859:5 @[ src/p521/src/ecmult_gen_impl.h:87:17 ] ]

## xtensa_clang22_O3_9x58-g1.s, assembly line 125320
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a9, a15, 64                     # 4-byte Folded Reload
	beq	a9, a5, .LBB107_4
# %bb.3:                                #   in Loop: Header=BB107_2 Depth=1
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	or	a8, a13, a13
.LBB107_4:                              #   in Loop: Header=BB107_2 Depth=1
.Ltmp10004:
	.loc	11 341 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:341:18 @[ src/p521/src/ecmult_const_impl.h:52:9 ]

## xtensa_clang22_Os_21x25-g1.s, assembly line 16948
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a9, a15, 136                    # 4-byte Folded Reload
	beq	a7, a9, .LBB65_9
# %bb.8:                                #   in Loop: Header=BB65_7 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	or	a6, a10, a10
.LBB65_9:                               #   in Loop: Header=BB65_7 Depth=3
.Ltmp1152:
	.loc	11 314 18 is_stmt 1             # src/p521/src/field_21x25_impl.h:314:18 @[ src/p521/src/group_impl.h:859:5 @[ src/p521/src/ecmult_gen_impl.h:87:17 ] ]

## xtensa_clang22_Os_21x25-g1.s, assembly line 45703
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a8, a15, 8                      # 4-byte Folded Reload
	beq	a7, a8, .LBB128_3
# %bb.2:                                #   in Loop: Header=BB128_1 Depth=1
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a6, a15, 20                     # 4-byte Folded Reload
.LBB128_3:                              #   in Loop: Header=BB128_1 Depth=1
.Ltmp2412:
	.loc	11 264 18 is_stmt 1             # src/p521/src/field_21x25_impl.h:264:18 @[ src/p521/src/ecmult_const_impl.h:52:9 ]

## xtensa_clang22_Os_9x58-g1.s, assembly line 14503
	.loc	5 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a8, a15, 64                     # 4-byte Folded Reload
	beq	a5, a8, .LBB65_9
# %bb.8:                                #   in Loop: Header=BB65_7 Depth=3
	.loc	5 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	or	a9, a13, a13
.LBB65_9:                               #   in Loop: Header=BB65_7 Depth=3
.Ltmp1112:
	.loc	11 361 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:361:18 @[ src/p521/src/group_impl.h:859:5 @[ src/p521/src/ecmult_gen_impl.h:87:17 ] ]

## xtensa_clang22_Os_9x58-g1.s, assembly line 68335
	.loc	14 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a11, a15, 0                     # 4-byte Folded Reload
	beq	a7, a11, .LBB127_3
# %bb.2:                                #   in Loop: Header=BB127_1 Depth=1
	.loc	14 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	or	a6, a9, a9
.LBB127_3:                              #   in Loop: Header=BB127_1 Depth=1
.Ltmp6023:
	.loc	11 341 18 is_stmt 1             # src/p521/src/field_9x58_impl.h:341:18 @[ src/p521/src/ecmult_const_impl.h:52:9 ]

## xtensa_clang22_Oz_21x25-g1.s, assembly line 11153
	.loc	4 87 94 is_stmt 0               # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a8, a15, 60                     # 4-byte Folded Reload
	beq	a8, a14, .LBB77_13
# %bb.12:                               #   in Loop: Header=BB77_10 Depth=3
	.loc	4 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	movi	a13, 0
.LBB77_13:                              #   in Loop: Header=BB77_10 Depth=3
	.loc	4 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a8, a15, 72                     # 4-byte Folded Reload

## xtensa_clang22_Oz_21x25-g1.s, assembly line 28343
	.loc	12 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a8, a15, 12                     # 4-byte Folded Reload
	beq	a8, a14, .LBB160_4
# %bb.3:                                #   in Loop: Header=BB160_1 Depth=1
	.loc	12 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a13, a15, 0                     # 4-byte Folded Reload
.LBB160_4:                              #   in Loop: Header=BB160_1 Depth=1
	.loc	12 52 48 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a8, a15, 24                     # 4-byte Folded Reload

## xtensa_clang22_Oz_9x58-g1.s, assembly line 11262
	.loc	4 87 94 is_stmt 0               # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a8, a15, 60                     # 4-byte Folded Reload
	beq	a8, a14, .LBB77_13
# %bb.12:                               #   in Loop: Header=BB77_10 Depth=3
	.loc	4 0 94                          # src/p521/src/ecmult_gen_impl.h:0:94
	movi	a13, 0
.LBB77_13:                              #   in Loop: Header=BB77_10 Depth=3
	.loc	4 87 94                         # src/p521/src/ecmult_gen_impl.h:87:94
	l32i	a8, a15, 72                     # 4-byte Folded Reload

## xtensa_clang22_Oz_9x58-g1.s, assembly line 32999
	.loc	12 52 48                        # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a8, a15, 16                     # 4-byte Folded Reload
	beq	a8, a14, .LBB165_4
# %bb.3:                                #   in Loop: Header=BB165_1 Depth=1
	.loc	12 0 48                         # src/p521/src/ecmult_const_impl.h:0:48
	l32i	a13, a15, 0                     # 4-byte Folded Reload
.LBB165_4:                              #   in Loop: Header=BB165_1 Depth=1
	.loc	12 52 48 is_stmt 1              # src/p521/src/ecmult_const_impl.h:52:48
	l32i	a8, a15, 28                     # 4-byte Folded Reload

```
