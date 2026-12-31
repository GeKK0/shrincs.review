"""Recompute every blob hash of the pinned tree and compare it with the manifest.

The manifest in /work/baseline.md was written from the upstream commit's own tree listing.
This recomputes the git blob hash of every file in /work/pin and compares, so that the tree
the runs were made against is shown to be the commit's tree and nothing else. It is run
before the work and again at the end of it, and both runs are recorded here.
"""
import hashlib
import pathlib
import re
import sys


def main():
    man = {}
    for line in open('/work/baseline.md'):
        m = re.match(r'\s+"(.+)": "([0-9a-f]{40})",?$', line)
        if m:
            man[m.group(1)] = m.group(2)
    missing, bad = [], []
    for path, blob in sorted(man.items()):
        p = pathlib.Path('/work/pin', path)
        if not p.exists():
            missing.append(path)
            continue
        d = p.read_bytes()
        got = hashlib.sha1(b'blob %d\0' % len(d) + d).hexdigest()
        if got != blob:
            bad.append((path, blob, got))
    extra = []
    for p in pathlib.Path('/work/pin').rglob('*'):
        if p.is_file():
            rel = str(p.relative_to('/work/pin'))
            if rel not in man:
                extra.append(rel)
    print("  paths in the manifest            : %d" % len(man))
    print("  recomputed and matching          : %d" % (len(man) - len(bad) - len(missing)))
    print("  differing from the manifest      : %d" % len(bad))
    print("  named in the manifest but absent : %d" % len(missing))
    print("  present in the tree but not in the manifest: %d" % len(extra))
    for b in bad[:10]:
        print("    differs: %s manifest %s recomputed %s" % b)
    for e in extra[:10]:
        print("    extra: %s" % e)
    print("  %s" % ("VERIFIED: the tree is the commit's tree"
                    if not (bad or missing or extra) else "NOT VERIFIED"))
    return 1 if (bad or missing or extra) else 0


if __name__ == "__main__":
    sys.exit(main())
