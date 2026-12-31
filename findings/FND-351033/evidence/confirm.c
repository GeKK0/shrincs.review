/* Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch. */
/* What the bare declarations in p521/src/group.h leave a caller to guess, run against the pinned group code.
 * Two preconditions that upstream's src/group.h states at the declaration and the port's group.h does not:
 *   A. p521_gej_add_zinv_var: bzinv is the inverse of b's Z coordinate (upstream group.h: "with the inverse of b's
 *      Z coordinate passed as bzinv"); a caller who passes b's Z itself, as the bare name and type allow;
 *   B. p521_gej_add_ge: b must not be infinity (upstream: "with b given in affine coordinates, and not infinity").
 * Each sum is compared with p521_gej_add_ge_var of the true affine point (the reference sum).
 * Mode argv[1]: zinv | inf. Built with and without -DVERIFY, like the library's own tests. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "assumptions.h"
#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
#include "group_impl.h"

static void multiple(p521_gej *r, int k) { /* r = k*G, k >= 1 */
    int i;
    p521_gej_set_ge(r, &p521_ge_const_g);
    for (i = 1; i < k; ++i) p521_gej_add_ge_var(r, r, &p521_ge_const_g, NULL);
}

int main(int argc, char **argv) {
    const char *mode = argc > 1 ? argv[1] : "zinv";
#ifdef VERIFY
    const char *build = "VERIFY";
#else
    const char *build = "normal";
#endif
    if (!strcmp(mode, "zinv")) {
        int i, right_ok = 0, wrong_differs = 0, n = 0;
        p521_fe zc, one;
        p521_fe_set_int(&zc, 2);
        p521_fe_set_int(&one, 1);
        for (i = 1; i <= 200; ++i) {
            p521_gej a, ref, got_right, got_wrong, bj;
            p521_ge b, scaled;
            p521_fe z, zinv;
            multiple(&a, i);
            multiple(&bj, 2 * i + 1);
            p521_ge_set_gej_var(&b, &bj);                /* b in affine form, the true point */
            p521_gej_add_ge_var(&ref, &a, &b, NULL);    /* reference a + b */
            p521_fe_add(&zc, &one); p521_fe_normalize_var(&zc);
            z = zc;                                     /* b's Z coordinate: 3, 4, 5, ... */
            p521_fe_inv_var(&zinv, &z);
            p521_ge_set_ge_zinv(&scaled, &b, &z);       /* b with Z = z: (x z^2, y z^3), as tests.c:609-613 builds it */
            p521_gej_add_zinv_var(&got_right, &a, &scaled, &zinv); /* bzinv = 1/Z, as upstream's comment says */
            p521_gej_add_zinv_var(&got_wrong, &a, &scaled, &z);    /* bzinv = Z, which the bare declaration permits */
            ++n;
            right_ok += p521_gej_eq_var(&got_right, &ref);
            wrong_differs += !p521_gej_eq_var(&got_wrong, &ref);
        }
        printf("ZINV (%s build): %d sums; with bzinv = 1/Z %d equal the reference; with bzinv = Z %d differ from it, and no check stopped the run\n",
               build, n, right_ok, wrong_differs);
        return 0;
    }
    if (!strcmp(mode, "inf")) {
        p521_gej a, r;
        p521_ge inf;
        memset(&inf, 0, sizeof(inf));
        p521_ge_set_infinity(&inf);
        multiple(&a, 5);
        printf("INF (%s build): p521_gej_add_ge(5G, infinity): calling\n", build);
        fflush(stdout);
        p521_gej_add_ge(&r, &a, &inf);
        printf("INF (%s build): returned; result equals 5G %d, result is infinity %d\n", build, p521_gej_eq_var(&r, &a), r.infinity);
        return 0;
    }
    return 2;
}
