#!/usr/bin/env python3
"""Writes plan_synth.txt, a plan file in the format gen/dump.go writes for
tools/order64/search.c (dump.go L34-74), used to exercise build() in harness.c.

N=1500 (< M=8000), H=100 scalar homes, C=0 cells, room0=1024, top=2560
(the SVE-chain header: gen/svetimes.go L42 sveScratch=2560, L98 scratch:1024).
Instructions 0..99 produce one home each; instructions 100..1499 read four
homes each in a cyclic pattern. Neither gcc nor gen's Go code is needed here."""
H, N, room0, top = 100, 1500, 1024, 2560
lines = [f"{N} {H} 0 {room0} {top}"]
lines += ["0 0"] * H                      # vecp=0 (scalar), adr=0 (not an address)
for i in range(H):                        # producer: n=1 inplace=0 cell=-1 loads=0 store=0 nout=1 nin=0 npred=0 out=i
    lines.append(f"1 0 -1 0 0 1 0 0 {i}")
for i in range(N - H):                    # consumer: 4 homes, 4 producers as preds
    ins = [(i * 4 + k * 3) % H for k in range(4)]
    assert len(set(ins)) == 4
    preds = sorted(set(ins))
    lines.append(f"4 0 -1 0 0 0 4 {len(preds)} " + " ".join(map(str, ins)) + " " + " ".join(map(str, preds)))
lines.append(" ".join(map(str, range(N))))  # order: identity
open("plan_synth.txt", "w").write("\n".join(lines) + "\n")
