Pinned inputs and isolated runner
================================
BP-WG/schnorr448 commit: 96710ea251eceb396934b4457f611421f7b0b9f8
src/musig2.zig blob: 1969a40bf1f0720fbd18d5e12cb7206264332dbc
src/c_api.zig blob: a0243f05045593318e11b63919b7326aa06f97f0
decaf448.zig submodule: af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7
Zig: 0.17.1 (official aarch64-linux archive SHA-256 a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795)
Host: aarch64 Linux

alias-reproduction.patch adds one local test to the pinned src/musig2.zig and
changes nothing else. It constructs three signers and one tweak, signs once with
disjoint out_pubnonce/aggothernonce and once with those pointers exactly equal.
It checks that R1 is unchanged, R2 and the partial signature differ, manually
recomputes both second-half hashes, verifies the aliased partial signature, and
verifies the final three-signer Schnorr signature.

Run from the patched repository:
bwrap --unshare-net --ro-bind / / --dev-bind /dev/null /dev/null \
  --bind /tmp/opencode /tmp/opencode --setenv HOME /tmp/opencode/351851-home \
  --chdir /tmp/opencode/351851-repo /tmp/opencode/351851-zig/zig build test --summary all

Result: exit 0; Build Summary 24/24 steps succeeded; 113/113 tests passed.
zig-test.log contains the complete output. The printed changed_second_hash_input
has clean R1 in bytes 0..56 and the original other nonce in bytes 56..112.
Hashing that mutated buffer predicts the aliased R2 exactly, while hashing the
original buffer predicts clean R2. No Bitcoin network was used.
