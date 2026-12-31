# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
"""Adds the missing positive rows to test/functional/feature_tapscript_c2.py (this work's proposal, not the pin):
OP_IF in a 0xc2 leaf with 0x01 (succeeds) and an empty argument (leaves an empty stack), and OP_NOTIF with an empty argument
(succeeds), 0x01 (leaves an empty stack) and 0x02 (not minimal). Usage: patch_test.py FILE"""
import sys
p = sys.argv[1]
s = open(p).read()
edits = [
    ('            ("minimalif", CScript([OP_IF, OP_1, OP_ENDIF])),\n',
     '            ("minimalif", CScript([OP_IF, OP_1, OP_ENDIF])),\n            ("minimalnotif", CScript([CScriptOp(0x64), OP_1, OP_ENDIF])),\n'),
    ('        self.utxos = self.fund(143)\n', '        self.utxos = self.fund(148)\n'),
    ('        self.attempt("minimalif", lambda tx, sp: [b"\\x02"], ERR_MINIMALIF, "OP_IF takes a minimal argument")\n',
     '        self.attempt("minimalif", lambda tx, sp: [b"\\x02"], ERR_MINIMALIF, "OP_IF takes a minimal argument")\n'
     '        self.attempt("minimalif", lambda tx, sp: [b"\\x01"], None, "OP_IF with 0x01 runs its branch")\n'
     '        self.attempt("minimalif", lambda tx, sp: [b""], "Stack size must be exactly one after execution", "OP_IF with an empty argument skips its branch")\n'
     '        self.attempt("minimalnotif", lambda tx, sp: [b""], None, "OP_NOTIF with an empty argument runs its branch")\n'
     '        self.attempt("minimalnotif", lambda tx, sp: [b"\\x01"], "Stack size must be exactly one after execution", "OP_NOTIF with 0x01 skips its branch")\n'
     '        self.attempt("minimalnotif", lambda tx, sp: [b"\\x02"], ERR_MINIMALIF, "OP_NOTIF takes a minimal argument")\n'),
]
for old, new in edits:
    assert s.count(old) == 1, old
    s = s.replace(old, new)
open(p, "w").write(s)
print("patched", p)
