#!/usr/bin/env python3
"""Inventory of every direct SHRINCS/P2MR signer call in the pinned bdk-dev tests.

Reads the pinned bdk-dev tree (commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab)
and prints, per test file, every call to sign_psbt, sign_psbt_input, sign_pqc or
sign_mux_schnorr with its enclosing function, whether the call's result is
unwrapped (Ok expected) or asserted Err, and the counts per file.  No wallet code
is executed; this is a source inventory over the five files that name the
SHRINCS / P2MR signers.
"""
import re, sys, pathlib

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "bdk-clone")
FILES = ["tests/shrincs.rs", "tests/shrincs_regtest.rs", "tests/p2mr.rs",
         "tests/p2mr_regtest.rs", "tests/p2mr_vectors.rs"]
CALLEES = ["sign_psbt_input", "sign_psbt", "sign_pqc", "sign_mux_schnorr"]
SIGN = re.compile(r"\b(" + "|".join(CALLEES) + r")\s*\(")
FN = re.compile(r"^\s*(?:pub\s+)?(?:async\s+)?fn\s+(\w+)\s*\(")

def functions(lines):
    """All fn spans (start,end 1-based), plus whether preceded by #[test]."""
    spans = []
    for i, line in enumerate(lines):
        m = FN.match(line)
        if not m: continue
        name = m.group(1)
        depth = 0; started = False; k = i
        while k < len(lines):
            depth += lines[k].count("{") - lines[k].count("}")
            if "{" in lines[k]: started = True
            if started and depth <= 0: break
            k += 1
        test = any(lines[x].strip() == "#[test]" for x in range(max(0, i - 3), i))
        spans.append((name, i + 1, k + 1, test))
    return spans

def enclosing(spans, ln):
    hits = [s for s in spans if s[1] <= ln <= s[2]]
    hits.sort(key=lambda s: s[2] - s[1])
    return hits[0] if hits else None

def statement(lines, start_idx):
    """Collect from the line with the call through the next ';' (max 14 lines)."""
    out = ""; i = start_idx
    while i < len(lines) and i - start_idx <= 14:
        seg = lines[i]
        out += " " + seg.strip()
        if ";" in seg: break
        i += 1
    return " ".join(out.split())

def classify(stmt):
    if ".is_err()" in stmt: return "is_err (Err expected)"
    if "unwrap_err" in stmt: return "unwrap_err (Err expected)"
    if ".unwrap()" in stmt: return "unwrap (Ok expected)"
    if ".is_ok()" in stmt: return "is_ok (Ok expected)"
    if re.search(r"\?\s*[;)]", stmt): return "? (propagates)"
    return "other"

def main():
    grand = {c: 0 for c in CALLEES}
    err_calls = []
    print(f"bdk-dev pinned tree: {root}")
    for rel in FILES:
        p = root / rel
        lines = p.read_text().splitlines()
        spans = functions(lines)
        counts = {c: 0 for c in CALLEES}
        print(f"\n== {rel}")
        for i, line in enumerate(lines):
            for m in SIGN.finditer(line):
                callee = m.group(1)
                stmt = statement(lines, i)
                kind = classify(stmt)
                fn = enclosing(spans, i + 1)
                where = f"{fn[0]}{'' if fn[3] else ' [helper]'}" if fn else "<file scope>"
                counts[callee] += 1; grand[callee] += 1
                flag = ""
                if kind.startswith(("is_err", "unwrap_err")):
                    err_calls.append((rel, i + 1, callee, kind, where))
                    flag = "   <<< Err expected"
                print(f"  L{i+1}: {callee} in {where} -> {kind}{flag}")
        print("  counts: " + ", ".join(f"{c}={counts[c]}" for c in CALLEES))
    print("\n== totals across the five files: " +
          ", ".join(f"{c}={grand[c]}" for c in CALLEES) +
          f"; all signer calls={sum(grand.values())}")
    print("\n== signer calls whose result is checked as Err")
    for rel, ln, callee, kind, where in err_calls:
        print(f"  {rel}:{ln} {callee} ({kind}) in {where}")
    # Which of those have an earlier signature in the PSBT? inspect the test body.
    print("\n== context of each Err-expected signer call")
    for rel, ln, callee, kind, where in err_calls:
        lines = (root / rel).read_text().splitlines()
        print(f"  -- {rel}:{ln} in {where}")
        for x in range(max(0, ln - 12), min(len(lines), ln + 8)):
            print(f"     {x+1}: {lines[x]}")
    # Proprietary-signature assertions in tests that also make signer calls.
    print("\n== tests/helpers with a signer call that mention 'proprietary'")
    for rel in FILES:
        text = (root / rel).read_text(); lines = text.splitlines(); spans = functions(lines)
        for name, start, end, test in spans:
            body = "\n".join(lines[start - 1:end])
            if "proprietary" in body and SIGN.search(body):
                print(f"  {rel}: {name}{'' if test else ' [helper]'} L{start}-{end}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
