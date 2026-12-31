	.text
	.file	"nw.c"
	.globl	w                               # -- Begin function w
	.p2align	4, 0x90
	.type	w,@function
w:                                      # @w
.Lfunc_begin0:
	.file	0 "/home/marian/.hermes/cache/scratch/w1502" "/home/marian/.hermes/cache/scratch/w1502/probe/nw.c" md5 0x728334498beb96f6a52187b55fc6935c
	.file	1 "probe" "nw.c" md5 0x728334498beb96f6a52187b55fc6935c
	.loc	1 3 0                           # probe/nw.c:3:0
	.cfi_startproc
# %bb.0:
	#DEBUG_VALUE: w:r <- $rdi
	pushq	%r15
	.cfi_def_cfa_offset 16
	pushq	%r14
	.cfi_def_cfa_offset 24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset %rbx, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
.Ltmp0:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:r <- $rdi
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t0 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t1 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t2 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t3 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t4 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t5 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t6 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t7 <- undef
	.file	2 "/home/marian/.hermes/cache/scratch" "w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h" md5 0x431b39454e7a895ca0e65f74665ed8a0
	.loc	2 86 61 prologue_end            # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:86:61
	movq	64(%rdi), %rcx
.Ltmp1:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t8 <- $rcx
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:x <- undef
	.loc	2 0 61 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:61
	movabsq	$144115188075855871, %rax       # imm = 0x1FFFFFFFFFFFFFF
	.loc	2 87 31 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:87:31
	andq	%rcx, %rax
.Ltmp2:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t8 <- $rax
	.loc	2 87 21 is_stmt 0               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:87:21
	shrq	$57, %rcx
.Ltmp3:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:x <- $rcx
	.loc	2 89 8 is_stmt 1                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:89:8
	addq	(%rdi), %rcx
.Ltmp4:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t0 <- $rcx
	.loc	2 90 15                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:90:15
	movq	%rcx, %rdx
	shrq	$58, %rdx
	.loc	2 90 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:90:8
	addq	8(%rdi), %rdx
.Ltmp5:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t1 <- $rdx
	.loc	2 0 8                           # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:8
	movabsq	$288230376151711743, %rsi       # imm = 0x3FFFFFFFFFFFFFF
.Ltmp6:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t0 <- undef
	.loc	2 91 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:91:15
	movq	%rdx, %r8
	shrq	$58, %r8
	.loc	2 91 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:91:8
	addq	16(%rdi), %r8
.Ltmp7:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t2 <- $r8
	.loc	2 90 26 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:90:26
	andq	%rsi, %rcx
.Ltmp8:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t0 <- $rcx
	.loc	2 91 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:91:26
	andq	%rsi, %rdx
.Ltmp9:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t1 <- $rdx
	.loc	2 92 15                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:92:15
	movq	%r8, %r9
	shrq	$58, %r9
	.loc	2 92 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:92:8
	addq	24(%rdi), %r9
.Ltmp10:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t3 <- $r9
	.loc	2 92 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:92:26
	andq	%rsi, %r8
.Ltmp11:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t2 <- $r8
	.loc	2 93 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:93:15
	movq	%r9, %r10
	shrq	$58, %r10
	.loc	2 93 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:93:8
	addq	32(%rdi), %r10
.Ltmp12:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t4 <- $r10
	.loc	2 93 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:93:26
	andq	%rsi, %r9
.Ltmp13:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t3 <- $r9
	.loc	2 94 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:94:15
	movq	%r10, %r11
	shrq	$58, %r11
	.loc	2 94 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:94:8
	addq	40(%rdi), %r11
.Ltmp14:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t5 <- $r11
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t4 <- undef
	.loc	2 95 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:95:15
	movq	%r11, %rbx
	shrq	$58, %rbx
	.loc	2 95 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:95:8
	addq	48(%rdi), %rbx
.Ltmp15:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t6 <- $rbx
	.loc	2 94 26 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:94:26
	andq	%rsi, %r10
.Ltmp16:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t4 <- $r10
	.loc	2 95 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:95:26
	andq	%rsi, %r11
.Ltmp17:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t5 <- $r11
	.loc	2 96 15                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:96:15
	movq	%rbx, %r14
	shrq	$58, %r14
	.loc	2 96 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:96:8
	addq	56(%rdi), %r14
.Ltmp18:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t7 <- $r14
	.loc	2 96 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:96:26
	andq	%rsi, %rbx
.Ltmp19:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t6 <- $rbx
	.loc	2 97 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:97:15
	movq	%r14, %r15
	shrq	$58, %r15
	.loc	2 97 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:97:8
	addq	%rax, %r15
.Ltmp20:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t8 <- $r15
	.loc	2 97 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:97:26
	andq	%rsi, %r14
.Ltmp21:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t7 <- $r14
	.loc	2 99 13 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:99:13
	movq	%rcx, (%rdi)
	.loc	2 99 27 is_stmt 0               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:99:27
	movq	%rdx, 8(%rdi)
	.loc	2 99 41                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:99:41
	movq	%r8, 16(%rdi)
	.loc	2 99 55                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:99:55
	movq	%r9, 24(%rdi)
	.loc	2 99 69                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:99:69
	movq	%r10, 32(%rdi)
	.loc	2 100 13 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:100:13
	movq	%r11, 40(%rdi)
	.loc	2 100 27 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:100:27
	movq	%rbx, 48(%rdi)
	.loc	2 100 41                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:100:41
	movq	%r14, 56(%rdi)
	.loc	2 100 55                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:100:55
	movq	%r15, 64(%rdi)
.Ltmp22:
	.loc	1 3 49 epilogue_begin is_stmt 1 # probe/nw.c:3:49
	popq	%rbx
.Ltmp23:
	.cfi_def_cfa_offset 24
	popq	%r14
.Ltmp24:
	.cfi_def_cfa_offset 16
	popq	%r15
.Ltmp25:
	.cfi_def_cfa_offset 8
	retq
.Ltmp26:
.Lfunc_end0:
	.size	w, .Lfunc_end0-w
	.cfi_endproc
	.file	3 "/usr/include/x86_64-linux-gnu/bits" "types.h" md5 0xe1865d9fe29fe1b5ced550b7ba458f9e
	.file	4 "/usr/include/x86_64-linux-gnu/bits" "stdint-uintn.h" md5 0x256fcabbefa27ca8cf5e6d37525e6e16
	.file	5 "/home/marian/.hermes/cache/scratch" "w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h" md5 0xd05e8e675f56a2dbb74f12eab33612aa
                                        # -- End function
	.section	.debug_loclists,"",@progbits
	.long	.Ldebug_list_header_end0-.Ldebug_list_header_start0 # Length
.Ldebug_list_header_start0:
	.short	5                               # Version
	.byte	8                               # Address size
	.byte	0                               # Segment selector size
	.long	10                              # Offset entry count
.Lloclists_table_base0:
	.long	.Ldebug_loc0-.Lloclists_table_base0
	.long	.Ldebug_loc1-.Lloclists_table_base0
	.long	.Ldebug_loc2-.Lloclists_table_base0
	.long	.Ldebug_loc3-.Lloclists_table_base0
	.long	.Ldebug_loc4-.Lloclists_table_base0
	.long	.Ldebug_loc5-.Lloclists_table_base0
	.long	.Ldebug_loc6-.Lloclists_table_base0
	.long	.Ldebug_loc7-.Lloclists_table_base0
	.long	.Ldebug_loc8-.Lloclists_table_base0
	.long	.Ldebug_loc9-.Lloclists_table_base0
.Ldebug_loc0:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp4-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp6-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	82                              # DW_OP_reg2
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp8-.Lfunc_begin0           #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	82                              # DW_OP_reg2
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc1:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp5-.Lfunc_begin0           #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	81                              # DW_OP_reg1
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc2:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp7-.Lfunc_begin0           #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	88                              # DW_OP_reg8
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc3:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp10-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	89                              # DW_OP_reg9
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc4:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp12-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp14-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	90                              # DW_OP_reg10
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp16-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	90                              # DW_OP_reg10
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc5:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp14-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	91                              # DW_OP_reg11
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc6:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp15-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp23-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	83                              # DW_OP_reg3
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc7:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp18-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp24-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	94                              # DW_OP_reg14
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc8:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp1-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp2-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	82                              # DW_OP_reg2
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp2-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp20-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	80                              # DW_OP_reg0
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp20-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp25-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	95                              # DW_OP_reg15
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc9:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp3-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp4-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	82                              # DW_OP_reg2
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_list_header_end0:
	.section	.debug_abbrev,"",@progbits
	.byte	1                               # Abbreviation Code
	.byte	17                              # DW_TAG_compile_unit
	.byte	1                               # DW_CHILDREN_yes
	.byte	37                              # DW_AT_producer
	.byte	37                              # DW_FORM_strx1
	.byte	19                              # DW_AT_language
	.byte	5                               # DW_FORM_data2
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	114                             # DW_AT_str_offsets_base
	.byte	23                              # DW_FORM_sec_offset
	.byte	16                              # DW_AT_stmt_list
	.byte	23                              # DW_FORM_sec_offset
	.byte	27                              # DW_AT_comp_dir
	.byte	37                              # DW_FORM_strx1
	.byte	17                              # DW_AT_low_pc
	.byte	27                              # DW_FORM_addrx
	.byte	18                              # DW_AT_high_pc
	.byte	6                               # DW_FORM_data4
	.byte	115                             # DW_AT_addr_base
	.byte	23                              # DW_FORM_sec_offset
	.ascii	"\214\001"                      # DW_AT_loclists_base
	.byte	23                              # DW_FORM_sec_offset
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	2                               # Abbreviation Code
	.byte	46                              # DW_TAG_subprogram
	.byte	1                               # DW_CHILDREN_yes
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	39                              # DW_AT_prototyped
	.byte	25                              # DW_FORM_flag_present
	.byte	32                              # DW_AT_inline
	.byte	33                              # DW_FORM_implicit_const
	.byte	1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	3                               # Abbreviation Code
	.byte	5                               # DW_TAG_formal_parameter
	.byte	0                               # DW_CHILDREN_no
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	4                               # Abbreviation Code
	.byte	52                              # DW_TAG_variable
	.byte	0                               # DW_CHILDREN_no
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	5                               # Abbreviation Code
	.byte	15                              # DW_TAG_pointer_type
	.byte	0                               # DW_CHILDREN_no
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	6                               # Abbreviation Code
	.byte	22                              # DW_TAG_typedef
	.byte	0                               # DW_CHILDREN_no
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	7                               # Abbreviation Code
	.byte	19                              # DW_TAG_structure_type
	.byte	1                               # DW_CHILDREN_yes
	.byte	11                              # DW_AT_byte_size
	.byte	11                              # DW_FORM_data1
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	8                               # Abbreviation Code
	.byte	13                              # DW_TAG_member
	.byte	0                               # DW_CHILDREN_no
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	56                              # DW_AT_data_member_location
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	9                               # Abbreviation Code
	.byte	1                               # DW_TAG_array_type
	.byte	1                               # DW_CHILDREN_yes
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	10                              # Abbreviation Code
	.byte	33                              # DW_TAG_subrange_type
	.byte	0                               # DW_CHILDREN_no
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	55                              # DW_AT_count
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	11                              # Abbreviation Code
	.byte	36                              # DW_TAG_base_type
	.byte	0                               # DW_CHILDREN_no
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	62                              # DW_AT_encoding
	.byte	11                              # DW_FORM_data1
	.byte	11                              # DW_AT_byte_size
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	12                              # Abbreviation Code
	.byte	36                              # DW_TAG_base_type
	.byte	0                               # DW_CHILDREN_no
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	11                              # DW_AT_byte_size
	.byte	11                              # DW_FORM_data1
	.byte	62                              # DW_AT_encoding
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	13                              # Abbreviation Code
	.byte	46                              # DW_TAG_subprogram
	.byte	1                               # DW_CHILDREN_yes
	.byte	17                              # DW_AT_low_pc
	.byte	27                              # DW_FORM_addrx
	.byte	18                              # DW_AT_high_pc
	.byte	6                               # DW_FORM_data4
	.byte	64                              # DW_AT_frame_base
	.byte	24                              # DW_FORM_exprloc
	.byte	122                             # DW_AT_call_all_calls
	.byte	25                              # DW_FORM_flag_present
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	39                              # DW_AT_prototyped
	.byte	25                              # DW_FORM_flag_present
	.byte	63                              # DW_AT_external
	.byte	25                              # DW_FORM_flag_present
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	14                              # Abbreviation Code
	.byte	5                               # DW_TAG_formal_parameter
	.byte	0                               # DW_CHILDREN_no
	.byte	2                               # DW_AT_location
	.byte	24                              # DW_FORM_exprloc
	.byte	3                               # DW_AT_name
	.byte	37                              # DW_FORM_strx1
	.byte	58                              # DW_AT_decl_file
	.byte	11                              # DW_FORM_data1
	.byte	59                              # DW_AT_decl_line
	.byte	11                              # DW_FORM_data1
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	15                              # Abbreviation Code
	.byte	29                              # DW_TAG_inlined_subroutine
	.byte	1                               # DW_CHILDREN_yes
	.byte	49                              # DW_AT_abstract_origin
	.byte	19                              # DW_FORM_ref4
	.byte	17                              # DW_AT_low_pc
	.byte	27                              # DW_FORM_addrx
	.byte	18                              # DW_AT_high_pc
	.byte	6                               # DW_FORM_data4
	.byte	88                              # DW_AT_call_file
	.byte	11                              # DW_FORM_data1
	.byte	89                              # DW_AT_call_line
	.byte	11                              # DW_FORM_data1
	.byte	87                              # DW_AT_call_column
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	16                              # Abbreviation Code
	.byte	5                               # DW_TAG_formal_parameter
	.byte	0                               # DW_CHILDREN_no
	.byte	2                               # DW_AT_location
	.byte	24                              # DW_FORM_exprloc
	.byte	49                              # DW_AT_abstract_origin
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	17                              # Abbreviation Code
	.byte	52                              # DW_TAG_variable
	.byte	0                               # DW_CHILDREN_no
	.byte	2                               # DW_AT_location
	.byte	34                              # DW_FORM_loclistx
	.byte	49                              # DW_AT_abstract_origin
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	0                               # EOM(3)
	.section	.debug_info,"",@progbits
.Lcu_begin0:
	.long	.Ldebug_info_end0-.Ldebug_info_start0 # Length of Unit
.Ldebug_info_start0:
	.short	5                               # DWARF version number
	.byte	1                               # DWARF Unit Type
	.byte	8                               # Address Size (in bytes)
	.long	.debug_abbrev                   # Offset Into Abbrev. Section
	.byte	1                               # Abbrev [1] 0xc:0x11f DW_TAG_compile_unit
	.byte	0                               # DW_AT_producer
	.short	29                              # DW_AT_language
	.byte	1                               # DW_AT_name
	.long	.Lstr_offsets_base0             # DW_AT_str_offsets_base
	.long	.Lline_table_start0             # DW_AT_stmt_list
	.byte	2                               # DW_AT_comp_dir
	.byte	0                               # DW_AT_low_pc
	.long	.Lfunc_end0-.Lfunc_begin0       # DW_AT_high_pc
	.long	.Laddr_table_base0              # DW_AT_addr_base
	.long	.Lloclists_table_base0          # DW_AT_loclists_base
	.byte	2                               # Abbrev [2] 0x27:0x5d DW_TAG_subprogram
	.byte	3                               # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	84                              # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_inline
	.byte	3                               # Abbrev [3] 0x2b:0x8 DW_TAG_formal_parameter
	.byte	4                               # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	84                              # DW_AT_decl_line
	.long	132                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x33:0x8 DW_TAG_variable
	.byte	11                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x3b:0x8 DW_TAG_variable
	.byte	12                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x43:0x8 DW_TAG_variable
	.byte	13                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x4b:0x8 DW_TAG_variable
	.byte	14                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x53:0x8 DW_TAG_variable
	.byte	15                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x5b:0x8 DW_TAG_variable
	.byte	16                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x63:0x8 DW_TAG_variable
	.byte	17                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x6b:0x8 DW_TAG_variable
	.byte	18                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x73:0x8 DW_TAG_variable
	.byte	19                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x7b:0x8 DW_TAG_variable
	.byte	20                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	87                              # DW_AT_decl_line
	.long	171                             # DW_AT_type
	.byte	0                               # End Of Children Mark
	.byte	5                               # Abbrev [5] 0x84:0x5 DW_TAG_pointer_type
	.long	137                             # DW_AT_type
	.byte	6                               # Abbrev [6] 0x89:0x8 DW_TAG_typedef
	.long	145                             # DW_AT_type
	.byte	10                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	19                              # DW_AT_decl_line
	.byte	7                               # Abbrev [7] 0x91:0xe DW_TAG_structure_type
	.byte	72                              # DW_AT_byte_size
	.byte	5                               # DW_AT_decl_file
	.byte	16                              # DW_AT_decl_line
	.byte	8                               # Abbrev [8] 0x95:0x9 DW_TAG_member
	.byte	5                               # DW_AT_name
	.long	159                             # DW_AT_type
	.byte	5                               # DW_AT_decl_file
	.byte	17                              # DW_AT_decl_line
	.byte	0                               # DW_AT_data_member_location
	.byte	0                               # End Of Children Mark
	.byte	9                               # Abbrev [9] 0x9f:0xc DW_TAG_array_type
	.long	171                             # DW_AT_type
	.byte	10                              # Abbrev [10] 0xa4:0x6 DW_TAG_subrange_type
	.long	191                             # DW_AT_type
	.byte	9                               # DW_AT_count
	.byte	0                               # End Of Children Mark
	.byte	6                               # Abbrev [6] 0xab:0x8 DW_TAG_typedef
	.long	179                             # DW_AT_type
	.byte	8                               # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.byte	27                              # DW_AT_decl_line
	.byte	6                               # Abbrev [6] 0xb3:0x8 DW_TAG_typedef
	.long	187                             # DW_AT_type
	.byte	7                               # DW_AT_name
	.byte	3                               # DW_AT_decl_file
	.byte	45                              # DW_AT_decl_line
	.byte	11                              # Abbrev [11] 0xbb:0x4 DW_TAG_base_type
	.byte	6                               # DW_AT_name
	.byte	7                               # DW_AT_encoding
	.byte	8                               # DW_AT_byte_size
	.byte	12                              # Abbrev [12] 0xbf:0x4 DW_TAG_base_type
	.byte	9                               # DW_AT_name
	.byte	8                               # DW_AT_byte_size
	.byte	7                               # DW_AT_encoding
	.byte	13                              # Abbrev [13] 0xc3:0x67 DW_TAG_subprogram
	.byte	0                               # DW_AT_low_pc
	.long	.Lfunc_end0-.Lfunc_begin0       # DW_AT_high_pc
	.byte	1                               # DW_AT_frame_base
	.byte	87
                                        # DW_AT_call_all_calls
	.byte	21                              # DW_AT_name
	.byte	1                               # DW_AT_decl_file
	.byte	3                               # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_external
	.byte	14                              # Abbrev [14] 0xce:0xa DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.byte	85
	.byte	4                               # DW_AT_name
	.byte	1                               # DW_AT_decl_file
	.byte	3                               # DW_AT_decl_line
	.long	132                             # DW_AT_type
	.byte	15                              # Abbrev [15] 0xd8:0x51 DW_TAG_inlined_subroutine
	.long	39                              # DW_AT_abstract_origin
	.byte	0                               # DW_AT_low_pc
	.long	.Ltmp22-.Lfunc_begin0           # DW_AT_high_pc
	.byte	1                               # DW_AT_call_file
	.byte	3                               # DW_AT_call_line
	.byte	22                              # DW_AT_call_column
	.byte	16                              # Abbrev [16] 0xe5:0x7 DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.byte	85
	.long	43                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0xec:0x6 DW_TAG_variable
	.byte	0                               # DW_AT_location
	.long	51                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0xf2:0x6 DW_TAG_variable
	.byte	1                               # DW_AT_location
	.long	59                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0xf8:0x6 DW_TAG_variable
	.byte	2                               # DW_AT_location
	.long	67                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0xfe:0x6 DW_TAG_variable
	.byte	3                               # DW_AT_location
	.long	75                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x104:0x6 DW_TAG_variable
	.byte	4                               # DW_AT_location
	.long	83                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x10a:0x6 DW_TAG_variable
	.byte	5                               # DW_AT_location
	.long	91                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x110:0x6 DW_TAG_variable
	.byte	6                               # DW_AT_location
	.long	99                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x116:0x6 DW_TAG_variable
	.byte	7                               # DW_AT_location
	.long	107                             # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x11c:0x6 DW_TAG_variable
	.byte	8                               # DW_AT_location
	.long	115                             # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x122:0x6 DW_TAG_variable
	.byte	9                               # DW_AT_location
	.long	123                             # DW_AT_abstract_origin
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
.Ldebug_info_end0:
	.section	.debug_str_offsets,"",@progbits
	.long	92                              # Length of String Offsets Set
	.short	5
	.short	0
.Lstr_offsets_base0:
	.section	.debug_str,"MS",@progbits,1
.Linfo_string0:
	.asciz	"Ubuntu clang version 18.1.3 (1ubuntu1)" # string offset=0
.Linfo_string1:
	.asciz	"/home/marian/.hermes/cache/scratch/w1502/probe/nw.c" # string offset=39
.Linfo_string2:
	.asciz	"/home/marian/.hermes/cache/scratch/w1502" # string offset=91
.Linfo_string3:
	.asciz	"p521_fe_impl_normalize_weak"   # string offset=132
.Linfo_string4:
	.asciz	"r"                             # string offset=160
.Linfo_string5:
	.asciz	"n"                             # string offset=162
.Linfo_string6:
	.asciz	"unsigned long"                 # string offset=164
.Linfo_string7:
	.asciz	"__uint64_t"                    # string offset=178
.Linfo_string8:
	.asciz	"uint64_t"                      # string offset=189
.Linfo_string9:
	.asciz	"__ARRAY_SIZE_TYPE__"           # string offset=198
.Linfo_string10:
	.asciz	"p521_fe"                       # string offset=218
.Linfo_string11:
	.asciz	"t0"                            # string offset=226
.Linfo_string12:
	.asciz	"t1"                            # string offset=229
.Linfo_string13:
	.asciz	"t2"                            # string offset=232
.Linfo_string14:
	.asciz	"t3"                            # string offset=235
.Linfo_string15:
	.asciz	"t4"                            # string offset=238
.Linfo_string16:
	.asciz	"t5"                            # string offset=241
.Linfo_string17:
	.asciz	"t6"                            # string offset=244
.Linfo_string18:
	.asciz	"t7"                            # string offset=247
.Linfo_string19:
	.asciz	"t8"                            # string offset=250
.Linfo_string20:
	.asciz	"x"                             # string offset=253
.Linfo_string21:
	.asciz	"w"                             # string offset=255
	.section	.debug_str_offsets,"",@progbits
	.long	.Linfo_string0
	.long	.Linfo_string1
	.long	.Linfo_string2
	.long	.Linfo_string3
	.long	.Linfo_string4
	.long	.Linfo_string5
	.long	.Linfo_string6
	.long	.Linfo_string7
	.long	.Linfo_string8
	.long	.Linfo_string9
	.long	.Linfo_string10
	.long	.Linfo_string11
	.long	.Linfo_string12
	.long	.Linfo_string13
	.long	.Linfo_string14
	.long	.Linfo_string15
	.long	.Linfo_string16
	.long	.Linfo_string17
	.long	.Linfo_string18
	.long	.Linfo_string19
	.long	.Linfo_string20
	.long	.Linfo_string21
	.section	.debug_addr,"",@progbits
	.long	.Ldebug_addr_end0-.Ldebug_addr_start0 # Length of contribution
.Ldebug_addr_start0:
	.short	5                               # DWARF version number
	.byte	8                               # Address size
	.byte	0                               # Segment selector size
.Laddr_table_base0:
	.quad	.Lfunc_begin0
.Ldebug_addr_end0:
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.section	.debug_line,"",@progbits
.Lline_table_start0:
