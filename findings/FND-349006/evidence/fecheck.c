/* The field's normalization and zero tests (p521/src/field_9x58_impl.h and field_21x25_impl.h:
 * normalize, normalize_var, normalize_weak, normalizes_to_zero, normalizes_to_zero_var; the
 * functions whose equality terms against P521_FE_M and P521_FE_TOPM the question asks about) on
 * edge and random inputs. Every result is printed for an exact check in Python (fecheck.py): per
 * case the input limbs, then the limbs after normalize, normalize_var and normalize_weak, then the
 * two zero tests. The same file builds for either limb layout (USE_FORCE_WIDEMUL_INT64 gives
 * 21x25, the default on x86-64 9x58). Inputs:
 *   - edge: p, p-1, p+1, p+M, 2p, 0, 1, 2^521; every limb at its bound for magnitude 1, 2, 8 and
 *     32 (the largest p521_fe_verify_magnitude allows), that with one limb lowered by 1 at each
 *     position, p with one limb raised to its bound at each position; k*p limb by limb, k=1..64;
 *     p with one low limb lowered by 1 at each position (values just under p, limb by limb);
 *   - random: sums and negations of random field elements up to magnitude 31, built with the
 *     library's p521_fe_add and p521_fe_negate (with VERIFY the library checks each call).
 * Written for this lease. Usage: fecheck <random-count> > out.txt */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "secp521r1.c"

#define NL P521_FE_N
typedef __typeof__(((p521_fe *)0)->n[0]) limb_t;

static uint64_t st = 0x0123456789ABCDEFull;
static uint64_t xr(void) { st ^= st << 13; st ^= st >> 7; st ^= st << 17; return st; }

static void dump(const limb_t *n) { int i; for (i = 0; i < NL; i++) printf("%llx%c", (unsigned long long)n[i], i == NL - 1 ? ';' : ','); }

static void one(const p521_fe *in) {
    p521_fe a = *in, b = *in, c = *in;
    int z0 = p521_fe_impl_normalizes_to_zero(in), z1 = p521_fe_impl_normalizes_to_zero_var(in);
    dump(in->n);
    p521_fe_impl_normalize(&a); dump(a.n);
    p521_fe_impl_normalize_var(&b); dump(b.n);
    p521_fe_impl_normalize_weak(&c); dump(c.n);
    printf("%d;%d\n", z0, z1);
}

static void set_limbs(p521_fe *r, limb_t low, limb_t top) {
    int i; memset(r, 0, sizeof(*r));
    for (i = 0; i < NL - 1; i++) r->n[i] = low;
    r->n[NL - 1] = top;
}

int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 100000, k;
    p521_fe e; int i, m, pos;
    static const int mags[] = { 1, 2, 8, 32 };
    printf("#layout %d limbs\n", NL);
    set_limbs(&e, P521_FE_M, P521_FE_TOPM); one(&e);
    set_limbs(&e, P521_FE_M, P521_FE_TOPM); e.n[0] -= 1; one(&e);
    set_limbs(&e, P521_FE_M, P521_FE_TOPM); e.n[0] += 1; one(&e);
    set_limbs(&e, P521_FE_M, P521_FE_TOPM); e.n[0] += P521_FE_M; one(&e);
    set_limbs(&e, 2 * P521_FE_M, 2 * P521_FE_TOPM); one(&e);
    set_limbs(&e, 0, 0); one(&e);
    set_limbs(&e, 0, 0); e.n[0] = 1; one(&e);
    set_limbs(&e, 0, 0); e.n[NL - 1] = P521_FE_TOPM + 1; one(&e);
    for (m = 0; m < 4; m++) {
        limb_t lo = P521_FE_M * (limb_t)(2 * mags[m]), hi = P521_FE_TOPM * (limb_t)(2 * mags[m]);
        set_limbs(&e, lo, hi); one(&e);
        for (pos = 0; pos < NL; pos++) { set_limbs(&e, lo, hi); e.n[pos] -= 1; one(&e); }
        for (pos = 0; pos < NL; pos++) { set_limbs(&e, P521_FE_M, P521_FE_TOPM); e.n[pos] = (pos == NL - 1 ? hi : lo); one(&e); }
    }
    for (k = 1; k <= 64; k++) { set_limbs(&e, P521_FE_M * (limb_t)k, P521_FE_TOPM * (limb_t)k); one(&e); }
    for (pos = 0; pos < NL; pos++) { set_limbs(&e, P521_FE_M, P521_FE_TOPM); e.n[pos] -= 1; one(&e); }
    for (k = 0; k < n; k++) {
        unsigned char b[66]; p521_fe acc, x; int terms = 1 + (int)(xr() % 32), mag;
        for (i = 0; i < 66; i++) b[i] = (unsigned char)xr();
        b[0] &= 1;
        if (k % 7 == 0) { memset(b, 0xff, 66); b[0] = 1; b[65] = (unsigned char)(0xff - (xr() % 3)); }
        p521_fe_set_bytes_mod(&acc, b); p521_fe_normalize(&acc); mag = 1;
        for (i = 1; i < terms && mag < 30; i++) {
            int j; for (j = 0; j < 66; j++) b[j] = (unsigned char)xr();
            b[0] &= 1;
            if (xr() % 5 == 0) { memset(b, 0xff, 66); b[0] = 1; }
            p521_fe_set_bytes_mod(&x, b); p521_fe_normalize(&x);
            if (xr() & 1) { p521_fe_negate(&x, &x, 1); p521_fe_add(&acc, &x); mag += 2; }
            else { p521_fe_add(&acc, &x); mag += 1; }
        }
        one(&acc);
    }
    return 0;
}
