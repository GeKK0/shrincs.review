---
id: FND-354415
type: finding
title: max_ray_scale omits the vertex-count assertion that point_in_ccw_hull makes
summary: In p521/tools/verify_safegcd_bound.py at commit 5576d1da, point_in_ccw_hull asserts n >= 3 at line 73, while max_ray_scale (lines 103-118) has no vertex-count assertion and on 0-, 1- or 2-vertex lists fails at its line 111 origin assertion or line 117 best assertion.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-30'
updated: '2026-12-30'
license: MIT
baseline: R4
task: TASK-107740
lease: LSE-405513
finding_type: impl-bug
claim: In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, point_in_ccw_hull enforces a three-vertex minimum at line 73 of p521/tools/verify_safegcd_bound.py, while max_ray_scale (lines 103-118) omits that precondition assertion and relies on its per-edge origin assertion at line 111 and final best assertion at line 117 to reject shorter lists. Every in-tree caller at lines 214-216 passes the converged 34-vertex P_pos, so the omission is a helper-level precondition gap rather than a reachable wrong result.
targets:
- IMP-ext-libsecp521r1
- COD-ext-libsecp521r1-field-safegcd
claimed_severity: low
severity_argument: 'This is the low-row precondition deviation: point_in_ccw_hull validates the shared CCW-polygon precondition with assert n >= 3 at line 73, while max_ray_scale omits that helper-level check. All current callers at lines 214-216 pass the converged 34-vertex P_pos, so no current output or security property is wrong; on a direct 0-, 1- or 2-vertex call max_ray_scale still raises AssertionError, but at line 117 for the empty list and at line 111 with an origin-interiority message for one or two vertices, so the failure is misleading rather than silent and no wrong value is returned. Recorded low under the interface-precondition rule even though callers enforce the condition today.'
assumptions:
- The pinned file is rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521/tools/verify_safegcd_bound.py blob 314f1ed124e9ed2fd16ec68c6d66b9140badcbf4, which hashes to the manifest value.
- Both helper docstrings describe the same CCW convex polygon/hull input class, so the three-vertex precondition belongs to both documented contracts.
- The only in-tree callers of max_ray_scale are the three fixed calls at lines 214-216; repository-wide grep found no other references, import, or test of the helper.
evidence: 'p521/tools/verify_safegcd_bound.py (blob 314f1ed124e9ed2fd16ec68c6d66b9140badcbf4): point_in_ccw_hull lines 70-80, docstring line 71, assert n >= 3 at line 73; max_ray_scale lines 103-118, docstring line 104, no n/len assert, per-edge assert at line 111, final assert best is not None at line 117; callers lines 214-216. Clean-room script check_ray_precondition.py (run with python3) parsed the pinned file''s AST without importing or executing it, confirming asserts at [73] for point_in_ccw_hull and [111, 117] for max_ray_scale, and exercised reimplemented copies on empty, one-, two- and three-vertex lists: point_in_ccw_hull raised bare AssertionError for 0, 1 and 2 vertices; max_ray_scale raised bare AssertionError for 0 vertices, ''origin must lie strictly inside polygon'' for 1 and 2 vertices, and returned Fraction(1, 1) for the triangle. Repo-wide grep confirmed only p521/ci/check_repro.sh line 21 invokes the script and no other file defines or calls max_ray_scale or point_in_ccw_hull.'
finder_confidence: 0.93
prior_art: GRV-087138 (context/records) classifies max_ray_scale on degenerate inputs and shows 1-vertex (rhs=0) and 2-vertex (opposite rhs) lists fail the line 111 assertion while an empty list fails line 117, but treats this as a null result about the L117 assert and does not compare the missing vertex-count assertion with point_in_ccw_hull. GRV-165531 covers convex_hull collapsing to two endpoints and notes no caller reaches point_in_ccw_hull's n >= 3 assert or max_ray_scale's assertions with a degenerate hull. GRV-087917 (TASK-098156) reports that max_ray_scale raises the origin assertion at line 111 on 1- and 2-vertex lists in isolation while concluding no proof-loop call site reaches it. GRV-213839 (TASK-107716) records fail-closed AssertionError behavior at lines 73, 111 and 117 for 0- and 1-element lists. These are null results on caller reachability or fail-closed behavior; none reports the helper-level precondition omission as a defect. This check differs by comparing the two adjacent
  helpers' documented polygon precondition and filing the missing assert n >= 3 in max_ray_scale at low severity under the interface-precondition rule, while stating that all in-tree callers pass the converged hull.
follow_ups:
- title: Do other helpers in verify_safegcd_bound.py omit comparable input-precondition asserts?
  question: In p521/tools/verify_safegcd_bound.py, do mat_inv, mat_apply and the zeta recurrence model at lines 258-316 validate their documented input preconditions the way point_in_ccw_hull asserts n >= 3 at line 73 and mat_inv asserts det != 0 at line 94, or can a malformed direct call return a wrong value instead of raising?
  why: The missing vertex-count assert in max_ray_scale shows that helper preconditions in this proof tool are not uniform; a malformed direct call to another helper returning a wrong value could weaken the machine-checked SafeGCD bound.
  targets:
  - IMP-ext-libsecp521r1
  - COD-ext-libsecp521r1-field-safegcd
  severity_guess: informational
  suggested_kind: lead-research
- title: Are SafeGCD modulus and input-range preconditions enforced outside VERIFY builds?
  question: In p521/src/modinv64_impl.h and p521/src/modinv32_impl.h at commit 5576d1da, do p521_modinv64 and p521_modinv32 enforce their odd-modulus and 0 <= g <= f input preconditions in builds where VERIFY is disabled, or are those checks present only as VERIFY_CHECK assertions that compile out?
  why: The verifier's 1203-divstep bound assumes an odd positive modulus and bounded inputs; if release builds rely only on compiled-out assertions, a caller violating the documented domain could reach out-of-range SafeGCD state without a check.
  targets:
  - COD-ext-libsecp521r1-field-safegcd
  - IMP-ext-libsecp521r1
  severity_guess: low
  suggested_kind: lead-research
pins:
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/tools/verify_safegcd_bound.py
  blob: 314f1ed124e9ed2fd16ec68c6d66b9140badcbf4
  lines: 70-73
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/verify_safegcd_bound.py#L70-L73
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/tools/verify_safegcd_bound.py
  blob: 314f1ed124e9ed2fd16ec68c6d66b9140badcbf4
  lines: 103-118
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/verify_safegcd_bound.py#L103-L118
- pin: PIN-EXT-ext-libsecp521r1
  path: p521/tools/verify_safegcd_bound.py
  blob: 314f1ed124e9ed2fd16ec68c6d66b9140badcbf4
  lines: 214-216
  permalink: https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/verify_safegcd_bound.py#L214-L216
links:
- type: about
  target: IMP-ext-libsecp521r1
- type: cites
  target: GRV-087138
- type: cites
  target: GRV-165531
- type: cites
  target: GRV-087917
- type: cites
  target: GRV-213839
---

# max_ray_scale omits the vertex-count assertion that point_in_ccw_hull makes

## What the text says

In p521/tools/verify_safegcd_bound.py, point_in_ccw_hull tests whether a point lies in a CCW convex polygon and asserts at line 73 that the polygon has at least three vertices. max_ray_scale computes the largest ray scale inside a CCW hull containing the origin and scans the polygon edges at lines 103 to 118 without asserting a minimum vertex count.

## The issue

This is about the verification tool, not SHRINCS itself. Both helpers document a counter-clockwise convex polygon or convex hull as their polygon input, yet max_ray_scale omits the vertex-count precondition assertion its sibling makes at line 73. For zero vertices the loop is skipped and the bare assertion at line 117 fails; for one or two vertices the origin-interiority assertion at line 111 fails first.

## Does it matter

All three callers at lines 214 to 216 pass the converged 34-vertex hull, so the current run is unaffected. A direct caller or later edit that supplies a shorter list gets a misleading origin-interiority failure, or a bare assertion failure for an empty list, instead of the missing vertex-count precondition check.

## What would fix it

Add an assertion that poly has at least three vertices at the start of max_ray_scale, matching the assertion in point_in_ccw_hull at line 73.

## Words I introduce

None.

# Working notes for LSE-405513 / TASK-107740

Adopted baseline R4. The pinned source for this lead is
`PIN-EXT-ext-libsecp521r1` = `PIN-EXT-ext-libsecp521r1 `,
commit `5576d1da62415864b2046e0e208ad63f89d95258`.

## Question

Does `max_ray_scale` lack `assert len(poly) >= 3` unlike `point_in_ccw_hull`, and what is the
failure mode on 0-, 1-, and 2-vertex lists?

## Source checked

`p521/tools/verify_safegcd_bound.py`, blob `314f1ed124e9ed2fd16ec68c6d66b9140badcbf4`
(verified by reading the file and computing the git blob SHA-1 in `check_ray_precondition.py`):

- `point_in_ccw_hull` lines 70-80: docstring line 71 says "Exact test that pt lies inside or
  on the boundary of CCW convex polygon poly."; line 72 sets `n = len(poly)`; line 73 is
  `assert n >= 3`; lines 75-79 iterate the `n` edges and reject a negative cross product.
- `max_ray_scale` lines 103-118: docstring line 104 says "Exact maximum t > 0 such that
  (t*dx, t*dy) lies in CCW hull containing (0, 0)."; line 106 sets `n = len(poly)`; no
  assertion on `n` or `len(poly)`; line 110 computes `rhs = x1 * y2 - y1 * x2`; line 111 is
  `assert rhs > 0, "origin must lie strictly inside polygon"`; line 117 is
  `assert best is not None`.
- Callers: lines 214-216 only, three calls on `P_pos` with `(1,0)`, `(1,1)`, `(0,1)`.
  Repository-wide grep in the pinned tree found no other occurrence of `max_ray_scale` or
  `point_in_ccw_hull` except `p521/ci/check_repro.sh:21` invoking the script with plain
  `python3`.

## Check run

`check_ray_precondition.py` reads the pinned file only to report its blob hash and AST assert
locations (no import and no execution of the pinned script), then runs a clean-room copy of
both helpers on four Fraction polygons:

```
point_in_ccw_hull lines 70 80 asserts_at [73]
max_ray_scale lines 103 118 asserts_at [117, 111]
empty    n=0 point_in_ccw_hull : AssertionError
empty    n=0 max_ray_scale     : AssertionError
one      n=1 point_in_ccw_hull : AssertionError
one      n=1 max_ray_scale     : AssertionError origin must lie strictly inside polygon
two      n=2 point_in_ccw_hull : AssertionError
two      n=2 max_ray_scale     : AssertionError origin must lie strictly inside polygon
triangle n=3 point_in_ccw_hull : returned True
triangle n=3 max_ray_scale     : returned Fraction(1, 1)
```

Thus the premise is true in the literal sense: `max_ray_scale` has no three-vertex assertion.
For n=0 it skips the loop and hits the bare `assert best is not None` at line 117; for n=1,
`rhs = x1*y1 - y1*x1 = 0`, so line 111 fails; for n=2 the two edge cross products are
negatives of each other, so at least one is <= 0 and line 111 fails. No degenerate list is
silently accepted, and no wrong value is returned while assertions are active.

## Outcome choice

I filed this as a low finding rather than an already-reported/null result because the pinned
code's two sibling helpers document the same CCW polygon/hull input class, and one makes the
`n >= 3` precondition assertion while the other omits it. The task instructions treat such an
omitted helper-level precondition assertion as a defect even when every caller enforces the
condition today. Existing records GRV-087138, GRV-087917, GRV-213839 and GRV-165531 document
the failure modes and the unreachability from current callers, but none files or records the
omitted assertion as a defect; they are cited in prior/prior_art.

## Caveats

- All relevant guards are Python `assert`s; under `python -O` both helpers lose them. That
  broader -O question was not the lead and is left open in follow-up territory; I did not
  execute the pinned script.
- No C was compiled or run; the lead is about a Python proof-checking helper only.
- `notes.md` from an earlier contributor calls this already answered/no new record; I checked
  the records it names. They establish the failure behavior but do not report the missing
  assertion as a helper-level defect, so I did not follow the note's conclusion.


## Script check_ray_precondition.py

```python
#!/usr/bin/env python3
"""Clean-room check of point_in_ccw_hull and max_ray_scale precondition behaviour
at PIN-EXT-ext-libsecp521r1 commit 5576d1da, from pinned source lines 70-80 and 103-118.
The pinned file is read only for AST/inspection; its functions are reimplemented below."""
import ast, hashlib, pathlib

PIN = pathlib.Path("pins/rbitcoin-org--libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/tools/verify_safegcd_bound.py")
src = PIN.read_text()
print("blob", hashlib.sha1(b"blob %d\0" % len(src.encode()) + src.encode()).hexdigest())
tree = ast.parse(src)
for node in tree.body:
    if isinstance(node, ast.FunctionDef) and node.name in ("point_in_ccw_hull", "max_ray_scale"):
        asserts = [n.lineno for n in ast.walk(node) if isinstance(n, ast.Assert)]
        print(node.name, "lines", node.lineno, node.end_lineno, "asserts_at", asserts)

def point_in_ccw_hull(poly, pt):
    n = len(poly)
    assert n >= 3
    px, py = pt
    for i in range(n):
        x1, y1 = poly[i]
        x2, y2 = poly[(i + 1) % n]
        if (x2 - x1) * (py - y1) - (y2 - y1) * (px - x1) < 0:
            return False
    return True

def max_ray_scale(poly, dx, dy):
    best = None
    n = len(poly)
    for i in range(n):
        x1, y1 = poly[i]
        x2, y2 = poly[(i + 1) % n]
        rhs = x1 * y2 - y1 * x2
        assert rhs > 0, "origin must lie strictly inside polygon"
        denom = -((x2 - x1) * dy - (y2 - y1) * dx)
        if denom > 0:
            t = rhs / denom
            if best is None or t < best:
                best = t
    assert best is not None
    return best

from fractions import Fraction
polys = {
    "empty": [],
    "one": [(Fraction(1), Fraction(0))],
    "two": [(Fraction(1), Fraction(0)), (Fraction(-1), Fraction(0))],
    "triangle": [(Fraction(1), Fraction(0)), (Fraction(0), Fraction(1)), (Fraction(-1), Fraction(-1))],
}
for name, poly in polys.items():
    for fn, args in [("point_in_ccw_hull", ((Fraction(0), Fraction(0)),)),
                     ("max_ray_scale", (Fraction(1), Fraction(0)))]:
        try:
            res = (point_in_ccw_hull(poly, *args) if fn == "point_in_ccw_hull"
                   else max_ray_scale(poly, *args))
            out = f"returned {res!r}"
        except AssertionError as e:
            out = f"AssertionError {e}"
        print(f"{name:8s} n={len(poly)} {fn:18s}: {out}")
```
