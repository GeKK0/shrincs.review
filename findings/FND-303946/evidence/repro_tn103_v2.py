#!/usr/bin/env python3
"""Standalone GNU x86_64-elf-as + Lean 4 differential witness for X86 REX/high-byte register conflicts."""
import pathlib
import subprocess
import sys
import tempfile

LEAN_SRC = r"""import Isa.X86.Parse
import Isa.Sem
import Isa.Run
open Isa Core

def fmtOp : Operand → String
  | .r n w => s!"r({n},{w})"
  | .mem m => s!"mem(b={m.base},i={m.index},sz={m.size})"
  | o => toString (repr o)

def cases : List (String × Bool × String) := [
  ("ATT-01", true,  "movb %bh, %spl"),
  ("ATT-02", true,  "movb %ah, %r8b"),
  ("ATT-03", true,  "addb %ch, %dil"),
  ("ATT-04", true,  "xorb %dh, %bpl"),
  ("ATT-05", true,  "cmpb %ah, %sil"),
  ("ATT-06", true,  "movb %bh, (%r8)"),
  ("ATT-07", true,  "addb (%r9), %ah"),
  ("ATT-08", true,  "movzbl %bh, %r8d"),
  ("ATT-09", true,  "movzbq %ah, %rax"),
  ("ATT-10", true,  "movsbq %bh, %rax"),
  ("ATT-11-IDX", true, "movb %bh, (%rax,%r8,1)"),
  ("INT-01", false, "mov spl, bh"),
  ("INT-02", false, "mov r8b, ah"),
  ("INT-03", false, "movzx rax, ah"),
  ("INT-04", false, "movsx rax, bh"),
  ("CTRL-01", true, "movb %bh, %al"),
  ("CTRL-02", true, "movb %bh, (%rax)"),
  ("CTRL-03", true, "movzbl %ah, %eax"),
  ("CTRL-04", true, "movb %al, %spl")
]

def main : IO Unit := do
  for (lbl, att, asm) in cases do
    let st := match (X86.parseRaw att asm.toList).bind (·.resolve fun _ => throw "s") with
      | .ok i =>
        let sem := match Core.sem i with | some _ => "OK_SEM" | none => "OK_NOSEM"
        s!"{sem}[{String.intercalate "," (i.ops.map fmtOp)}]"
      | .error e => s!"ERR({e})"
    IO.println s!"{lbl}	{st}"
  let .ok i := (X86.parseRaw true "movb %bh, %spl".toList).bind (·.resolve fun _ => throw "s") | throw (IO.userError "p")
  let some μ := Core.sem i | throw (IO.userError "sem")
  let s0 : State := { reg := fun l => if l == 3 then 0xab00#64 else if l == 4 then 0x100020#64 else 0#64, mem := fun _ => 0#8, rip := 0x1000#64 }
  let some (s1, _) := μ.step (fun _ => 0#64) 0x1002#64 (fun _ => 0#64) s0 | throw (IO.userError "step")
  IO.println s!"STEP\trbx=0xab00 rsp0=0x100020 -> rsp1=0x{Nat.toDigits 16 (s1.reg 4).toNat |> String.ofList}"
"""

CASES = [
    ("ATT-01", True,  "movb %bh, %spl"),
    ("ATT-02", True,  "movb %ah, %r8b"),
    ("ATT-03", True,  "addb %ch, %dil"),
    ("ATT-04", True,  "xorb %dh, %bpl"),
    ("ATT-05", True,  "cmpb %ah, %sil"),
    ("ATT-06", True,  "movb %bh, (%r8)"),
    ("ATT-07", True,  "addb (%r9), %ah"),
    ("ATT-08", True,  "movzbl %bh, %r8d"),
    ("ATT-09", True,  "movzbq %ah, %rax"),
    ("ATT-10", True,  "movsbq %bh, %rax"),
    ("ATT-11-IDX", True, "movb %bh, (%rax,%r8,1)"),
    ("INT-01", False, "mov spl, bh"),
    ("INT-02", False, "mov r8b, ah"),
    ("INT-03", False, "movzx rax, ah"),
    ("INT-04", False, "movsx rax, bh"),
    ("CTRL-01", True, "movb %bh, %al"),
    ("CTRL-02", True, "movb %bh, (%rax)"),
    ("CTRL-03", True, "movzbl %ah, %eax"),
    ("CTRL-04", True, "movb %al, %spl"),
]

def main() -> None:
    lean_dir = pathlib.Path(sys.argv[1])
    gas_v = subprocess.check_output(["x86_64-elf-as", "--version"], text=True).splitlines()[0]
    lean_v = subprocess.check_output(["lake", "env", "lean", "--version"], cwd=lean_dir, text=True).splitlines()[0]
    print(f"VERSIONS: {gas_v} | {lean_v}")

    with tempfile.TemporaryDirectory() as td:
        td_p = pathlib.Path(td)
        lf = td_p / "VerifyTN103.lean"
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
        for lbl, att, ins in CASES:
            sp = td_p / f"{lbl}.s"
            op = td_p / f"{lbl}.o"
            sp.write_text(("" if att else ".intel_syntax noprefix\n") + ins + "\n", encoding="utf-8")
            pr = subprocess.run(["x86_64-elf-as", str(sp), "-o", str(op)], capture_output=True, text=True)
            err_line = next((l.split("Error:", 1)[1].strip() for l in pr.stderr.splitlines() if "Error:" in l), "")
            st = lmap.get(lbl, "MISSING")
            if lbl.startswith("CTRL-"):
                ctrl_gas_ok += int(pr.returncode == 0)
                ctrl_lean_ok += int(st.startswith("OK_SEM"))
            else:
                has_enc_err = "can't encode register" in err_line and "REX" in err_line
                bad_gas_rej += int(pr.returncode == 1 and has_enc_err)
                bad_lean_ok += int(st.startswith("OK_SEM"))
            print(f"{lbl:10s} | gas_rc={pr.returncode} | {st:38s} | {ins:24s} | {err_line}")
        print(step_line)
        print(f"SUMMARY: unencodable gas_rejected={bad_gas_rej}/15 lean_ok_sem={bad_lean_ok}/15 | controls gas_ok={ctrl_gas_ok}/4 lean_ok_sem={ctrl_lean_ok}/4")
        assert len(CASES) == 19
        assert bad_gas_rej == 15 and bad_lean_ok == 15 and ctrl_gas_ok == 4 and ctrl_lean_ok == 4

if __name__ == "__main__":
    main()
