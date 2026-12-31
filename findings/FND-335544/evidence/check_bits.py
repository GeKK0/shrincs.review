"""The independent check of every line the driver printed.

The driver executes the pinned C. This reads what it produced and judges it with Python's
own big integers, which share no code with the library: for the wide path the output must
equal the whole 528-bit input modulo the group order, and for the masked path it must equal
the input with its top 7 bits cleared, with the overflow and zero flags the library reported
agreeing with that value.

It also reports how often the two rules disagree, which is the answer to the question: if the
excess bits were being masked away rather than folded in, the two would always agree.
"""
import re
import sys

# The order of the group, taken from the library's own output rather than from a constant
# written here: the driver prints n - 1 as its first line.
def main(path):
    text = open(path).read()
    m = re.search(r"^ORDER-MINUS-1 ([0-9a-f]{132})$", text, re.M)
    if not m:
        print("could not read the order from the driver's output")
        return 2
    n = int(m.group(1), 16) + 1
    print("    the order, read back from the library itself:")
    print("      n = %d" % n)
    print("      n = 0x%x" % n)
    print("      2^521 - n = %d  (the constant the fold multiplies the excess bits by)" % (2**521 - n))

    wide = re.findall(r"^WIDE (.+)\n  in  ([0-9a-f]{132})\n  out ([0-9a-f]{132})$", text, re.M)
    masked = re.findall(
        r"^MASKED (.+?) overflow=(\d) zero=(\d)\n  in  ([0-9a-f]{132})\n  msk ([0-9a-f]{132})\n  out ([0-9a-f]{132})$",
        text, re.M)

    bad = []
    agree = 0
    for name, hin, hout in wide:
        a = int(hin, 16)
        got = int(hout, 16)
        want = a % n
        if got != want:
            bad.append(("wide", name, hin, hex(got), hex(want)))
        # what masking the excess bits away would have given instead
        if (a & ((1 << 521) - 1)) % n == want:
            agree += 1
    print("    wide-reduction cases checked : %d" % len(wide))
    print("      mismatches against (the whole 528-bit value mod n) : %d" % len([b for b in bad if b[0] == 'wide']))
    print("      cases where masking the 7 excess bits away would give the same answer: %d"
          % agree)
    print("      so the excess bits change the result in %d of %d cases, which is what"
          % (len(wide) - agree, len(wide)))
    print("      'reduced, not masked' means on this path")

    for name, ov, zero, hin, hmsk, hout in masked:
        a = int(hin, 16)
        msk = int(hmsk, 16)
        got = int(hout, 16)
        want_msk = a & ((1 << 521) - 1)
        if msk != want_msk:
            bad.append(("masked-bits", name, hin, hex(msk), hex(want_msk)))
        # the library clears the top 7 bits, then parses with overflow reporting
        exp_ov = 1 if want_msk >= n else 0
        if int(ov) != exp_ov:
            bad.append(("masked-overflow", name, hin, ov, str(exp_ov)))
        exp_val = want_msk % n if exp_ov else want_msk
        # on overflow the parser leaves the reduced value; on no overflow, the value itself
        if got != exp_val:
            bad.append(("masked-value", name, hin, hex(got), hex(exp_val)))
        exp_zero = 1 if exp_val == 0 else 0
        if int(zero) != exp_zero:
            bad.append(("masked-zero", name, hin, zero, str(exp_zero)))
    print("    masked-path cases checked    : %d" % len(masked))
    print("      mismatches on the masking itself, the overflow flag, the value or the"
          " zero flag: %d" % len([b for b in bad if b[0].startswith('masked')]))

    if bad:
        print("    the first mismatches:")
        for b in bad[:6]:
            print("      %s %s: got %s, expected %s" % (b[0], b[1], b[3], b[4]))
        print("    CHECK FAILED: %d mismatches in total" % len(bad))
        return 1
    print("    CHECK PASSED: every case matches the independent computation")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
