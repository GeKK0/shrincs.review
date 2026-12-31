# Evidence: SPARC V8 Clang 18.1.3 & 22.1.8 `int128_struct` Carry Branches in `p521_modinv64` and 9x58 Field `mul`/`sqr`

## Pinned Target & Verified Git Blob SHAs
- **Repository / Commit:** `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Verified git blob SHAs:**
  - `src/int128_struct_impl.h`: `962a71d13bc3a15016ce83cf7f1e800ec8d00803` (`L62-72`, `L123-140`)
  - `p521/src/modinv64_impl.h`: `b86d096474e36aac0f0ac0b19f8201af70af7ffb` (`L363-534`)
  - `p521/src/curves/secp521r1_field_mul.h`: `4a66ff6175dba981248e69ecb83a2524588b5e70` (`L157-335`)
  - `p521/src/field_9x58_impl.h`: `9add48b40288726187fb58d64249f0a3587b246b`
  - `p521/src/secp521r1.c`: `6b26ba3e853d80ac7edbd0381e8336998f962657`
  - `p521/README.md`: `7a31248104e815790ffd60f8a6753c8530e94a42` (`L65-71`)
- **Compilers:**
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=sparc`)
  - `Ubuntu clang version 22.1.8 (++20260714014902+ca7933e47d3a-1~exp1~20260714135019.80)` (`--target=sparc`)

## Reproduction Commands (Unmodified `p521/src/secp521r1.c`)
Compiled with header-only freestanding libc shims (`stdint.h`, `limits.h`, `string.h`, `stdlib.h`, `stdio.h` via `-isystem <shim_dir>`) and `VERIFY` off:
```sh
for cc in clang-18 clang-22; do
  for cpu in "" "-mcpu=leon3" "-mcpu=v9"; do
    for opt in -O1 -O2 -O3 -Os -Oz; do
      "$cc" --target=sparc $cpu "$opt" -S \
        -DUSE_FORCE_WIDEMUL_INT128_STRUCT -DSECP256K1_BUILD -DSECP521R1_BUILD \
        -isystem <shim_dir> -I<repo> -I<repo>/src -I<repo>/p521/include -I<repo>/p521/src \
        <repo>/p521/src/secp521r1.c -o "sparc_${cc}_${cpu#-mcpu=}_${opt#-}.s"
    done
  done
done
```

## Verbatim SPARC V8 vs SPARC V9 Carry Disassembly (`clang-22 -O2`, `p521_modinv64_update_de_62`)

### 32-Bit SPARC V8 (`--target=sparc -O2`): 3 Secret Branches per Carry Site
```sparc
addcc  %i0, %i3, %l0
addxcc %i1, %i5, %l3
cmp    %l3, %i1
bcs    .LBB69_8          ! SECRET BRANCH #1 (new_hi32 < old_hi32)
mov    %l5, %i3          ! %l5 = 1
mov    %g0, %i3
.LBB69_8:
cmp    %l0, %i0
bcs    .LBB69_10         ! SECRET BRANCH #2 (new_lo32 < old_lo32)
mov    %l5, %i5
mov    %g0, %i5
.LBB69_10:
...
cmp    %l3, %i1
be     .LBB69_12         ! SECRET BRANCH #3 (new_hi32 == old_hi32)
...
mov    %i3, %i5
```

### Matched SPARC V9 Control (`--target=sparc -mcpu=v9 -O2`): 0 Secret Branches
```sparc
cmp    %o5, %l6
...
movcs  %icc, 1, %i2
...
cmp    %l5, %g4
...
move   %icc, %i2, %o1
```

## Complete Measured Matrix (`secret_branches / loop_branches / v9_movcc`)
| Compiler | CPU | Opt | `update_de_62` | `p521_modinv64` (`update_fg_62` + `divsteps_59`) | `p521_fe_impl_mul` | `p521_fe_impl_sqr` | `-Oz` Helpers (`i128` / `u128`) |
|---|---|---|---:|---:|---:|---:|---|
| `clang-18` | V8 default | `-O1/-O2/-Os` | `30 / 1 / 0` | `18 / 3 / 0` | `243 / 0 / 0` | `135 / 0 / 0` | — |
| `clang-18` | V8 default | `-O3` | `40 / 1 / 0` | `26 / 3 / 0` | `375 / 0 / 0` | `181 / 0 / 0` | — |
| `clang-18` | V8 default | `-Oz` | `0 / 1 / 0` (10 calls) | `0 / 3 / 0` (6 calls) | `3 / 0 / 0` (+81 calls) | `3 / 0 / 0` (+45 calls) | `3/0`, `3/0` |
| `clang-18` | `leon3` | `-O1/-O2` | `30 / 1 / 0` | `20 / 3 / 0` | `243 / 0 / 0` | `135 / 0 / 0` | — |
| `clang-18` | `leon3` | `-O3` | `40 / 1 / 0` | `28 / 3 / 0` | `375 / 0 / 0` | `183 / 0 / 0` | — |
| `clang-18` | `leon3` | `-Os` | `30 / 1 / 0` | `18 / 3 / 0` | `243 / 0 / 0` | `135 / 0 / 0` | — |
| `clang-18` | `leon3` | `-Oz` | `0 / 1 / 0` | `0 / 3 / 0` | `3 / 0 / 0` | `3 / 0 / 0` | `3/0`, `3/0` |
| `clang-22` | V8 / `leon3` | `-O1/-Os` | `30 / 1 / 0` | `18 / 3 / 0` | `243 / 0 / 0` | `135 / 0 / 0` | — |
| `clang-22` | V8 / `leon3` | `-O2` | `30 / 1 / 0` | `18 / 3 / 0` | `245 / 0 / 0` | `135 / 0 / 0` | — |
| `clang-22` | V8 default | `-O3` | `40 / 1 / 0` | `22 / 3 / 0` | `375 / 0 / 0` | `181 / 0 / 0` | — |
| `clang-22` | `leon3` | `-O3` | `40 / 1 / 0` | `24 / 3 / 0` | `375 / 0 / 0` | `183 / 0 / 0` | — |
| `clang-22` | V8 / `leon3` | `-Oz` | `0 / 1 / 0` | `0 / 3 / 0` | `3 / 0 / 0` | `3 / 0 / 0` | `3/0`, `3/0` |
| `clang-18` & `clang-22` | `-mcpu=v9` | `-O1..-Os` | `0 / 1 / 30` | `0 / 3 / 18` | `0 / 0 / 243` | `0 / 0 / 135` | — |
| `clang-18` & `clang-22` | `-mcpu=v9` | `-Oz` | `0 / 1 / 0` | `0 / 3 / 0` | `0 / 0 / 3` | `0 / 0 / 3` | `0/3`, `0/3` |

## Algebraic Witnesses & Dynamic Carry Counts
- **Unit 3-branch witness:** `A = (r->lo=0, lo=0)` -> `(b1=NT, b2=NT, b3=T)` vs `B = (r->lo=2^64-1, lo=1)` -> `(b1=T, b2=T, b3=NT)`.
- **`p521_fe_mul_inner` (81 carry sites -> 243 branches):** `(1, 1)` = `0/81` vs `(p-1, p-1)` = `72/81` (`Δ=72`).
- **`p521_fe_sqr_inner` (45 carry sites -> 135 branches):** `a=1` = `0/45` vs `a=p-1` = `36/45` (`Δ=36`).
- **`p521_modinv64` (`1,892` carry evals -> `5,676` branches):**
  - mod `p`: `x=(p-1)/2` -> `78/1,892` (`36+42`); `x=p-1` -> `102/1,892` (`52+50`); `x=1` -> `233/1,892` (`134+99`); `x=3` -> `305/1,892` (`198+107`).
  - mod `n`: `x=1` -> `543/1,892` (`345+198`); `x=2` -> `723/1,892` (`486+237`); `x=3` -> `737/1,892` (`522+215`).
