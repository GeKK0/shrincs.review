#!/usr/bin/env python3
"""Own analysis script (A7): census of pq_script_assets.json for the cleanstack
vector question. Reads only the local pinned JSON as data. No upstream code run."""
import json, sys, collections

CLEANSTACK = "Stack size must be exactly one after execution"

def prevout_script(prev_hex):
    b = bytes.fromhex(prev_hex)
    n = b[8]
    if n < 0xfd:
        off, sl = 9, n
    elif n == 0xfd:
        off, sl = 11, int.from_bytes(b[9:11], 'little')
    elif n == 0xfe:
        off, sl = 13, int.from_bytes(b[9:13], 'little')
    else:
        off, sl = 17, int.from_bytes(b[9:17], 'little')
    return b[off:off+sl]

def classify(row):
    spend = row.get('success') if 'success' in row else row.get('failure')
    w = [bytes.fromhex(x) for x in spend['witness']]
    spk = prevout_script(row['prevouts'][row['index']])
    witver = 'P2TR' if spk[0] == 0x51 else ('P2MR' if spk[0] == 0x52 else hex(spk[0]))
    annex = False
    ww = w[:]
    if len(ww) >= 2 and ww[-1] and ww[-1][0] == 0x50 and len(ww) > 2:
        annex = True
        ww = ww[:-1]
    ctrl = ww[-1] if len(ww) >= 2 else b''
    script = ww[-2] if len(ww) >= 2 else b''
    init = ww[:-2] if len(ww) >= 2 else []
    leafver = (ctrl[0] & 0xfe) if ctrl else None
    return {
        'w': w, 'ww': ww, 'witver': witver, 'annex': annex,
        'ctrl': ctrl, 'script': script, 'init': init,
        'leafver': leafver, 'success': 'success' in row,
        'error': row.get('error'), 'comment': row.get('comment'),
        'requires': row.get('requires'), 'flags': row.get('flags'),
    }

def main(path):
    rows = json.load(open(path))
    info = [classify(r) for r in rows]
    print('file', path)
    print('total_rows', len(rows))
    print('success', sum(1 for r in rows if 'success' in r),
          'failure', sum(1 for r in rows if 'failure' in r))
    print('\nCensus by witness version and leaf version:')
    c = collections.Counter((x['witver'], x['leafver']) for x in info)
    for (wv, lv), n in sorted(c.items(), key=lambda kv: (str(kv[0][0]), -1 if kv[0][1] is None else kv[0][1])):
        print('  %-4s leaf=%s count=%d' % (wv, ('0x%02x' % lv) if lv is not None else 'none', n))

    cs = [(i, x) for i, x in enumerate(info) if x['error'] == CLEANSTACK]
    print('\nRows whose expected error is CLEANSTACK: count=%d' % len(cs))
    for i, x in cs:
        lens = collections.Counter(len(b) for b in x['init'])
        print('  row=%d witver=%s leafver=0x%02x control0=0x%02x init_items=%d init_sizes=%s' % (
            i, x['witver'], x['leafver'], x['ctrl'][0] if x['ctrl'] else 0, len(x['init']),
            dict(sorted(lens.items()))))
        print('    script_hex=%s' % x['script'].hex())
        print('    comment=%r' % x['comment'])
        print('    requires=%r' % x['requires'])
        # For a single-key CHECKSIG leaf with init = [k-1 leftovers..., sig],
        # pushing key then CHECKSIG consumes one sig and one key and pushes one
        # bool, leaving len(init) items.
        if x['script'][-1:] == b'\xac' and x['script'][0] == 0x20:
            print('    final_stack_size_if_sig_valid=%d (init_items - sig + bool)' % len(x['init']))

    c2 = [(i, x) for i, x in enumerate(info) if x['leafver'] == 0xc2]
    print('\nLeaf version 0xc2 rows: total=%d' % len(c2))
    print('  by witness version:', dict(collections.Counter(x['witver'] for _, x in c2)))
    print('  by result:', dict(collections.Counter('success' if x['success'] else 'failure' for _, x in c2)))
    print('  expected error histogram:')
    ec = collections.Counter(x['error'] for _, x in c2)
    for e, n in ec.most_common():
        print('    %3d %s' % (n, e))
    print('  leaf-0xc2 rows expecting CLEANSTACK:', sum(1 for _, x in c2 if x['error'] == CLEANSTACK))
    p2mr_c2 = [(i, x) for i, x in c2 if x['witver'] == 'P2MR']
    print('\nP2MR leaf version 0xc2 rows: count=%d' % len(p2mr_c2))
    for i, x in p2mr_c2:
        print('  row=%d result=%s error=%r init_items=%d script_hex=%s comment=%r' % (
            i, 'success' if x['success'] else 'failure', x['error'], len(x['init']),
            x['script'].hex(), x['comment']))
    p2tr_c2_errors = collections.Counter(x['error'] for i, x in c2 if x['witver'] == 'P2TR')
    print('\nP2TR leaf version 0xc2 error histogram:')
    for e, n in sorted(p2tr_c2_errors.items(), key=lambda kv: (-kv[1], str(kv[0]))):
        print('  %3d %s' % (n, e))

    # Rows that can leave a final stack >1 with a successful EvalScript are
    # those with success result or EVAL_FALSE (the only post-execution error
    # other than CLEANSTACK). Show their witness/script properties.
    post = [(i, x) for i, x in enumerate(info)
            if x['leafver'] == 0xc2 and (x['success'] or x['error'] == 'Script evaluated without error but finished with a false/empty top stack element')]
    print('\nLeaf-0xc2 rows with post-execution outcome (success or EVAL_FALSE): count=%d' % len(post))
    print('  EVAL_FALSE rows:', [i for i, x in post if x['error'] is not None])
    op_success = [i for i, x in post if x['success'] and len(x['script']) == 1 and (0x50 <= x['script'][0] <= 0x61 or 0xbb <= x['script'][0] <= 0xfe)]
    inactive = [i for i, x in c2 if x['success'] and 'TAPSCRIPT_C2' not in (x['flags'] or '')]
    print('  OP_SUCCESS rows (script is a single OP_SUCCESS opcode):', op_success)
    print('  inactive-flag success rows (flags omit TAPSCRIPT_C2):', inactive)
    executed_success = [i for i, x in c2 if x['success'] and 'TAPSCRIPT_C2' in (x['flags'] or '') and i not in op_success]
    print('  executed success rows expected to finish with one item: count=%d' % len(executed_success))

if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'scratch/w3_328688/pq_rest.json')
