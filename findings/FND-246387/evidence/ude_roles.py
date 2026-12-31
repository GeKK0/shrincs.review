"""Tag the rB operand of every mulld/mulhd in the ude function of a clang ppc64 .s file.
rB is tagged u, v, q or r when it is the register loaded from 0, 8, 16 or 24 off r5 (t->u, t->v,
t->q, t->r) and still holds that value; otherwise 'other'. Usage: python3 -I ude_roles.py file.s"""
import collections, re, sys

NAMES = {0: "u", 8: "v", 16: "q", 24: "r"}
body, on = [], False
for line in open(sys.argv[1]).read().splitlines():
    if line.startswith("ude:"):
        on = True
    elif on and line.startswith(".Lfunc_end"):
        break
    if on:
        body.append(line)

held, roles, ops = {}, collections.Counter(), collections.Counter()
for line in body:
    m = re.match(r"\s+ld (\d+), (0|8|16|24)\(5\)", line)
    if m:
        held[m.group(1)] = NAMES[int(m.group(2))]
        continue
    m = re.match(r"\s+(mul\w+)\s+(\d+), (\d+), (\d+)", line)
    if m:
        op, dst, ra, rb = m.groups()
        tag = held.get(rb, "other")
        roles[tag] += 1
        ops[op] += 1
        print(f"{line.strip():24s} # rB = {tag}")
        held.pop(dst, None)
        continue
    m = re.match(r"\s+(?!st)[a-z.]+\s+(\d+),", line)
    if m:
        held.pop(m.group(1), None)

print("mul instructions:", sum(ops.values()), dict(ops))
print("rB role counts:", dict(sorted(roles.items())))
print("branches other than blr:", sum(1 for l in body if re.match(r"\s+b(?!lr)\w*\s", l)))
print("shifts:", dict(collections.Counter(l.split()[0] for l in body
      if re.match(r"\s+(sldi|sradi|srdi|rldicl|srad|sld|srd)\s", l))))
