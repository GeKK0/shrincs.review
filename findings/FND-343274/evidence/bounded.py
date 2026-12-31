#!/usr/bin/env python3
"""Every way, within a bound, that an OP_CHECKSIGADD can be made to land on the budget boundary.

Move 9 of this hunt. The question names a bound, the validation weight budget reaching exactly 0 and
-1 at an OP_CHECKSIGADD, so the reachable side of that bound is swept rather than argued: for every
number of checks up to 24 and every annex length up to 240, with the leaf holding an
OP_CHECKSIGVERIFY chain and a final OP_CHECKSIGADD, what does the draft's rule leave after the last
check? This says whether the vector the corpus lacks is a curiosity that happens to exist at one
size, or a whole family, and it gives the smallest of them.

Usage: python3 -I bounded.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fill  # noqa: E402


def slack(verifies, annex_len):
    """What the draft's rule leaves after the last check, which is the OP_CHECKSIGADD."""
    _, budget, charge, _ = fill.build(verifies, 1, annex_len, "", True, 0)
    return budget - charge


def main():
    print("  the leaf is an OP_CHECKSIGVERIFY chain and a final OP_CHECKSIGADD, one key reached")
    print("  through the alt stack, every signature non-empty, so every check is charged 50.")
    print()
    print("  %-10s %-12s %-12s %s" % ("checks", "annex 0", "exactly 0 at", "-1 at"))
    exact_family = []
    minus_family = []
    for verifies in range(0, 24):
        checks = verifies + 1
        base = slack(verifies, 0)
        at_zero = [n for n in range(2, 240) if slack(verifies, n) == 0]
        at_minus = [n for n in range(2, 240) if slack(verifies, n) == -1]
        if at_zero:
            exact_family.append((checks, at_zero[0]))
        if at_minus:
            minus_family.append((checks, at_minus[0]))
        print("  %-10d %-12d %-12s %s"
              % (checks, base,
                 ("annex %d" % at_zero[0]) if at_zero else "past this annex bound",
                 ("annex %d" % at_minus[0]) if at_minus else "past this annex bound"))
    print()
    print("  constructions landing the add on exactly 0, within this bound: %d" % len(exact_family))
    print("  the smallest: %s checks with an annex of %s bytes"
          % (exact_family[0] if exact_family else ("none", "none")))
    print("  constructions landing it on -1: %d, the smallest %s"
          % (len(minus_family), minus_family[0] if minus_family else "none"))
    print()
    # The step per check is what makes the boundary reachable at all: each further check costs the
    # budget 50 and adds only a few bytes of witness.
    steps = {slack(v, 0) - slack(v + 1, 0) for v in range(1, 20)}
    print("  the budget each further check costs, net of the witness bytes it adds: %s" % steps)
    print("  an annex of n bytes raises the budget by: %s"
          % sorted({slack(4, n + 1) - slack(4, n) for n in range(2, 60)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
