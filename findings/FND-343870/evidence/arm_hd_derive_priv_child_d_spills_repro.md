# Evidence: ARM Clang 18.1.3, Clang 22.1.8, and GCC 13.2.1 `-O3` Caller-Frame `child_d` Stack Spills in `secp521r1_hd_derive_priv`

## Pinned Target & Verified Git Blob SHAs
- **Repository / Commit:** `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Verified git blob SHAs:**
  - `p521/src/modules/hd/main_impl.h`: `31370d670de098ffc26d7814324f28f8257b9b87` (`L139-209` `secp521r1_hd_derive_priv`)
  - `p521/include/secp521r1_hd.h`: `5b5147b6b84c5a23363d8ae2a14ac5fedb06b9a4` (`L80-98`)
  - `p521/src/secp521r1.c`: `6b26ba3e853d80ac7edbd0381e8336998f962657`
  - `p521/README.md`: `7a31248104e815790ffd60f8a6753c8530e94a42` (`L74-75`)
- **Compilers:**
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi` / `thumbv7m-none-eabi`)
  - `Ubuntu clang version 22.1.8 (++20260714014902+ca7933e47d3a-1~exp1~20260714135019.80)` (`--target=thumbv6m-none-eabi` / `thumbv7m-none-eabi`)
  - `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1` (`-mthumb -mcpu=cortex-m0` / `cortex-m3`)

## Pure-Release Reproduction Commands (Verified 0 `.debug_*` Sections via `readelf -S`)
```sh
COMMON_DEFS="-std=c89 -DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
INC="-I<repo> -I<repo>/src -I<repo>/p521/include -I<repo>/p521/src"

# Clang 18.1.3 & Clang 22.1.8 (bare-metal newlib, pure-release: no -g)
for cc in clang-18 clang-22; do
  for cpu in cortex-m0 cortex-m3; do
    tgt=$([ "$cpu" = "cortex-m0" ] && echo thumbv6m-none-eabi || echo thumbv7m-none-eabi)
    for field in "" "-DUSE_FORCE_WIDEMUL_INT128_STRUCT"; do
      for opt in -O1 -O2 -O3 -Os; do
        "$cc" --target="$tgt" -mcpu="$cpu" "$opt" $COMMON_DEFS $field \
          -isystem /usr/include/newlib $INC -c <repo>/p521/src/secp521r1.c -o out.o
        readelf -S out.o | grep -c '\.debug_'   # confirmed 0 on every build
        arm-none-eabi-objdump -d -r out.o > out.dis
      done
    done
  done
done

# arm-none-eabi-gcc 13.2.1 (bare-metal newlib, pure-release: no -g)
for cpu in cortex-m0 cortex-m3; do
  for field in "" "-DUSE_FORCE_WIDEMUL_INT128_STRUCT"; do
    for opt in -O1 -O2 -O3 -Os; do
      arm-none-eabi-gcc -mthumb -mcpu="$cpu" "$opt" $COMMON_DEFS $field \
        $INC -c <repo>/p521/src/secp521r1.c -o out.o
      readelf -S out.o | grep -c '\.debug_'     # confirmed 0 on every build
      arm-none-eabi-objdump -d -r out.o > out.dis
    done
  done
done
```

## Measured Spill-Slot & Overwrite Traces (`secp521r1_hd_derive_priv`, Normal Depth `0..254`)

### 1. Hosted Bare-Metal Newlib Builds (`0` `.debug_*` sections)
| Compiler | CPU | Field | Opt | Inlines `get_b66`? | Untouched Raw `child_d` | Spilled `[sp+off]` (PC Range) | Lowest Cleared Buffer |
|---|---|---|---|---|---|---|---|
| `clang-18` (18.1.3) | Cortex-M0 | `21x25` | `-O3` | Yes | **425 b** (14 slots) | `sp+16..68` (`0xf2a8..0xf2fe`) | `out` (`sp+104..249`, `__aeabi_memclr4`) |
| `clang-18` (18.1.3) | Cortex-M0 | `9x58s` | `-O3` | Yes | **425 b** (14 slots) | `sp+16..60, 76, 80` (`0xa45e..0xa4b4`) | `out` (`sp+100..245`) |
| `clang-18` (18.1.3) | Cortex-M3 | `21x25` | `-O3` | Yes | **320 b** (10 slots) | `sp+8..40, 52` (`0x11c14..0x11cb8`) | `out` (`sp+56..201`) |
| `clang-18` (18.1.3) | Cortex-M3 | `9x58s` | `-O3` | Yes | **320 b** (10 slots) | `sp+8..40, 52` (`0xbcc4..0xbd6a`) | `out` (`sp+56..201`) |
| `clang-22` (22.1.8) | Cortex-M0 | `21x25` | `-O3` | Yes | **425 b** (14 slots) | `sp+12..64` (`0x10516..0x1056c`) | `out` (strictly above) |
| `clang-22` (22.1.8) | Cortex-M0 | `9x58s` | `-O3` | Yes | **425 b** (14 slots) | `sp+12..56, 64, 88` (`0xac22..0xacba`) | `out` (strictly above) |
| `clang-22` (22.1.8) | Cortex-M3 | `21x25` | `-O3` | Yes | **288 b** (9 slots) | `sp+12..40, 52` (`0x12d56..0x12dd8`) | `out` (strictly above) |
| `clang-22` (22.1.8) | Cortex-M3 | `9x58s` | `-O3` | Yes | **288 b** (9 slots) | `sp+12..44` (`0xbd8c..0xbe38`) | `out` (strictly above) |
| `gcc-13` (13.2.1) | Cortex-M0 | `21x25` | `-O3` | Yes | **393 b** (13 slots + dup `rev16` at `sp+18`) | `sp+20..68` (`0x18bfe..0x18c68`; `sp+18` `0x18bf8`) | `key_id` (`sp+76..107`, `memset`) |
| `gcc-13` (13.2.1) | Cortex-M3 | `21x25` | `-O3` | Yes | **416 b** untouched raw (13 slots)* | `sp+16,20,28..48,56..68,80` (`0x170fc..0x1715a`) | `key_id` (`sp+116..147`, `memset`) |
| `gcc-13` (13.2.1) | CM0 / CM3 | `9x58s` | `-O3` | No | **0 b** (clean control) | — | — |
| All 3 compilers | CM0 / CM3 | `21x25`/`9x58s` | `-O1/-O2/-Os` | No / overwritten | **0 b** (clean control) | — | — |

*\*`gcc-13` Cortex-M3 `-O3` overwrite note:* Five additional initial spill slots (`sp+12` `d[8]_lo`, `sp+72` `d[7]_hi`, `sp+76` `d[8]_hi`, `sp+84` `d[5]_lo`, `sp+88` `d[6]_lo`) are overwritten during inlined `p521_scalar_get_b66` byte assembly (`bfi`-packed big-endian words) and excluded from the 416-bit untouched raw-half count (473/521 bits remain recoverable if those packed words are counted).

### 2. Freestanding Builds (`--target=arm-none-eabi -ffreestanding -DENABLE_MODULE_HD`)
- `clang-18 -O3` CM0: **169 b** (`5×32+9b`, 6 slots at `sp+12,16,20,24,40,48` for `21x25` and `sp+12,16,32,36,40,52` for `9x58s`); CM3: **0 b**.
- `clang-22 -O3` CM0: **201 b** (`6×32+9b`, 7 slots) for `21x25`, **169 b** (6 slots) for `9x58s`; CM3: **0 b**.
- `gcc-13 -O3`: **393 b** (CM0 `21x25`), **416 b** (CM3 `21x25`); **0 b** (`9x58s` and `-O1/-O2/-Os`).
