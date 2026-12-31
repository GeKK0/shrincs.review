#!/usr/bin/env python3
"""Standalone stdlib control-flow verification for bdk-hashcover miniscript
BIP 389 duplicate index handling, fmt_derivation_paths collapse in
MrTreeNode::try_concrete (mr.rs:831-840), and DerivPaths::new unequal-length
formatting behavior (silent truncation vs OOB panics).

Target commit:
- SatoshiPortal/bdk-hashcover (miniscript): 6db34cb14f8b40e9a9603f52b5036f554a472d39

Verifies:
1. Positive witness 1: mr(pk_mr(xpub/<0;0;1>)) parses in parse_xkey_deriv
   (key.rs:800-902) into MultiXPub with 3 paths [[0], [0], [1]], collapses to
   xpub/0 in fmt_derivation_paths (key.rs:392-411) by dropping the distinct
   third path (/1), populates Mr.concrete = Some(MrTree) at path 0 via
   fork-added MrTreeNode::try_concrete (mr.rs:831-840), errors MultiKey on
   at_derivation_index(0) (key.rs:659-683, mod.rs:659-677), and expands to 3
   descriptors [xpub/0, xpub/0, xpub/1] in into_single_descriptors (mod.rs:869-922).
2. Control 1: distinct mr(pk_mr(xpub/<0;1;2>)) renders as xpub/<0;1;2> and
   returns None from MrTreeNode::try_concrete.
3. Control 2: wildcard mr(pk_mr(xpub/<0;0;1>/*)) renders as xpub/0/* (dropping
   the distinct third path (/1)) while try_concrete returns None due to wildcard.
4. Positive witness 2 (unequal DerivPaths orderings):
   - 2A: [2, 2, 1] followed by [2, 1] (lengths 3, 2) triggers OOB panic at
     &paths[1][2] (key.rs:397).
   - 2B: [2, 1] before [2, 2, 1] (lengths 2, 3) does NOT panic; it silently
     truncates paths[1]'s trailing /1 step to /2/<1;2>.
   - 2C: 3-path [[2, 2, 1], [2, 2, 0], [2, 1]] (lengths 3, 3, 2) passes L397
     and triggers OOB panic at p[2] (key.rs:400) on paths[2].
5. Control 3: fixed parser/constructor/formatter rejects duplicate indices,
   rejects unequal path lengths, and compares all paths[1..] against paths[0].
"""


def parse_xkey_deriv(key_deriv: str, reject_duplicates: bool = False):
    """Models src/descriptor/key.rs:800-902 (parse_xkey_deriv)."""
    parts = key_deriv.split("/")
    xkey = parts[0]
    wildcard = "None"
    multipath = False
    steps = []
    for p in parts[1:]:
        if wildcard == "None" and p == "*":
            wildcard = "Unhardened"
            continue
        if wildcard == "None" and p in ("*'", "*h"):
            wildcard = "Hardened"
            continue
        if wildcard != "None":
            raise ValueError("'*' may only appear as last element")
        if p.startswith("<") and p.endswith(">"):
            if multipath:
                raise ValueError("'<' may only appear once")
            multipath = True
            if len(p) < 5 or ";" not in p:
                raise ValueError("Invalid multi index step")
            indexes = [int(idx) for idx in p[1:-1].split(";")]
            if reject_duplicates and len(set(indexes)) != len(indexes):
                raise ValueError("Duplicate index in BIP 389 multipath step")
            steps.append(indexes)
        else:
            steps.append([int(p)])

    paths = []
    for index_list in steps:
        first = index_list[0]
        if not paths:
            paths.append([first])
        else:
            for path in paths:
                path.append(first)
        for i, idx in enumerate(index_list[1:]):
            paths.append(list(paths[0]))
            paths[i + 1][-1] = idx
    return xkey, paths, wildcard


def fmt_derivation_paths(paths, check_all_paths: bool = False):
    """Models src/descriptor/key.rs:395-411 (fmt_derivation_paths)."""
    out = []
    for i, child in enumerate(paths[0]):
        if check_all_paths:
            differs = len(paths) > 1 and any(p[i] != child for p in paths[1:])
        else:
            # key.rs:397: if paths.len() > 1 && child != &paths[1][i]
            differs = len(paths) > 1 and child != paths[1][i]
        if differs:
            # key.rs:399-400: for (j, p) in paths.iter().enumerate() { write!(f, "{}", p[i])?; }
            out.append("/<" + ";".join(str(p[i]) for p in paths) + ">")
        else:
            out.append(f"/{child}")
    return "".join(out)


def fmt_pk(kind, xkey, paths, wildcard, check_all_paths: bool = False):
    """Models Display for DescriptorPublicKey (src/descriptor/key.rs:270-303)."""
    if kind == "XPub":
        body = xkey + "".join(f"/{c}" for c in paths[0])
    elif kind == "MultiXPub":
        body = xkey + fmt_derivation_paths(paths, check_all_paths=check_all_paths)
    else:
        raise ValueError(kind)
    if wildcard == "Unhardened":
        body += "/*"
    elif wildcard == "Hardened":
        body += "/*h"
    return body


def parse_descriptor_public_key(s: str, reject_duplicates: bool = False):
    """Models DescriptorPublicKey::from_str (src/descriptor/key.rs:416-443)."""
    xkey, paths, wildcard = parse_xkey_deriv(s, reject_duplicates=reject_duplicates)
    if len(paths) > 1:
        return ("MultiXPub", xkey, paths, wildcard)
    return ("XPub", xkey, paths if paths else [[]], wildcard)


def at_derivation_index(pk, idx: int):
    """Models DescriptorPublicKey::at_derivation_index (src/descriptor/key.rs:659-683)
    invoked by Descriptor::at_derivation_index (src/descriptor/mod.rs:659-677)."""
    if pk[0] == "MultiXPub":
        return ("Err", "ConversionError::MultiKey")
    if pk[3] == "Hardened":
        return ("Err", "ConversionError::HardenedChild")
    new_path = pk[2][0] + ([idx] if pk[3] == "Unhardened" else [])
    return ("Ok", (pk[0], pk[1], [new_path], "None"))


def definite_from_str(s: str):
    """Models DefiniteDescriptorKey::from_str (src/descriptor/key.rs:1063-1101)."""
    kind, xkey, paths, wildcard = parse_descriptor_public_key(s)
    if wildcard != "None" or kind == "MultiXPub":
        return None
    return (kind, xkey, paths, wildcard)


def try_concrete_single_leaf(pk, check_all_paths: bool = False):
    """Models fork-added MrTreeNode::try_concrete (src/descriptor/mr.rs:831-840)."""
    rendered = fmt_pk(*pk, check_all_paths=check_all_paths)
    return definite_from_str(rendered), rendered


def deriv_paths_new(paths, validate_equal_len: bool = False):
    """Models DerivPaths::new (src/descriptor/key.rs:78-84)."""
    if not paths:
        return None
    if validate_equal_len:
        expected = len(paths[0])
        if any(len(p) != expected for p in paths[1:]):
            return None
    return paths


def main():
    xpub = "xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8"

    # Witness 1: mr(pk_mr(xpub/<0;0;1>)) -> MrTreeNode::try_concrete collapse
    pk = parse_descriptor_public_key(f"{xpub}/<0;0;1>")
    assert pk[0] == "MultiXPub" and pk[2] == [[0], [0], [1]] and pk[3] == "None"
    definite, rendered = try_concrete_single_leaf(pk)
    assert rendered == f"{xpub}/0"
    assert definite == ("XPub", xpub, [[0]], "None")
    assert at_derivation_index(pk, 0) == ("Err", "ConversionError::MultiKey")
    single_keys = [("XPub", xpub, [p], pk[3]) for p in pk[2]]
    assert len(single_keys) == 3
    print("WITNESS 1 (<0;0;1> in mr() -> MrTreeNode::try_concrete):")
    print(f"  parsed kind={pk[0]}, paths={pk[2]}, is_multipath=True")
    print(f"  Display (pk.to_string()) = {rendered} (drops distinct third path /1)")
    print(f"  MrTreeNode::try_concrete -> Some({definite[0]} path={definite[2][0]})")
    print(f"  at_derivation_index(0) -> {at_derivation_index(pk, 0)}")
    print(f"  into_single_descriptors count = {len(single_keys)}, paths = {[k[2][0] for k in single_keys]}")

    # Control 1: distinct BIP 389 indices mr(pk_mr(xpub/<0;1;2>))
    pk_ok = parse_descriptor_public_key(f"{xpub}/<0;1;2>")
    definite_ok, rendered_ok = try_concrete_single_leaf(pk_ok)
    assert rendered_ok == f"{xpub}/<0;1;2>"
    assert definite_ok is None
    print("CONTROL 1 (<0;1;2> in mr()):")
    print(f"  Display = {rendered_ok}")
    print(f"  MrTreeNode::try_concrete -> {definite_ok}")

    # Control 2: wildcard mr(pk_mr(xpub/<0;0;1>/*))
    pk_wc = parse_descriptor_public_key(f"{xpub}/<0;0;1>/*")
    definite_wc, rendered_wc = try_concrete_single_leaf(pk_wc)
    assert rendered_wc == f"{xpub}/0/*"
    assert definite_wc is None
    print("CONTROL 2 (wildcard <0;0;1>/* in mr()):")
    print(f"  Display = {rendered_wc} (distinct third path /1 still dropped)")
    print(f"  MrTreeNode::try_concrete -> {definite_wc} (blocked by wildcard)")

    # Witness 2A: [[2, 2, 1], [2, 1]] ([2, 2, 1] followed by [2, 1]) -> OOB panic at &paths[1][2] (key.rs:397)
    dp_3_2 = deriv_paths_new([[2, 2, 1], [2, 1]], validate_equal_len=False)
    assert dp_3_2 is not None
    try:
        fmt_derivation_paths(dp_3_2)
        raise AssertionError("expected IndexError for [[2, 2, 1], [2, 1]]")
    except IndexError as exc:
        print(f"WITNESS 2A (DerivPaths [[2, 2, 1], [2, 1]]): OOB panic at paths[1][2] (key.rs:397) ({exc})")

    # Witness 2B: [[2, 1], [2, 2, 1]] ([2, 1] before [2, 2, 1]) -> NO panic, silent truncation to /2/<1;2>
    dp_2_3 = deriv_paths_new([[2, 1], [2, 2, 1]], validate_equal_len=False)
    assert dp_2_3 is not None
    truncated = fmt_derivation_paths(dp_2_3)
    assert truncated == "/2/<1;2>"
    print(f"WITNESS 2B (DerivPaths [[2, 1], [2, 2, 1]]): NO panic; silent truncation to {truncated} (drops trailing /1)")

    # Witness 2C: [[2, 2, 1], [2, 2, 0], [2, 1]] -> passes L397, OOB panic at p[2] (key.rs:400)
    dp_3_3_2 = deriv_paths_new([[2, 2, 1], [2, 2, 0], [2, 1]], validate_equal_len=False)
    assert dp_3_3_2 is not None
    try:
        fmt_derivation_paths(dp_3_3_2)
        raise AssertionError("expected IndexError for [[2, 2, 1], [2, 2, 0], [2, 1]]")
    except IndexError as exc:
        print(f"WITNESS 2C (DerivPaths [[2, 2, 1], [2, 2, 0], [2, 1]]): OOB panic at p[2] (key.rs:400) ({exc})")

    # Control 3: Remediation checks
    try:
        parse_descriptor_public_key(f"{xpub}/<0;0;1>", reject_duplicates=True)
        raise AssertionError("expected ValueError")
    except ValueError as exc:
        print(f"CONTROL 3A (fixed parser rejects <0;0;1>): {exc}")

    fixed_def, fixed_rend = try_concrete_single_leaf(pk, check_all_paths=True)
    assert fixed_rend == f"{xpub}/<0;0;1>" and fixed_def is None
    assert deriv_paths_new([[2, 2, 1], [2, 1]], validate_equal_len=True) is None
    assert deriv_paths_new([[2, 1], [2, 2, 1]], validate_equal_len=True) is None
    assert deriv_paths_new([[2, 2, 1], [2, 2, 0], [2, 1]], validate_equal_len=True) is None
    print(f"CONTROL 3B (fixed formatter & DerivPaths::new): Display={fixed_rend}, try_concrete={fixed_def}, unequal=None")
    print("ALL CHECKS PASSED.")


if __name__ == "__main__":
    main()
