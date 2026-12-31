# Which (pubkey byte position, bit) pairs are never set in any valid vector key?
# A single-bit key-drop mutant (ignore bit b at position p) is caught by the exact verdict
# check (shrincs_tests.cpp L34) when some valid key sets the pair, and by the bit-7 flip
# loop (L50-54) only for bit 7 when some valid key has the bit clear. For b != 7 the loop
# never flips the bit, so such a mutant escapes exactly when no valid key sets the pair.
import json
d = json.load(open("/work/hs/src/test/data/shrincs_vectors.json"))
valid = [v for v in d if v["valid"]]
never_valid = [(p, b) for p in range(48) for b in range(8)
               if not any(bytes.fromhex(v["pubkey"])[p] >> b & 1 for v in valid)]
never_all = [(p, b) for p in range(48) for b in range(8)
             if not any(bytes.fromhex(v["pubkey"])[p] >> b & 1 for v in d)]
print("never set in any of the 31 valid keys:", never_valid)
print("never set in any of the 44 keys (valid + invalid):", never_all)
print("escape pairs for single-bit key-drop mutants (b != 7):",
      [(p, b) for (p, b) in never_valid if b != 7])
b7_clear = [p for p in range(48)
            if not any(bytes.fromhex(v["pubkey"])[p] >> 7 & 1 for v in valid)]
print("bit-7 clear in all valid keys (0x80 loop catches drop-7 there):", b7_clear)
