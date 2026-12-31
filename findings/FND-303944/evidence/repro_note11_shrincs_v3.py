#!/usr/bin/env python3
"""Standalone witness for notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py keygen width validation."""
import importlib.util
import pathlib
import sys

def load_module(repo_root: pathlib.Path):
    target = repo_root / "notes/000011-bitcoin-upgrade/scripts/shrincs/shrincs.py"
    spec = importlib.util.spec_from_file_location("note11_shrincs", target)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod

def main() -> None:
    repo_root = pathlib.Path(sys.argv[1])
    mod = load_module(repo_root)
    print(f"python={sys.version.splitlines()[0]} byteorder={sys.byteorder}")

    seed = bytes(range(48))
    opt = b"\x00" * 16
    msg = b"shrincs-keygen-witness"
    ctx = b"ctx"

    # Control: documented 2-byte ordinary bytes structure yields 82B seckey and 48B pubkey
    sk0, pk0 = mod.shrincs_keygen(seed, bytes([1, 1]))
    sig0 = mod.shrincs_sign(msg, ctx, sk0, 0, opt)
    assert len(sk0) == 82 and len(pk0) == 48 and len(sig0) == 548
    assert mod.shrincs_verify(msg, sig0, ctx, pk0) is True
    print(f"control_bytes: sk={len(sk0)} pk={len(pk0)} sig={len(sig0)} verify=True")

    # Undocumented wide-item view: 2 elements (itemsize=4, nbytes=8) passes unpacking and emits 88B seckey / 54B pubkey
    struct_raw = (1).to_bytes(4, sys.byteorder) + (1).to_bytes(4, sys.byteorder)
    struct_mv = memoryview(struct_raw).cast("I")
    assert len(struct_mv) == 2 and struct_mv.itemsize == 4 and struct_mv.nbytes == 8
    sk_bad, pk_bad = mod.shrincs_keygen(seed, struct_mv)
    assert isinstance(sk_bad, bytes) and isinstance(pk_bad, bytes)
    assert len(sk_bad) == 88 and len(pk_bad) == 54
    # Explicit source guard at line 525 rejects any pubkey with len(pubkey) != 48
    assert mod.shrincs_verify(msg, sig0, ctx, pk_bad) is False
    print(f"castI_structure: mv_len={len(struct_mv)} itemsize={struct_mv.itemsize} nbytes={struct_mv.nbytes} sk_bad={len(sk_bad)} pk_bad={len(pk_bad)} verify_rejected=True")

if __name__ == "__main__":
    main()
