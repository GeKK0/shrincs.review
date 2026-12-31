# Evidence for this finding: Hazard3 RTL simulation of p521_modinv32

All runs: Hazard3 RTL in Verilator, cycle-accurate; times read from `mcycle` inside the simulated core.
No emulator or latency model is involved. Code comments and output labels are in Portuguese
(the files are kept byte-identical to what ran; md5s below).

## Pins and tools

| item | value |
|---|---|
| libsecp521r1 | `rbitcoin-org/libsecp521r1` @ `5576d1da62415864b2046e0e208ad63f89d95258`, unmodified |
| Hazard3 | `Wren6991/Hazard3` @ `8af992930f71a69b0e06c38734c1094f41a05ca0`, plus its `scripts` submodule @ `1e768865` |
| container | `hpretl/iic-osic-tools:2026.10`, run with `--network none` |
| compiler | `riscv64-unknown-elf-gcc` 16.1.0, `-march=rv32imcb -mabi=ilp32 -O2`, `-DUSE_FORCE_WIDEMUL_INT64` (21x25 field, modinv32) |
| simulator | Verilator 5.052 |

## Two core configurations (Hazard3's own testbench configs)

| config file (Hazard3 `test/sim/tb_common/hdl/`) | MUL_FAST | MULH_FAST | MULDIV_UNROLL | note |
|---|---|---|---|---|
| `config_default.vh` | 1 | 1 | 2 | Hazard3 Readme: the default testbench build uses the RP2350 configuration |
| `config_late_mul.vh` | 1 | 0 | 1 | MULH/MULHSU/MULHU run on the sequential multiply/divide unit |

The core's own parameter defaults (`hdl/hazard3_config.vh` L216, L226) are MUL_FAST = 0 and MULH_FAST = 0.

## Steps

1. Build both testbenches (`build_tb.sh <config> <dir>`). The upstream `test/sim/tb_verilator/Makefile`
   hung in ccache with precompiled headers on this toolchain, so the build used `tb_verilator_makefile.patch`
   (drops `CFG_GCH_IF_CLANG=.gch`, sets `OBJCACHE=`). This changes only how the C++ model is compiled,
   not the RTL. The late_mul build used a copy of the directory so the two builds do not share objects.
2. `build_ctrl.sh` and `build_inv_emenda1.sh` build the two programs against Hazard3's
   `test/sim/common/{init.S,memmap.ld}`.
3. `correr.sh <tb> <bin> <max_cycles>` runs one program on one configuration.

Example run (from a folder holding both checkouts as `hazard3/` and `libsecp521r1/`, and these files in `medir/`):

```
docker run --rm --network none --entrypoint /bin/bash -u $(id -u):$(id -g) -e HOME=/tmp \
  -e PATH=/foss/tools/bin:/usr/local/bin:/usr/bin:/bin -v $PWD:/w hpretl/iic-osic-tools:2026.10 \
  /w/medir/correr.sh /w/hazard3/test/sim/tb_verilator_late/tb-late_mul /w/medir/inv_emenda1.bin 2000000000
```

## Instrument check first (ctrl.c, g0_result.json)

1000 back-to-back instructions, cycles for the whole loop:

| instruction | a > 0, b > 0 | a < 0, b > 0 | a < 0, b < 0 | a > 0, b > 0 again |
|---|---|---|---|---|
| default `mulh` | 3006 | 3006 | 3006 | 3006 |
| late_mul `mulh` | 36006 | 38006 | 37006 | 36006 |
| late_mul `mulhu` | 36008 | 36008 | | |
| late_mul `mul` | 3008 | 3008 | | |

So on late_mul, signed `mulh` costs one extra cycle per negative operand pre-adjust and one or two
post-adjust cycles when the signs differ. Unsigned `mulhu` and `mul` do not change with the operands,
and on the default configuration nothing does.

## Measurement (inv_emenda1.c, raw_*.txt, measurement_result.json)

259 inputs: 1, 2, p-1, then 256 from a fixed LCG (seed 20261226). The 66 bytes of each input are
used both as a scalar (`p521_scalar_set_b66`, then `p521_scalar_inverse`) and as a field element
(`p521_fe_set_bytes_mod`, then `p521_fe_inv`). Each result is checked (x * x^-1 = 1).
Columns of a raw line `R idx scalar fe rep0 rep1 ok_s ok_f`: cycles of `p521_scalar_inverse`,
cycles of `p521_fe_inv`, then two more `p521_scalar_inverse` calls of the same input from
one call site (repeatability control), and the two correctness flags.

| config | p521_scalar_inverse cycles | p521_fe_inv cycles | rep1 - rep0, all inputs | wrong results |
|---|---|---|---|---|
| default | 123011 for all 259 | 123093 for all 259 | 0 | 0 |
| late_mul | 385150 to 387997 (range 2847, sd 443.8, 239 distinct values) | 379238 to 387770 (range 8532, sd 915.5, 240 distinct values) | 0 | 0 |

The same input gives the same count every time (rep1 - rep0 = 0 for all 259), so the instrument has no
run-to-run noise. On default the count is the same for all inputs, so the executed path does not depend
on the input. On late_mul only the multiplier timing differs, and the count changes with the input.

`mulh_sites_in_p521_modinv32.txt`: all 20 signed `mulh` in the binary are inside `p521_modinv32`
(update_de_30 and update_fg_30 are inlined there). No other function of the measured code uses `mulh`.

## Earlier run

An earlier run of the same measurement (same binary except the repeat calls sat on two call sites)
gave the same ranges (2847 and 8532). Its repeat control differed by a constant +1 cycle for every
input, because of the second call site, not because of the input; the control was moved to one call
site for the run reported here.

## md5

| file | md5 |
|---|---|
| ctrl.c | 5a388c652912edafd7cef474661d7a8f |
| inv_emenda1.c | e2a257180b2035e05c6f260f2b9a0df0 |
| inv_emenda1.bin (not included) | 11d57e0132c18dad9559963a1eaf4c58 |
| measurement_result.json | da4f773e31cc457358eda068d1ededa9 |
| raw_default.txt | ddb5ede7b9715dd9c6b9efdcc1bbfb49 |
| raw_late_mul.txt | 32d4c52f84bc40f930de057c84890650 |
