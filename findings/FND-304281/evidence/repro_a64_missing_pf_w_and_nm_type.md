## Reproducer Transcript: `Isa/A64/CrossCheck.lean` Drops `PF_W` Flag Check and `nm -p` Symbol Types

- **Commit:** `a9d52cd52f439085d5bcb306a8c318cd258878e9` (`PIN-R4-anthropic-000015`)
- **Primary blob:** `8207a406a312240d3ab9f4842da8e529f1f411f6` (`notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean`)
- **Reference blob:** `2e1bf39a441be5277e40aea243cc600c468a17e3` (`notes/000015-processor-model/lean/Isa/X86/CrossCheck.lean`)
- **Script:** `evidence/repro_a64_missing_pf_w_and_nm_type.py`

### Exact Code Sites
1. `A64/CrossCheck.lean:3,16`: imports and opens `Isa.X86.CrossCheck`, which exports `elfSegments` (`X86/CrossCheck.lean:217-223`, filtering `!flags.any (·.contains 'W')`).
2. `A64/CrossCheck.lean:221-225`: instead of calling `elfSegments`, reimplements `readelf -lW` parsing inline as `if let "LOAD" :: off :: va :: _ :: fs :: _ := ...`, dropping `Flg` (`PF_W`) completely.
3. `A64/CrossCheck.lean:173-205` vs `X86/CrossCheck.lean:160`: the instruction comparison loop never verifies that code addresses reside in non-writable segments (`X86/CrossCheck.lean:160` emits `"is in writable memory"`).
4. `A64/CrossCheck.lean:228-239` vs `X86/CrossCheck.lean:205-211`: constant data blocks are accepted from any `LOAD` segment including `RW` and `RWE` segments.
5. `A64/CrossCheck.lean:111-113` vs `X86/CrossCheck.lean:254-259`: `nm -p` parsing binds `if let [a, _, n] := l.splitOn " "`, discarding symbol types instead of checking `["T", "t", "R", "r"]`.

### Observed Output (`python3 evidence/repro_a64_missing_pf_w_and_nm_type.py`)
```text
=== readelf -lW LOAD segments ===
  LOAD           0x000000 0x0000000000400000 0x0000000000400000 0x0000b0 0x0000b0 R   0x1000
  LOAD           0x001000 0x0000000000401000 0x0000000000401000 0x000010 0x000010 RWE 0x1000

=== nm -p symbols ===
  0000000000401008 D d_rw
  0000000000401000 T f_rwe

=== Comparison ===
ld stderr has RWX warning: True
X86/CrossCheck.lean: f_rwe in RO=False, d_rw in RO=False, nm odd=[('d_rw', 'D')]
A64/CrossCheck.lean: code seg checked=False, d_rw in segs=True, nm ty checked=False
```
