#!/usr/bin/env python3
"""Standalone stdlib verification for Note 000002 formula.py FORMAT.md gaps.

Mirrors the exact parsing, validation, cost, Lean-generation, check, export,
and witness rules from anthropics/crypto-notes at commit
a9d52cd52f439085d5bcb306a8c318cd258878e9:
  - notes/000002-fast-p521-p384/formulas/tools/formula.py (blob 93d00dd1)
  - notes/000002-fast-p521-p384/formulas/tools/gen_lean.py (blob 1b684230)
  - notes/000002-fast-p521-p384/formulas/tools/check.py (blob adb7b6ec)
  - notes/000002-fast-p521-p384/formulas/tools/export.py (blob c9769945)
  - notes/000002-fast-p521-p384/formulas/tools/witness.py (blob 5d85e9ef)

Pure Python standard library; does not import or execute pinned repository code.
"""
import re
from fractions import Fraction


class FormatError(Exception):
    pass


TOKEN = re.compile(r"\s*(?:(\d+)|([A-Za-z][A-Za-z0-9_]*'*(?:\.[xyl])?)|(!=|[-+^/()\[\],=*]))")
FUNCS = ("inv", "sqrt", "iszero", "sel")
IDENT_RE = re.compile(r"[A-Za-z][A-Za-z0-9_]*'*$")
RESERVED = ("half", "third", "O", "Pt", "Rep", "IsAff", "Slp", "Over", "key", "poly")


def tokenize(s):
    out, i = [], 0
    s = s.rstrip()
    while i < len(s):
        m = TOKEN.match(s, i)
        if not m:
            raise FormatError(f"cannot read {s!r} at {s[i:]!r}")
        if m.group(1):
            out.append(("n", int(m.group(1))))
        elif m.group(2):
            out.append(("v", m.group(2)))
        else:
            out.append(("o", m.group(3)))
        i = m.end()
    return out


class Parser:
    def __init__(self, s):
        self.s, self.t, self.i = s, tokenize(s), 0

    def peek(self):
        return self.t[self.i] if self.i < len(self.t) else ("o", None)

    def isop(self, o):
        return self.peek() == ("o", o)

    def eat(self, o):
        if not self.isop(o):
            raise FormatError(f"expected {o!r} in {self.s!r}")
        self.i += 1

    def done(self):
        return self.i >= len(self.t)

    def expr(self):
        if self.isop("-"):
            self.i += 1
            e = ("neg", self.term())
        else:
            e = self.term()
        while self.isop("+") or self.isop("-"):
            o = self.peek()[1]
            self.i += 1
            e = (o, e, self.term())
        return e

    def starts_atom(self):
        k, v = self.peek()
        return k in "nv" or v in ("(", "[")

    def term(self):
        fs = [self.power()]
        while True:
            if self.isop("*"):
                self.i += 1
                fs.append(self.power())
            elif self.starts_atom():
                fs.append(self.power())
            else:
                break
        return fs[0] if len(fs) == 1 else ("*", fs)

    def power(self):
        e = self.atom()
        if self.isop("^"):
            self.i += 1
            k, v = self.peek()
            if k != "n":
                raise FormatError(f"exponent must be a number: {self.s!r}")
            self.i += 1
            e = ("^", e, v)
        return e

    def atom(self):
        k, v = self.peek()
        self.i += 1
        if k == "n":
            return ("n", v)
        if k == "v":
            if v in FUNCS and self.isop("("):
                self.eat("(")
                args = [self.expr()]
                while self.isop(","):
                    self.i += 1
                    args.append(self.expr())
                self.eat(")")
                if len(args) != (3 if v == "sel" else 1):
                    raise FormatError(f"wrong number of arguments of {v}")
                return ("sel",) + tuple(args) if v == "sel" else ("fn", v, args[0])
            return ("v", v)
        if v in ("(", "["):
            e = self.expr()
            self.eat(")" if v == "(" else "]")
            return ("par", e) if v == "(" else ("br", e)
        raise FormatError(f"unexpected {v!r} in {self.s!r}")


def strip(e):
    if e[0] == "par":
        return strip(e[1])
    if e[0] in ("n", "v"):
        return e
    if e[0] == "*":
        return ("*", [strip(x) for x in e[1]])
    if e[0] == "^":
        return ("^", strip(e[1]), e[2])
    if e[0] == "fn":
        return ("fn", e[1], strip(e[2]))
    return (e[0],) + tuple(strip(x) for x in e[1:])


def parse_expr(s):
    p = Parser(s)
    e = p.expr()
    if not p.done():
        raise FormatError(f"trailing text in {s!r}")
    return strip(e)


def parse_rel(s):
    """Mirrors formula.py L171-182: accepts '=' or '!='."""
    p = Parser(s)
    l = p.expr()
    op = p.peek()[1]
    if op not in ("=", "!="):
        raise FormatError(f"expected = or != in {s!r}")
    p.i += 1
    r = p.expr()
    if not p.done():
        raise FormatError(f"trailing text in {s!r}")
    return (op, strip(l), strip(r))


def children(e):
    t = e[0]
    if t in "nv":
        return []
    if t == "*":
        return e[1]
    if t == "^":
        return [e[1]]
    if t == "fn":
        return [e[2]]
    return list(e[1:])


def variables(e, acc=None):
    acc = [] if acc is None else acc
    if e[0] == "v" and e[1] not in acc:
        acc.append(e[1])
    for c in children(e):
        variables(c, acc)
    return acc


def show(e):
    t = e[0]
    if t == "n":
        return str(e[1])
    if t == "v":
        return e[1]
    if t in "+-":
        return f"{show(e[1])} {t} {show(e[2])}"
    if t == "neg":
        return f"-{show(e[1])}"
    if t == "*":
        return " ".join(show(x) for x in e[1])
    if t == "^":
        return f"{show(e[1])}^{e[2]}"
    return f"{e[1]}({show(e[2])})"


def padd(p, q, c=1):
    r = dict(p)
    for m, k in q.items():
        r[m] = r.get(m, Fraction(0)) + c * k
        if r[m] == 0:
            del r[m]
    return r


def pmul(p, q):
    r = {}
    for m1, k1 in p.items():
        for m2, k2 in q.items():
            d = dict(m1)
            for v, e in m2:
                d[v] = d.get(v, 0) + e
            m = tuple(sorted(d.items()))
            r[m] = r.get(m, Fraction(0)) + k1 * k2
            if r[m] == 0:
                del r[m]
    return r


def poly(e):
    t = e[0]
    if t == "n":
        return {(): Fraction(e[1])} if e[1] else {}
    if t == "v":
        return {((e[1], 1),): Fraction(1)}
    if t == "neg":
        return padd({}, poly(e[1]), -1)
    if t == "+":
        return padd(poly(e[1]), poly(e[2]), 1)
    if t == "-":
        return padd(poly(e[1]), poly(e[2]), -1)
    if t == "*":
        r = {(): Fraction(1)}
        for x in e[1]:
            r = pmul(r, poly(x))
        return r
    if t == "^":
        r = {(): Fraction(1)}
        b = poly(e[1])
        for _ in range(e[2]):
            r = pmul(r, b)
        return r
    raise FormatError(f"cannot polynomialize {t}")


def parse_body(rows):
    """Mirrors formula.py L561-609."""
    out = []
    for n, text in rows:
        code = text.partition("#")[0].strip()
        if not code:
            continue
        if code.startswith("given "):
            v, _, eq = code[6:].partition(":")
            op, l, r = parse_rel(eq)  # L573: op silently discarded
            out.append(dict(var=v.strip(), expr=(l, r), kind="given"))  # L574
            continue  # L575: skips L602 identifier regex
        kind = "line"
        if code.startswith("ghost "):
            kind, code = "ghost", code[6:]
        lhs, _, rhs = code.partition("=")
        e, v = parse_expr(rhs), lhs.strip()
        if not IDENT_RE.match(v):  # L602
            raise FormatError(f"line {n}: cannot read the line {code!r}")
        if e[0] == "fn":  # L604-605: only top-level fn promoted
            kind, e = e[1], e[2]
        out.append(dict(var=v, expr=e, kind=kind))
    return out


class Formula:
    def __init__(
        self,
        ins,
        outs,
        lines,
        claims=(),
        const=(),
        masks=(),
        unused=(),
        family="shipped",
        kinds=(),
        exactly=None,
        points=(),
    ):
        self.ins = list(ins)
        self.outs = list(outs)
        self.lines = list(lines)
        self.claims = list(claims)
        self.const = list(const)
        self.masks = list(masks)
        self.unused = list(unused)
        self.family = family
        self.kinds = list(kinds)
        self.exactly = exactly
        self.points = list(points)
        self.names = {p: {p: 1} for p, _ in points}

    def real_lines(self):
        return [l for l in self.lines if l["kind"] == "line"]

    def ghosts(self):
        # Statement ghosts (formula.py L543-551); none in these minimal witnesses.
        return []

    def extra_inputs(self):
        return [l["var"] for l in self.lines if l["kind"] in ("inv", "sqrt", "iszero", "given")]

    def probes(self):
        defined = {l["var"] for l in self.real_lines()}
        r = []
        for l in self.lines:
            if l["kind"] in ("inv", "sqrt", "iszero", "given"):
                es = list(l["expr"]) if l["kind"] == "given" else [l["expr"]]
                for e in es:
                    for u in variables(e):
                        if u in defined and u not in self.outs and u not in r:
                            r.append(u)
        return r


def dead(f):
    """Mirrors formula.py L865-873."""
    live, out = set(f.outs) | set(f.probes()), []
    for l in reversed(f.lines):
        if l["kind"] == "line" and l["var"] not in live:
            out.append(l["var"])
        elif l["kind"] != "ghost":
            es = l["expr"] if l["kind"] == "given" else [l["expr"]]
            live |= {u for e in es for u in variables(e)}
    return out[::-1]


def count_expr(e, const, c):
    """Mirrors formula.py L973-1002."""
    t = e[0]
    if t == "n":
        return True
    if t == "v":
        return e[1] in const
    ks = [count_expr(x, const, c) for x in children(e)]
    if t == "*":
        nv = ks.count(False)
        named = any(k and variables(x) for k, x in zip(ks, e[1]))
        if nv > 1:
            c["M"] = c.get("M", 0) + nv - 1
        if nv and named:
            c["C"] = c.get("C", 0) + 1
    elif t == "^" and not ks[0]:
        k = e[2]
        c["S"] = c.get("S", 0) + k.bit_length() - 1
        if bin(k).count("1") > 1:
            c["M"] = c.get("M", 0) + bin(k).count("1") - 1
    return all(ks)


def cost(f):
    """Mirrors formula.py L1008-1019."""
    c, const = {}, set(f.const) | {"a", "b"}
    for l in f.lines:
        if l["kind"] == "line":
            if count_expr(l["expr"], const, c):
                const.add(l["var"])
        elif l["kind"] == "inv":
            count_expr(l["expr"], const, c)
            c["I"] = c.get("I", 0) + 1
        elif l["kind"] in ("sqrt", "given"):
            c["R"] = c.get("R", 0) + 1
    return c


def validate(f):
    """Mirrors formula.py L883-968."""
    real, ghost = set(f.ins), set(f.ghosts()) | {"a", "b"}
    if len(real) != len(f.ins):  # L925
        raise FormatError("an input is named twice")
    for l in f.lines:
        v = l["var"]
        if v in real or v in ghost or v in RESERVED:  # L929
            raise FormatError(f"{v} is defined twice or reserved")
        es = list(l["expr"]) if l["kind"] == "given" else [l["expr"]]
        for u in [u for e in es for u in variables(e)]:
            if (
                u not in real
                and not (l["kind"] == "ghost" and u in ghost)
                and not (l["kind"] == "given" and u == v)
            ):
                raise FormatError(f"{u} is used in the line of {v} before it is defined")
        (ghost if l["kind"] == "ghost" else real).add(v)
    for v in f.outs:
        if v not in {l["var"] for l in f.lines if l["kind"] != "ghost"}:  # L937
            raise FormatError(f"result {v} is not computed by a line")
    stated = {u for _, l, r in f.claims for e in (l, r) for u in variables(e)}
    if set(f.outs) - stated:  # L955
        raise FormatError("results of which nothing is stated")
    if set(dead(f)) != set(f.unused) or (f.unused and f.family != "shipped"):  # L957
        raise FormatError("values that nothing reads")
    read = {u for l in f.lines if l["kind"] not in ("given", "ghost") for u in variables(l["expr"])}
    degree = lambda l, r, v: max([dict(m).get(v, 0) for m in poly(("-", l, r))] or [0])
    for v, (l, r) in [(x["var"], x["expr"]) for x in f.lines if x["kind"] == "given"]:
        roots = [
            c
            for c in f.claims
            if c[0] == "="
            and degree(c[1], c[2], v) == 2
            and set(variables(c[1]) + variables(c[2])) <= read | set(f.outs)
        ]
        if degree(l, r, v) < 2 and not roots:  # L967: omits degree > 2
            raise FormatError(f"given {v} is linear")


def ln(v):
    """Mirrors prover.py L10-12."""
    return v.replace(".", "_")


def gen_lean_program(f):
    """Mirrors gen_lean.py L96-153, L188 (prover.py L10-12, L58-59 default op='=')."""
    ins = f.ins + f.extra_inputs()
    outs = f.outs + f.probes()
    passed = [v for v in outs if v in ins]
    if passed:  # L135-137
        raise FormatError(f"{passed} are results: pass them through a line of their own")
    given_hyps = [
        f"(γ_{ln(l['var'])} : {show(l['expr'][0]).replace('.', '_')} = {show(l['expr'][1]).replace('.', '_')})"
        for l in f.lines
        if l["kind"] == "given"
    ]
    shape_binders = f"∃ {' '.join(map(ln, outs))}"
    lines_binders = f"{{{ ' '.join(map(ln, ins + outs)) } : 𝔽}}"
    omega_hyps = [f"ω_{ln(v)}" for v in outs]
    return shape_binders, lines_binders, omega_hyps, given_hyps


def check_py_compile(f):
    """Mirrors check.py L48, L171-178."""
    def check_expr(e):
        if e[0] == "fn":
            raise FormatError(f"{e[1]}(..) must be the whole right side of a line")  # L48
        for c in children(e):
            check_expr(c)

    given_polys = []
    for l in f.lines:
        if l["kind"] == "given":
            q = poly(("-",) + l["expr"])  # L172: always l - r = 0
            for m in q:
                d = dict(m).get(l["var"], 0)
                if d > 2:  # L176
                    raise FormatError(f"given {l['var']}: degree above 2")
            given_polys.append((l["var"], q))
        else:
            check_expr(l["expr"])
    return given_polys


def export_py_given(f):
    """Mirrors export.py L29, L46."""
    return [f"{show(l['expr'][0])} = {show(l['expr'][1])}" for l in f.lines if l["kind"] == "given"]


def witness_py_check(f):
    """Mirrors witness.py L108-109."""
    if bool(f.exactly) != ("excluding" in f.kinds):
        raise FormatError("excluding and exactly go together")


def main():
    # Witness 1a: given r : r^2 != t silently inverted to equality everywhere
    lines1 = parse_body([(1, "given r : r^2 != t"), (2, "y = r")])
    f1 = Formula(["t"], ["y"], lines1, claims=[parse_rel("y = r")])
    validate(f1)
    _, _, _, hyps1 = gen_lean_program(f1)
    polys1 = check_py_compile(f1)
    exp1 = export_py_given(f1)
    assert hyps1 == ["(γ_r : r^2 = t)"]
    assert exp1 == ["r^2 = t"]
    assert polys1[0][1] == {(("r", 2),): Fraction(1), (("t", 1),): Fraction(-1)}
    print("[PASS] Witness 1a: 'given r : r^2 != t' passes validate/check/gen_lean/export as equality 'r^2 = t'")

    # Witness 1b: given r.x : r.x^2 = t lexes via TOKEN L23, bypasses L602 regex via L575 continue, and passes validate()
    try:
        parse_body([(1, "r.x = t")])
        raise AssertionError("expected L602 identifier regex to reject 'r.x = t'")
    except FormatError as e:
        assert "cannot read the line" in str(e)
    lines1b = parse_body([(1, "given r.x : r.x^2 = t"), (2, "y = r.x")])
    assert lines1b[0]["var"] == "r.x"
    f1b = Formula(["t"], ["y"], lines1b, claims=[parse_rel("y = r.x")])
    validate(f1b)
    _, _, _, hyps1b = gen_lean_program(f1b)
    polys1b = check_py_compile(f1b)
    exp1b = export_py_given(f1b)
    assert hyps1b == ["(γ_r_x : r_x^2 = t)"]
    assert exp1b == ["r.x^2 = t"]
    assert polys1b[0][1] == {(("r.x", 2),): Fraction(1), (("t", 1),): Fraction(-1)}
    print("[PASS] Witness 1b: 'given r.x : r.x^2 = t' lexes via TOKEN L23, bypasses L602 (unlike 'r.x = t'), and passes validate/check/gen_lean/export")

    # Witness 2: degree > 2 given passes validate() and gen_lean.py, fails only in check.py L176
    lines2 = parse_body([(1, "given r : r^3 = t"), (2, "y = r")])
    f2 = Formula(["t"], ["y"], lines2, claims=[parse_rel("y = r")])
    validate(f2)
    _, _, _, hyps2 = gen_lean_program(f2)
    assert hyps2 == ["(γ_r : r^3 = t)"]
    try:
        check_py_compile(f2)
        raise AssertionError("expected check.py L176 to reject degree > 2")
    except FormatError as e:
        assert "degree above 2" in str(e)
    print("[PASS] Witness 2: 'given r : r^3 = t' (degree 3) passes validate() and gen_lean.py, rejected only in check.py L176")

    # Witness 3: duplicate outputs pass validate(), emit duplicate Lean binders and omega_y
    lines3 = parse_body([(1, "y = x + 1")])
    f3 = Formula(["x"], ["y", "y"], lines3, claims=[parse_rel("y = x + 1")])
    validate(f3)
    shape3, lbind3, omegas3, _ = gen_lean_program(f3)
    assert shape3 == "∃ y y" and lbind3 == "{x y y : 𝔽}" and omegas3 == ["ω_y", "ω_y"]
    print("[PASS] Witness 3: duplicate outputs 'program x -> y y' pass validate(), emit '∃ y y', '{x y y : 𝔽}', and duplicate ω_y")

    # Witness 4: direct extra-input output passes validate(), crashes gen_lean.py L137
    lines4 = parse_body([(1, "i = inv(x)")])
    f4 = Formula(["x"], ["i"], lines4, claims=[parse_rel("i = i")])
    validate(f4)
    try:
        gen_lean_program(f4)
        raise AssertionError("expected gen_lean.py L137 to reject direct extra-input output")
    except FormatError as e:
        assert "pass them through a line of their own" in str(e)
    print("[PASS] Witness 4: direct extra-input output 'i = inv(x)' passes validate(), crashes gen_lean.py L137")

    # Witness 5: nested inv/sqrt/iszero passes validate() as kind='line' with cost={} and empty extra_inputs
    lines5 = parse_body([(1, "y = 1 + inv(x)")])
    assert lines5[0]["kind"] == "line"
    f5 = Formula(["x"], ["y"], lines5, claims=[parse_rel("y = y")])
    validate(f5)
    assert cost(f5) == {} and f5.extra_inputs() == []
    try:
        check_py_compile(f5)
        raise AssertionError("expected check.py L48 to reject nested inv")
    except FormatError as e:
        assert "must be the whole right side" in str(e)
    print("[PASS] Witness 5: nested 'y = 1 + inv(x)' passes validate() as kind='line', cost={} (0I), extra_inputs=[], fails only in check.py L48")

    # Witness 6: unvalidated const/mask membership, duplicate in-point name, excluding without exactly
    lines6 = parse_body([(1, "y = x + 1")])
    f6 = Formula(
        ["x"],
        ["y"],
        lines6,
        claims=[parse_rel("y = x + 1")],
        const=["nonexistent"],
        masks=["not_an_input"],
        kinds=["excluding"],
        exactly=None,
        points=[("P", "jac"), ("P", "jac")],
    )
    validate(f6)
    assert len(f6.points) == 2 and len(f6.names) == 1
    try:
        witness_py_check(f6)
        raise AssertionError("expected witness.py L108 to reject excluding without exactly")
    except FormatError as e:
        assert "excluding and exactly go together" in str(e)
    print("[PASS] Witness 6: unvalidated const/mask names, duplicate 'in P', and 'excluding' without 'exactly' pass validate()")

    # Clean controls: valid equality given + rules that validate() DOES enforce
    lines_ok = parse_body([(1, "given r : r^2 = t"), (2, "y = r")])
    f_ok = Formula(["t"], ["y"], lines_ok, claims=[parse_rel("y = r")])
    validate(f_ok)
    assert cost(f_ok) == {"R": 1} and gen_lean_program(f_ok)[3] == ["(γ_r : r^2 = t)"]
    for bad_unused in (["y"], ["nonexistent_var"]):
        try:
            validate(
                Formula(["x"], ["y"], parse_body([(1, "y = x + 1")]), claims=[parse_rel("y = x + 1")], unused=bad_unused)
            )
            raise AssertionError("expected unused mismatch rejection")
        except FormatError:
            pass
    try:
        validate(Formula(["x"], ["y"], parse_body([(1, "y = x"), (2, "y = x + 1")]), claims=[parse_rel("y = x + 1")]))
        raise AssertionError("expected duplicate line definition rejection")
    except FormatError:
        pass
    try:
        validate(Formula(["x"], ["y"], parse_body([(1, "y = x + 1")]), claims=[parse_rel("x = x")]))
        raise AssertionError("expected unstated output rejection")
    except FormatError:
        pass
    print("[PASS] Controls: valid equality 'given r : r^2 = t' charges 1R; invalid unused, duplicate line defs, and unstated outputs are rejected")


if __name__ == "__main__":
    main()
