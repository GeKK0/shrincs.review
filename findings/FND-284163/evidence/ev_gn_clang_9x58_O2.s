	.text
	.file	"gejneg.c"
	.file	0 "/home/marian/.hermes/cache/scratch/w1502" "/home/marian/.hermes/cache/scratch/w1502/probe/gejneg.c" md5 0x3d8c482f36bd92e2a254abbeead2ab5f
	.file	1 "/usr/include/x86_64-linux-gnu/bits" "types.h" md5 0xe1865d9fe29fe1b5ced550b7ba458f9e
	.file	2 "/usr/include/x86_64-linux-gnu/bits" "stdint-uintn.h" md5 0x256fcabbefa27ca8cf5e6d37525e6e16
	.globl	w                               # -- Begin function w
	.p2align	4, 0x90
	.type	w,@function
w:                                      # @w
.Lfunc_begin0:
	.file	3 "probe" "gejneg.c" md5 0x3d8c482f36bd92e2a254abbeead2ab5f
	.loc	3 5 0                           # probe/gejneg.c:5:0
	.cfi_startproc
# %bb.0:
	#DEBUG_VALUE: w:r <- $rdi
	#DEBUG_VALUE: w:a <- $rsi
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
	#DEBUG_VALUE: p521_gej_neg:r <- $rdi
	#DEBUG_VALUE: p521_gej_neg:a <- $rsi
	#DEBUG_VALUE: p521_gej_impl_neg:r <- $rdi
	#DEBUG_VALUE: p521_gej_impl_neg:a <- $rsi
	.file	4 "/home/marian/.hermes/cache/scratch" "w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h" md5 0x9cf97cbe0a6091b7bf585412fc55b96e
	.loc	4 437 22 prologue_end           # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h:437:22
	movl	216(%rsi), %eax
	.loc	4 437 17 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h:437:17
	movl	%eax, 216(%rdi)
	.loc	4 438 15 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h:438:15
	movq	64(%rsi), %rax
	movq	%rax, 64(%rdi)
	movups	(%rsi), %xmm0
	movups	16(%rsi), %xmm1
	movups	32(%rsi), %xmm2
	movups	48(%rsi), %xmm3
	movups	%xmm3, 48(%rdi)
	movups	%xmm2, 32(%rdi)
	movups	%xmm1, 16(%rdi)
	movups	%xmm0, (%rdi)
	.loc	4 439 15                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h:439:15
	movups	72(%rsi), %xmm0
	movups	88(%rsi), %xmm1
	movups	104(%rsi), %xmm2
	movups	120(%rsi), %xmm3
	movups	%xmm0, 72(%rdi)
	movups	%xmm1, 88(%rdi)
	movups	%xmm2, 104(%rdi)
	movups	%xmm3, 120(%rdi)
	movq	136(%rsi), %rax
	movq	%rax, 136(%rdi)
	.loc	4 440 15                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h:440:15
	movups	144(%rsi), %xmm0
	movups	160(%rsi), %xmm1
	movups	176(%rsi), %xmm2
	movups	192(%rsi), %xmm3
	movups	%xmm0, 144(%rdi)
	movups	%xmm1, 160(%rdi)
	movups	%xmm2, 176(%rdi)
	movups	%xmm3, 192(%rdi)
	movq	208(%rsi), %rax
	movq	%rax, 208(%rdi)
.Ltmp1:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:r <- [DW_OP_plus_uconst 72, DW_OP_stack_value] $rdi
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t0 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t1 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t2 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t3 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t4 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t5 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t6 <- undef
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t7 <- undef
	.file	5 "/home/marian/.hermes/cache/scratch" "w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h" md5 0x431b39454e7a895ca0e65f74665ed8a0
	.loc	5 86 61                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:86:61
	movq	136(%rdi), %rsi
.Ltmp2:
	#DEBUG_VALUE: w:a <- [DW_OP_LLVM_entry_value 1] $rsi
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t8 <- $rsi
	.loc	5 87 21                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:87:21
	movq	%rsi, %rax
	shrq	$57, %rax
.Ltmp3:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:x <- $rax
	.loc	5 0 21 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:21
	movabsq	$144115188075855871, %rdx       # imm = 0x1FFFFFFFFFFFFFF
.Ltmp4:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t8 <- undef
	.loc	5 89 8 is_stmt 1                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:89:8
	addq	72(%rdi), %rax
.Ltmp5:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t0 <- $rax
	.loc	5 90 15                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:90:15
	movq	%rax, %rcx
	shrq	$58, %rcx
	.loc	5 90 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:90:8
	addq	80(%rdi), %rcx
.Ltmp6:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t1 <- $rcx
	.loc	5 87 31 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:87:31
	andq	%rsi, %rdx
.Ltmp7:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t8 <- $rdx
	.loc	5 0 31 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:31
	movabsq	$288230376151711743, %r9        # imm = 0x3FFFFFFFFFFFFFF
	.loc	5 90 26 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:90:26
	andq	%r9, %rax
.Ltmp8:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t0 <- $rax
	.loc	5 91 15                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:91:15
	movq	%rcx, %rsi
	shrq	$58, %rsi
	.loc	5 91 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:91:8
	addq	88(%rdi), %rsi
.Ltmp9:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t2 <- $rsi
	.loc	5 91 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:91:26
	andq	%r9, %rcx
.Ltmp10:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t1 <- $rcx
	.loc	5 92 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:92:15
	movq	%rsi, %r8
	shrq	$58, %r8
	.loc	5 92 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:92:8
	addq	96(%rdi), %r8
.Ltmp11:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t3 <- $r8
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t2 <- undef
	.loc	5 93 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:93:15
	movq	%r8, %r10
	shrq	$58, %r10
	.loc	5 93 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:93:8
	addq	104(%rdi), %r10
.Ltmp12:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t4 <- $r10
	.loc	5 92 26 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:92:26
	andq	%r9, %rsi
.Ltmp13:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t2 <- $rsi
	.loc	5 93 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:93:26
	andq	%r9, %r8
.Ltmp14:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t3 <- $r8
	.loc	5 94 15                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:94:15
	movq	%r10, %r11
	shrq	$58, %r11
	.loc	5 94 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:94:8
	addq	112(%rdi), %r11
.Ltmp15:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t5 <- $r11
	.loc	5 94 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:94:26
	andq	%r9, %r10
.Ltmp16:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t4 <- $r10
	.loc	5 95 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:95:15
	movq	%r11, %rbx
	shrq	$58, %rbx
	.loc	5 95 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:95:8
	addq	120(%rdi), %rbx
.Ltmp17:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t6 <- $rbx
	.loc	5 95 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:95:26
	andq	%r9, %r11
.Ltmp18:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t5 <- $r11
	.loc	5 96 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:96:15
	movq	%rbx, %r14
	shrq	$58, %r14
	.loc	5 96 8 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:96:8
	addq	128(%rdi), %r14
.Ltmp19:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t7 <- $r14
	.loc	5 96 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:96:26
	andq	%r9, %rbx
.Ltmp20:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t6 <- $rbx
	.loc	5 97 15 is_stmt 1               # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:97:15
	movq	%r14, %r15
	shrq	$58, %r15
.Ltmp21:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t8 <- undef
	.loc	5 293 32                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	addq	%rdx, %r15
.Ltmp22:
	.loc	5 97 26                         # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:97:26
	andq	%r9, %r14
.Ltmp23:
	#DEBUG_VALUE: p521_fe_impl_normalize_weak:t7 <- $r14
	.loc	5 0 26 is_stmt 0                # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:26
	movabsq	$1152921504606846972, %rdx      # imm = 0xFFFFFFFFFFFFFFC
.Ltmp24:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:m <- 1
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:k <- 4
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:c <- 1152921504606846972
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 0
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:r <- [DW_OP_plus_uconst 72, DW_OP_stack_value] $rdi
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:a <- [DW_OP_plus_uconst 72, DW_OP_stack_value] $rdi
	.loc	5 291 21 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	movq	%rdx, %r9
	subq	%rax, %r9
	.loc	5 291 17 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%r9, 72(%rdi)
.Ltmp25:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 1
	.loc	5 291 21                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	movq	%rdx, %rax
.Ltmp26:
	subq	%rcx, %rax
	.loc	5 291 17                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%rax, 80(%rdi)
.Ltmp27:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 2
	.loc	5 291 21                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	movq	%rdx, %rax
	subq	%rsi, %rax
	.loc	5 291 17                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%rax, 88(%rdi)
.Ltmp28:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 3
	.loc	5 291 21                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	movq	%rdx, %rax
	subq	%r8, %rax
	.loc	5 291 17                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%rax, 96(%rdi)
.Ltmp29:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 4
	.loc	5 291 21                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	movq	%rdx, %rax
	subq	%r10, %rax
	.loc	5 291 17                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%rax, 104(%rdi)
.Ltmp30:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 5
	.loc	5 291 21                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	movq	%rdx, %rax
	subq	%r11, %rax
	.loc	5 291 17                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%rax, 112(%rdi)
.Ltmp31:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 6
	.loc	5 291 21                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	movq	%rdx, %rax
	subq	%rbx, %rax
	.loc	5 291 17                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%rax, 120(%rdi)
.Ltmp32:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 7
	.loc	5 291 21                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:21
	subq	%r14, %rdx
	.loc	5 291 17                        # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:291:17
	movq	%rdx, 128(%rdi)
.Ltmp33:
	#DEBUG_VALUE: p521_fe_impl_negate_unchecked:i <- 8
	.loc	5 0 17                          # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:0:17
	movabsq	$576460752303423484, %rax       # imm = 0x7FFFFFFFFFFFFFC
.Ltmp34:
	.loc	5 293 32 is_stmt 1              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:32
	subq	%r15, %rax
	.loc	5 293 13 is_stmt 0              # w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h:293:13
	movq	%rax, 136(%rdi)
.Ltmp35:
	.loc	3 5 62 epilogue_begin is_stmt 1 # probe/gejneg.c:5:62
	popq	%rbx
.Ltmp36:
	.cfi_def_cfa_offset 24
	popq	%r14
.Ltmp37:
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
.Ltmp38:
.Lfunc_end0:
	.size	w, .Lfunc_end0-w
	.cfi_endproc
	.file	6 "/home/marian/.hermes/cache/scratch" "w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h" md5 0xd05e8e675f56a2dbb74f12eab33612aa
	.file	7 "/home/marian/.hermes/cache/scratch" "w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group.h" md5 0xa80828ddd9ab1df1f560a5497633b6e4
                                        # -- End function
	.section	.debug_loclists,"",@progbits
	.long	.Ldebug_list_header_end0-.Ldebug_list_header_start0 # Length
.Ldebug_list_header_start0:
	.short	5                               # Version
	.byte	8                               # Address size
	.byte	0                               # Segment selector size
	.long	19                              # Offset entry count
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
	.long	.Ldebug_loc10-.Lloclists_table_base0
	.long	.Ldebug_loc11-.Lloclists_table_base0
	.long	.Ldebug_loc12-.Lloclists_table_base0
	.long	.Ldebug_loc13-.Lloclists_table_base0
	.long	.Ldebug_loc14-.Lloclists_table_base0
	.long	.Ldebug_loc15-.Lloclists_table_base0
	.long	.Ldebug_loc16-.Lloclists_table_base0
	.long	.Ldebug_loc17-.Lloclists_table_base0
	.long	.Ldebug_loc18-.Lloclists_table_base0
.Ldebug_loc0:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Lfunc_begin0-.Lfunc_begin0    #   starting offset
	.uleb128 .Ltmp2-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	84                              # DW_OP_reg4
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp2-.Lfunc_begin0           #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	4                               # Loc expr size
	.byte	163                             # DW_OP_entry_value
	.byte	1                               # 1
	.byte	84                              # DW_OP_reg4
	.byte	159                             # DW_OP_stack_value
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc1:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp0-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp2-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	84                              # DW_OP_reg4
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc2:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp0-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp2-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	84                              # DW_OP_reg4
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc3:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp5-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp26-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	80                              # DW_OP_reg0
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc4:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp6-.Lfunc_begin0           #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	82                              # DW_OP_reg2
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc5:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp9-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp11-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	84                              # DW_OP_reg4
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp13-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	84                              # DW_OP_reg4
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc6:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp11-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	88                              # DW_OP_reg8
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc7:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp12-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	90                              # DW_OP_reg10
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc8:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp15-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	1                               # Loc expr size
	.byte	91                              # DW_OP_reg11
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc9:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp17-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp36-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	83                              # DW_OP_reg3
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc10:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp19-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp37-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	94                              # DW_OP_reg14
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc11:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp2-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp4-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	84                              # DW_OP_reg4
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp7-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp21-.Lfunc_begin0          #   ending offset
	.byte	1                               # Loc expr size
	.byte	81                              # DW_OP_reg1
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc12:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp3-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp5-.Lfunc_begin0           #   ending offset
	.byte	1                               # Loc expr size
	.byte	80                              # DW_OP_reg0
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc13:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp24-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	1                               # 1
	.byte	159                             # DW_OP_stack_value
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc14:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp24-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	2                               # Loc expr size
	.byte	52                              # DW_OP_lit4
	.byte	159                             # DW_OP_stack_value
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc15:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp24-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	11                              # Loc expr size
	.byte	16                              # DW_OP_constu
	.byte	252                             # 1152921504606846972
	.byte	255                             # 
	.byte	255                             # 
	.byte	255                             # 
	.byte	255                             # 
	.byte	255                             # 
	.byte	255                             # 
	.byte	255                             # 
	.byte	15                              # 
	.byte	159                             # DW_OP_stack_value
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc16:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp24-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp25-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	0                               # 0
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp25-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp27-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	1                               # 1
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp27-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp28-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	2                               # 2
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp28-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp29-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	3                               # 3
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp29-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp30-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	4                               # 4
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp30-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp31-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	5                               # 5
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp31-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp32-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	6                               # 6
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp32-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp33-.Lfunc_begin0          #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	7                               # 7
	.byte	159                             # DW_OP_stack_value
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp33-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	3                               # Loc expr size
	.byte	17                              # DW_OP_consts
	.byte	8                               # 8
	.byte	159                             # DW_OP_stack_value
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc17:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp24-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	4                               # Loc expr size
	.byte	117                             # DW_OP_breg5
	.byte	200                             # 72
	.byte	0                               # 
	.byte	159                             # DW_OP_stack_value
	.byte	0                               # DW_LLE_end_of_list
.Ldebug_loc18:
	.byte	4                               # DW_LLE_offset_pair
	.uleb128 .Ltmp24-.Lfunc_begin0          #   starting offset
	.uleb128 .Lfunc_end0-.Lfunc_begin0      #   ending offset
	.byte	4                               # Loc expr size
	.byte	117                             # DW_OP_breg5
	.byte	200                             # 72
	.byte	0                               # 
	.byte	159                             # DW_OP_stack_value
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
	.byte	116                             # DW_AT_rnglists_base
	.byte	23                              # DW_FORM_sec_offset
	.ascii	"\214\001"                      # DW_AT_loclists_base
	.byte	23                              # DW_FORM_sec_offset
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	2                               # Abbreviation Code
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
	.byte	3                               # Abbreviation Code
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
	.byte	4                               # Abbreviation Code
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
	.byte	5                               # Abbreviation Code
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
	.byte	6                               # Abbreviation Code
	.byte	15                              # DW_TAG_pointer_type
	.byte	0                               # DW_CHILDREN_no
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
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
	.byte	11                              # DW_AT_byte_size
	.byte	11                              # DW_FORM_data1
	.byte	62                              # DW_AT_encoding
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	12                              # Abbreviation Code
	.byte	38                              # DW_TAG_const_type
	.byte	0                               # DW_CHILDREN_no
	.byte	73                              # DW_AT_type
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	13                              # Abbreviation Code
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
	.byte	14                              # Abbreviation Code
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
	.byte	15                              # Abbreviation Code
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
	.byte	16                              # Abbreviation Code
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
	.byte	17                              # Abbreviation Code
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
	.byte	18                              # Abbreviation Code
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
	.byte	19                              # Abbreviation Code
	.byte	5                               # DW_TAG_formal_parameter
	.byte	0                               # DW_CHILDREN_no
	.byte	2                               # DW_AT_location
	.byte	34                              # DW_FORM_loclistx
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
	.byte	20                              # Abbreviation Code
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
	.byte	21                              # Abbreviation Code
	.byte	5                               # DW_TAG_formal_parameter
	.byte	0                               # DW_CHILDREN_no
	.byte	2                               # DW_AT_location
	.byte	24                              # DW_FORM_exprloc
	.byte	49                              # DW_AT_abstract_origin
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	22                              # Abbreviation Code
	.byte	5                               # DW_TAG_formal_parameter
	.byte	0                               # DW_CHILDREN_no
	.byte	2                               # DW_AT_location
	.byte	34                              # DW_FORM_loclistx
	.byte	49                              # DW_AT_abstract_origin
	.byte	19                              # DW_FORM_ref4
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	23                              # Abbreviation Code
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
	.byte	5                               # DW_FORM_data2
	.byte	87                              # DW_AT_call_column
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	24                              # Abbreviation Code
	.byte	29                              # DW_TAG_inlined_subroutine
	.byte	1                               # DW_CHILDREN_yes
	.byte	49                              # DW_AT_abstract_origin
	.byte	19                              # DW_FORM_ref4
	.byte	85                              # DW_AT_ranges
	.byte	35                              # DW_FORM_rnglistx
	.byte	88                              # DW_AT_call_file
	.byte	11                              # DW_FORM_data1
	.byte	89                              # DW_AT_call_line
	.byte	5                               # DW_FORM_data2
	.byte	87                              # DW_AT_call_column
	.byte	11                              # DW_FORM_data1
	.byte	0                               # EOM(1)
	.byte	0                               # EOM(2)
	.byte	25                              # Abbreviation Code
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
	.byte	1                               # Abbrev [1] 0xc:0x24c DW_TAG_compile_unit
	.byte	0                               # DW_AT_producer
	.short	29                              # DW_AT_language
	.byte	1                               # DW_AT_name
	.long	.Lstr_offsets_base0             # DW_AT_str_offsets_base
	.long	.Lline_table_start0             # DW_AT_stmt_list
	.byte	2                               # DW_AT_comp_dir
	.byte	0                               # DW_AT_low_pc
	.long	.Lfunc_end0-.Lfunc_begin0       # DW_AT_high_pc
	.long	.Laddr_table_base0              # DW_AT_addr_base
	.long	.Lrnglists_table_base0          # DW_AT_rnglists_base
	.long	.Lloclists_table_base0          # DW_AT_loclists_base
	.byte	2                               # Abbrev [2] 0x2b:0x8 DW_TAG_typedef
	.long	51                              # DW_AT_type
	.byte	5                               # DW_AT_name
	.byte	2                               # DW_AT_decl_file
	.byte	27                              # DW_AT_decl_line
	.byte	2                               # Abbrev [2] 0x33:0x8 DW_TAG_typedef
	.long	59                              # DW_AT_type
	.byte	4                               # DW_AT_name
	.byte	1                               # DW_AT_decl_file
	.byte	45                              # DW_AT_decl_line
	.byte	3                               # Abbrev [3] 0x3b:0x4 DW_TAG_base_type
	.byte	3                               # DW_AT_name
	.byte	7                               # DW_AT_encoding
	.byte	8                               # DW_AT_byte_size
	.byte	4                               # Abbrev [4] 0x3f:0x18 DW_TAG_subprogram
	.byte	6                               # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.short	436                             # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_inline
	.byte	5                               # Abbrev [5] 0x44:0x9 DW_TAG_formal_parameter
	.byte	7                               # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.short	436                             # DW_AT_decl_line
	.long	87                              # DW_AT_type
	.byte	5                               # Abbrev [5] 0x4d:0x9 DW_TAG_formal_parameter
	.byte	17                              # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.short	436                             # DW_AT_decl_line
	.long	183                             # DW_AT_type
	.byte	0                               # End Of Children Mark
	.byte	6                               # Abbrev [6] 0x57:0x5 DW_TAG_pointer_type
	.long	92                              # DW_AT_type
	.byte	2                               # Abbrev [2] 0x5c:0x8 DW_TAG_typedef
	.long	100                             # DW_AT_type
	.byte	16                              # DW_AT_name
	.byte	7                               # DW_AT_decl_file
	.byte	25                              # DW_AT_decl_line
	.byte	7                               # Abbrev [7] 0x64:0x29 DW_TAG_structure_type
	.byte	224                             # DW_AT_byte_size
	.byte	7                               # DW_AT_decl_file
	.byte	20                              # DW_AT_decl_line
	.byte	8                               # Abbrev [8] 0x68:0x9 DW_TAG_member
	.byte	8                               # DW_AT_name
	.long	141                             # DW_AT_type
	.byte	7                               # DW_AT_decl_file
	.byte	21                              # DW_AT_decl_line
	.byte	0                               # DW_AT_data_member_location
	.byte	8                               # Abbrev [8] 0x71:0x9 DW_TAG_member
	.byte	12                              # DW_AT_name
	.long	141                             # DW_AT_type
	.byte	7                               # DW_AT_decl_file
	.byte	22                              # DW_AT_decl_line
	.byte	72                              # DW_AT_data_member_location
	.byte	8                               # Abbrev [8] 0x7a:0x9 DW_TAG_member
	.byte	13                              # DW_AT_name
	.long	141                             # DW_AT_type
	.byte	7                               # DW_AT_decl_file
	.byte	23                              # DW_AT_decl_line
	.byte	144                             # DW_AT_data_member_location
	.byte	8                               # Abbrev [8] 0x83:0x9 DW_TAG_member
	.byte	14                              # DW_AT_name
	.long	179                             # DW_AT_type
	.byte	7                               # DW_AT_decl_file
	.byte	24                              # DW_AT_decl_line
	.byte	216                             # DW_AT_data_member_location
	.byte	0                               # End Of Children Mark
	.byte	2                               # Abbrev [2] 0x8d:0x8 DW_TAG_typedef
	.long	149                             # DW_AT_type
	.byte	11                              # DW_AT_name
	.byte	6                               # DW_AT_decl_file
	.byte	19                              # DW_AT_decl_line
	.byte	7                               # Abbrev [7] 0x95:0xe DW_TAG_structure_type
	.byte	72                              # DW_AT_byte_size
	.byte	6                               # DW_AT_decl_file
	.byte	16                              # DW_AT_decl_line
	.byte	8                               # Abbrev [8] 0x99:0x9 DW_TAG_member
	.byte	9                               # DW_AT_name
	.long	163                             # DW_AT_type
	.byte	6                               # DW_AT_decl_file
	.byte	17                              # DW_AT_decl_line
	.byte	0                               # DW_AT_data_member_location
	.byte	0                               # End Of Children Mark
	.byte	9                               # Abbrev [9] 0xa3:0xc DW_TAG_array_type
	.long	43                              # DW_AT_type
	.byte	10                              # Abbrev [10] 0xa8:0x6 DW_TAG_subrange_type
	.long	175                             # DW_AT_type
	.byte	9                               # DW_AT_count
	.byte	0                               # End Of Children Mark
	.byte	11                              # Abbrev [11] 0xaf:0x4 DW_TAG_base_type
	.byte	10                              # DW_AT_name
	.byte	8                               # DW_AT_byte_size
	.byte	7                               # DW_AT_encoding
	.byte	3                               # Abbrev [3] 0xb3:0x4 DW_TAG_base_type
	.byte	15                              # DW_AT_name
	.byte	5                               # DW_AT_encoding
	.byte	4                               # DW_AT_byte_size
	.byte	6                               # Abbrev [6] 0xb7:0x5 DW_TAG_pointer_type
	.long	188                             # DW_AT_type
	.byte	12                              # Abbrev [12] 0xbc:0x5 DW_TAG_const_type
	.long	92                              # DW_AT_type
	.byte	4                               # Abbrev [4] 0xc1:0x18 DW_TAG_subprogram
	.byte	18                              # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_inline
	.byte	5                               # Abbrev [5] 0xc6:0x9 DW_TAG_formal_parameter
	.byte	7                               # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
	.long	87                              # DW_AT_type
	.byte	5                               # Abbrev [5] 0xcf:0x9 DW_TAG_formal_parameter
	.byte	17                              # DW_AT_name
	.byte	4                               # DW_AT_decl_file
	.short	444                             # DW_AT_decl_line
	.long	183                             # DW_AT_type
	.byte	0                               # End Of Children Mark
	.byte	13                              # Abbrev [13] 0xd9:0x5d DW_TAG_subprogram
	.byte	19                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	84                              # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_inline
	.byte	14                              # Abbrev [14] 0xdd:0x8 DW_TAG_formal_parameter
	.byte	7                               # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	84                              # DW_AT_decl_line
	.long	310                             # DW_AT_type
	.byte	15                              # Abbrev [15] 0xe5:0x8 DW_TAG_variable
	.byte	20                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0xed:0x8 DW_TAG_variable
	.byte	21                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0xf5:0x8 DW_TAG_variable
	.byte	22                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0xfd:0x8 DW_TAG_variable
	.byte	23                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0x105:0x8 DW_TAG_variable
	.byte	24                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	85                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0x10d:0x8 DW_TAG_variable
	.byte	25                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0x115:0x8 DW_TAG_variable
	.byte	26                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0x11d:0x8 DW_TAG_variable
	.byte	27                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0x125:0x8 DW_TAG_variable
	.byte	28                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	86                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	15                              # Abbrev [15] 0x12d:0x8 DW_TAG_variable
	.byte	8                               # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.byte	87                              # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	0                               # End Of Children Mark
	.byte	6                               # Abbrev [6] 0x136:0x5 DW_TAG_pointer_type
	.long	141                             # DW_AT_type
	.byte	4                               # Abbrev [4] 0x13b:0x3c DW_TAG_subprogram
	.byte	29                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.short	286                             # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_inline
	.byte	5                               # Abbrev [5] 0x140:0x9 DW_TAG_formal_parameter
	.byte	7                               # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.short	286                             # DW_AT_decl_line
	.long	310                             # DW_AT_type
	.byte	5                               # Abbrev [5] 0x149:0x9 DW_TAG_formal_parameter
	.byte	17                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.short	286                             # DW_AT_decl_line
	.long	375                             # DW_AT_type
	.byte	5                               # Abbrev [5] 0x152:0x9 DW_TAG_formal_parameter
	.byte	30                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.short	286                             # DW_AT_decl_line
	.long	179                             # DW_AT_type
	.byte	16                              # Abbrev [16] 0x15b:0x9 DW_TAG_variable
	.byte	31                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.short	287                             # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	16                              # Abbrev [16] 0x164:0x9 DW_TAG_variable
	.byte	32                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.short	288                             # DW_AT_decl_line
	.long	43                              # DW_AT_type
	.byte	16                              # Abbrev [16] 0x16d:0x9 DW_TAG_variable
	.byte	33                              # DW_AT_name
	.byte	5                               # DW_AT_decl_file
	.short	289                             # DW_AT_decl_line
	.long	179                             # DW_AT_type
	.byte	0                               # End Of Children Mark
	.byte	6                               # Abbrev [6] 0x177:0x5 DW_TAG_pointer_type
	.long	380                             # DW_AT_type
	.byte	12                              # Abbrev [12] 0x17c:0x5 DW_TAG_const_type
	.long	141                             # DW_AT_type
	.byte	17                              # Abbrev [17] 0x181:0xd6 DW_TAG_subprogram
	.byte	0                               # DW_AT_low_pc
	.long	.Lfunc_end0-.Lfunc_begin0       # DW_AT_high_pc
	.byte	1                               # DW_AT_frame_base
	.byte	87
                                        # DW_AT_call_all_calls
	.byte	34                              # DW_AT_name
	.byte	3                               # DW_AT_decl_file
	.byte	5                               # DW_AT_decl_line
                                        # DW_AT_prototyped
                                        # DW_AT_external
	.byte	18                              # Abbrev [18] 0x18c:0xa DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.byte	85
	.byte	7                               # DW_AT_name
	.byte	3                               # DW_AT_decl_file
	.byte	5                               # DW_AT_decl_line
	.long	87                              # DW_AT_type
	.byte	19                              # Abbrev [19] 0x196:0x9 DW_TAG_formal_parameter
	.byte	0                               # DW_AT_location
	.byte	17                              # DW_AT_name
	.byte	3                               # DW_AT_decl_file
	.byte	5                               # DW_AT_decl_line
	.long	183                             # DW_AT_type
	.byte	20                              # Abbrev [20] 0x19f:0xb7 DW_TAG_inlined_subroutine
	.long	193                             # DW_AT_abstract_origin
	.byte	0                               # DW_AT_low_pc
	.long	.Ltmp35-.Lfunc_begin0           # DW_AT_high_pc
	.byte	3                               # DW_AT_call_file
	.byte	5                               # DW_AT_call_line
	.byte	42                              # DW_AT_call_column
	.byte	21                              # Abbrev [21] 0x1ac:0x7 DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.byte	85
	.long	198                             # DW_AT_abstract_origin
	.byte	22                              # Abbrev [22] 0x1b3:0x6 DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.long	207                             # DW_AT_abstract_origin
	.byte	23                              # Abbrev [23] 0x1b9:0x9c DW_TAG_inlined_subroutine
	.long	63                              # DW_AT_abstract_origin
	.byte	0                               # DW_AT_low_pc
	.long	.Ltmp35-.Lfunc_begin0           # DW_AT_high_pc
	.byte	4                               # DW_AT_call_file
	.short	446                             # DW_AT_call_line
	.byte	5                               # DW_AT_call_column
	.byte	21                              # Abbrev [21] 0x1c7:0x7 DW_TAG_formal_parameter
	.byte	1                               # DW_AT_location
	.byte	85
	.long	68                              # DW_AT_abstract_origin
	.byte	22                              # Abbrev [22] 0x1ce:0x6 DW_TAG_formal_parameter
	.byte	2                               # DW_AT_location
	.long	77                              # DW_AT_abstract_origin
	.byte	24                              # Abbrev [24] 0x1d4:0x51 DW_TAG_inlined_subroutine
	.long	217                             # DW_AT_abstract_origin
	.byte	0                               # DW_AT_ranges
	.byte	4                               # DW_AT_call_file
	.short	441                             # DW_AT_call_line
	.byte	5                               # DW_AT_call_column
	.byte	21                              # Abbrev [21] 0x1de:0xa DW_TAG_formal_parameter
	.byte	4                               # DW_AT_location
	.byte	117
	.asciz	"\310"
	.byte	159
	.long	221                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x1e8:0x6 DW_TAG_variable
	.byte	3                               # DW_AT_location
	.long	229                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x1ee:0x6 DW_TAG_variable
	.byte	4                               # DW_AT_location
	.long	237                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x1f4:0x6 DW_TAG_variable
	.byte	5                               # DW_AT_location
	.long	245                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x1fa:0x6 DW_TAG_variable
	.byte	6                               # DW_AT_location
	.long	253                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x200:0x6 DW_TAG_variable
	.byte	7                               # DW_AT_location
	.long	261                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x206:0x6 DW_TAG_variable
	.byte	8                               # DW_AT_location
	.long	269                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x20c:0x6 DW_TAG_variable
	.byte	9                               # DW_AT_location
	.long	277                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x212:0x6 DW_TAG_variable
	.byte	10                              # DW_AT_location
	.long	285                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x218:0x6 DW_TAG_variable
	.byte	11                              # DW_AT_location
	.long	293                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x21e:0x6 DW_TAG_variable
	.byte	12                              # DW_AT_location
	.long	301                             # DW_AT_abstract_origin
	.byte	0                               # End Of Children Mark
	.byte	24                              # Abbrev [24] 0x225:0x2f DW_TAG_inlined_subroutine
	.long	315                             # DW_AT_abstract_origin
	.byte	1                               # DW_AT_ranges
	.byte	4                               # DW_AT_call_file
	.short	442                             # DW_AT_call_line
	.byte	5                               # DW_AT_call_column
	.byte	22                              # Abbrev [22] 0x22f:0x6 DW_TAG_formal_parameter
	.byte	17                              # DW_AT_location
	.long	320                             # DW_AT_abstract_origin
	.byte	22                              # Abbrev [22] 0x235:0x6 DW_TAG_formal_parameter
	.byte	18                              # DW_AT_location
	.long	329                             # DW_AT_abstract_origin
	.byte	22                              # Abbrev [22] 0x23b:0x6 DW_TAG_formal_parameter
	.byte	13                              # DW_AT_location
	.long	338                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x241:0x6 DW_TAG_variable
	.byte	14                              # DW_AT_location
	.long	347                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x247:0x6 DW_TAG_variable
	.byte	15                              # DW_AT_location
	.long	356                             # DW_AT_abstract_origin
	.byte	25                              # Abbrev [25] 0x24d:0x6 DW_TAG_variable
	.byte	16                              # DW_AT_location
	.long	365                             # DW_AT_abstract_origin
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
	.byte	0                               # End Of Children Mark
.Ldebug_info_end0:
	.section	.debug_rnglists,"",@progbits
	.long	.Ldebug_list_header_end1-.Ldebug_list_header_start1 # Length
.Ldebug_list_header_start1:
	.short	5                               # Version
	.byte	8                               # Address size
	.byte	0                               # Segment selector size
	.long	2                               # Offset entry count
.Lrnglists_table_base0:
	.long	.Ldebug_ranges0-.Lrnglists_table_base0
	.long	.Ldebug_ranges1-.Lrnglists_table_base0
.Ldebug_ranges0:
	.byte	4                               # DW_RLE_offset_pair
	.uleb128 .Ltmp1-.Lfunc_begin0           #   starting offset
	.uleb128 .Ltmp21-.Lfunc_begin0          #   ending offset
	.byte	4                               # DW_RLE_offset_pair
	.uleb128 .Ltmp22-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp24-.Lfunc_begin0          #   ending offset
	.byte	0                               # DW_RLE_end_of_list
.Ldebug_ranges1:
	.byte	4                               # DW_RLE_offset_pair
	.uleb128 .Ltmp21-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp22-.Lfunc_begin0          #   ending offset
	.byte	4                               # DW_RLE_offset_pair
	.uleb128 .Ltmp24-.Lfunc_begin0          #   starting offset
	.uleb128 .Ltmp35-.Lfunc_begin0          #   ending offset
	.byte	0                               # DW_RLE_end_of_list
.Ldebug_list_header_end1:
	.section	.debug_str_offsets,"",@progbits
	.long	144                             # Length of String Offsets Set
	.short	5
	.short	0
.Lstr_offsets_base0:
	.section	.debug_str,"MS",@progbits,1
.Linfo_string0:
	.asciz	"Ubuntu clang version 18.1.3 (1ubuntu1)" # string offset=0
.Linfo_string1:
	.asciz	"/home/marian/.hermes/cache/scratch/w1502/probe/gejneg.c" # string offset=39
.Linfo_string2:
	.asciz	"/home/marian/.hermes/cache/scratch/w1502" # string offset=95
.Linfo_string3:
	.asciz	"unsigned long"                 # string offset=136
.Linfo_string4:
	.asciz	"__uint64_t"                    # string offset=150
.Linfo_string5:
	.asciz	"uint64_t"                      # string offset=161
.Linfo_string6:
	.asciz	"p521_gej_impl_neg"             # string offset=170
.Linfo_string7:
	.asciz	"r"                             # string offset=188
.Linfo_string8:
	.asciz	"x"                             # string offset=190
.Linfo_string9:
	.asciz	"n"                             # string offset=192
.Linfo_string10:
	.asciz	"__ARRAY_SIZE_TYPE__"           # string offset=194
.Linfo_string11:
	.asciz	"p521_fe"                       # string offset=214
.Linfo_string12:
	.asciz	"y"                             # string offset=222
.Linfo_string13:
	.asciz	"z"                             # string offset=224
.Linfo_string14:
	.asciz	"infinity"                      # string offset=226
.Linfo_string15:
	.asciz	"int"                           # string offset=235
.Linfo_string16:
	.asciz	"p521_gej"                      # string offset=239
.Linfo_string17:
	.asciz	"a"                             # string offset=248
.Linfo_string18:
	.asciz	"p521_gej_neg"                  # string offset=250
.Linfo_string19:
	.asciz	"p521_fe_impl_normalize_weak"   # string offset=263
.Linfo_string20:
	.asciz	"t0"                            # string offset=291
.Linfo_string21:
	.asciz	"t1"                            # string offset=294
.Linfo_string22:
	.asciz	"t2"                            # string offset=297
.Linfo_string23:
	.asciz	"t3"                            # string offset=300
.Linfo_string24:
	.asciz	"t4"                            # string offset=303
.Linfo_string25:
	.asciz	"t5"                            # string offset=306
.Linfo_string26:
	.asciz	"t6"                            # string offset=309
.Linfo_string27:
	.asciz	"t7"                            # string offset=312
.Linfo_string28:
	.asciz	"t8"                            # string offset=315
.Linfo_string29:
	.asciz	"p521_fe_impl_negate_unchecked" # string offset=318
.Linfo_string30:
	.asciz	"m"                             # string offset=348
.Linfo_string31:
	.asciz	"k"                             # string offset=350
.Linfo_string32:
	.asciz	"c"                             # string offset=352
.Linfo_string33:
	.asciz	"i"                             # string offset=354
.Linfo_string34:
	.asciz	"w"                             # string offset=356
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
	.long	.Linfo_string23
	.long	.Linfo_string24
	.long	.Linfo_string25
	.long	.Linfo_string26
	.long	.Linfo_string27
	.long	.Linfo_string28
	.long	.Linfo_string29
	.long	.Linfo_string30
	.long	.Linfo_string31
	.long	.Linfo_string32
	.long	.Linfo_string33
	.long	.Linfo_string34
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
