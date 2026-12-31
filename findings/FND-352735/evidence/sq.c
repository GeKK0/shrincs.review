/* Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch. */
/* p521_fe_sqr and p521_fe_mul on the largest limbs each magnitude m permits (p521_fe_impl_get_bounds: every limb
 * 2*m*M, the top limb 2*m*MTOP), m = 1..MMAX, on the field the build selects (21x25 with
 * -DUSE_FORCE_WIDEMUL_INT64, else 9x58). Upstream's field.h says the input magnitude of mul and sqr must not
 * exceed 8; the port's field.h does not. For each m it prints the input limbs and the normalized 66-byte result
 * of sqr(a) and mul(a, copy of a), for ref.py to check against Python integers.
 * Mode argv[1]: bounds [MMAX] | alias (mul with b == a) | rand N (random limbs up to the magnitude-8 bound, the contract kept). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "assumptions.h"
#include "util.h"
#include "field_impl.h"

#define NL ((int)(sizeof(((p521_fe *)0)->n) / sizeof(((p521_fe *)0)->n[0])))

static void out(const char *tag, int m, const p521_fe *a, p521_fe *r) {
    unsigned char b[66];
    int i;
    p521_fe_normalize_var(r);
    p521_fe_get_bytes(b, r);
    printf("%s %d %d", tag, m, NL);
    for (i = 0; i < NL; i++) printf(" %llx", (unsigned long long)a->n[i]);
    printf(" ");
    for (i = 0; i < 66; i++) printf("%02x", b[i]);
    printf("\n");
}

static unsigned long long rs = 0x9e3779b97f4a7c15ULL;
static unsigned long long rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return rs; }

int main(int argc, char **argv) {
    const char *mode = argc > 1 ? argv[1] : "bounds";
    int m, mmax = argc > 2 ? atoi(argv[2]) : 40;
    if (!strcmp(mode, "bounds")) {
        for (m = 1; m <= mmax; m++) {
            p521_fe a, b, r;
            memset(&a, 0, sizeof(a));
            p521_fe_impl_get_bounds(&a, m);
#ifdef VERIFY
            a.magnitude = m; a.normalized = 0;
            if (m == 9) { printf("VERIFY: calling p521_fe_sqr at magnitude %d\n", m); fflush(stdout); }
#endif
            b = a; /* mul's b may not alias a (VERIFY_CHECK(a != b), field_impl.h:262) */
            p521_fe_sqr(&r, &a); out("sqr", m, &a, &r);
            p521_fe_mul(&r, &a, &b); out("mul", m, &a, &r);
        }
    } else if (!strcmp(mode, "alias")) { /* mul(r, a, a): b aliasing a, which upstream's comment forbids */
        for (m = 1; m <= 8; m++) {
            p521_fe a, r;
            memset(&a, 0, sizeof(a));
            p521_fe_impl_get_bounds(&a, m);
#ifdef VERIFY
            a.magnitude = m; a.normalized = 0;
#endif
            p521_fe_mul(&r, &a, &a); out("mul", m, &a, &r);
        }
    } else {
        long n = argc > 2 ? atol(argv[2]) : 1000, k;
        for (k = 0; k < n; k++) {
            p521_fe a, b, r;
            int i;
            memset(&a, 0, sizeof(a));
            p521_fe_impl_get_bounds(&a, 8);
            b = a;
            for (i = 0; i < NL; i++) a.n[i] = (a.n[i] == 0) ? 0 : (rnd() % ((unsigned long long)b.n[i] + 1));
#ifdef VERIFY
            a.magnitude = 8; a.normalized = 0;
#endif
            p521_fe_sqr(&r, &a); out("sqr", 8, &a, &r);
        }
    }
    return 0;
}
