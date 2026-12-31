	.text
	.file	"addint.c"
	.globl	w                               # -- Begin function w
	.p2align	4, 0x90
	.type	w,@function
w:                                      # @w
	.cfi_startproc
# %bb.0:
	incq	(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end0:
	.size	w, .Lfunc_end0-w
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
