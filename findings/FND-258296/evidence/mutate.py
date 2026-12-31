#!/usr/bin/env python3
"""Apply or revert one mutation of the pinned Tripwire sweep in src/validation.cpp.

Usage: mutate.py <pin|ibd|nosweep> <path to validation.cpp>
  pin      restore the pinned text
  ibd      guard the sweep with !IsInitialBlockDownload(), as line 3149 guards its signal
  nosweep  drop the removeRecursive call, leaving the sweep without its effect
"""
import re
import sys

PIN_COND = ("        if (const Coin& marker{CoinsTip().AccessCoin(GetP2MRTripwireMarker())}; "
            "!marker.IsSpent() && marker.nHeight == static_cast<uint32_t>(pindexNew->nHeight)) {\n")
IBD_COND = ("        if (const Coin& marker{CoinsTip().AccessCoin(GetP2MRTripwireMarker())}; "
            "!marker.IsSpent() && marker.nHeight == static_cast<uint32_t>(pindexNew->nHeight)"
            " && !m_chainman.IsInitialBlockDownload()) {\n")
PIN_CALL = "                m_mempool->removeRecursive(*tx, MemPoolRemovalReason::CONFLICT);\n"
NO_CALL = "                (void)tx; // mutation: the sweep no longer removes anything\n"


def apply(kind, path):
    text = open(path).read()
    cond = IBD_COND if kind == "ibd" else PIN_COND
    call = NO_CALL if kind == "nosweep" else PIN_CALL
    for old in (PIN_COND, IBD_COND):
        text = text.replace(old, cond)
    for old in (PIN_CALL, NO_CALL):
        text = text.replace(old, call)
    if cond not in text or call not in text:
        sys.exit("mutation %s did not apply to %s" % (kind, path))
    open(path, "w").write(text)
    for n, line in enumerate(text.splitlines(), 1):
        if "GetP2MRTripwireMarker())}" in line and "CoinsTip" in line:
            print("%s L%d: %s" % (kind, n, line.strip()))
        if "removeRecursive(*tx" in line or "the sweep no longer removes" in line:
            print("%s L%d: %s" % (kind, n, line.strip()))


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("pin", "ibd", "nosweep"):
        sys.exit(__doc__)
    apply(sys.argv[1], sys.argv[2])
