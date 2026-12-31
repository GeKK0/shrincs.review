#!/usr/bin/env python3
"""Every leaf script written in the pinned node's functional tests, and the check opcodes in it.

The question's own premise is that no functional test runs OP_CHECKSIGVERIFY and OP_CHECKSIGADD
together in a leaf of version 0xc2 or in a P2MR spend. That premise is checked here rather than
taken on trust, and checked over every leaf script in the files rather than over the ones a search
happens to show: each CScript(...) expression is taken whole, by balancing the parentheses of
the call itself, and the check opcodes named inside it are tallied. A leaf built by repetition or
concatenation, such as [OP_2DUP, OP_CHECKSIGVERIFY] * n + [OP_2, OP_CHECKSIGADD], is counted for
every opcode it names, which is what matters here.

Usage: python3 -I tests_census.py <file.py> [more.py ...]
"""
import re
import sys

OPS = ("OP_CHECKSIGVERIFY", "OP_CHECKSIGADD", "OP_CHECKSIG")


def expressions(text, opener="CScript("):
    """Every CScript(...) in the text, taken whole by balancing brackets.

    The balance starts at the opening parenthesis of the call, not at the first bracket inside it.
    Starting at the bracket was a mistake, found in review: a leaf written as
    CScript([a] + [b] * n + [c]) closes its first bracket early, so everything after it was dropped
    and such a leaf was counted for its first list alone.
    """
    out = []
    start = 0
    while True:
        at = text.find(opener, start)
        if at < 0:
            return out
        depth = 0
        i = at + len(opener) - 1
        while i < len(text):
            if text[i] in "([":
                depth += 1
            elif text[i] in ")]":
                depth -= 1
                if depth == 0:
                    break
            i += 1
        out.append(text[at:i + 1])
        start = i + 1


def opcodes_in(expression):
    """The check opcodes named in this expression, longest name first so CHECKSIG is not greedy."""
    found = []
    for name in OPS:
        for match in re.finditer(r"\b%s\b" % name, expression):
            found.append((match.start(), name))
    return sorted(found)


def main():
    grand = {}
    mixed_total = 0
    for path in sys.argv[1:]:
        text = open(path, encoding="utf-8").read()
        leaves = expressions(text)
        shapes = {}
        mixed = []
        for leaf in leaves:
            names = [name for _, name in opcodes_in(leaf)]
            if not names:
                continue
            key = ",".join(sorted(set(names)))
            shapes[key] = shapes.get(key, 0) + 1
            grand[key] = grand.get(key, 0) + 1
            if "OP_CHECKSIGVERIFY" in names and "OP_CHECKSIGADD" in names:
                mixed.append(" ".join(leaf.split())[:150])
        print("  %s" % path)
        print("    CScript expressions: %d, of them holding a check opcode: %d"
              % (len(leaves), sum(shapes.values())))
        for key, count in sorted(shapes.items(), key=lambda kv: -kv[1]):
            print("      %-52s %d" % (key, count))
        if mixed:
            mixed_total += len(mixed)
            for leaf in mixed:
                print("      MIXED: %s" % leaf)
    print()
    print("  over all these files, the sets of check opcodes per leaf script:")
    for key, count in sorted(grand.items(), key=lambda kv: -kv[1]):
        print("    %-54s %d" % (key, count))
    print("  leaf scripts holding both OP_CHECKSIGVERIFY and OP_CHECKSIGADD: %d" % mixed_total)
    return 0


if __name__ == "__main__":
    sys.exit(main())
