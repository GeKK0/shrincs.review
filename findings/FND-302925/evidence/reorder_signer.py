#!/usr/bin/env python3
"""Turns the signer's Store-then-Sign into Sign-then-Store, keeping the signature bytes and the
final counter identical wherever nothing fails, and runs the tests against both.

Usage: python3 reorder_signer.py <checkout of the pinned commit>"""
import subprocess, sys, shutil, os
# The first argument is a checkout of the pinned commit; default to the current directory.
ROOT = (sys.argv[1] if len(sys.argv) > 1 else '.').rstrip('/')
SRC = ROOT + '/src/shrincs/signer.rs'
OLD = '''        let counter = match &mut self.store {
            Some(store) => {
                if structure.leaf_count().is_none_or(|n| n > self.max_leaves)
                    && store
                        .state(&self.public_key)
                        .map_err(SignError::State)?
                        .is_some_and(|state| state.usable_counter(structure).is_some())
                {
                    return Err(SignError::Shrincs(bdk_shrincs::Error::TreeTooLarge));
                }
                store
                    .reserve(&self.public_key, structure)
                    .map_err(SignError::State)?
            }
            None => None,
        };
        bdk_shrincs::sign_with_limit(
            message,
            TAPSCRIPT_CONTEXT,
            &self.secret_key,
            counter,
            None,
            self.max_leaves,
        )
        .map_err(SignError::Shrincs)
'''
NEW = '''        let counter = match &self.store {
            Some(store) => {
                if structure.leaf_count().is_none_or(|n| n > self.max_leaves)
                    && store
                        .state(&self.public_key)
                        .map_err(SignError::State)?
                        .is_some_and(|state| state.usable_counter(structure).is_some())
                {
                    return Err(SignError::Shrincs(bdk_shrincs::Error::TreeTooLarge));
                }
                store
                    .state(&self.public_key)
                    .map_err(SignError::State)?
                    .and_then(|state| state.usable_counter(structure))
            }
            None => None,
        };
        let signature = bdk_shrincs::sign_with_limit(
            message,
            TAPSCRIPT_CONTEXT,
            &self.secret_key,
            counter,
            None,
            self.max_leaves,
        )
        .map_err(SignError::Shrincs)?;
        if let Some(store) = &mut self.store {
            store
                .reserve(&self.public_key, structure)
                .map_err(SignError::State)?;
        }
        Ok(signature)
'''
TARGETS = ['--lib', '--test', 'shrincs', '--test', 'p2mr', '--test', 'p2mr_vectors']
def run(label):
    p = subprocess.run(['cargo','test','--offline'] + TARGETS,
                       cwd=ROOT, capture_output=True, text=True)
    out = p.stdout + p.stderr
    lines = [l for l in out.splitlines() if l.startswith('test result:') or ' FAILED' in l
             or l.startswith('error') or l.startswith('warning: unused')]
    print(f"--- {label}: exit {p.returncode}")
    for l in lines: print("   ", l)
    return p.returncode, out
if __name__ == '__main__':
    shutil.copy(SRC, SRC + '.orig')
    code0, out0 = run('baseline (Store-then-Sign, as pinned)')
    open('mut-baseline.log','w').write(out0)
    s = open(SRC).read()
    n = s.count(OLD)
    print(f"the pinned block occurs {n} time(s)")
    if n != 1:
        sys.exit("cannot apply the mutation")
    open(SRC,'w').write(s.replace(OLD, NEW))
    code1, out1 = run('M1 Sign-then-Store (reserve moved after sign_with_limit)')
    open('mut-m1.log','w').write(out1)
    shutil.copy(SRC + '.orig', SRC); os.remove(SRC + '.orig')
    code2, _ = run('restored')
    print()
    print("VERDICT:", "the mutant SURVIVES: no pinned test distinguishes Store-then-Sign from Sign-then-Store"
          if code1 == 0 else "the mutant is KILLED by a pinned test")
    print("exit codes: baseline", code0, "| M1", code1, "| restored", code2)
