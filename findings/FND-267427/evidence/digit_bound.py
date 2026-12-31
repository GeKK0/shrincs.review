#!/usr/bin/env python3
"""TASK-977946 (LEAD-auto-GRV-170978-2): does hashsig.cpp's encode stay inside
digit[MAXL] and y[5]?

My own model of the index arithmetic of encode() (hashsig.cpp L193-200) and of
main()'s parameter check (L450-452), written from the pinned text, which is read
here as data.  It compiles and runs none of the pinned C++: that needs a
no-network container (F2, F3) and none could be created during this lease.

Pinned facts the model encodes, each with its line:
  L109  const int MAXL = 72, MAXK = 40;
  L194  int n = SUM ? L : 128 / LOGW;
  L195  if (x[3] & ((1u << (128 - n * LOGW)) - 1)) return false;
  L196  u32 y[5] = {x[0], x[1], x[2], x[3], 0};
  L197  for (int i = 0; i < n; i++) total += digit[i] = bits(y, i * LOGW, LOGW);
  L198  for (int i = L - 1, c = n * (W - 1) - total; i >= n; i--, c >>= LOGW) digit[i] = c & (W - 1);
  L145  bits(const u32 *x, int at, int n)  // reads one word beyond the last bit
  L207  int digit[MAXL], zero[MAXL] = {};            (wots_sign)
  L425  int digit[MAXL], top[MAXL];                  (verify)
  L451  LOGW = lg(W)                                  lg(x) = 31 - clz(x)
  L452  assert(L <= MAXL && K <= MAXK && H - layer_height(0) <= 64);
"""
import sys

MAXL, MAXK = 72, 40


def lg(x):
    return x.bit_length() - 1 if x > 0 else None     # 31 - __builtin_clz(x)


def harness_accepts(h, d, w, l, s, k, t, m):
    """main()'s only parameter check, L452 (layer_height(0) = (h + d - 1) / d)."""
    return l <= MAXL and k <= MAXK and h - (h + d - 1) // d <= 64


def encode_writes(w, l, s):
    """The highest index encode() writes, and the widest bits() reach, for these
    parameters.  Returns (n, highest_digit_index, highest_y_word_touched)."""
    logw = lg(w)
    if logw is None or logw == 0:
        return None                                   # 128 / 0 at L194
    n = l if s else 128 // logw
    hi = max([i for i in range(n)] + [i for i in range(n, l)], default=-1)
    last_bit = (n - 1) * logw + logw - 1 if n else 0   # last bit bits() reads
    y_word = last_bit // 32 + 1                        # "one word beyond"
    return n, hi, y_word


def main():
    print("A. the parameter sets hashsig_test.py ships (SETS, L25-39)")
    sets = [(45, 5, 16, 35, 0, 10, 81920, 0), (20, 2, 16, 35, 0, 12, 98304, 0),
            (63, 7, 16, 35, 0, 14, 57344, 0), (44, 4, 16, 32, 240, 8, 524288, 97),
            (41, 5, 32, 24, 386, 11, 81920, 111), (32, 4, 64, 21, 820, 11, 61440, 106),
            (24, 3, 64, 20, 655, 10, 73728, 97), (68, 17, 16, 35, 0, 33, 2112, 0),
            (66, 22, 16, 35, 0, 32, 2048, 0), (20, 4, 16, 32, 240, 14, 5000, 112),
            (12, 3, 16, 32, 240, 40, 1000, 160), (20, 5, 16, 32, 240, 14, 2000, 90),
            (12, 2, 128, 17, 1252, 8, 5000, 70), (57, 8, 4, 68, 0, 10, 1280, 0),
            (22, 4, 256, 18, 0, 9, 4608, 0)]
    worst = 0
    for p in sets:
        h, d, w, l, s, k, t, m = p
        r = encode_writes(w, l, s)
        n, hi, yw = r
        worst = max(worst, hi)
        flag = "" if hi < MAXL and yw <= 5 else "  OUT OF BOUNDS"
        print(f"   w={w:4} l={l:3} sum={s:5} -> LOGW={lg(w)} n={n:4} "
              f"highest digit index {hi:4} (limit {MAXL - 1})  y word {yw} (limit 5){flag}")
    print(f"   every shipped set stays inside digit[{MAXL}]; the highest index any reaches is {worst}")

    print("\nB. parameter sets the harness accepts at L452 but encode does not fit")
    print(f"{'w':>5}{'l':>5}{'sum':>5}{'LOGW':>6}{'n':>6}{'high idx':>10}{'y word':>8}  verdict")
    bad = 0
    for w in (1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 65536):
        l, s, h, d, k, t, m = 68, 0, 57, 8, 10, 1280, 0
        if not harness_accepts(h, d, w, l, s, k, t, m):
            print(f"{w:>5}{l:>5}{s:>5}   harness rejects, skipped")
            continue
        r = encode_writes(w, l, s)
        if r is None:
            print(f"{w:>5}{l:>5}{s:>5}{lg(w) if lg(w) is not None else -1:>6}"
                  f"{'-':>6}{'-':>10}{'-':>8}  DIVIDES BY ZERO at L194")
            bad += 1
            continue
        n, hi, yw = r
        ok = hi < MAXL and yw <= 5
        if not ok:
            bad += 1
        print(f"{w:>5}{l:>5}{s:>5}{lg(w):>6}{n:>6}{hi:>10}{yw:>8}  "
              f"{'inside both buffers' if ok else 'WRITES PAST digit[' + str(MAXL) + ']'}")
    print(f"   {bad} of the accepted sets do not fit")

    print("\nC. the shift at L195 for each width, 1u << (128 - n*LOGW)")
    for w in (2, 4, 8, 16, 32, 64, 128, 256):
        logw = lg(w)
        n = 128 // logw
        sh = 128 - n * logw
        print(f"   w={w:4} LOGW={logw:2} n={n:4} shift {sh:3}"
              f"{'  (>= 32: undefined)' if sh >= 32 else ''}")

    print("\nD. where the overflowing writes land")
    logw, l = lg(2), 68
    n = 128 // logw
    print(f"   at w=2: n = 128 / {logw} = {n}, so L197 writes digit[0..{n - 1}]")
    print(f"   digit is int[{MAXL}] at hashsig.cpp:207 (wots_sign) and :425 (verify)")
    print(f"   indices {MAXL}..{n - 1} are past the end: {n - MAXL} ints, "
          f"{(n - MAXL) * 4} bytes, written on those two stacks")
    print(f"   L198's loop runs from l-1={l - 1} down to n={n}: empty here, since {l - 1} < {n}")
    print(f"   bits() reaches y word {(n - 1) * logw // 32 + 1}, inside y[5], so y is not the problem")

    print("\nresult: the answer to the question is no for digit[] and yes for y[5]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
