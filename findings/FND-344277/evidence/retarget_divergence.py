#!/usr/bin/env python3
"""Retarget divergence between the argument-parser signet path and the
libbitcoinkernel C API path, measured against the live SHRINCSNET signet.

Finding FND-344277, answering ASK-036630 on target COD-net-node-signet-blocktime-option.

Mirrors, line for line, the pinned source of shrincsnet/bitcoin-dev commit
d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node):

  src/pow.cpp L14-85               GetNextWorkRequired / CalculateNextWorkRequired
                                   (blob 9a9f4e58, outside the pin's path list)
  src/arith_uint256.cpp L176-216   arith_uint256::SetCompact / GetCompact
                                   (blob 54513990, outside the pin's path list)
  src/consensus/params.h L140      DifficultyAdjustmentInterval()
                                   = nPowTargetTimespan / nPowTargetSpacing
  src/kernel/chainparams.cpp L521-535
                                   SigNetParams consensus fields (timespan,
                                   spacing from the option, no min-difficulty,
                                   no-retargeting false, BIP94 false, powLimit)
  src/kernel/chainparams.cpp L546  signet genesis nTime = 1598918400
  src/chainparams.cpp L107-135     ReadSigNetArgs validation (custom signet
                                   required; 0 < value <= TIMESPAN;
                                   TIMESPAN % value == 0), then the single
                                   store of options.pow_target_spacing

Live anchors (fetched 2026-12-30 from https://mempool.shrincsnet.com,
GET /api/block-height/<h> then /api/block/<hash>): the current chain state,
mined from height 1 = 2026-12-23T13:16:17Z onward. (The timestamp FND-030105
recorded for height 2015, 1797057256, queried 2026-12-14, belongs to an
earlier chain state that no longer exists.)

No pinned code was compiled or executed; this script is my own Python
re-implementation of the arithmetic above, asserted against the live
measurements below. Run: python3 -I retarget_divergence.py
"""

import sys

# ---------------------------------------------------------------------------
# Pinned constants (SigNetParams, src/kernel/chainparams.cpp L521-527)
# ---------------------------------------------------------------------------
TIMESPAN = 14 * 24 * 60 * 60  # 1,209,600 seconds, "two weeks" (L521)
# signet powLimit (L527): "00000377ae" compact; decoded 0x0377AE * 2^216
POW_LIMIT = 0x0377AE << 216

# ---------------------------------------------------------------------------
# Live anchors: (height -> timestamp, seconds since epoch). Every measured
# block from height 0 to 4032 carries nBits 503543726 = 0x1E0377AE.
# ---------------------------------------------------------------------------
LIVE_TS = {
    0: 1598918400,      # genesis; matches the pinned L546 nTime exactly
    1: 1798031777,      # 2026-12-23T13:16:17Z, first mined block of the current chain
    1000: 1798165401,   # 2026-12-25T02:23:21Z
    2000: 1798315417,   # 2026-12-26T20:03:37Z
    2015: 1798317668,   # 2026-12-26T20:41:08Z
    2016: 1798317818,   # 2026-12-26T20:43:38Z (exactly 150 s after 2015)
    4031: 1798620094,   # 2026-12-30T08:41:34Z
    4032: 1798620244,   # 2026-12-30T08:44:04Z (exactly 150 s after 4031)
}
LIVE_BITS = 503543726  # = 0x1E0377AE, powLimit compact; every measured block

# ---------------------------------------------------------------------------
# arith_uint256::SetCompact / GetCompact (src/arith_uint256.cpp L176-216),
# positive branch only (signet nBits are always positive)
# ---------------------------------------------------------------------------
def set_compact(n: int) -> int:
    n_size = n >> 24
    n_word = n & 0x007FFFFF
    if n_size <= 3:
        return n_word >> (8 * (3 - n_size))
    return n_word << (8 * (n_size - 3))


def get_compact(v: int) -> int:
    if v == 0:
        return 0
    n_size = (v.bit_length() + 7) // 8  # CeilDiv(bits(), 8)
    if n_size <= 3:
        n_compact = v << (8 * (3 - n_size))
    else:
        n_compact = v >> (8 * (n_size - 3))  # top 3 bytes (GetLow64 of bn)
    # The 0x00800000 bit denotes the sign; if already set in the mantissa,
    # divide the mantissa by 256 and increase the exponent.
    if n_compact & 0x00800000:
        n_compact >>= 8
        n_size += 1
    assert (n_compact & ~0x007FFFFF) == 0
    n_compact |= n_size << 24
    return n_compact


# ---------------------------------------------------------------------------
# GetNextWorkRequired / CalculateNextWorkRequired (src/pow.cpp L14-85)
# ---------------------------------------------------------------------------
def calculate_next_work_required(last_time, first_time, last_bits):
    # fPowNoRetargeting is false on signet (kernel/chainparams.cpp L525),
    # so the early return at pow.cpp L52-53 never fires.
    n_actual = last_time - first_time
    if n_actual < TIMESPAN // 4:  # pow.cpp L57-58, lower clamp
        n_actual = TIMESPAN // 4
    if n_actual > TIMESPAN * 4:  # pow.cpp L59-60, upper clamp
        n_actual = TIMESPAN * 4
    bn_new = set_compact(last_bits)  # pow.cpp L75 (enforce_BIP94 false, L524)
    bn_new *= n_actual  # pow.cpp L78
    bn_new //= TIMESPAN  # pow.cpp L79
    if bn_new > POW_LIMIT:  # pow.cpp L81-82
        bn_new = POW_LIMIT
    return get_compact(bn_new)


def difficulty_adjustment_interval(spacing):
    # src/consensus/params.h L140: nPowTargetTimespan / nPowTargetSpacing
    return TIMESPAN // spacing


def get_next_work_required(last_height, times, last_bits, spacing):
    """Mirror of pow.cpp L14-48 for the next block's expected nBits.

    `times` holds the timestamps of the whole chain built so far, so the
    ancestor lookup at pow.cpp L42-47 is exact. Signet has
    fPowAllowMinDifficultyBlocks = false (kernel/chainparams.cpp L523),
    so the non-boundary branch returns pindexLast->nBits (pow.cpp L38).
    """
    interval = difficulty_adjustment_interval(spacing)
    if (last_height + 1) % interval != 0:  # pow.cpp L20
        return last_bits  # pow.cpp L38, sticky nBits
    n_height_first = last_height - (interval - 1)  # pow.cpp L42
    first_time = times[n_height_first]  # pow.cpp L44-47
    return calculate_next_work_required(times[last_height], first_time, last_bits)


# ---------------------------------------------------------------------------
# ReadSigNetArgs validation (src/chainparams.cpp L123-133)
# ---------------------------------------------------------------------------
def args_accepts(value):
    """The three checks ReadSigNetArgs applies to -signetblocktime."""
    if value <= 0 or value > TIMESPAN:
        return False, "must be a number of seconds that divides two weeks"
    if TIMESPAN % value != 0:
        return False, "must divide two weeks exactly"
    return True, "accepted"


def sig_net_params_spacing(option_value):
    """SigNetParams L522: options.pow_target_spacing.value_or(10 * 60).

    No re-validation happens here; only ReadSigNetArgs validates.
    """
    return 10 * 60 if option_value is None else option_value


# ---------------------------------------------------------------------------
# Chain construction and the validator walk
# ---------------------------------------------------------------------------
def build_live_chain(n_blocks):
    """Timestamps of the current SHRINCSNET signet as measured/fetched.

    Measured anchors at the LIVE_TS heights. Heights 2..2014 are interpolated
    between the anchors at 1 and 2015: no retarget boundary window reads them
    (the validator's windows at 2016 and 4032 read only t[0]/t[2015] and
    t[2016]/t[4031]; the network's windows at 8064 and 16128 read only
    t[0]/t[8063] and t[8064]/t[16127]). From height 2016 on the chain is
    modelled at exactly 150 s spacing; the measured span [2016..4031] =
    302,276 s carries 26 s of jitter over 2015*150 = 302,250 s, and both
    values are below the 302,400 s clamp floor, so both clamp identically.
    """
    times = [0] * n_blocks
    for h, t in LIVE_TS.items():
        if h < n_blocks:
            times[h] = t
    for h in range(2, 2015):
        times[h] = LIVE_TS[1] + round((LIVE_TS[2015] - LIVE_TS[1]) * (h - 1) / 2014)
    for h in range(2017, 4031):
        times[h] = LIVE_TS[2016] + (h - 2016) * 150
    for h in range(4033, n_blocks):
        times[h] = LIVE_TS[4031] + (h - 4031) * 150
    return times


def build_chain_bits(times, n_blocks, spacing):
    """Bits a miner following `spacing` produces: each block carries the
    nBits GetNextWorkRequired expects under `spacing` (genesis nBits = the
    signet powLimit compact, pinned src/kernel/chainparams.cpp L546)."""
    bits = [get_compact(POW_LIMIT)]
    for h in range(1, n_blocks):
        bits.append(get_next_work_required(h - 1, times, bits[h - 1], spacing))
    return bits


def validate_walk(times, bits, validator_spacing):
    """Mirror validation.cpp L4156-4157: reject when
    block.nBits != GetNextWorkRequired(pindexPrev, &block, params)."""
    mismatches = []
    for h in range(1, len(times)):
        expected = get_next_work_required(h - 1, times, bits[h - 1], validator_spacing)
        if bits[h] != expected:
            mismatches.append((h, bits[h], expected))
    return mismatches


def main():
    print("FND-344277 / ASK-036630 retarget-divergence simulation")
    print("pin: shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node)")
    print()

    # --- sanity: my compact mirror round-trips the pinned powLimit -------
    pow_limit_compact = get_compact(POW_LIMIT)
    assert set_compact(pow_limit_compact) == POW_LIMIT
    print("Part 0. Compact-encoding sanity")
    print(f"  signet powLimit target      = 0x{POW_LIMIT:064X}")
    print(f"  its compact encoding        = 0x{pow_limit_compact:08X} (live nBits 503543726: {pow_limit_compact == LIVE_BITS})")
    assert pow_limit_compact == LIVE_BITS
    # The exact clamp value FND-030105 predicts for a window at or below
    # the clamp floor: powLimit * 302400 / 1209600, floored.
    quarter = (POW_LIMIT * (TIMESPAN // 4)) // TIMESPAN
    print(f"  powLimit/4 (clamped-window target) = 0x{quarter:064X}")
    print(f"  its compact encoding        = 0x{get_compact(quarter):08X} (FND-030105 predicts 0x1E00DDEB: {get_compact(quarter) == 0x1E00DDEB})")
    assert get_compact(quarter) == 0x1E00DDEB
    print()

    # --- Part A: parameter construction paths ---------------------------
    print("Part A. Parameter construction paths")
    print()
    print("  A1. ReadSigNetArgs (src/chainparams.cpp L123-133) validation:")
    for v in (150, 600, 672, 13, 0, 1_300_000):
        ok, why = args_accepts(v)
        interval = difficulty_adjustment_interval(v) if v > 0 else "n/a (divisor)"
        print(f"    -signetblocktime={v:>9} -> {'ACCEPTED' if ok else 'rejected'} ({why}); interval = {interval}")
    print()
    print("  A2. SigNetParams (src/kernel/chainparams.cpp L522) does NOT re-validate:")
    print("      nPowTargetSpacing = options.pow_target_spacing.value_or(10 * 60)")
    for label, opt in (("C API create(SIGNET) / create_signet(challenge) / SigNet()", None),
                       ("C++ SigNet(opts) with .pow_target_spacing = 13", 13),
                       ("C++ SigNet(opts) with .pow_target_spacing = 0", 0),
                       ("C++ SigNet(opts) with .pow_target_spacing = 1300000", 1_300_000)):
        spacing = sig_net_params_spacing(opt)
        if spacing == 0:
            outcome = "interval = 1209600 / 0 -> SIGFPE at the first DifficultyAdjustmentInterval() call"
        else:
            interval = difficulty_adjustment_interval(spacing)
            if interval == 0:
                outcome = f"interval = 1209600 / {spacing} = 0 -> (h+1) % 0 SIGFPE at the first GetNextWorkRequired call"
            else:
                drift = TIMESPAN - interval * spacing
                outcome = f"interval = {interval}" + (f"; {interval} * {spacing} = {interval * spacing} != {TIMESPAN} (drift {drift}s/period)" if drift else "")
        print(f"    {label}")
        print(f"      -> spacing {spacing}; {outcome}")
    print()
    print("  A3. libbitcoinkernel C API (src/kernel/bitcoinkernel.cpp L841-871, header L953-1002):")
    print("      btck_chain_parameters_create(SIGNET)      -> CChainParams::SigNet()      -> spacing nullopt -> 600")
    print("      btck_chain_parameters_create_signet(chal) -> SigNetOptions{.challenge}   -> spacing nullopt -> 600")
    print("      Complete function set: create, create_signet, copy, get_consensus_params,")
    print("      destroy (+ btck_context_options_set_chainparams). No spacing setter exists;")
    print("      btck_ConsensusParams is opaque with no field accessors, so a C consumer")
    print("      cannot read the spacing back either.")
    print()

    # --- Part B: the divergence on the live 150-second chain -------------
    print("Part B. Validator divergence on the live 150-second SHRINCSNET signet")
    print()
    NET_SPACING = 150
    VAL_SPACING = 600  # what every C API / non-args construction yields
    net_interval = difficulty_adjustment_interval(NET_SPACING)
    val_interval = difficulty_adjustment_interval(VAL_SPACING)
    print(f"  network  (spacing {NET_SPACING}): interval = {TIMESPAN} / {NET_SPACING} = {net_interval}")
    print(f"  validator(c API, spacing {VAL_SPACING}): interval = {TIMESPAN} / {VAL_SPACING} = {val_interval}")
    print()

    # Live measurements grounding the premises (fetched 2026-12-30).
    span_2016 = LIVE_TS[2015] - LIVE_TS[0]
    span_4032 = LIVE_TS[4031] - LIVE_TS[2016]
    print("  live measurements (GET https://mempool.shrincsnet.com, 2026-12-30):")
    print(f"    genesis nTime            = {LIVE_TS[0]} (matches pinned src/kernel/chainparams.cpp L546)")
    print(f"    height 1                 = {LIVE_TS[1]} (mining on the current chain began 2026-12-23T13:16:17Z)")
    print(f"    t[2015] -> t[2016]       = {LIVE_TS[2016] - LIVE_TS[2015]} s (exactly 150)")
    print(f"    window [0..2015] span    = {span_2016} s  (> 4x timespan = {4 * TIMESPAN})")
    print(f"    window [2016..4031] span = {span_4032} s  (<= clamp floor {TIMESPAN // 4}; 2015*150 = {2015 * 150}, jitter {span_4032 - 2015 * 150} s)")
    print(f"    t[4031] -> t[4032]       = {LIVE_TS[4032] - LIVE_TS[4031]} s (exactly 150)")
    print(f"    every measured block 0..4032 carries nBits {LIVE_BITS} = 0x{pow_limit_compact:08X} (sticky)")
    assert span_2016 > 4 * TIMESPAN
    assert span_4032 <= TIMESPAN // 4
    assert LIVE_TS[2016] - LIVE_TS[2015] == 150
    assert LIVE_TS[4032] - LIVE_TS[4031] == 150
    print()

    N_BLOCKS = 17001  # heights 0..17000: two network epochs + validator boundaries
    times = build_live_chain(N_BLOCKS)
    bits = build_chain_bits(times, N_BLOCKS, NET_SPACING)
    # The modelled chain must agree with every measured block's nBits.
    for h, t in LIVE_TS.items():
        assert bits[h] == LIVE_BITS, f"model disagrees with measured block {h}"
    mismatches = validate_walk(times, bits, VAL_SPACING)
    heights = [h for h, _, _ in mismatches]
    print(f"  Simulated chain: the measured live chain, {N_BLOCKS} blocks, 150-s spacing from height 2016 on")
    print(f"    (model bits equal the measured nBits 0x{pow_limit_compact:08X} at heights 0, 1, 1000, 2000, 2015, 2016, 4031, 4032)")
    print(f"  Validator walk with spacing {VAL_SPACING} over the same chain")
    print(f"  (validation.cpp L4156-4157, equality -> bad-diffbits):")
    print(f"    matching heights: 1..{heights[0] - 1} (including the {val_interval} boundary at {val_interval})")
    print(f"    mismatching heights: {heights}")
    print(f"    count: {len(heights)} — every multiple of {val_interval} from {heights[0]} on;")
    print(f"    height {val_interval} matches (clamp coincidence, below)")
    assert heights == [4032, 6048, 8064, 10080, 12096, 14112, 16128]
    print()

    # Detail on the height-2016 boundary: why it MATCHES on the live chain.
    print(f"  Height {val_interval} (validator boundary) — matches:")
    span = times[val_interval - 1] - times[0]
    clamped = min(max(span, TIMESPAN // 4), TIMESPAN * 4)
    target = POW_LIMIT * clamped // TIMESPAN
    if target > POW_LIMIT:
        target = POW_LIMIT
    exp_2016 = get_compact(target)
    print(f"    window [0..{val_interval - 1}] span = {span} s > 4x timespan -> clamped to {clamped} s")
    print(f"    target = powLimit * {clamped} / {TIMESPAN} -> capped at powLimit")
    print(f"    expected nBits 0x{exp_2016:08X} == carried nBits 0x{bits[val_interval]:08X} (sticky) -> valid")
    print(f"    (FND-030105: the window reaches the 2020 genesis, so the span exceeds 4x")
    print(f"     the timespan and the clamped, capped target lands back on powLimit)")
    assert exp_2016 == bits[val_interval] == pow_limit_compact
    print()

    # Detail on the first divergence (height 4032), measured.
    h, actual, expected = mismatches[0]
    span_m = LIVE_TS[4031] - LIVE_TS[2016]   # measured
    span_mod = times[4031] - times[2016]    # model (exact 150 s)
    print(f"  First divergence at height {h}:")
    print(f"    network side:  ({h - 1}+1) % {net_interval} != 0 -> sticky; block carries nBits 0x{actual:08X} (measured at height 4032)")
    print(f"    validator side: ({h - 1}+1) % {val_interval} == 0 -> retarget over blocks [2016..4031]")
    print(f"      nActualTimespan = {span_m} s (measured; model {span_mod} s) < timespan/4 = {TIMESPAN // 4} s -> clamped to {TIMESPAN // 4} s")
    print(f"      expected nBits  = 0x{expected:08X} (target = powLimit/4 floored, 4x harder)")
    print(f"      actual   nBits  = 0x{actual:08X}")
    print(f"      equal: {actual == expected} -> validator rejects with bad-diffbits (BLOCK_INVALID_HEADER)")
    assert span_m == span_mod or (span_m <= TIMESPAN // 4 and span_mod <= TIMESPAN // 4)
    dec_actual = set_compact(actual)
    dec_expected = set_compact(expected)
    print(f"    decoded targets: actual 0x{dec_actual:064X}")
    print(f"                     expected 0x{dec_expected:064X}")
    print(f"                     ratio actual/expected = {dec_actual / dec_expected:.6f}")
    assert get_compact((POW_LIMIT * (TIMESPAN // 4)) // TIMESPAN) == expected
    print()

    # The network's own trajectory: sticky through 8064 (window reaches the
    # 2020 genesis -> clamped -> capped at powLimit), first actual change at
    # 16128 (window [8064..16127], entirely in the 150-s regime).
    print(f"  Network trajectory (interval {net_interval}):")
    for hb in (net_interval, 2 * net_interval):
        first = hb - net_interval
        span = times[hb - 1] - times[first]
        clamped = min(max(span, TIMESPAN // 4), TIMESPAN * 4)
        target = min(POW_LIMIT * clamped // TIMESPAN, POW_LIMIT)
        net_bits = get_compact(target)
        val_bits = get_next_work_required(hb - 1, times, bits[hb - 1], VAL_SPACING)
        print(f"    height {hb}: window [{first}..{hb - 1}] span = {span} s -> network nBits 0x{net_bits:08X},"
              f" validator expects 0x{val_bits:08X} -> {'equal' if net_bits == val_bits else 'MISMATCH'}")
    assert bits[net_interval] == pow_limit_compact  # network unchanged at 8064
    assert bits[2 * net_interval] != pow_limit_compact  # first actual network change at 16128
    print()

    # --- Part B2: the synthetic fresh-genesis regime (secondary contrast) -
    print("Part B2. Synthetic contrast: a chain mined at 150 s from a fresh genesis")
    print("        (the regime of FND-030105's first table row; NOT the live chain)")
    t0 = 1798617000
    syn_times = [t0 + i * NET_SPACING for i in range(N_BLOCKS)]
    syn_bits = build_chain_bits(syn_times, N_BLOCKS, NET_SPACING)
    syn_mismatches = validate_walk(syn_times, syn_bits, VAL_SPACING)
    syn_heights = [h for h, _, _ in syn_mismatches]
    print(f"    first divergence at height {syn_heights[0]} (every multiple of {val_interval})")
    print(f"    mismatching heights: {syn_heights}")
    print(f"    the live chain differs because its window [0..2015] reaches the 2020")
    print(f"    genesis (span {span_2016} s), so height {val_interval} matches there")
    assert syn_heights[0] == val_interval
    print()

    # --- Part C: matched controls ----------------------------------------
    print("Part C. Controls")
    print()
    print("  C1. In-simulation control: a spacing-600 chain validated with spacing-600")
    print("      parameters (the default-signet case, and what upstream's C API and")
    print("      argument parser both produce):")
    # A 600-s chain: spacing 600 from the same genesis anchor.
    c_times = [LIVE_TS[0] + i * VAL_SPACING for i in range(N_BLOCKS)]
    c_bits = build_chain_bits(c_times, N_BLOCKS, VAL_SPACING)
    c_mismatches = validate_walk(c_times, c_bits, VAL_SPACING)
    print(f"      mismatches: {len(c_mismatches)} (expected 0: the divergence needs")
    print(f"      validator spacing != chain spacing)")
    assert len(c_mismatches) == 0
    print()
    print("  C2. Upstream control (merge base d25470d992b72b1960729478e677473f5bf860a8,")
    print("      inspected, not executed): SigNetOptions has no pow_target_spacing field;")
    print("      signet spacing is hardcoded 10 * 60 (base src/kernel/chainparams.cpp L128);")
    print("      btck_chain_parameters_create_signet is identical (sets only .challenge).")
    print("      Upstream has no option at all, so its C API and argument parser cannot")
    print("      diverge; the asymmetry is introduced by the branch's addition of the")
    print("      option to the C++ path only.")
    print()
    print("ALL CHECKS PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
