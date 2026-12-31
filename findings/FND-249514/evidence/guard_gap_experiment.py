#!/usr/bin/env python3
"""Evidence for FND-249514: the confirmation guard in model_check.py (lines 303-309)
blocks time advancement exactly when a pending spend is one block from confirming,
and displaced() -- the only place the outbid assumption is implemented -- is called
only inside that advancement branch.

This script runs the pinned model twice on the model's own test configuration
("claim leaves without a lock, ECC spends may outbid", slack 2*(DELTA-1), the case
the script's CASES list asserts is "safe" when disabling is on):

  Variant A: as pinned (guard blocks the window; displacement unreachable there).
  Variant B: identical, except that in guard-blocked states the displacement branch
             the assumptions permit ("a valid transaction from Alice confirms within
             DELTA blocks unless a conflicting one does"; "outbid: in the last block
             before the cutoff, Bob replaces Alice's pending spends ...") is offered.

Run from the directory holding the pinned model_check.py and leaves.py
(commit a9d52cd52f439085d5bcb306a8c318cd258878e9 of anthropics/crypto-notes,
path notes/000011-bitcoin-upgrade/scripts/channel/):

    python3 guard_gap_experiment.py [DELTA]        (DELTA defaults to 2)

Both blob hashes are verified before anything runs.
"""
import hashlib, importlib.util, os, sys, tempfile
from collections import deque

EXPECTED = {
    "model_check.py": "9c75a7bd620fb6a9d393a82e720eb99f16eb9174",
    "leaves.py": "ecbf973dbcae47bb5ad61653312fd646dfdda0fb",
}

def blob_sha1(path):
    data = open(path, "rb").read()
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()

for name, want in EXPECTED.items():
    if not os.path.exists(name):
        sys.exit(f"missing {name}; run this script from the channel scripts directory")
    got = blob_sha1(name)
    if got != want:
        sys.exit(f"{name} blob {got} != pinned {want}")
print("blob hashes verified:", ", ".join(f"{k}={v[:12]}..." for k, v in EXPECTED.items()))

SRC = open("model_check.py").read()

OLD = """        pending = [c.sent] if isinstance(c, Open) else [o.sent for o in c.outputs]
        if s.t < self.horizon and not any(self.minable(s, p) and p[2] == 1 for p in pending):
            for announce in (False, True)[: 1 + (self.cfg.disabling and s.ecc is None)]:
                yield "DISABLING" * announce, self.next_block(s, announce)
                if (n := self.displaced(s, announce)) != s:
                    yield "B displaces A's spends" + "; DISABLING" * announce, self.next_block(n, announce)
"""

NEW = """        pending = [c.sent] if isinstance(c, Open) else [o.sent for o in c.outputs]
        guard = any(self.minable(s, p) and p[2] == 1 for p in pending)
        if s.t < self.horizon and not guard:
            for announce in (False, True)[: 1 + (self.cfg.disabling and s.ecc is None)]:
                yield "DISABLING" * announce, self.next_block(s, announce)
                if (n := self.displaced(s, announce)) != s:
                    yield "B displaces A's spends" + "; DISABLING" * announce, self.next_block(n, announce)
        # FND-249514 instrumentation: states where the guard blocks the window AND the
        # outbid branch displaced() implements would fire there (count), and/or the
        # displacement branch is re-offered in that window (counterfactual).
        if s.t < self.horizon and guard:
            for announce in (False, True)[: 1 + (self.cfg.disabling and s.ecc is None)]:
                n = self.displaced(s, announce)
                if n != s:
                    self.gap_count += 1
                    GAPSTATES.append((self.cfg.relay, self.cfg.outbid, self.cfg.flaw,
                                      announce, s.ecc, s.t,
                                      tuple(self.minable(s, p) and p[2] == 1 for p in pending)))
                    if self.DISP_WHEN_BLOCKED:
                        yield "B displaces A's spends (guard-blocked)" + "; DISABLING" * announce, self.next_block(n, announce)
"""

assert SRC.count(OLD) == 1, "anchor not found; model_check.py differs from the pinned blob"
patched = SRC.replace(OLD, NEW)

def load(name, source):
    fd, path = tempfile.mkstemp(suffix=".py", prefix=name + "_")
    with os.fdopen(fd, "w") as f:
        f.write(source)
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[name] = mod
    spec.loader.exec_module(mod)
    os.unlink(path)
    return mod

def bfs(mod, count_gaps, disp_when_blocked, cap=600000):
    Model, Open, State = mod.Model, mod.Open, mod.State
    mod.GAPSTATES = []
    Model.gap_count, Model.TRACE, Model.DISP_WHEN_BLOCKED = 0, count_gaps, disp_when_blocked
    m = Model(CFG)
    opened = Open((0, 0), None, False, False, False, frozenset(), False, False, (), None)
    starts = [State(0, None, opened, 0, False, False, False, bob, 0) for bob in (0, 1, 2)]
    parent, queue, found = dict.fromkeys(starts), deque(starts), {}
    while queue and "theft" not in found:
        s = queue.popleft()
        found.setdefault(m.verdict(s), s)
        moves = list(m.moves(s))
        assert moves or s.t == m.horizon, "deadlock"
        for label, n in moves:
            if n not in parent:
                parent[n] = s, label
                queue.append(n)
        if len(parent) > cap:
            break
    verdict = next((v for v in ("theft", "frozen") if v in found), "safe")
    trace, s = [], found.get(verdict, starts[0])
    while parent[s]:
        s, label = parent[s]
        if label:
            trace.append(f"[{s.t}] {label}")
    return verdict, len(parent), m.gap_count, list(mod.GAPSTATES), trace[::-1]

sys.path.insert(0, os.getcwd())
import model_check as mc
DELTA = int(sys.argv[1]) if sys.argv[1:] else 2
# The model's own CASES entry: BOTH + "timeouts longer by j ..., nodes replace, claim
# leaves without a lock, ECC spends may outbid", j = 2, expected verdict "safe"
# (both() = Config(mirrored=True, **k); the __main__ loop runs each case with
# disabling=True and strict=(expected == "safe")).
CFG = mc.both(notice=DELTA - 1, slack=2 * (DELTA - 1), flaw="claim", outbid=True)
CFG = CFG._replace(disabling=True, strict=True)

# Both variants run from the patched source; with DISP_WHEN_BLOCKED off the patch
# yields exactly the pinned moves (the guard computation is unchanged), so Variant A
# reproduces the pinned behaviour and additionally counts the blocked-window states.
mod_a = load("model_a", patched)
mod_b = load("model_b", patched)

va, na, ga, gaps, _ = bfs(mod_a, True, False)
vb, nb, _, _, tr = bfs(mod_b, False, True)

print(f"DELTA = {DELTA}")
print(f"config: relay={CFG.relay} outbid={CFG.outbid} flaw={CFG.flaw} notice={CFG.notice} "
      f"slack={CFG.slack} disabling={CFG.disabling} strict={CFG.strict} mirrored={CFG.mirrored}")
print(f"Variant A (as pinned)                  : {va:6} ({na} states)  guard-blocked displacement states: {ga}")
print(f"Variant B (outbid re-offered in window): {vb:6} ({nb} states)")
print(f"verdict changed: {va != vb}")
if gaps:
    print("example blocked-window states (relay, outbid, flaw, announce, ecc, t, blocks-left):")
    for g in gaps[:3]:
        print("  ", g)
print("Variant B shortest theft trace:", " | ".join(tr) if tr else "(none)")