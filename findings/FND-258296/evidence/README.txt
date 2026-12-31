Mutation evidence for the Tripwire mempool sweep in src/validation.cpp at
shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a.

mutate.py            applies or reverts one mutation of the sweep
mut_ibd.diff         the lines after the initial-block-download mutation, run 1
mut_ibd_run2.diff    the same lines after the mutation, run 2 (clean extract)
mut_nosweep.diff     the lines after the removeRecursive mutation (the control)
ft_nosweep.out       pinned feature_p2mr.py on the control mutant: FAILS (L603)
ft_ibd.out           pinned feature_p2mr.py on the mutant: PASSES, run 1
clean_pin.out        pinned feature_p2mr.py on the unmodified pin: PASSES
clean_ibd.out        pinned feature_p2mr.py on the mutant: PASSES, run 2
clean_nosweep.out    pinned feature_p2mr.py on the control: FAILS, run 2
validation.cpp.pin   the pinned text of the two mutated lines' file
