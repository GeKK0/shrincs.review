/* Move 9: bounded checking of the p test. Every input whose limbs are each drawn from the values
 * where the equality terms against P521_FE_M and P521_FE_TOPM change, low limbs from
 * {0, 1, M-1, M, M+1, 2M} and the top limb from {0, 1, TOPM-1, TOPM, TOPM+1, 2TOPM}: for 9x58
 * all 6^9 = 10,077,696 of them; for 21x25, where 6^21 is too many, 10,000,000 drawn at random
 * from the same sets. Each is run through normalize, normalize_var, normalize_weak (then
 * normalize), normalizes_to_zero and normalizes_to_zero_var, and checked against an independent
 * reference: the input's value summed into a 576-bit integer, reduced mod 2^521 - 1 by folding.
 * Written for this lease. Usage: bounded */
#include <stdio.h>
#include <string.h>
#include "secp521r1.c"

#define NL P521_FE_N
typedef __typeof__(((p521_fe *)0)->n[0]) limb_t;
#define BITS (NL == 9 ? 58 : 25)

typedef struct { uint64_t w[10]; } big; /* 640 bits */

static void big_add_shifted(big *r, uint64_t v, int shift) {
    int wi = shift / 64, bi = shift % 64; unsigned __int128 c;
    uint64_t lo = v << bi, hi = bi ? v >> (64 - bi) : 0; int i;
    c = (unsigned __int128)r->w[wi] + lo; r->w[wi] = (uint64_t)c; c >>= 64;
    c += (unsigned __int128)r->w[wi + 1] + hi; r->w[wi + 1] = (uint64_t)c; c >>= 64;
    for (i = wi + 2; i < 10 && c; i++) { c += r->w[i]; r->w[i] = (uint64_t)c; c >>= 64; }
}
/* reduce mod 2^521-1: fold bits >= 521 down until none are left, then map p to 0 */
static void big_mod_p(big *r) {
    int i, again = 1;
    while (again) {
        big hi; memset(&hi, 0, sizeof(hi));
        for (i = 0; i < 10; i++) {
            /* hi = r >> 521 */
            int src = i + 8; if (src < 10) hi.w[i] = (r->w[src] >> 9) | (src + 1 < 10 ? r->w[src + 1] << 55 : 0);
        }
        r->w[8] &= 0x1ff; r->w[9] = 0;
        again = 0;
        for (i = 0; i < 10; i++) if (hi.w[i]) again = 1;
        if (again) for (i = 0; i < 10; i++) if (hi.w[i]) big_add_shifted(r, hi.w[i], 64 * i);
    }
    { int allones = (r->w[8] == 0x1ff); for (i = 0; i < 8; i++) allones &= (r->w[i] == ~0ULL); if (allones) memset(r, 0, sizeof(*r)); }
}
static void to_big(big *r, const limb_t *n) { int i; memset(r, 0, sizeof(*r)); for (i = 0; i < NL; i++) big_add_shifted(r, (uint64_t)n[i], BITS * i); }

static unsigned long long cases, bad, zeros;
static void check(const p521_fe *in) {
    p521_fe a = *in, b = *in, c = *in; big ref, ga, gb, gc; int i, ok = 1, z0, z1, refzero = 1;
    to_big(&ref, in->n); big_mod_p(&ref);
    for (i = 0; i < 10; i++) refzero &= (ref.w[i] == 0);
    p521_fe_impl_normalize(&a); p521_fe_impl_normalize_var(&b);
    p521_fe_impl_normalize_weak(&c); p521_fe_impl_normalize(&c);
    z0 = p521_fe_impl_normalizes_to_zero(in); z1 = p521_fe_impl_normalizes_to_zero_var(in);
    to_big(&ga, a.n); to_big(&gb, b.n); to_big(&gc, c.n);
    ok &= memcmp(&ga, &ref, sizeof(big)) == 0 && memcmp(&gb, &ref, sizeof(big)) == 0 && memcmp(&gc, &ref, sizeof(big)) == 0;
    for (i = 0; i < NL - 1; i++) ok &= a.n[i] <= P521_FE_M;
    ok &= a.n[NL - 1] <= P521_FE_TOPM;
    ok &= z0 == refzero && z1 == refzero;
    cases++; zeros += refzero;
    if (!ok && bad++ < 5) { printf("BAD:"); for (i = 0; i < NL; i++) printf(" %llx", (unsigned long long)in->n[i]); printf("\n"); }
}

static uint64_t st = 0x9E3779B97F4A7C15ull;
static uint64_t xr(void) { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }

int main(void) {
    const limb_t lo[6] = { 0, 1, P521_FE_M - 1, P521_FE_M, P521_FE_M + 1, 2 * P521_FE_M };
    const limb_t hi[6] = { 0, 1, P521_FE_TOPM - 1, P521_FE_TOPM, P521_FE_TOPM + 1, 2 * P521_FE_TOPM };
    p521_fe e; memset(&e, 0, sizeof(e));
    if (NL == 9) {
        unsigned long idx, total = 1; int i;
        for (i = 0; i < NL; i++) total *= 6;
        for (idx = 0; idx < total; idx++) {
            unsigned long t = idx;
            for (i = 0; i < NL; i++) { e.n[i] = (i == NL - 1 ? hi : lo)[t % 6]; t /= 6; }
            check(&e);
        }
        printf("9x58: every one of %llu inputs (limbs from the 6 edge values each): wrong %llu, of value 0 mod p %llu\n", cases, bad, zeros);
    } else {
        long k; int i;
        for (k = 0; k < 10000000; k++) {
            for (i = 0; i < NL; i++) e.n[i] = (i == NL - 1 ? hi : lo)[xr() % 6];
            if (k % 3 == 0) for (i = 0; i < NL - 1; i++) e.n[i] = lo[3 + (int)(xr() % 2) * (xr() & 1)];
            check(&e);
        }
        printf("21x25: %llu inputs drawn from the 6 edge values per limb, a third with every low limb M or M+1: wrong %llu, of value 0 mod p %llu\n", cases, bad, zeros);
    }
    return bad != 0;
}
