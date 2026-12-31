	.text
	.file	"half.c"
	.globl	w                               # -- Begin function w
	.p2align	4, 0x90
	.type	w,@function
w:                                      # @w
.Lfunc_begin0:
	.file	0 "/home/marian/.hermes/cache/scratch/w1502" "/home/marian/.hermes/cache/scratch/w1502/probe/half.c" md5 0xebb58cbba8dfc247b190c5071aef9d0e
	.file	1 "probe" "half.c" md5 0xebb58cbba8dfc247b190c5071aef9d0e
	.loc	1 3 0                           # probe/half.c:3:0
	.cfi_startproc
# %bb.0:
	#DEBUG_VALUE: w:r <- $rdi
	pushq	%r14
	.cfi_def_cfa_offset 16
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset %rbx, -24
	.cfi_offset %r14, -16
.Ltmp0:
	#DEBUG_VALUE: p521_fe_impl_half:r <- $rdi
	.file	2 "/home/marian/.hermes/cache/scratch" "w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h" md5 0x431b39454e7a895ca0e65f74665ed8a0
	.loc	2 444 19 prologue_end           # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:444:19
	movq	(%rdi), %r11
.Ltmp1:
	#DEBUG_VALUE: p521_fe_impl_half:t0 <- $r11
	#DEBUG_VALUE: p521_fe_impl_half:t1 <- undef
	#DEBUG_VALUE: p521_fe_impl_half:t2 <- undef
	#DEBUG_VALUE: p521_fe_impl_half:t3 <- undef
	#DEBUG_VALUE: p521_fe_impl_half:t4 <- undef
	#DEBUG_VALUE: p521_fe_impl_half:t5 <- undef
	#DEBUG_VALUE: p521_fe_impl_half:t6 <- undef
	#DEBUG_VALUE: p521_fe_impl_half:t7 <- undef
	#DEBUG_VALUE: p521_fe_impl_half:t8 <- undef
	.loc	2 446 26                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:446:26
	movl	%r11d, %r14d
	andl	$1, %r14d
	.loc	2 446 21 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:446:21
	negq	%r14
.Ltmp2:
	#DEBUG_VALUE: p521_fe_impl_half:mask <- $r14
	.loc	2 0 21                          # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	movabsq	$288230376151711743, %rax       # imm = 0x3FFFFFFFFFFFFFF
	.loc	2 447 30 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:447:30
	andq	%r14, %rax
.Ltmp3:
	#DEBUG_VALUE: p521_fe_impl_half:one <- $rax
	.loc	2 448 8                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:448:8
	addq	%rax, %r11
.Ltmp4:
	#DEBUG_VALUE: p521_fe_impl_half:t0 <- $r11
	.loc	2 0 8 is_stmt 0                 # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:8
	movq	8(%rdi), %rbx
	.loc	2 448 19                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:448:19
	addq	%rax, %rbx
	#DEBUG_VALUE: p521_fe_impl_half:t1 <- undef
	movq	16(%rdi), %r10
	.loc	2 448 30                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:448:30
	addq	%rax, %r10
	#DEBUG_VALUE: p521_fe_impl_half:t2 <- undef
	movq	24(%rdi), %r9
	.loc	2 448 41                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:448:41
	addq	%rax, %r9
	#DEBUG_VALUE: p521_fe_impl_half:t3 <- undef
	movq	32(%rdi), %r8
	.loc	2 449 8 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:449:8
	addq	%rax, %r8
	#DEBUG_VALUE: p521_fe_impl_half:t4 <- undef
	movq	40(%rdi), %rsi
	.loc	2 449 19 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:449:19
	addq	%rax, %rsi
	#DEBUG_VALUE: p521_fe_impl_half:t5 <- undef
	movq	48(%rdi), %rdx
	.loc	2 449 30                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:449:30
	addq	%rax, %rdx
	#DEBUG_VALUE: p521_fe_impl_half:t6 <- undef
	.loc	2 449 41                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:449:41
	addq	56(%rdi), %rax
.Ltmp5:
	#DEBUG_VALUE: p521_fe_impl_half:t7 <- $rax
	.loc	2 0 41                          # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:41
	movabsq	$144115188075855872, %rcx       # imm = 0x200000000000000
	.loc	2 450 24 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:450:24
	decq	%rcx
	andq	%r14, %rcx
	.loc	2 450 8 is_stmt 0               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:450:8
	addq	64(%rdi), %rcx
.Ltmp6:
	#DEBUG_VALUE: p521_fe_impl_half:t8 <- $rcx
	.loc	2 452 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:452:19
	shrq	%r11
.Ltmp7:
	.loc	2 452 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:452:37
	movl	%ebx, %r14d
.Ltmp8:
	andl	$1, %r14d
	shlq	$57, %r14
	.loc	2 452 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:452:25
	addq	%r11, %r14
	.loc	2 452 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:452:13
	movq	%r14, (%rdi)
	.loc	2 453 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:453:19
	shrq	%rbx
	.loc	2 453 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:453:37
	movl	%r10d, %r11d
	andl	$1, %r11d
	shlq	$57, %r11
	.loc	2 453 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:453:25
	addq	%rbx, %r11
	.loc	2 453 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:453:13
	movq	%r11, 8(%rdi)
	.loc	2 454 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:454:19
	shrq	%r10
	.loc	2 454 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:454:37
	movl	%r9d, %r11d
	andl	$1, %r11d
	shlq	$57, %r11
	.loc	2 454 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:454:25
	addq	%r10, %r11
	.loc	2 454 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:454:13
	movq	%r11, 16(%rdi)
	.loc	2 455 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:455:19
	shrq	%r9
	.loc	2 455 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:455:37
	movl	%r8d, %r10d
	andl	$1, %r10d
	shlq	$57, %r10
	.loc	2 455 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:455:25
	addq	%r9, %r10
	.loc	2 455 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:455:13
	movq	%r10, 24(%rdi)
	.loc	2 456 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:456:19
	shrq	%r8
	.loc	2 456 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:456:37
	movl	%esi, %r9d
	andl	$1, %r9d
	shlq	$57, %r9
	.loc	2 456 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:456:25
	addq	%r8, %r9
	.loc	2 456 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:456:13
	movq	%r9, 32(%rdi)
	.loc	2 457 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:457:19
	shrq	%rsi
	.loc	2 457 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:457:37
	movl	%edx, %r8d
	andl	$1, %r8d
	shlq	$57, %r8
	.loc	2 457 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:457:25
	addq	%rsi, %r8
	.loc	2 457 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:457:13
	movq	%r8, 40(%rdi)
	.loc	2 458 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:458:19
	shrq	%rdx
	.loc	2 458 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:458:37
	movl	%eax, %esi
	andl	$1, %esi
	shlq	$57, %rsi
	.loc	2 458 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:458:25
	addq	%rdx, %rsi
	.loc	2 458 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:458:13
	movq	%rsi, 48(%rdi)
	.loc	2 459 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:459:19
	shrq	%rax
.Ltmp9:
	.loc	2 459 37 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:459:37
	movl	%ecx, %edx
	andl	$1, %edx
	shlq	$57, %rdx
	.loc	2 459 25                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:459:25
	addq	%rax, %rdx
	.loc	2 459 13                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:459:13
	movq	%rdx, 56(%rdi)
	.loc	2 460 19 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:460:19
	shrq	%rcx
.Ltmp10:
	.loc	2 460 13 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:460:13
	movq	%rcx, 64(%rdi)
.Ltmp11:
	.loc	1 3 39 epilogue_begin is_stmt 1 # probe/half.c:3:39
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	retq
.Ltmp12:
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
	.long	5                               # Offset entry count
.Lloclists_table_base0:
	.long	.Ldebug_loc0-.Lloclists_table_base0
	.long	.Ldebug_loc1-.Lloclists_table_base0
	.long	.Ldebug_loc2-.Lloclists_table_base0
	.long	.Ldebug_loc3-.Lloclists_table_base0
	.long	.Ldebug_loc4-.Lloclists_table_base0
.Ldebug_loc0:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp1-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp7-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	91                              # DW_OP_reg11
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc1:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp5-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp9-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	80                              # DW_OP_reg0
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc2:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp6-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp10-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	82                              # DW_OP_reg2
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc3:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp2-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp8-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	94                              # DW_OP_reg14
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc4:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp3-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp5-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	80                              # DW_OP_reg0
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
	.byte	5                               # DW_FORM_data2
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
	.byte	5                               # DW_FORM_data2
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
	.byte	5                               # DW_FORM_data2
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
	.byte	1                               # Abbrev [1] 0xc:0x116 DW_TAG_compile_unit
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
	.byte	2                               # Abbrev [2] 0x27:0x72 DW_TAG_subprogram
	.byte	3                               # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	443                             # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_inline
	.byte	3                               # Abbrev [3] 0x2c:0x9 DW_TAG_formal_parameter
	.byte	4                               # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	443                             # DW_AT_decl_line
	.long	153                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x35:0x9 DW_TAG_variable
	.byte	11                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x3e:0x9 DW_TAG_variable
	.byte	12                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	445                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x47:0x9 DW_TAG_variable
	.byte	13                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	445                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x50:0x9 DW_TAG_variable
	.byte	14                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	446                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x59:0x9 DW_TAG_variable
	.byte	15                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	447                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x62:0x9 DW_TAG_variable
	.byte	16                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x6b:0x9 DW_TAG_variable
	.byte	17                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x74:0x9 DW_TAG_variable
	.byte	18                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x7d:0x9 DW_TAG_variable
	.byte	19                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x86:0x9 DW_TAG_variable
	.byte	20                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	445                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x8f:0x9 DW_TAG_variable
	.byte	21                              # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.short	445                             # DW_AT_decl_line
	.long	192                             # DW_AT_type
	.byte	0                               # End Of Children Mark
	.byte	5                               # Abbrev [5] 0x99:0x5 DW_TAG_pointer_type
	.long	158                             # DW_AT_type
	.byte	6                               # Abbrev [6] 0x9e:0x8 DW_TAG_typedef
	.long	166                             # DW_AT_type
	.byte	10                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	19                              # DW_AT_decl_line
	.byte	7                               # Abbrev [7] 0xa6:0xe DW_TAG_structure_type
	.byte	72                              # DW_AT_byte_size
	.byte	5                               # DW_AT_decl_file
	.byte	16                              # DW_AT_decl_line
	.byte	8                               # Abbrev [8] 0xaa:0x9 DW_TAG_member
	.byte	5                               # DW_AT_name
	.long	180                             # DW_AT_type
	.byte	5                               # DW_AT_decl_file
	.byte	17                              # DW_AT_decl_line
	.byte	0                               # DW_AT_data_member_location
	.byte	0                               # End Of Children Mark
	.byte	9                               # Abbrev [9] 0xb4:0xc DW_TAG_array_type
	.long	192                             # DW_AT_type
	.byte	10                              # Abbrev [10] 0xb9:0x6 DW_TAG_subrange_type
	.long	212                             # DW_AT_type
	.byte	9                               # DW_AT_count
	.byte	0                               # End Of Children Mark
	.byte	6                               # Abbrev [6] 0xc0:0x8 DW_TAG_typedef
	.long	200                             # DW_AT_type
	.byte	8                               # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.byte	27                              # DW_AT_decl_line
	.byte	6                               # Abbrev [6] 0xc8:0x8 DW_TAG_typedef
	.long	208                             # DW_AT_type
	.byte	7                               # DW_AT_name
	.byte	3                               # DW_AT_decl_file
	.byte	45                              # DW_AT_decl_line
	.byte	11                              # Abbrev [11] 0xd0:0x4 DW_TAG_base_type
	.byte	6                               # DW_AT_name
	.byte	7                               # DW_AT_encoding
	.byte	8                               # DW_AT_byte_size
	.byte	12                              # Abbrev [12] 0xd4:0x4 DW_TAG_base_type
	.byte	9                               # DW_AT_name
	.byte	8                               # DW_AT_byte_size
	.byte	7                               # DW_AT_encoding
	.byte	13                              # Abbrev [13] 0xd8:0x49 DW_TAG_subprogram
	.byte	0                               # DW_AT_low_pc
	.long	.Lfunc_end0-.Lfunc_begin0       # DW_AT_high_pc
	.byte	1                               # DW_AT_frame_base
	.byte	87
                                        # DW_AT_call_all_calls
	.byte	22                              # DW_AT_name
	.byte	1                               # DW_AT_decl_file
	.byte	3                               # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_external
	.byte	14                              # Abbrev [14] 0xe3:0xa DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.byte	85
	.byte	4                               # DW_AT_name
	.byte	1                               # DW_AT_decl_file
	.byte	3                               # DW_AT_decl_line
	.long	153                             # DW_AT_type
	.byte	15                              # Abbrev [15] 0xed:0x33 DW_TAG_inlined_subroutine
	.long	39                              # DW_AT_abstract_origin
	.byte	0                               # DW_AT_low_pc
	.long	.Ltmp11-.Lfunc_begin0           # DW_AT_high_pc
	.byte	1                               # DW_AT_call_file
	.byte	3                               # DW_AT_call_line
	.byte	22                              # DW_AT_call_column
	.byte	16                              # Abbrev [16] 0xfa:0x7 DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.byte	85
	.long	44                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x101:0x6 DW_TAG_variable
	.byte	0                               # DW_AT_location
	.long	53                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x107:0x6 DW_TAG_variable
	.byte	1                               # DW_AT_location
	.long	62                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x10d:0x6 DW_TAG_variable
	.byte	2                               # DW_AT_location
	.long	71                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x113:0x6 DW_TAG_variable
	.byte	3                               # DW_AT_location
	.long	80                              # DW_AT_abstract_origin
	.byte	17                              # Abbrev [17] 0x119:0x6 DW_TAG_variable
	.byte	4                               # DW_AT_location
	.long	89                              # DW_AT_abstract_origin
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
.Ldebug_info_end0:
	.section	.debug_str_offsets,"",@progbits
	.long	96                              # Length of String Offsets Set
	.short	5
	.short	0
.Lstr_offsets_base0:
	.section	.debug_str,"MS",@progbits,1
.Linfo_string0:
	.asciz	"Ubuntu clang version 18.1.3 (1ubuntu1)" # string offset=0
.Linfo_string1:
	.asciz	"/home/marian/.hermes/cache/scratch/w1502/probe/half.c" # string offset=39
.Linfo_string2:
	.asciz	"/home/marian/.hermes/cache/scratch/w1502" # string offset=93
.Linfo_string3:
	.asciz	"p521_fe_impl_half"             # string offset=134
.Linfo_string4:
	.asciz	"r"                             # string offset=152
.Linfo_string5:
	.asciz	"n"                             # string offset=154
.Linfo_string6:
	.asciz	"unsigned long"                 # string offset=156
.Linfo_string7:
	.asciz	"__uint64_t"                    # string offset=170
.Linfo_string8:
	.asciz	"uint64_t"                      # string offset=181
.Linfo_string9:
	.asciz	"__ARRAY_SIZE_TYPE__"           # string offset=190
.Linfo_string10:
	.asciz	"p521_fe"                       # string offset=210
.Linfo_string11:
	.asciz	"t0"                            # string offset=218
.Linfo_string12:
	.asciz	"t7"                            # string offset=221
.Linfo_string13:
	.asciz	"t8"                            # string offset=224
.Linfo_string14:
	.asciz	"mask"                          # string offset=227
.Linfo_string15:
	.asciz	"one"                           # string offset=232
.Linfo_string16:
	.asciz	"t1"                            # string offset=236
.Linfo_string17:
	.asciz	"t2"                            # string offset=239
.Linfo_string18:
	.asciz	"t3"                            # string offset=242
.Linfo_string19:
	.asciz	"t4"                            # string offset=245
.Linfo_string20:
	.asciz	"t5"                            # string offset=248
.Linfo_string21:
	.asciz	"t6"                            # string offset=251
.Linfo_string22:
	.asciz	"w"                             # string offset=254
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
	.long	.Linfo_string22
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
