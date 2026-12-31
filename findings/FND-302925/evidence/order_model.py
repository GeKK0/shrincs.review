"""Move 9: bounded check of the two orders as a model, over every small schedule.

Models src/shrincs/state.rs (KeyState::after, usable_counter, MemoryStateStore::reserve) and
src/shrincs/signer.rs sign_message, under the pinned order (reserve, then sign) and under the
mutant order (read, sign, then reserve), and enumerates every schedule of signing attempts with
each attempt's signing result and store result in {ok, err}, plus a stop between the two steps.
"""
import itertools

FXMSS_HEIGHT = 20
FXMSS_INDEX_BITS = 64

def leaf_position(shape, depth, ctr):
    if depth == 0: return None
    if shape == 'unbalanced':
        if ctr == depth: return (0, FXMSS_HEIGHT - depth)
        if ctr < depth: return (1, FXMSS_HEIGHT - 1 - ctr)
        return None
    if depth >= FXMSS_INDEX_BITS or ctr < (1 << depth): return (ctr, FXMSS_HEIGHT - depth)
    return None

def usable(state, shape, depth):
    return state[1] if state[0] == 'next' and leaf_position(shape, depth, state[1]) is not None else None

def after(ctr, shape, depth):
    n = ctr + 1
    if n <= 0xFFFF_FFFF_FFFF_FFFF and leaf_position(shape, depth, n) is not None: return ('next', n)
    return ('exhausted', None)

def reserve(state, shape, depth):
    """MemoryStateStore::reserve for a registered key. Returns (new_state, counter|None)."""
    c = usable(state, shape, depth)
    if c is None: return ('exhausted', None), None
    return after(c, shape, depth), c

def run(order, shape, depth, schedule):
    """schedule: list of (sign_ok, store_ok, stop_between), one entry per signing attempt.

    An attempt that is stopped between the two steps, or whose store call fails, models a crash or
    a store error; the caller then retries, so the next attempt runs against whatever state was
    persisted. Returns (counters that produced a signature, final state, events)."""
    state = ('next', 0)
    signed, events = [], []
    for sign_ok, store_ok, stop_between in schedule:
        if order == 'store-then-sign':
            if not store_ok:
                events.append('store error, nothing signed'); continue
            state, c = reserve(state, shape, depth)
            if stop_between:
                events.append('stopped after storing, before signing'); continue
            if sign_ok: signed.append(c)
            else: events.append('signing failed, counter already consumed')
        else:
            c = usable(state, shape, depth)
            if sign_ok: signed.append(c)
            else:
                # The mutant propagates the signing error with `?` before it reserves, so the
                # counter is not consumed and the next attempt takes the same one.
                events.append('signing failed, counter not yet consumed'); continue
            if stop_between:
                events.append('stopped after signing, before storing'); continue
            if not store_ok:
                events.append('store error after signing'); continue
            state, _ = reserve(state, shape, depth)
    return signed, state, events

cases = divergent = reuse_mutant = reuse_pinned = all_ok_total = 0
first_reuse = None
all_ok_same = 0
for shape, depth in [('unbalanced', d) for d in range(0, 4)] + [('balanced', d) for d in range(0, 4)]:
    for n in range(1, 4):
        for sched in itertools.product([(a, b, c) for a in (True, False) for b in (True, False) for c in (False, True)], repeat=n):
            cases += 1
            if all(s[0] and s[1] and not s[2] for s in sched): all_ok_total += 1
            a = run('store-then-sign', shape, depth, sched)
            b = run('sign-then-store', shape, depth, sched)
            if (a[0], a[1]) != (b[0], b[1]):
                divergent += 1
            else:
                if all(s[0] and s[1] and not s[2] for s in sched): all_ok_same += 1
            for label, (signed, _, _) in (('pinned', a), ('mutant', b)):
                used = [c for c in signed if c is not None]
                if len(used) != len(set(used)):
                    if label == 'mutant':
                        reuse_mutant += 1
                        if first_reuse is None: first_reuse = (shape, depth, sched, signed)
                    else: reuse_pinned += 1

print("=== move 9: the two orders as a model, over every small schedule ===")
print(f"structures: unbalanced and balanced of depth 0 to 3; up to 3 signing attempts each")
print(f"schedules enumerated: {cases}")
print(f"  schedules where the two orders differ in the counters signed or the final state: {divergent}")
print(f"  schedules where every step succeeds and nothing stops between: {all_ok_total}, and the two orders")
print(f"    agree on {all_ok_same} of those {all_ok_total},")
print(f"    and that is the only kind of schedule the pinned tests create")
print(f"  schedules in which the same counter signs twice: pinned order {reuse_pinned}, mutant order {reuse_mutant}")
if first_reuse:
    shape, depth, sched, signed = first_reuse
    print(f"  smallest counter reuse under the mutant order: {shape} depth {depth}, schedule {sched}, counters signed {signed}")
print()
print("reading: the orders are observationally identical on the all-success schedules, which is why a test")
print("suite that only drives those cannot distinguish them; they differ exactly when a signing attempt")
print("fails, when the store fails, or when the process stops between the two steps, and only the mutant")
print("order can sign twice with one counter - the condition the module doc of state.rs calls out as")
print("letting anyone who sees both signatures forge more.")
