# Tags each mullw/mulhw in the ct_loop body (from "# %bb.3" to the outer "bne") of a clang
# PPC405 assembly file by whether rA or rB holds a divstep matrix entry. The divsteps loop
# builds u, v, q, r in r8, r9, r10, r11 (li 8,1 / li 9,0 / li 10,0 / li 11,1 then slwi/add);
# the script asserts nothing writes r8-r11 in the multiply region, then counts multiplies per
# region and weights the two inner loops (BB0_4, BB0_6) by their trip count (mtctr 25 = 17).
# Usage: python3 -I mul_roles.py modinv32_ppc405_O2.s
import re, sys
M = {"8": "u", "9": "v", "10": "q", "11": "r"}
NOWRITE = ("stw", "stwu", "cmplwi", "cmpwi", "mtctr", "bdnz", "bne")
lines = open(sys.argv[1]).read().split("\n")
start = next(i for i, l in enumerate(lines) if l.startswith("# %bb.3"))
end = next(i for i in range(start, len(lines)) if lines[i].strip().startswith("bne"))
region, counts, total = "bb.3 (first limb, update_de_30)", {}, {"secret": 0, "other": 0}
order = []
for l in lines[start:end]:
    s = l.split("#")[0].strip()
    if l.startswith(".LBB0_4"): region = "LBB0_4 (update_de_30 limbs 1..17, x17)"
    elif l.startswith("# %bb.5"): region = "bb.5 (first limb, update_fg_30)"
    elif l.startswith(".LBB0_6"): region = "LBB0_6 (update_fg_30 limbs 1..17, x17)"
    if not s or s.endswith(":"): continue
    op, *rest = s.split(None, 1)
    ops = [o.strip() for o in rest[0].split(",")] if rest else []
    if op not in NOWRITE and ops and ops[0] in M:
        sys.exit("r%s written in region: %s" % (ops[0], s))
    if op in ("mullw", "mulhw", "mulhwu"):
        ra, rb = ops[1], ops[2]
        tag = "rB=" + M[rb] if rb in M else ("rA=" + M[ra] if ra in M else "other")
        if region not in counts: counts[region] = {}; order.append(region)
        counts[region][tag] = counts[region].get(tag, 0) + 1
        w = 17 if "x17" in region else 1
        total["secret" if tag != "other" else "other"] += w
        print("%-40s %-6s rA=r%-3s rB=r%-3s %s" % (region, op, ra, rb, tag))
print()
for r in order: print(r, dict(sorted(counts[r].items())))
print("per outer iteration: %d multiplies with a matrix entry operand, %d other" % (total["secret"], total["other"]))
print("per inversion (43 iterations): %d with a matrix entry operand" % (43 * total["secret"]))
