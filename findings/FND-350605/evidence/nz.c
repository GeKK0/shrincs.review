/* libsecp521r1 5576d1da: p521_fe_normalizes_to_zero (field.h L113-116) and the backends' impl
 * (field_9x58_impl.h L139-157, field_21x25_impl.h L111-130), driven through every representation class the
 * VERIFY bounds allow (field_*_impl.h impl_verify: limb i < N-1 at most 2m*M, the top limb at most 2m*TOPM).
 * At magnitude m the largest value the bounds allow is exactly 2m*p, so the multiples of p are k*p, k = 0..2m.
 *
 * The oracle is a big-integer reduction written here (no library code): V is rebuilt from the limbs in 32-bit
 * words and folded by 2^521 == 1 (mod p). Each case also checks that r is unchanged (memcmp with a copy), that
 * the _var variant agrees, and, in a VERIFY build, that p521_fe_verify accepts the element at its magnitude.
 *
 * Usage: nz [mode] [arg]
 *   sweep [reps]   magnitude 0..32 x k = 0..2m x reps random spreads, plus the two greedy spreads, plus near misses
 *   rand  [count]  random magnitude, random value (a multiple of p in half the cases), random spread
 *   dump  [count]  like rand, printing "m limbs... verdict" lines for an outside oracle
 *   equal [count]  p521_fe_equal (field_impl.h L25-35) on a (magnitude 1) and a + k*p (+ d), b at magnitude <= 30
 *   equal31 [count] the same with b at magnitude 31, one past the bound p521_fe_equal checks (misuse)
 *   over           misuse: magnitudes 33..64 and limbs past the bounds, release semantics, verdict vs oracle
 * Every mode ends with "<mode>: N cases, F failures, verdict-hash H" (H covers the verdicts of the value
 * sequence only, which does not depend on the backend).
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include "field_impl.h"

#if P521_FE_N == 9
#  define W 58
#  define LT uint64_t
#else
#  define W 25
#  define LT uint32_t
#endif
#define TOPW (521 - W * (P521_FE_N - 1))
#define BW 24 /* 32-bit words of the big integers: 768 bits */
typedef struct { uint32_t w[BW]; } big;

static uint64_t s_val = 1, s_spr = 2;
static uint64_t rnd(uint64_t *s) { /* splitmix64 */
    uint64_t z = (*s += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL; z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
}
static void big_zero(big *a) { memset(a, 0, sizeof(*a)); }
static void big_add(big *r, const big *a) { uint64_t c = 0; int i; for (i = 0; i < BW; i++) { c += (uint64_t)r->w[i] + a->w[i]; r->w[i] = (uint32_t)c; c >>= 32; } }
static int big_cmp(const big *a, const big *b) { int i; for (i = BW - 1; i >= 0; i--) if (a->w[i] != b->w[i]) return a->w[i] < b->w[i] ? -1 : 1; return 0; }
static void big_sub(big *r, const big *a) { /* r -= a, r >= a */
    uint64_t b = 0; int i; for (i = 0; i < BW; i++) { uint64_t t = (uint64_t)r->w[i] - a->w[i] - b; r->w[i] = (uint32_t)t; b = (t >> 32) & 1; } }
static void big_shl_add(big *r, uint64_t v, int sh) { /* r += v << sh */
    big t; int i; big_zero(&t);
    for (i = 0; i < 64; i++) if ((v >> i) & 1) { int b = sh + i; t.w[b / 32] |= 1u << (b % 32); }
    big_add(r, &t);
}
static big P;
static void big_mul_small(big *r, const big *a, uint32_t k) { uint64_t c = 0; int i; for (i = 0; i < BW; i++) { c += (uint64_t)a->w[i] * k; r->w[i] = (uint32_t)c; c >>= 32; } }
static int big_bit(const big *a, int b) { return (a->w[b / 32] >> (b % 32)) & 1; }
/* oracle: a mod p == 0, by folding the bits above 521 onto the bottom */
static int oracle_zero(const big *a) {
    big x = *a;
    for (;;) {
        big lo, hi; int i; big_zero(&lo); big_zero(&hi);
        for (i = 0; i < BW * 32; i++) if (big_bit(&x, i)) { if (i < 521) lo.w[i / 32] |= 1u << (i % 32); else hi.w[(i - 521) / 32] |= 1u << ((i - 521) % 32); }
        big_add(&lo, &hi);
        x = lo;
        { big z; big_zero(&z); if (big_cmp(&hi, &z) == 0) break; }
    }
    { big z; big_zero(&z); return big_cmp(&x, &z) == 0 || big_cmp(&x, &P) == 0; }
}
static void limbs_value(big *r, const LT *n) { int i; big_zero(r); for (i = 0; i < P521_FE_N; i++) big_shl_add(r, (uint64_t)n[i], W * i); }
static uint64_t bound(int i, int m) { /* impl_verify's bound, capped at what the limb type holds */
    uint64_t lim = (uint64_t)(LT)~(LT)0, base = (i == P521_FE_N - 1 ? (uint64_t)P521_FE_TOPM : (uint64_t)P521_FE_M);
    uint64_t mm = (uint64_t)(2 * m);
    if (mm && base > lim / mm) return lim;
    return base * mm; }

/* canonical split: limbs 0..N-2 take W bits each, the top limb takes the rest (may exceed its bound) */
static void split(uint64_t *n, const big *v) {
    int i, b;
    for (i = 0; i < P521_FE_N; i++) {
        int lo = W * i, hi = (i == P521_FE_N - 1) ? BW * 32 : W * (i + 1);
        n[i] = 0; for (b = lo; b < hi && b - lo < 64; b++) if (big_bit(v, b)) n[i] |= 1ULL << (b - lo);
    }
}
/* move units down (limb i loses u, limb i-1 gains u << W; the value is unchanged) until every limb is within its
 * bound at magnitude m. mode 2: only what the bounds need (excess cascades down from the top); mode 1: then fill
 * every lower limb to its bound, bottom limbs first (greedy low); mode 0: then random moves. 0 if impossible. */
static uint64_t room_units(const uint64_t *n, int i, int m) { return n[i] >= bound(i, m) ? 0 : (bound(i, m) - n[i]) >> W; }
static int spread(uint64_t *n, int m, int mode) {
    int i, it;
    for (i = P521_FE_N - 1; i > 0; i--) {
        if (n[i] > bound(i, m)) {
            uint64_t u = n[i] - bound(i, m);
            if (u > (UINT64_MAX - n[i - 1]) >> W) return 0; /* would not fit a 64-bit limb: impossible */
            n[i] -= u; n[i - 1] += u << W;
        }
    }
    if (mode == 1) {
        for (it = 0; it < P521_FE_N; it++) for (i = 1; i < P521_FE_N; i++) { uint64_t u = room_units(n, i - 1, m); if (u > n[i]) u = n[i]; n[i] -= u; n[i - 1] += u << W; }
    } else if (mode == 0) {
        for (it = 0; it < 3 * P521_FE_N; it++) {
            uint64_t u; i = 1 + (int)(rnd(&s_spr) % (P521_FE_N - 1)); u = room_units(n, i - 1, m); if (u > n[i]) u = n[i];
            if (u) u = rnd(&s_spr) % (u + 1);
            n[i] -= u; n[i - 1] += u << W;
        }
    }
    for (i = 0; i < P521_FE_N; i++) if (n[i] > bound(i, m)) return 0;
    return 1;
}

static int dump_mode;
static long cases, fails; static uint64_t vhash = 1469598103934665603ULL;
static int one(const big *v, int m, int mode, int expect_known, int expect) {
    uint64_t n[P521_FE_N]; p521_fe a, c; int i, got, gotv, want; big chk;
    split(n, v);
    if (!spread(n, m, mode)) return -1;
    memset(&a, 0, sizeof(a));
    for (i = 0; i < P521_FE_N; i++) a.n[i] = (LT)n[i];
#ifdef VERIFY
    a.magnitude = m; a.normalized = 0;
    p521_fe_verify(&a); /* aborts on a representation outside the bounds */
#endif
    limbs_value(&chk, a.n);
    want = oracle_zero(&chk);
    c = a;
    got = p521_fe_normalizes_to_zero(&a);
    gotv = p521_fe_normalizes_to_zero_var(&a);
    cases++;
    if (big_cmp(&chk, v) != 0 || got != want || gotv != want || memcmp(&a, &c, sizeof(a)) != 0 || (expect_known && want != expect)) {
        fails++;
        if (fails <= 10) { printf("FAIL m=%d got=%d var=%d oracle=%d expect=%d limbs:", m, got, gotv, want, expect); for (i = 0; i < P521_FE_N; i++) printf(" %llx", (unsigned long long)n[i]); printf("\n"); }
    }
    vhash = (vhash ^ (uint64_t)(want * 2 + 1)) * 1099511628211ULL;
    if (dump_mode) { printf("%d", m); for (i = 0; i < P521_FE_N; i++) printf(" %llx", (unsigned long long)a.n[i]); printf(" %d\n", got); }
    return got;
}
static void random_big(big *r, uint64_t *s) { int i; big_zero(r); for (i = 0; i < 17; i++) r->w[i] = (uint32_t)rnd(s); r->w[16] &= 0x1ff; } /* < 2^521 */
static void big_mod_p(big *r) { while (big_cmp(r, &P) >= 0) big_sub(r, &P); }

int main(int argc, char **argv) {
    const char *mode = argc > 1 ? argv[1] : "sweep"; long arg = argc > 2 ? atol(argv[2]) : 0; int i;
    big_zero(&P); for (i = 0; i < 521; i++) P.w[i / 32] |= 1u << (i % 32);
    if (!strcmp(mode, "sweep")) {
        int m, k, md; long reps = arg ? arg : 64, near = 0, skipped = 0;
        for (m = 0; m <= 32; m++) for (k = 0; k <= 2 * m; k++) {
            big v; big_mul_small(&v, &P, (uint32_t)k);
            for (md = 0; md < 3; md++) { long r, nr = md == 0 ? reps : 1; for (r = 0; r < nr; r++) if (one(&v, m, md, 1, 1) < 0) skipped++; }
            { /* near misses: k*p +- d for d = 1, 2^j (j < 521), random; expect 0 */
                int j; big d, w;
                for (j = -1; j < 521; j += (j < 70 ? 1 : 9)) {
                    big_zero(&d); if (j < 0) d.w[0] = 1; else d.w[j / 32] |= 1u << (j % 32);
                    w = v; big_add(&w, &d); if (one(&w, m, 0, 1, 0) >= 0) near++;
                    if (big_cmp(&v, &d) > 0) { w = v; big_sub(&w, &d); if (one(&w, m, 0, 1, 0) >= 0) near++; }
                }
            }
        }
        printf("sweep: magnitudes 0..32, k*p for k = 0..2m, %ld random spreads + greedy-low + minimal each, %ld near misses (k*p +- 1, +- 2^j); %ld spreads impossible within the bounds\n", reps, near, skipped);
    } else if (!strcmp(mode, "rand") || !strcmp(mode, "dump")) {
        long cnt = arg ? arg : 1000000, c; int dump = !strcmp(mode, "dump");
        for (c = 0; c < cnt; c++) {
            int m = 1 + (int)(rnd(&s_val) % 32); big v, x; uint32_t k = (uint32_t)(rnd(&s_val) % (2 * m + 1));
            big_mul_small(&v, &P, k);
            if (rnd(&s_val) & 1) { random_big(&x, &s_val); big_mod_p(&x); big_add(&v, &x); if (big_cmp(&v, &P) > 0) { big t; big_mul_small(&t, &P, 2 * m); if (big_cmp(&v, &t) > 0) big_sub(&v, &P); } }
            dump_mode = dump; one(&v, m, (int)(rnd(&s_spr) % 3), 0, 0);
        }
        if (dump) return 0;
        printf("rand: random magnitude 1..32, k*p plus a random residue in half the cases, random spread mode\n");
    } else if (!strcmp(mode, "equal") || !strcmp(mode, "equal31")) {
        long cnt = arg ? arg : 100000, c, eq = 0; int maxm = !strcmp(mode, "equal") ? 30 : 31; /* VERIFY_MAGNITUDE(b, 30), field_impl.h L30 */
        for (c = 0; c < cnt; c++) {
            big x, v, t; p521_fe a, b, ac, bc; uint64_t n[P521_FE_N]; int m = maxm == 30 ? 1 + (int)(rnd(&s_val) % 30) : 31, k = (int)(rnd(&s_val) % (2 * m)), d = (int)(rnd(&s_val) % 3), ok, want;
            random_big(&x, &s_val); big_mod_p(&x);
            memset(&a, 0, sizeof(a)); split(n, &x); for (i = 0; i < P521_FE_N; i++) a.n[i] = (LT)n[i];
#ifdef VERIFY
            a.magnitude = 1; a.normalized = 1;
#endif
            big_mul_small(&v, &P, (uint32_t)k); big_add(&v, &x); if (d == 1) { big_zero(&t); t.w[0] = 1; big_add(&v, &t); } if (d == 2) { big_zero(&t); t.w[rnd(&s_val) % 16] = 1u << (rnd(&s_val) % 32); big_add(&v, &t); }
            split(n, &v); if (!spread(n, m, (int)(rnd(&s_spr) % 3))) continue;
            memset(&b, 0, sizeof(b)); for (i = 0; i < P521_FE_N; i++) b.n[i] = (LT)n[i];
#ifdef VERIFY
            b.magnitude = m; b.normalized = 0;
#endif
            ac = a; bc = b; ok = p521_fe_equal(&a, &b); want = (d == 0); cases++;
            if (ok != want || memcmp(&a, &ac, sizeof(a)) || memcmp(&b, &bc, sizeof(b))) { fails++; if (fails <= 10) printf("FAIL equal m=%d k=%d d=%d got=%d\n", m, k, d, ok); }
            eq += ok; vhash = (vhash ^ (uint64_t)(want * 2 + 1)) * 1099511628211ULL;
        }
        printf("equal: a reduced (magnitude 1), b = a + k*p (k < 2m) plus 0, 1 or a random 2^j, b at magnitude %s: %ld equal\n", maxm == 30 ? "1..30 (the bound p521_fe_equal checks, field_impl.h L30)" : "31 (one past that bound: misuse)", eq);
    } else if (!strcmp(mode, "verify33")) {
#ifdef VERIFY
        p521_fe a; memset(&a, 0, sizeof(a)); a.magnitude = 33; a.normalized = 0;
        printf("verify33: calling p521_fe_normalizes_to_zero on a zero element marked magnitude 33 (must abort)\n"); fflush(stdout);
        p521_fe_normalizes_to_zero(&a);
        printf("verify33: returned (no abort)\n"); return 1;
#else
        printf("verify33: needs a VERIFY build\n"); return 1;
#endif
    } else if (!strcmp(mode, "over")) {
        /* outside the contract (release semantics; a VERIFY build aborts in p521_fe_verify before this) */
        int m, k; long wrong = 0, first_m = -1, unfit = 0;
        for (m = 33; m <= 64; m++) for (k = 0; k <= 2 * m; k++) {
            big v; uint64_t n[P521_FE_N]; p521_fe a; int g, w; big chk; big_mul_small(&v, &P, (uint32_t)k);
            split(n, &v); if (!spread(n, m, 1)) { unfit++; continue; }
            memset(&a, 0, sizeof(a)); for (i = 0; i < P521_FE_N; i++) a.n[i] = (LT)n[i];
            limbs_value(&chk, a.n); w = oracle_zero(&chk); g = p521_fe_impl_normalizes_to_zero(&a); cases++;
            if (g != w) { wrong++; if (first_m < 0) { first_m = m; printf("first wrong verdict past the bound: magnitude %d, k=%d (value k*p), got %d\n", m, k, g); } }
        }
        printf("over: magnitudes 33..64 (outside field.h's [0, 32]), k*p greedy-low spreads, limbs capped at the limb type: %ld wrong verdicts (not counted as failures: outside the contract); %ld values do not fit the limb type at that magnitude\n", wrong, unfit);
    }
    printf("%s: %ld cases, %ld failures, verdict-hash %016llx\n", mode, cases, fails, (unsigned long long)vhash);
    return fails != 0;
}
