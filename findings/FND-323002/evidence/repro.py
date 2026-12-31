#!/usr/bin/env python3
"""Verify MrTree::walk sibling-hash retention vs path-free root computation.

Targets SatoshiPortal/bdk-hashcover branch miniscript at commit
6db34cb14f8b40e9a9603f52b5036f554a472d39 (src/descriptor/mr.rs:
MR_MAX_DEPTH = 128 at L95, MrTree::height at L579-584, MrTree::walk at
L587-607, Mr::merkle_root at L1021).
"""

import hashlib

MR_MAX_DEPTH = 128
HASH_BYTES = 32


def build_chain(n: int):
    """Build a maximally unbalanced binary tree with n leaves (height n - 1)."""
    assert n >= 1
    tree = ("leaf", 0)
    for i in range(1, n):
        tree = ("branch", ("leaf", i), tree)
    return tree


def build_balanced(depth: int):
    """Build a full balanced binary tree of the given depth (2**depth leaves)."""
    if depth == 0:
        return ("leaf", 0)
    return ("branch", build_balanced(depth - 1), build_balanced(depth - 1))


def height(node) -> int:
    if node[0] == "leaf":
        return 0
    return 1 + max(height(node[1]), height(node[2]))


def leaf_hash(leaf_id: int) -> bytes:
    return hashlib.sha256(b"leaf:" + leaf_id.to_bytes(4, "big")).digest()


def branch_hash(left_h: bytes, right_h: bytes) -> bytes:
    a, b = (left_h, right_h) if left_h <= right_h else (right_h, left_h)
    return hashlib.sha256(b"branch:" + a + b).digest()


def walk_exact(node, leaves: list) -> bytes:
    """Mirror MrTree::walk (src/descriptor/mr.rs L587-607) tracking sibling vectors."""
    if node[0] == "leaf":
        leaves.append((node[1], []))
        return leaf_hash(node[1])
    start = len(leaves)
    left_h = walk_exact(node[1], leaves)
    mid = len(leaves)
    right_h = walk_exact(node[2], leaves)
    for i in range(start, mid):
        leaves[i][1].append(right_h)
    for i in range(mid, len(leaves)):
        leaves[i][1].append(left_h)
    return branch_hash(left_h, right_h)


def root_only(node) -> bytes:
    """Path-free control recursion computing the identical root with zero sibling retention."""
    if node[0] == "leaf":
        return leaf_hash(node[1])
    return branch_hash(root_only(node[1]), root_only(node[2]))


def main() -> None:
    print("=== Positive Witness: Maximally Unbalanced Chains (n = 1..129) ===")
    for n in range(1, MR_MAX_DEPTH + 2):
        tree = build_chain(n)
        h = height(tree)
        assert h == n - 1, f"expected height {n - 1}, got {h}"
        leaves = []
        root_walk = walk_exact(tree, leaves)
        root_ctrl = root_only(tree)
        assert root_walk == root_ctrl
        total_hashes = sum(len(branch) for _, branch in leaves)
        formula = n * (n + 1) // 2 - 1
        assert len(leaves) == n
        assert total_hashes == formula, f"n={n}: got {total_hashes}, expected {formula}"
        if n in (1, 2, 10, 64, 128, 129):
            print(
                f"  n={n:3d} (height={h:3d}): leaf_entries={len(leaves):3d}, "
                f"retained_sibling_hashes={total_hashes:5d} "
                f"({total_hashes * HASH_BYTES:6d} B payload), "
                f"path_free_retained=0"
            )

    max_n = MR_MAX_DEPTH + 1
    max_hashes = max_n * (max_n + 1) // 2 - 1
    assert max_hashes == 8384
    assert max_hashes * HASH_BYTES == 268288
    print(
        f"Verified exact formula n(n+1)/2 - 1 across all {max_n} valid chain sizes "
        f"(height 0..={MR_MAX_DEPTH}); peak = {max_hashes} hashes ({max_hashes * HASH_BYTES} bytes)."
    )

    print("\n=== Clean Controls: Balanced Trees (depth = 0..10) ===")
    for d in range(0, 11):
        tree = build_balanced(d)
        assert height(tree) == d
        leaves = []
        root_walk = walk_exact(tree, leaves)
        root_ctrl = root_only(tree)
        assert root_walk == root_ctrl
        n = 1 << d
        total_hashes = sum(len(branch) for _, branch in leaves)
        assert len(leaves) == n
        assert total_hashes == n * d
        if d in (0, 1, 4, 8, 10):
            print(
                f"  depth={d:2d} (n={n:4d}): retained_sibling_hashes={total_hashes:5d} "
                f"(== 2^d * d), path_free_retained=0, roots_match=True"
            )
    print("PASS: all unbalanced witnesses and balanced/path-free controls verified.")


if __name__ == "__main__":
    main()
