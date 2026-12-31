#!/usr/bin/env python3
"""Standalone GNU aarch64-elf-as + Lean 4 differential witness for A64 37-arm mixed-width GPR operands."""
import pathlib
import subprocess
import sys
import tempfile

LEAN_SRC = r"""import Isa.A64.Parse
import Isa.Sem
import Isa.Run
open Isa Core

def cases : List (String × String × Nat) := [
  ("L464", "dup z0.d, w1", 128), ("L465", "mov z0.s, x1", 128),
  ("L575", "ubfx x0, w1, #0, #8", 0), ("L578", "sbfx x0, w1, #0, #8", 0),
  ("L581", "ubfiz x0, w1, #0, #8", 0), ("L584", "sbfiz x0, w1, #0, #8", 0),
  ("L587", "bfi x0, w1, #0, #8", 0), ("L590", "bfxil x0, w1, #0, #8", 0),
  ("L593", "ubfm x0, w1, #0, #7", 0), ("L594", "sbfm x0, w1, #0, #7", 0),
  ("L595", "bfm x0, w1, #0, #7", 0), ("L601", "extr x0, w1, w2, #4", 0),
  ("L602", "lsl x0, w1, w2", 0), ("L603", "lsr x0, w1, w2", 0),
  ("L604", "asr x0, w1, w2", 0), ("L605", "ror x0, w1, w2", 0),
  ("L606", "lslv x0, w1, w2", 0), ("L607", "lsrv x0, w1, w2", 0),
  ("L608", "asrv x0, w1, w2", 0), ("L609", "rorv x0, w1, w2", 0),
  ("L610", "mul x0, w1, w2", 0), ("L611", "mneg x0, w1, w2", 0),
  ("L612", "madd x0, w1, w2, w3", 0), ("L613", "msub x0, w1, w2, w3", 0),
  ("L624", "csel x0, w1, w2, eq", 0), ("L625", "csinc x0, w1, w2, eq", 0),
  ("L626", "csinv x0, w1, w2, eq", 0), ("L627", "csneg x0, w1, w2, eq", 0),
  ("L632", "cinc x0, w1, eq", 0), ("L634", "cinv x0, w1, eq", 0),
  ("L636", "cneg x0, w1, eq", 0), ("L638", "ccmp x0, w1, #5, eq", 0),
  ("L640", "ccmn x0, w1, #5, eq", 0), ("L642", "clz x0, w1", 0),
  ("L643", "rbit x0, w1", 0), ("L644", "rev x0, w1", 0),
  ("L646", "rev16 x0, w1", 0), ("L610r", "mul w0, x1, x2", 0),
  ("L624r", "csel w0, x1, x2, eq", 0), ("L610s1", "mul x0, w1, x2", 0),
  ("L610s2", "mul x0, x1, w2", 0),
  ("CTRL-01", "mul x0, x1, x2", 0), ("CTRL-02", "umull x0, w1, w2", 0)
]

def main : IO Unit := do
  for (tag, asm, vl) in cases do
    let r := match (A64.parseRaw asm.toList vl).bind (·.resolve fun _ => throw "s") with
      | .ok i => match Core.sem i with | some _ => "OK_SEM" | none => "OK_NOSEM"
      | .error e => s!"ERR({e})"
    IO.println s!"{tag}	{r}"
  let .ok i := (A64.parseRaw "mul x0, w1, w2".toList 0).bind (·.resolve fun _ => throw "s") | throw (IO.userError "p")
  let some μ := Core.sem i | throw (IO.userError "sem")
  let s0 : State := { reg := fun l => if l == A64.xLoc 1 then 0x0000000100000002#64 else if l == A64.xLoc 2 then 3#64 else 0#64, mem := fun _ => 0#8, rip := 0x1000#64 }
  let some (s1, _) := μ.step (fun _ => 0#64) 0x1004#64 (fun _ => 0#64) s0 | throw (IO.userError "step")
  IO.println s!"STEP\tmul x0, w1, w2 (x1=0x100000002 x2=3) -> {repr i.mn}, x0=0x{Nat.toDigits 16 (s1.reg (A64.xLoc 0)).toNat |> String.ofList}"
"""

CASES = [
    ("L464", "dup z0.d, w1", True), ("L465", "mov z0.s, x1", True),
    ("L575", "ubfx x0, w1, #0, #8", False), ("L578", "sbfx x0, w1, #0, #8", False),
    ("L581", "ubfiz x0, w1, #0, #8", False), ("L584", "sbfiz x0, w1, #0, #8", False),
    ("L587", "bfi x0, w1, #0, #8", False), ("L590", "bfxil x0, w1, #0, #8", False),
    ("L593", "ubfm x0, w1, #0, #7", False), ("L594", "sbfm x0, w1, #0, #7", False),
    ("L595", "bfm x0, w1, #0, #7", False), ("L601", "extr x0, w1, w2, #4", False),
    ("L602", "lsl x0, w1, w2", False), ("L603", "lsr x0, w1, w2", False),
    ("L604", "asr x0, w1, w2", False), ("L605", "ror x0, w1, w2", False),
    ("L606", "lslv x0, w1, w2", False), ("L607", "lsrv x0, w1, w2", False),
    ("L608", "asrv x0, w1, w2", False), ("L609", "rorv x0, w1, w2", False),
    ("L610", "mul x0, w1, w2", False), ("L611", "mneg x0, w1, w2", False),
    ("L612", "madd x0, w1, w2, w3", False), ("L613", "msub x0, w1, w2, w3", False),
    ("L624", "csel x0, w1, w2, eq", False), ("L625", "csinc x0, w1, w2, eq", False),
    ("L626", "csinv x0, w1, w2, eq", False), ("L627", "csneg x0, w1, w2, eq", False),
    ("L632", "cinc x0, w1, eq", False), ("L634", "cinv x0, w1, eq", False),
    ("L636", "cneg x0, w1, eq", False), ("L638", "ccmp x0, w1, #5, eq", False),
    ("L640", "ccmn x0, w1, #5, eq", False), ("L642", "clz x0, w1", False),
    ("L643", "rbit x0, w1", False), ("L644", "rev x0, w1", False),
    ("L646", "rev16 x0, w1", False), ("L610r", "mul w0, x1, x2", False),
    ("L624r", "csel w0, x1, x2, eq", False), ("L610s1", "mul x0, w1, x2", False),
    ("L610s2", "mul x0, x1, w2", False),
    ("CTRL-01", "mul x0, x1, x2", False), ("CTRL-02", "umull x0, w1, w2", False),
]

def main() -> None:
    lean_dir = pathlib.Path(sys.argv[1])
    gas_v = subprocess.check_output(["aarch64-elf-as", "--version"], text=True).splitlines()[0]
    lean_v = subprocess.check_output(["lake", "env", "lean", "--version"], cwd=lean_dir, text=True).splitlines()[0]
    print(f"VERSIONS: {gas_v} | {lean_v}")

    with tempfile.TemporaryDirectory() as td:
        td_p = pathlib.Path(td)
        lf = td_p / "VerifyTN102.lean"
        lf.write_text(LEAN_SRC, encoding="utf-8")
        l_lines = subprocess.check_output(["lake", "env", "lean", "--run", str(lf)], cwd=lean_dir, text=True).splitlines()
        lmap = {}
        step_line = ""
        for ln in l_lines:
            if ln.startswith("STEP	"):
                step_line = ln
            elif "	" in ln:
                k, v = ln.split("	", 1)
                lmap[k] = v

        bad_gas_rej = bad_lean_ok = ctrl_gas_ok = ctrl_lean_ok = 0
        for tag, ins, is_sve in CASES:
            sp = td_p / f"{tag}.s"
            op = td_p / f"{tag}.o"
            sp.write_text(ins + "\n", encoding="utf-8")
            cmd = ["aarch64-elf-as", "-march=armv9-a+sve2", str(sp), "-o", str(op)]
            pr = subprocess.run(cmd, capture_output=True, text=True)
            err_line = next((l.split("Error:", 1)[1].strip() for l in pr.stderr.splitlines() if "Error:" in l), "")
            st = lmap.get(tag, "MISSING")
            if tag.startswith("CTRL-"):
                ctrl_gas_ok += int(pr.returncode == 0)
                ctrl_lean_ok += int(st == "OK_SEM")
            else:
                has_op_err = "operand mismatch" in err_line
                bad_gas_rej += int(pr.returncode == 1 and has_op_err)
                bad_lean_ok += int(st == "OK_SEM")
            print(f"{tag:8s} | gas_rc={pr.returncode} | {st:8s} | {ins:24s} | {err_line}")
        print(step_line)
        print(f"SUMMARY: mixed_width gas_rejected={bad_gas_rej}/41 lean_ok_sem={bad_lean_ok}/41 | controls gas_ok={ctrl_gas_ok}/2 lean_ok_sem={ctrl_lean_ok}/2")
        assert len(CASES) == 43
        assert bad_gas_rej == 41 and bad_lean_ok == 41 and ctrl_gas_ok == 2 and ctrl_lean_ok == 2

if __name__ == "__main__":
    main()
