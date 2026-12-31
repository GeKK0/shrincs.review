# Evidence: `BlockstreamResearch/shrincs-c` (`345b0a64`) `B = 18, T = 109571` Compilation & `pors_treehash` Wrapper Counts

## Attribution (`PIN-R4-famB-c`)
> `BlockstreamResearch/shrincs-c` at commit `345b0a64ce8d00c16c35952375dea6d13ec48c85`, https://github.com/BlockstreamResearch/shrincs-c/tree/345b0a64ce8d00c16c35952375dea6d13ec48c85. Licensed as stated in that repository: no license stated. Not copied into this repository.

## Verified Pinned Blobs (`345b0a64ce8d00c16c35952375dea6d13ec48c85`)
- `include/constants.h`: `ce92fa9a8cd26e89f46214836ae9e1231e6b4c86`
- `src/pors_fp.c`: `bc2e01bff5923c3005dfdf497cf7ec3d8f493683`
- `src/hash.c`: `866f9a58adeaaf70801a6f690174751f409e455a`
- `src/address.c`: `ec22f229d03a5f74631cacb82c02eb4c4ed2c4f3`
- `src/shrincs.c`: `7fe6e54d2959c00c056eb4707d1497f5bc178836`

## Toolchain & Experimental Setup
- `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`
- `Ubuntu clang version 18.1.3 (1ubuntu1)`
- Only line 38 of `include/constants.h` (inside the `SHRINCS_B32` block) is changed between the two variants: `B` from `17` to `18`, leaving `T = 109571`, `K = 11`, `M_MAX = 111`, `margin = 10`, and all seven `src/*.c` files 100% unmodified.
- Hash calls and leaf indices are counted by linking an external C test driver with `-Wl,--wrap=sha256_add_to_ctx -Wl,--wrap=SHA256_Finalize`, inspecting the 32-byte address block passed into each SHA-256 context (recording domain type `PORS_PRF`, `PORS_HASH`, `PORS_TREE`, tree height, and node/leaf index) without modifying any source line in `src/`.

## 1. Compiler Diagnostics (`-Wall -Wextra`)

Commands run for both variants (`orig`: `B = 17`; `b18`: `B = 18`):
```sh
# All src/*.c (matching upstream Makefile OpenSSL 3.0 deprecation suppression, with glibc _DEFAULT_SOURCE for htobe64):
gcc   -O3 -Wall -Wextra -std=c17 -D_DEFAULT_SOURCE -Wno-deprecated-declarations -Iinclude -DSHRINCS_B32 -c src/*.c
clang -O3 -Wall -Wextra -std=c17 -D_DEFAULT_SOURCE -Wno-deprecated-declarations -Iinclude -DSHRINCS_B32 -c src/*.c

# Strict src/pors_fp.c (without -Wno-deprecated-declarations):
gcc   -O3 -Wall -Wextra -Iinclude -DSHRINCS_B32 -c src/pors_fp.c
clang -O3 -Wall -Wextra -Iinclude -DSHRINCS_B32 -c src/pors_fp.c
```

Observed results:
- `orig` (`B = 17`): `gcc` exit `0` (**0 diagnostics**); `clang` exit `0` (**0 diagnostics**).
- `b18` (`B = 18`): `gcc` exit `0` (**0 diagnostics**); `clang` exit `0` (**0 diagnostics**).
- Adding `-Wconversion -Wsign-conversion` on `src/pors_fp.c` emits zero diagnostics on lines 90, 216, and 315 (`s` computation).

## 2. Unedited Header Output (`SHRINCS_B32`: `B = 17, T = 109571`)

Identical across `gcc 13.3.0` and `clang 18.1.3`:
```text
=== Parameter Summary ===
T = 109571, B = 17, K = 11, M_MAX = 111, margin = 10
1 << (B - 1) = 65536 (0x00010000)
s = T - (1 << (B - 1)) = 44035 (0x0000ac03)
2 * s (uint32_t) = 88070 (0x00015806), s << 1 = 88070 (0x00015806)
SHRINCS_C = 15, xof_offset_bits = 424, xof_block_idx = 2

=== pors_treehash(target_height = B = 17, idx = 0) ===
total SHA256_Finalize calls: 328712 (unmatched: 0)
  PORS_PRF  calls: 109571 (distinct: 109571, min_idx=0, max_idx=109570, idx>=T: 0)
  PORS_HASH calls: 109571 (distinct: 109571, min_idx=0, max_idx=109570, idx>=T: 0)
  PORS_TREE calls: 109570
  other     calls: 0
  PORS_TREE per height:
    height  1:   44035 calls (max_idx = 44034)
    height  2:   32768 calls (max_idx = 32767)
    height  3:   16384 calls (max_idx = 16383)
    height  4:    8192 calls (max_idx = 8191)
    height  5:    4096 calls (max_idx = 4095)
    height  6:    2048 calls (max_idx = 2047)
    height  7:    1024 calls (max_idx = 1023)
    height  8:     512 calls (max_idx = 511)
    height  9:     256 calls (max_idx = 255)
    height 10:     128 calls (max_idx = 127)
    height 11:      64 calls (max_idx = 63)
    height 12:      32 calls (max_idx = 31)
    height 13:      16 calls (max_idx = 15)
    height 14:       8 calls (max_idx = 7)
    height 15:       4 calls (max_idx = 3)
    height 16:       2 calls (max_idx = 1)
    height 17:       1 calls (max_idx = 0)
  root_B (height 17, idx 0): 147c790c8bd73cc592dded204badf536
  PORS_PK(root_B):           f25a49e6164dcdb49aff7dea523ae09f

=== pors_sign / pors_octopus / pors_auth_path / pors_pk_from_sig ===
pors_sign=1, pors_octopus=1, pors_auth_path=1, A_len=108, max_A_lvl=15
indices: 43803 44003 44075 47215 65819 65846 70508 73600 73602 98145 103636
pors_auth_path hashes: total=328572, PRF=109560, HASH=109560 (max_idx=109570, idx>=T=0), TREE=109452
recovered PORS_PK:          f25a49e6164dcdb49aff7dea523ae09f
matches PORS_PK(root_B):    YES
matches PORS_PK(root_17):   YES
shrincs_sign_stateless=1, shrincs_verify_stateless=1, SL_SIZE=3680
```

## 3. Edited Header Output (`B = 18, T = 109571`)

Identical across `gcc 13.3.0` and `clang 18.1.3`:
```text
=== Parameter Summary ===
T = 109571, B = 18, K = 11, M_MAX = 111, margin = 10
1 << (B - 1) = 131072 (0x00020000)
s = T - (1 << (B - 1)) = 4294945795 (0xffffac03)
2 * s (uint32_t) = 4294924294 (0xffff5806), s << 1 = 4294924294 (0xffff5806)
SHRINCS_C = 14, xof_offset_bits = 682, xof_block_idx = 3

=== pors_treehash(target_height = B = 18, idx = 0) ===
total SHA256_Finalize calls: 786431 (unmatched: 0)
  PORS_PRF  calls: 262144 (distinct: 262144, min_idx=0, max_idx=262143, idx>=T: 152573)
  PORS_HASH calls: 262144 (distinct: 262144, min_idx=0, max_idx=262143, idx>=T: 152573)
  PORS_TREE calls: 262143
  other     calls: 0
  PORS_TREE per height:
    height  1:  131072 calls (max_idx = 131071)
    height  2:   65536 calls (max_idx = 65535)
    height  3:   32768 calls (max_idx = 32767)
    height  4:   16384 calls (max_idx = 16383)
    height  5:    8192 calls (max_idx = 8191)
    height  6:    4096 calls (max_idx = 4095)
    height  7:    2048 calls (max_idx = 2047)
    height  8:    1024 calls (max_idx = 1023)
    height  9:     512 calls (max_idx = 511)
    height 10:     256 calls (max_idx = 255)
    height 11:     128 calls (max_idx = 127)
    height 12:      64 calls (max_idx = 63)
    height 13:      32 calls (max_idx = 31)
    height 14:      16 calls (max_idx = 15)
    height 15:       8 calls (max_idx = 7)
    height 16:       4 calls (max_idx = 3)
    height 17:       2 calls (max_idx = 1)
    height 18:       1 calls (max_idx = 0)
  root_B (height 18, idx 0): cbb56d13a7a3507cd64730ddfd0ad7b2
  PORS_PK(root_B):           e957cfd8fe385a53ff3011ca7f44073a

=== pors_treehash(target_height = 17, idx = 0) ===
total SHA256_Finalize calls: 393215 (PRF=131072, HASH=131072, TREE=131071, max_leaf_idx=131071, idx>=T=21501)
  root_17 (height 17, idx 0): 684cb27ad770ed5f53f959695f010e4b
  PORS_PK(root_17):           ce151b6785c49380b20fe6c79a32279c

=== pors_sign / pors_octopus / pors_auth_path / pors_pk_from_sig ===
pors_sign=1, pors_octopus=1, pors_auth_path=1, A_len=111, max_A_lvl=15
indices: 9637 10619 14348 14356 65537 79276 79279 86616 86634 101363 106688
pors_auth_path hashes: total=393072, PRF=131061, HASH=131061 (max_idx=131071, idx>=T=21501), TREE=130950
recovered PORS_PK:          ce151b6785c49380b20fe6c79a32279c
matches PORS_PK(root_B):    NO
matches PORS_PK(root_17):   YES
shrincs_sign_stateless=1, shrincs_verify_stateless=1, SL_SIZE=3680
```
