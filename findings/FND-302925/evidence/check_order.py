#!/usr/bin/env python3
"""Runs tests/shrincs_store_order.rs against the signer as it stands and against a signer whose
reservation is moved after the signing call, to show which tests hold the order in place.

Usage: python3 check_order.py <checkout of the commit> <path to shrincs_store_order.rs>
"""
import os
import shutil
import subprocess
import sys

ROOT = (sys.argv[1] if len(sys.argv) > 1 else '.').rstrip('/')
TEST = sys.argv[2] if len(sys.argv) > 2 else 'shrincs_store_order.rs'
SRC = ROOT + '/src/shrincs/signer.rs'
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from reorder_signer import OLD, NEW  # the same reordering

def run(label):
    p = subprocess.run(['cargo', 'test', '--offline', '--test', 'shrincs_store_order'],
                       cwd=ROOT, capture_output=True, text=True)
    out = p.stdout + p.stderr
    print(f"--- {label}: exit {p.returncode}")
    for l in out.splitlines():
        if l.startswith('test ') or l.startswith('test result:') or 'panicked' in l \
           or 'left:' in l or 'right:' in l or l.strip().startswith('the '):
            print("   ", l.strip()[:150])
    return p.returncode

shutil.copy(TEST, ROOT + '/tests/shrincs_store_order.rs')
shutil.copy(SRC, SRC + '.orig')
code0 = run('the three tests against the order as it stands')
s = open(SRC).read()
assert s.count(OLD) == 1, "cannot apply the reordering"
open(SRC, 'w').write(s.replace(OLD, NEW))
code1 = run('the same three tests with the reservation moved after the signing call')
shutil.copy(SRC + '.orig', SRC)
os.remove(SRC + '.orig')
code2 = run('restored')
os.remove(ROOT + '/tests/shrincs_store_order.rs')
print()
print("VERDICT:", "the tests hold the order in place"
      if code0 == 0 and code1 != 0 and code2 == 0
      else f"inconclusive (as it stands {code0}, reordered {code1}, restored {code2})")
