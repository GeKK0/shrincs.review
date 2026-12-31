/* Paths: SRC is the pinned libsecp521r1 tree, OUT the output directory, TMP scratch. */
/* Probe of p521_ecmult_verify_antipa (p521/src/ecmult_impl.h L385 on) at the pinned libsecp521r1 tree.
 * p521_gej_double_var is wrapped to count calls and calls on a finite point; each result is compared with
 * v*R + (+-u)*P + w*G computed by the library's general p521_ecmult. Scalars: u and v at and around the
 * 2^261 bound the contract states (ecmult.h L17-18), w at and around 0, 2^261 and n-1. R and P are k*G.
 * Modes: limits (the boundary grid), fuzz N (random u, v < 2^261, random w), misuse (outside the contract:
 * u, v >= 2^261 up to 2^265 and beyond, v = 0, infinity R or P).
 * Build: cc -O1 [-DVERIFY] -I p521/include -I p521/src -I src antipa.c p521/src/precomputed_ecmult.c */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
#include "group_impl.h"

static long g_calls, g_finite;
static void counted_double(p521_gej *r, const p521_gej *a, p521_fe *rzr) {
    g_calls++;
    if (!p521_gej_is_infinity(a)) g_finite++;
    p521_gej_double_var(r, a, rzr);
}
#define p521_gej_double_var counted_double
#include "ecmult_impl.h"
#undef p521_gej_double_var

static uint64_t rs = 0x9e3779b97f4a7c15ULL;
static unsigned rnd8(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (unsigned)(rs & 255); }

/* scalar = 2^e + d (d in -3..3; e < 0 means just d), from big-endian 66 bytes; overflow reduces mod n */
static void sc_pow(p521_scalar *s, int e, int d) {
    unsigned char b[66]; int i, borrow;
    memset(b, 0, 66);
    if (e >= 0) b[65 - e / 8] = (unsigned char)(1u << (e % 8));
    if (d > 0) { int c = d; for (i = 65; i >= 0 && c; i--) { int t = b[i] + c; b[i] = (unsigned char)t; c = t >> 8; } }
    if (d < 0) { borrow = -d; for (i = 65; i >= 0 && borrow; i--) { int t = b[i] - borrow; borrow = t < 0; b[i] = (unsigned char)(t & 255); if (t < 0 && i == 65) borrow = 1; } }
    p521_scalar_set_b66(s, b, NULL);
}
static void sc_rand_bits(p521_scalar *s, int bits) {
    unsigned char b[66]; int i;
    for (i = 0; i < 66; i++) b[i] = (unsigned char)rnd8();
    for (i = 0; i < 66; i++) { int lo = (65 - i) * 8; if (lo >= bits) b[i] = 0; else if (lo + 8 > bits) b[i] &= (unsigned char)((1u << (bits - lo)) - 1); }
    p521_scalar_set_b66(s, b, NULL);
}
static int bitlen(const p521_scalar *s) { unsigned char b[66]; int i, j; p521_scalar_get_b66(b, s);
    for (i = 0; i < 66; i++) if (b[i]) { for (j = 7; j >= 0; j--) if (b[i] >> j & 1) return (65 - i) * 8 + j + 1; } return 0; }

static void mulg(p521_gej *r, const p521_scalar *k) { p521_gej inf; p521_scalar z; p521_gej_set_infinity(&inf); p521_scalar_set_int(&z, 0); p521_ecmult(r, &inf, &z, k); }

/* one case: returns 1 if it matches the reference; prints a line when it does not or when asked */
static long n_cases, n_bad, max_calls, max_finite;
static int one(const char *tag, const p521_ge *R, const p521_scalar *v, const p521_ge *P, const p521_scalar *u, int uneg, const p521_scalar *w, int show) {
    p521_gej got, a, b, ref; p521_ge g1, g2; p521_scalar un, zero; int ok; long calls, finite;
    g_calls = g_finite = 0;
    p521_ecmult_verify_antipa(&got, R, v, P, u, uneg, w);
    calls = g_calls; finite = g_finite; /* before the reference, whose p521_ecmult also doubles */
    p521_scalar_set_int(&zero, 0);
    p521_gej_set_ge(&a, R); p521_ecmult(&a, &a, v, w);
    un = *u; if (uneg) p521_scalar_negate(&un, u);
    p521_gej_set_ge(&b, P); p521_ecmult(&b, &b, &un, &zero);
    p521_gej_add_var(&ref, &a, &b, NULL);
    if (p521_gej_is_infinity(&ref) || p521_gej_is_infinity(&got)) ok = p521_gej_is_infinity(&ref) == p521_gej_is_infinity(&got);
    else { p521_ge_set_gej_var(&g1, &got); p521_ge_set_gej_var(&g2, &ref); ok = p521_ge_eq_var(&g1, &g2); }
    n_cases++; if (!ok) n_bad++;
    if (calls > max_calls) max_calls = calls;
    if (finite > max_finite) max_finite = finite;
    if (show || !ok) printf("  %s: bits(v)=%d bits(u)=%d bits(w)=%d calls=%ld finite=%ld %s\n", tag, bitlen(v), bitlen(u), bitlen(w), calls, finite, ok ? "match" : "DIFFERS");
    return ok;
}

int main(int argc, char **argv) {
    const char *mode = argc > 1 ? argv[1] : "limits";
    setvbuf(stdout, NULL, _IONBF, 0); /* keep every line if a VERIFY check aborts */
    p521_scalar k1, k2, u, v, w; p521_gej Rj, Pj; p521_ge R, P, inf;
    int eu, du, ev, dv, ew, dw;
    p521_scalar_set_int(&k1, 7); p521_scalar_set_int(&k2, 11);
    mulg(&Rj, &k1); mulg(&Pj, &k2); p521_ge_set_gej(&R, &Rj); p521_ge_set_gej(&P, &Pj);
    p521_ge_set_infinity(&inf);
    printf("WINDOW_A=%d WINDOW_G=%d P521_WNAF_HALF_LEN=%d VERIFY=%s\n", WINDOW_A, WINDOW_G, P521_WNAF_HALF_LEN,
#ifdef VERIFY
           "yes"
#else
           "no"
#endif
    );
    if (!strcmp(mode, "limits")) {
        static const int es[] = {-1, 0, 1, 259, 260, 261};
        static const int ws[] = {-1, 260, 261, 262, 520};
        for (eu = 0; eu < 6; eu++) for (du = -1; du <= 1; du++) for (ev = 0; ev < 6; ev++) for (dv = -1; dv <= 1; dv++) {
            int iw;
            if ((es[eu] == 261 && du >= 0) || (es[ev] == 261 && dv >= 0)) continue; /* keep u, v < 2^261 */
            if (es[eu] < 0 && du < 0) continue;
            if (es[ev] < 0 && dv <= 0) continue; /* v > 0 */
            sc_pow(&u, es[eu], du); sc_pow(&v, es[ev], dv);
            for (iw = 0; iw < 5; iw++) { int uneg; sc_pow(&w, ws[iw], ws[iw] == 520 ? 0 : -1);
                for (uneg = 0; uneg < 2; uneg++) one("grid", &R, &v, &P, &u, uneg, &w, 0); }
        }
        sc_pow(&u, 261, -1); sc_pow(&v, 261, -1); sc_pow(&w, 261, -1);
        one("u = v = w = 2^261-1", &R, &v, &P, &u, 0, &w, 1);
        p521_scalar_set_int(&w, 1); p521_scalar_negate(&w, &w);
        one("u = v = 2^261-1, w = n-1", &R, &v, &P, &u, 1, &w, 1);
        printf("limits: %ld cases (u, v in {d, 2^e+d} for e in 0,1,259,260,261 and d in -1..1, kept below 2^261, v > 0; w in 2^260-1, 2^261-1, 2^262-1, 2^520, n-1 wrapped as 0-1; both signs of u): %ld differ from p521_ecmult; at most %ld doubling calls, %ld on a finite point\n", n_cases, n_bad, max_calls, max_finite);
    } else if (!strcmp(mode, "fuzz")) {
        long i, n = argc > 2 ? atol(argv[2]) : 2000;
        for (i = 0; i < n; i++) {
            sc_rand_bits(&u, 1 + (int)(rnd8() % 261)); sc_rand_bits(&v, 1 + (int)(rnd8() % 261));
            if (p521_scalar_is_zero(&v)) p521_scalar_set_int(&v, 1);
            sc_rand_bits(&w, 1 + (int)((rnd8() * 256 + rnd8()) % 521));
            one("fuzz", &R, &v, &P, &u, (int)(rnd8() & 1), &w, 0);
        }
        printf("fuzz: %ld cases, random u and v below 2^261 (random bit lengths 1..261, v > 0), random w of 1..521 bits, both signs of u: %ld differ from p521_ecmult; at most %ld doubling calls, %ld on a finite point\n", n_cases, n_bad, max_calls, max_finite);
    } else if (!strcmp(mode, "misuse")) {
        static const int es[] = {261, 262, 264};
        int i;
        for (i = 0; i < 3; i++) { sc_pow(&u, es[i], 0); sc_pow(&v, 260, 0); p521_scalar_set_int(&w, 5); one("u = 2^e outside the contract", &R, &v, &P, &u, 0, &w, 1); }
        sc_pow(&u, 265, -1); sc_pow(&v, 3, 0); one("u = 2^265-1 outside the contract", &R, &v, &P, &u, 0, &w, 1);
        sc_pow(&v, 264, 0); sc_pow(&u, 5, 0); one("v = 2^264 outside the contract", &R, &v, &P, &u, 0, &w, 1);
        p521_scalar_set_int(&v, 0); one("v = 0", &R, &v, &P, &u, 0, &w, 1);
        p521_scalar_set_int(&v, 3); one("R at infinity", &inf, &v, &P, &u, 0, &w, 1);
        one("P at infinity", &R, &v, &inf, &u, 1, &w, 1);
        p521_scalar_set_int(&u, 0); p521_scalar_set_int(&w, 0); one("u = w = 0", &R, &v, &P, &u, 0, &w, 1);
        printf("misuse: %ld cases, %ld differ from p521_ecmult (u = 2^265-1 and beyond are outside the wNAF buffers; a VERIFY build checks the carry there)\n", n_cases, n_bad);
    }
    return n_bad != 0;
}
