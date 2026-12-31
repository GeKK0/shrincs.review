#!/usr/bin/env python3
"""Deterministic cross-language CPU-detection and dispatch verification model.

Transcribes the exact bitmask and dispatch logic at anthropics/crypto-notes
commit a9d52cd52f439085d5bcb306a8c318cd258878e9 across:
  1. Go NetBSD x86-64: go/cpu_amd64.go L14-25 + go/cpu_amd64.s L124-187
  2. C vs Rust Apple x86-64: code/small/c/cpu.c L33-50 vs code/small/rust/src/x86_64.rs L47-66, L85-119
     and code/small/rust/src/system.rs L184, L230-232
  3. Linux AArch64 Go vs C/Rust: go/trios_arm64.go L62-78 vs code/small/c/cpu.c L11-20,
     code/small/c/curve.c L109-165, code/small/rust/src/aarch64.rs L89-109,
     and code/small/rust/src/field.rs L38-83
"""

# Feature bits from code/small/c/fastp.h L24-43 and code/small/rust/src/system.rs L171-205
FASTP_IFMA = 1
FASTP_MULX = 2
FASTP_A64 = 4
FASTP_DIT = 8
FASTP_SB = 16
FASTP_AVX2 = 32
FASTP_PACED = 64
FASTP_WIDE = 128
FASTP_PAIRS = 256
FASTP_SPACED = 512
FASTP_SHORT = 1024
FASTP_SVE2 = 2048
RUST_AVX512 = 4096  # Cpu::AVX512 in rust/src/system.rs L184 (reserved in fastp.h L39)
FASTP_MIXED = 8192
FASTP_NARROW = 16384
FASTP_TUNED = 65536
FASTP_LANES = 262144

# Routine sets and code-prefetch ahead tables from code/small/c/curve.c L118-141
SETS_ROUTINES = {
    "NEOVERSE_N3": (("r384_core_base_a64h_v2_large",), ("r521_core_base_a64_v2_large", "r521_core_mul_a64_v2")),
    "NEOVERSE_V2": (("r384_core_base_a64h_v2_large", "r384_core_mul_sve2_int"), ("r521_core_base_a64_v2_large",)),
    "NEOVERSE_V1": ((), ("r521_core_base_a64_v2_large",)),
    "APPLE_M2": (("r384_core_base_a64h_v2_large",), ()),
    "APPLE": (("r384_core_base_a64h_v2_large", "r384_core_mul_a64_v2"), ("r521_core_base_a64_v2_large",)),
    "PLAIN": ((), ()),
}
AHEAD = {
    "NEOVERSE_N3": (57, 16),
    "NEOVERSE_V2": (57, 16),
    "NEOVERSE_V1": (0, 16),
    "APPLE_M2": (0, 0),
    "APPLE": (0, 0),
    "PLAIN": (0, 0),
}


def go_init_amd64(goos: str, has_avx: bool, has_avx512f: bool, has_avx512vl: bool) -> dict:
    # go/cpu_amd64.go L14-25
    vector_level = 0
    if has_avx512f and has_avx512vl:
        vector_level = 2
    elif has_avx:
        vector_level = 1
    avx2_ifma_enabled = goos != "netbsd"
    # go/cpu_amd64.s L126-187
    insns = ["PXOR X0..X15"]
    if vector_level >= 1:
        insns.insert(0, "VZEROUPPER")
    if vector_level >= 2:
        insns.insert(1, "VPXORQ X16..X31 + KXORW K0..K7")
    return {
        "vectorLevel": vector_level,
        "avx2_ifma_enabled": avx2_ifma_enabled,
        "zeroRegisters_insns": insns,
    }


def c_rust_netbsd_x86_64() -> tuple[int, int]:
    # code/small/c/cpu.c L33, L65 (!defined(__NetBSD__) -> returns 0)
    # code/small/rust/src/x86_64.rs L87-89 (target_os = "netbsd" -> returns 0)
    return 0, 0


def c_vs_rust_apple_x86_64(xcr0: int, has_avx512f: bool, has_ifma_bits: bool, target_sse2: bool = True) -> dict:
    # code/small/c/cpu.c L42-49
    c_xcr0 = xcr0 & 7  # __APPLE__ mask at L43
    c_ifma = ((c_xcr0 & 0xE6) == 0xE6) and has_avx512f and has_ifma_bits
    # code/small/rust/src/x86_64.rs L98-119
    r_avx512 = target_sse2 and ((xcr0 & 0xE6) == 0xE6) and has_avx512f
    r_ifma = False  # masked by !cfg!(target_vendor = "apple") at L101
    r_cpu = (RUST_AVX512 if r_avx512 else 0) | (FASTP_MULX if ((xcr0 & 6) == 6) else 0)
    # code/small/rust/src/system.rs L230-232: Cpu::only(0) retains DIT | SB | AVX512 | SPACED
    r_cpu_only0 = r_cpu & (FASTP_DIT | FASTP_SB | RUST_AVX512 | FASTP_SPACED)
    return {
        "c_xcr0_after_apple_mask": hex(c_xcr0),
        "c_ifma": c_ifma,
        "rust_ifma": r_ifma,
        "rust_Cpu_AVX512": bool(r_cpu & RUST_AVX512),
        "rust_only0_keeps_AVX512": bool(r_cpu_only0 & RUST_AVX512),
        "rust_clear_registers_runs_avx512": bool(r_cpu & RUST_AVX512),
    }


def c_rust_linux_arm64_detect(midr: int, hwcap: int, hwcap2: int, sve_vl: int) -> int:
    # code/small/c/cpu.c L11-20 & code/small/rust/src/aarch64.rs L89-109
    has_cpuid = (hwcap >> 11) & 1
    masked_midr = (midr & 0xFF00FFF0) if has_cpuid else 0
    v2 = int(masked_midr == 0x4100D4F0 and (sve_vl & 65535) == 16)
    n3 = int(masked_midr == 0x4100D8E0)
    v1 = int(masked_midr == 0x4100D400)
    dit = (hwcap >> 24) & 1
    sb = (hwcap >> 29) & 1
    sve = (hwcap >> 22) & 1
    sve2 = (hwcap2 >> 1) & 1
    return (
        (v1 | v2 | n3) * FASTP_TUNED
        | (v1 | v2) * FASTP_LANES
        | FASTP_A64
        | dit * (FASTP_DIT | FASTP_PAIRS)
        | sb * FASTP_SB
        | (sve & sve2) * FASTP_SVE2
    )


def c_rust_arm64_choose(cpu: int, bits: int) -> tuple[str, str]:
    # code/small/c/curve.c L109-115 & code/small/rust/src/field.rs L69-80
    if cpu & FASTP_A64 and cpu & FASTP_SVE2:
        field = f"SVE{bits}"
    elif cpu & FASTP_A64 and cpu & FASTP_PAIRS and bits == 384:
        field = "WORDS384"
    elif cpu & FASTP_A64:
        field = f"NEON{bits}"
    else:
        field = f"PORTABLE{bits}"

    # code/small/c/curve.c L158-165 & code/small/rust/src/field.rs L38-45
    if not (cpu & FASTP_TUNED) or field.startswith("PORTABLE"):
        chosen_set = "PLAIN"
    elif field.startswith("SVE"):
        chosen_set = "NEOVERSE_V2" if (cpu & FASTP_LANES) else "NEOVERSE_N3"
    elif not (cpu & FASTP_PAIRS):
        chosen_set = "PLAIN"
    elif cpu & FASTP_LANES:
        chosen_set = "NEOVERSE_V1"
    else:
        chosen_set = "APPLE" if (cpu & FASTP_WIDE) else "APPLE_M2"
    return field, chosen_set


def go_arm64_allows_p384_neon(has_sve: bool, has_cpuid: bool, midr: int) -> bool:
    # go/trios_arm64.go L67
    implementer = (midr >> 24) & 0xFF
    return has_sve or (has_cpuid and implementer != 0x61)


def main() -> None:
    print("=== 1. Go NetBSD x86-64: vectorLevel outside netbsd guard ===")
    r_avx = go_init_amd64("netbsd", has_avx=True, has_avx512f=False, has_avx512vl=False)
    r_512 = go_init_amd64("netbsd", has_avx=True, has_avx512f=True, has_avx512vl=True)
    r_sse = go_init_amd64("netbsd", has_avx=False, has_avx512f=False, has_avx512vl=False)
    c_nb, r_nb = c_rust_netbsd_x86_64()
    assert r_avx["vectorLevel"] == 1 and not r_avx["avx2_ifma_enabled"]
    assert r_512["vectorLevel"] == 2 and not r_512["avx2_ifma_enabled"]
    assert r_sse["vectorLevel"] == 0 and c_nb == 0 and r_nb == 0
    print("  [witness] NetBSD AVX   :", r_avx)
    print("  [witness] NetBSD AVX512:", r_512)
    print(f"  [control] NetBSD SSE-only Go={r_sse['vectorLevel']}, C fastp_cpu()={c_nb}, Rust detect()={r_nb}")

    print("\n=== 2. C vs Rust Apple x86-64 (macOS): Cpu::AVX512 unmasked ===")
    apple_512 = c_vs_rust_apple_x86_64(xcr0=0xE7, has_avx512f=True, has_ifma_bits=True)
    apple_ctrl = c_vs_rust_apple_x86_64(xcr0=0x07, has_avx512f=True, has_ifma_bits=True)
    assert not apple_512["c_ifma"] and not apple_512["rust_ifma"]
    assert apple_512["rust_Cpu_AVX512"] and apple_512["rust_only0_keeps_AVX512"]
    assert not apple_ctrl["rust_Cpu_AVX512"] and not apple_ctrl["rust_clear_registers_runs_avx512"]
    print("  [witness] macOS XCR0=0xE7:", apple_512)
    print("  [control] macOS XCR0=0x07:", apple_ctrl)

    print("\n=== 3a. Linux AArch64 on Apple silicon (implementer 0x61) ===")
    apple_m2_midr = 0x610F0320  # implementer 0x61
    hwcap_cpuid_only = 1 << 11  # HWCAP_CPUID=1, HWCAP_DIT=0, HWCAP_SVE=0
    hwcap_cpuid_dit = (1 << 11) | (1 << 24)
    cpu_apple_nodit = c_rust_linux_arm64_detect(apple_m2_midr, hwcap_cpuid_only, 0, 0)
    f384_nodit, s384_nodit = c_rust_arm64_choose(cpu_apple_nodit, 384)
    go_neon = go_arm64_allows_p384_neon(False, True, apple_m2_midr)
    cpu_apple_dit = c_rust_linux_arm64_detect(apple_m2_midr, hwcap_cpuid_dit, 0, 0)
    f384_dit, s384_dit = c_rust_arm64_choose(cpu_apple_dit, 384)
    assert f384_nodit == "NEON384" and not go_neon
    assert f384_dit == "WORDS384"
    print(f"  [witness] Linux Apple DIT=0: C/Rust P-384={f384_nodit} (set={s384_nodit}), Go allows P-384 neon={go_neon}")
    print(f"  [control] Linux Apple DIT=1: C/Rust P-384={f384_dit} (set={s384_dit}), Go allows P-384 neon={go_neon}")

    print("\n=== 3b. Linux AArch64 Neoverse N3 & V2 routine-set routing ===")
    hwcap_sve_dit = hwcap_cpuid_dit | (1 << 22)
    hwcap2_sve2 = 1 << 1

    # Witness: Neoverse N3 (0x4100d8e0), (HWCAP_DIT=1, VL=16, HWCAP2_SVE2=0) -> FASTP_PAIRS=1
    cpu_n3_nosve2 = c_rust_linux_arm64_detect(0x4100D8E0, hwcap_sve_dit, 0, 16)
    assert bool(cpu_n3_nosve2 & FASTP_PAIRS) and not bool(cpu_n3_nosve2 & FASTP_SVE2)
    n3_384 = c_rust_arm64_choose(cpu_n3_nosve2, 384)
    n3_521 = c_rust_arm64_choose(cpu_n3_nosve2, 521)
    assert n3_384 == ("WORDS384", "APPLE_M2") and n3_521 == ("NEON521", "APPLE_M2")
    print(
        f"  [witness] N3 (HWCAP_DIT=1, VL=16, HWCAP2_SVE2=0; FASTP_PAIRS=1): P-384={n3_384}, P-521={n3_521} | "
        f"routines={SETS_ROUTINES['APPLE_M2']} vs N3={SETS_ROUTINES['NEOVERSE_N3']} | "
        f"ahead={AHEAD['APPLE_M2']} vs N3={AHEAD['NEOVERSE_N3']}"
    )

    # Witness: Neoverse V2 (0x4100d4f0), (HWCAP_DIT=1, VL=16, HWCAP2_SVE2=0) -> FASTP_PAIRS=1
    cpu_v2_nosve2 = c_rust_linux_arm64_detect(0x4100D4F0, hwcap_sve_dit, 0, 16)
    assert bool(cpu_v2_nosve2 & FASTP_PAIRS) and not bool(cpu_v2_nosve2 & FASTP_SVE2)
    v2_384 = c_rust_arm64_choose(cpu_v2_nosve2, 384)
    v2_521 = c_rust_arm64_choose(cpu_v2_nosve2, 521)
    assert v2_384 == ("WORDS384", "NEOVERSE_V1") and v2_521 == ("NEON521", "NEOVERSE_V1")
    print(
        f"  [witness] V2 (HWCAP_DIT=1, VL=16, HWCAP2_SVE2=0; FASTP_PAIRS=1): P-384={v2_384}, P-521={v2_521} | "
        f"routines={SETS_ROUTINES['NEOVERSE_V1']} vs V2={SETS_ROUTINES['NEOVERSE_V2']} | "
        f"ahead={AHEAD['NEOVERSE_V1']} vs V2={AHEAD['NEOVERSE_V2']}"
    )

    # Controls: N3 and V2 with SVE+SVE2 enabled, and V1 without SVE2
    cpu_n3_ok = c_rust_linux_arm64_detect(0x4100D8E0, hwcap_sve_dit, hwcap2_sve2, 16)
    cpu_v2_ok = c_rust_linux_arm64_detect(0x4100D4F0, hwcap_sve_dit, hwcap2_sve2, 16)
    cpu_v1_ok = c_rust_linux_arm64_detect(0x4100D400, hwcap_cpuid_dit, 0, 0)
    assert c_rust_arm64_choose(cpu_n3_ok, 384) == ("SVE384", "NEOVERSE_N3")
    assert c_rust_arm64_choose(cpu_v2_ok, 384) == ("SVE384", "NEOVERSE_V2")
    assert c_rust_arm64_choose(cpu_v1_ok, 384) == ("WORDS384", "NEOVERSE_V1")
    print(
        f"  [control] N3 SVE2=1 -> {c_rust_arm64_choose(cpu_n3_ok, 384)}, "
        f"V2 SVE2=1 -> {c_rust_arm64_choose(cpu_v2_ok, 384)}, "
        f"V1 SVE2=0 -> {c_rust_arm64_choose(cpu_v1_ok, 384)}"
    )

    print("\nALL ASSERTIONS PASSED.")


if __name__ == "__main__":
    main()
