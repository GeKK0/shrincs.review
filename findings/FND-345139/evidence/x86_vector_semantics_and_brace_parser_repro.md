# Evidence: `000015-processor-model` X86 Vector Semantics & Brace Parser Probes (`a9d52cd52f43`)

## Verified Pinned Blobs (`PIN-R4-anthropic-000015`, commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`)
- `notes/000015-processor-model/lean/Isa/X86/Vector.lean`: `9c98e8788dbde069ace494f4611846ce0bcfb5d8`
- `notes/000015-processor-model/lean/Isa/Run.lean`: `77eb8ba7c873259ee94a22d2ca0dc345b1555f35`
- `notes/000015-processor-model/lean/Isa/X86/Parse.lean`: `ca5d7d392b52017ed44e5a61a8a7e489dbde1452`
- `notes/000015-processor-model/SOUNDNESS.md`: `195ebf88e2d7ab920d16d7c836075f6843858a18`

## Toolchain
- `GNU assembler (GNU Binutils for Ubuntu) 2.42` (`as --64`)
- `Ubuntu clang version 18.1.3 (1ubuntu1)` (`clang-18 -x assembler -target x86_64-linux-gnu -c -o /dev/null -`)

## 1. Exact 8/16-Bit Broadcast Bit-Garbling Derivation (`Vector.lean:23, 66` + `Run.lean:26-27`)
- `load` (`Vector.lean:66`): `size := if m.bcast ∧ 32 ≤ w then w / 8 else size`. For `w = 8` (`vpaddb`) or `w = 16` (`vpaddw`) on `%zmm`, `32 ≤ w` is false, leaving `size = 64`.
- `Mem.word` (`Run.lean:26-27`): reads `min 8 (64 - 0) = 8` bytes at `a + 0`, yielding `.m 0 = (hi32 << 32) | lo32`.
- `lane` (`Vector.lean:23`): for `m.bcast = true` and `bw ≠ 64`, returns `.or (.m 0) (.shl (.m 0) 32)` for every quadword lane `0..7`:
  - Input 8 bytes at `mem[a..a+7]`: `0x1111222233334444` (`hi32 = 0x11112222`, `lo32 = 0x33334444`)
  - `.shl (.m 0) 32` = `0x3333444400000000`
  - `.or (.m 0) (.shl (.m 0) 32)` = `0x3333666633334444` (`hi32 | lo32 = 0x33336666`, `lo32 = 0x33334444`), repeated across all 8 lanes (`8 × 0x3333666633334444`).

## 2. Live Assembler Probe Matrix (36 Invalid Probes: 36/36 Rejected by Both)

```text
[bcast_garble_16         ] vpaddw (%rax){1to32}, %zmm1, %zmm0
  GAS=REJECT: Error: unsupported broadcast for `vpaddw'
  CLG=REJECT: error: invalid operand for instruction
[bcast_garble_8          ] vpaddb (%rax){1to64}, %zmm1, %zmm0
  GAS=REJECT: Error: Unsupported broadcast: `{1to64}'
  CLG=REJECT: error: Invalid memory broadcast primitive.
[sseMove_xmm16           ] movdqa %xmm16, %xmm17
  GAS=REJECT: Error: no EVEX encoding for `movdqa'
  CLG=REJECT: error: invalid operand for instruction
[sseMove_rmw_mask        ] movdqa %xmm1, (%rax){%k1}
  GAS=REJECT: Error: unsupported masking for `movdqa'
  CLG=REJECT: error: invalid operand for instruction
[sseMove_bcast           ] movdqa (%rax){1to2}, %xmm0
  GAS=REJECT: Error: no EVEX encoding for `movdqa'
  CLG=REJECT: error: invalid operand for instruction
[sse2_xmm16              ] pxor %xmm16, %xmm17
  GAS=REJECT: Error: no EVEX encoding for `pxor'
  CLG=REJECT: error: invalid operand for instruction
[sse2_mask_drop          ] pxor %xmm1, %xmm0{%k1}{z}
  GAS=REJECT: Error: unsupported masking for `pxor'
  CLG=REJECT: error: invalid operand for instruction
[sse2_bcast              ] pxor (%rax){1to2}, %xmm0
  GAS=REJECT: Error: no EVEX encoding for `pxor'
  CLG=REJECT: error: invalid operand for instruction
[movScalar_xmm16_to      ] movq %rax, %xmm16
  GAS=REJECT: Error: no EVEX encoding for `movq'
  CLG=REJECT: error: invalid operand for instruction
[movScalar_xmm16_from    ] movq %xmm16, %rax
  GAS=REJECT: Error: no EVEX encoding for `movq'
  CLG=REJECT: error: invalid operand for instruction
[movScalar_legacy_mask   ] movq %xmm1, (%rax){%k1}
  GAS=REJECT: Error: unsupported masking for `movq'
  CLG=REJECT: error: invalid operand for instruction
[movScalar_vex_mask      ] vmovq %xmm1, (%rax){%k1}
  GAS=REJECT: Error: unsupported masking for `vmovq'
  CLG=REJECT: error: invalid operand for instruction
[insertElem_mask         ] vpinsrb $0, %eax, %xmm1, %xmm0{%k1}{z}
  GAS=REJECT: Error: unsupported masking for `vpinsrb'
  CLG=REJECT: error: invalid operand for instruction
[movHalf_load_mask       ] vmovlps (%rax), %xmm1, %xmm0{%k1}{z}
  GAS=REJECT: Error: unsupported masking for `vmovlps'
  CLG=REJECT: error: invalid operand for instruction
[movHalf_store_mask      ] vmovlps %xmm1, (%rax){%k1}
  GAS=REJECT: Error: unsupported masking for `vmovlps'
  CLG=REJECT: error: invalid operand for instruction
[extractElem_store_mask  ] vpextrb $0, %xmm1, (%rax){%k1}
  GAS=REJECT: Error: unsupported masking for `vpextrb'
  CLG=REJECT: error: invalid operand for instruction
[extractElem_vpextrd_r64 ] vpextrd $0, %xmm0, %rax
  GAS=REJECT: Error: operand size mismatch for `vpextrd'
  CLG=REJECT: error: invalid operand for instruction
[stmxcsr_mask            ] stmxcsr (%rax){%k1}
  GAS=REJECT: Error: unsupported masking for `stmxcsr'
  CLG=REJECT: error: invalid operand for instruction
[kmov_store_mask         ] kmovq %k1, (%rax){%k2}
  GAS=REJECT: Error: unsupported masking for `kmovq'
  CLG=REJECT: error: invalid operand for instruction
[kmov_reg_mask           ] kmovw %eax, %k1{%k2}
  GAS=REJECT: Error: unsupported masking for `kmovw'
  CLG=REJECT: error: invalid operand for instruction
[maskToVec_mask          ] vpmovm2q %k1, %zmm0{%k2}{z}
  GAS=REJECT: Error: unsupported masking for `vpmovm2q'
  CLG=REJECT: error: invalid operand for instruction
[signBits_zmm_gpr        ] vpmovmskb %zmm0, %eax
  GAS=REJECT: Error: operand size mismatch for `vpmovmskb'
  CLG=REJECT: error: invalid operand for instruction
[signBits_mskb_to_k      ] vpmovmskb %xmm0, %k1
  GAS=REJECT: Error: operand type mismatch for `vpmovmskb'
  CLG=REJECT: error: invalid operand for instruction
[signBits_xmm16          ] vpmovmskb %xmm16, %eax
  GAS=REJECT: Error: no EVEX encoding for `vpmovmskb'
  CLG=REJECT: error: invalid operand for instruction
[signBits_b2m_to_gpr     ] vpmovb2m %zmm0, %eax
  GAS=REJECT: Error: operand type mismatch for `vpmovb2m'
  CLG=REJECT: error: invalid operand for instruction
[blendI_zmm_d            ] vpblendd $1, %zmm2, %zmm1, %zmm0
  GAS=REJECT: Error: operand size mismatch for `vpblendd'
  CLG=REJECT: error: invalid operand for instruction
[blendI_zmm_w            ] vpblendw $1, %zmm2, %zmm1, %zmm0
  GAS=REJECT: Error: operand size mismatch for `vpblendw'
  CLG=REJECT: error: invalid operand for instruction
[blendI_zmm_pd           ] vblendpd $1, %zmm2, %zmm1, %zmm0
  GAS=REJECT: Error: operand size mismatch for `vblendpd'
  CLG=REJECT: error: invalid operand for instruction
[blendV_zmm_vb           ] vpblendvb %zmm3, %zmm2, %zmm1, %zmm0
  GAS=REJECT: Error: operand size mismatch for `vpblendvb'
  CLG=REJECT: error: invalid operand for instruction
[test_zmm_vptest         ] vptest %zmm1, %zmm0
  GAS=REJECT: Error: operand size mismatch for `vptest'
  CLG=REJECT: error: invalid operand for instruction
[test_zmm_vtestpd        ] vtestpd %zmm1, %zmm0
  GAS=REJECT: Error: operand size mismatch for `vtestpd'
  CLG=REJECT: error: invalid operand for instruction
[test_zmm_vtestps        ] vtestps %zmm1, %zmm0
  GAS=REJECT: Error: operand size mismatch for `vtestps'
  CLG=REJECT: error: invalid operand for instruction
[decor_wrong_1toN        ] vaddpd (%rax){1to4}, %zmm1, %zmm0
  GAS=REJECT: Error: unsupported broadcast for `vaddpd'
  CLG=REJECT: error: invalid operand for instruction
[decor_bogus_1toN        ] vaddpd (%rax){1to99}, %zmm1, %zmm0
  GAS=REJECT: Error: Unsupported broadcast: `{1to99}'
  CLG=REJECT: error: Invalid memory broadcast primitive.
[decor_dup_mask          ] vaddpd %zmm2, %zmm1, %zmm0{%k1}{%k2}
  GAS=REJECT: Error: duplicated `{%k2}'
  CLG=REJECT: error: Expected a {z} mark at this point
[decor_unclosed_brace    ] vaddpd %zmm2, %zmm1, %zmm0{%k1
  GAS=REJECT: Error: missing `}' in `{%k1'
  CLG=REJECT: error: Expected } at this point

INVALID SUMMARY: 36/36 rejected by BOTH GAS 2.42 and clang-18.
```

## 3. Positive Controls (11/11 Accepted by Both)

```text
[ctrl_bcast_32           ] vpaddd (%rax){1to16}, %zmm1, %zmm0 -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_bcast_64           ] vaddpd (%rax){1to8}, %zmm1, %zmm0 -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_mask_z             ] vaddpd %zmm2, %zmm1, %zmm0{%k1}{z} -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_sseMove            ] movdqa %xmm1, (%rax) -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_sse2               ] pxor %xmm1, %xmm0 -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_vpextrd_r32        ] vpextrd $0, %xmm0, %eax -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_vpextrb_r64        ] vpextrb $0, %xmm0, %rax -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_signBits_256       ] vpmovmskb %ymm0, %eax -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_signBits_k         ] vpmovb2m %zmm0, %k1 -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_blend_256          ] vpblendd $1, %ymm2, %ymm1, %ymm0 -> GAS=ACCEPT, CLG=ACCEPT
[ctrl_test_256           ] vptest %ymm1, %ymm0 -> GAS=ACCEPT, CLG=ACCEPT

CONTROL SUMMARY: 11/11 accepted by BOTH GAS 2.42 and clang-18.
```
