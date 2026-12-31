/* Compile-only translation unit. The three function bodies are verbatim slices of the pinned
 * p521/src/modinv32_impl.h (blob c12dd187) at libsecp521r1 5576d1da (MIT licence):
 * L117-169 p521_modinv32_divsteps_30, L288-336 p521_modinv32_update_de_30,
 * L368-394 p521_modinv32_update_fg_30. Types follow p521/src/modinv32.h and L15-18.
 * VERIFY_CHECK is empty as in a non-VERIFY build. ct_loop() repeats the constant-time loop of
 * p521_modinv32 (L397-416) without its VERIFY lines, so the inlined code is emitted. */
typedef int int32_t; typedef unsigned int uint32_t; typedef long long int64_t;
#define UINT32_MAX 0xffffffffU
#define VERIFY_CHECK(x) ((void)0)
#define P521_MODINV32_LIMBS 18
#define P521_MODINV32_CT_ITERS 43
typedef struct { int32_t v[P521_MODINV32_LIMBS]; } p521_modinv32_signed30;
typedef struct { p521_modinv32_signed30 modulus; uint32_t modulus_inv30; } p521_modinv32_modinfo;
typedef struct { int32_t u, v, q, r; } p521_modinv32_trans2x2;

static int32_t p521_modinv32_divsteps_30(int32_t zeta, uint32_t f0, uint32_t g0, p521_modinv32_trans2x2 *t) {
    /* u,v,q,r are the elements of the transformation matrix being built up,
     * starting with the identity matrix. Semantically they are signed integers
     * in range [-2^30,2^30], but here represented as unsigned mod 2^32. This
     * permits left shifting (which is UB for negative numbers). The range
     * being inside [-2^31,2^31) means that casting to signed works correctly.
     */
    uint32_t u = 1, v = 0, q = 0, r = 1;
    volatile uint32_t c1, c2;
    uint32_t mask1, mask2, f = f0, g = g0, x, y, z;
    int i;

    for (i = 0; i < 30; ++i) {
        VERIFY_CHECK((f & 1) == 1); /* f must always be odd */
        VERIFY_CHECK((u * f0 + v * g0) == f << i);
        VERIFY_CHECK((q * f0 + r * g0) == g << i);
        /* Compute conditional masks for (zeta < 0) and for (g & 1). */
        c1 = zeta >> 31;
        mask1 = c1;
        c2 = g & 1;
        mask2 = -c2;
        /* Compute x,y,z, conditionally negated versions of f,u,v. */
        x = (f ^ mask1) - mask1;
        y = (u ^ mask1) - mask1;
        z = (v ^ mask1) - mask1;
        /* Conditionally add x,y,z to g,q,r. */
        g += x & mask2;
        q += y & mask2;
        r += z & mask2;
        /* In what follows, mask1 is a condition mask for (zeta < 0) and (g & 1). */
        mask1 &= mask2;
        /* Conditionally change zeta into -zeta-2 or zeta-1. */
        zeta = (zeta ^ mask1) - 1;
        /* Conditionally add g,q,r to f,u,v. */
        f += g & mask1;
        u += q & mask1;
        v += r & mask1;
        /* Shifts */
        g >>= 1;
        u <<= 1;
        v <<= 1;
        /* Bounds on zeta that follow from the bounds on iteration count. */
        VERIFY_CHECK(zeta >= -(P521_MODINV32_CT_ITERS * 30 + 1) && zeta <= (P521_MODINV32_CT_ITERS * 30 + 1));
    }
    /* Return data in t and return value. */
    t->u = (int32_t)u;
    t->v = (int32_t)v;
    t->q = (int32_t)q;
    t->r = (int32_t)r;
    /* Determinant of 30 divsteps is 2^30. */
    VERIFY_CHECK((int64_t)t->u * t->r - (int64_t)t->v * t->q == ((int64_t)1) << 30);
    return zeta;
}

static void p521_modinv32_update_de_30(p521_modinv32_signed30 *d, p521_modinv32_signed30 *e, const p521_modinv32_trans2x2 *t, const p521_modinv32_modinfo *modinfo) {
    const int32_t M30 = (int32_t)(UINT32_MAX >> 2);
    const int32_t u = t->u, v = t->v, q = t->q, r = t->r;
    int32_t md, me, sd, se, di, ei;
    int64_t cd, ce;
    int i;
    VERIFY_CHECK(p521_modinv32_mul_cmp_30(d, P521_MODINV32_LIMBS, &modinfo->modulus, -2) > 0);
    VERIFY_CHECK(p521_modinv32_mul_cmp_30(d, P521_MODINV32_LIMBS, &modinfo->modulus, 1) < 0);
    VERIFY_CHECK(p521_modinv32_mul_cmp_30(e, P521_MODINV32_LIMBS, &modinfo->modulus, -2) > 0);
    VERIFY_CHECK(p521_modinv32_mul_cmp_30(e, P521_MODINV32_LIMBS, &modinfo->modulus, 1) < 0);
    VERIFY_CHECK(p521_modinv32_abs(u) <= (((int32_t)1 << 30) - p521_modinv32_abs(v)));
    VERIFY_CHECK(p521_modinv32_abs(q) <= (((int32_t)1 << 30) - p521_modinv32_abs(r)));

    sd = d->v[P521_MODINV32_LIMBS - 1] >> 31;
    se = e->v[P521_MODINV32_LIMBS - 1] >> 31;
    md = (u & sd) + (v & se);
    me = (q & sd) + (r & se);

    di = d->v[0];
    ei = e->v[0];
    cd = (int64_t)u * di + (int64_t)v * ei;
    ce = (int64_t)q * di + (int64_t)r * ei;

    md -= (int32_t)((modinfo->modulus_inv30 * (uint32_t)cd + (uint32_t)md) & (uint32_t)M30);
    me -= (int32_t)((modinfo->modulus_inv30 * (uint32_t)ce + (uint32_t)me) & (uint32_t)M30);

    cd += (int64_t)modinfo->modulus.v[0] * md;
    ce += (int64_t)modinfo->modulus.v[0] * me;
    VERIFY_CHECK(((int32_t)cd & M30) == 0); cd >>= 30;
    VERIFY_CHECK(((int32_t)ce & M30) == 0); ce >>= 30;

    for (i = 1; i < P521_MODINV32_LIMBS; ++i) {
        di = d->v[i];
        ei = e->v[i];
        cd += (int64_t)u * di + (int64_t)v * ei + (int64_t)modinfo->modulus.v[i] * md;
        ce += (int64_t)q * di + (int64_t)r * ei + (int64_t)modinfo->modulus.v[i] * me;
        d->v[i - 1] = (int32_t)cd & M30; cd >>= 30;
        e->v[i - 1] = (int32_t)ce & M30; ce >>= 30;
    }
    VERIFY_CHECK(cd == (int32_t)cd);
    VERIFY_CHECK(ce == (int32_t)ce);
    d->v[P521_MODINV32_LIMBS - 1] = (int32_t)cd;
    e->v[P521_MODINV32_LIMBS - 1] = (int32_t)ce;

    VERIFY_CHECK(p521_modinv32_mul_cmp_30(d, P521_MODINV32_LIMBS, &modinfo->modulus, -2) > 0);
    VERIFY_CHECK(p521_modinv32_mul_cmp_30(d, P521_MODINV32_LIMBS, &modinfo->modulus, 1) < 0);
    VERIFY_CHECK(p521_modinv32_mul_cmp_30(e, P521_MODINV32_LIMBS, &modinfo->modulus, -2) > 0);
    VERIFY_CHECK(p521_modinv32_mul_cmp_30(e, P521_MODINV32_LIMBS, &modinfo->modulus, 1) < 0);
}

/* Compute (t/2^30) * [f, g], fixed-length constant-time version over P521_MODINV32_LIMBS limbs. */
static void p521_modinv32_update_fg_30(p521_modinv32_signed30 *f, p521_modinv32_signed30 *g, const p521_modinv32_trans2x2 *t) {
    const int32_t M30 = (int32_t)(UINT32_MAX >> 2);
    const int32_t u = t->u, v = t->v, q = t->q, r = t->r;
    int32_t fi, gi;
    int64_t cf, cg;
    int i;

    fi = f->v[0];
    gi = g->v[0];
    cf = (int64_t)u * fi + (int64_t)v * gi;
    cg = (int64_t)q * fi + (int64_t)r * gi;
    VERIFY_CHECK(((int32_t)cf & M30) == 0); cf >>= 30;
    VERIFY_CHECK(((int32_t)cg & M30) == 0); cg >>= 30;

    for (i = 1; i < P521_MODINV32_LIMBS; ++i) {
        fi = f->v[i];
        gi = g->v[i];
        cf += (int64_t)u * fi + (int64_t)v * gi;
        cg += (int64_t)q * fi + (int64_t)r * gi;
        f->v[i - 1] = (int32_t)cf & M30; cf >>= 30;
        g->v[i - 1] = (int32_t)cg & M30; cg >>= 30;
    }
    VERIFY_CHECK(cf == (int32_t)cf);
    VERIFY_CHECK(cg == (int32_t)cg);
    f->v[P521_MODINV32_LIMBS - 1] = (int32_t)cf;
    g->v[P521_MODINV32_LIMBS - 1] = (int32_t)cg;
}

void ct_loop(p521_modinv32_signed30 *x, const p521_modinv32_modinfo *modinfo, p521_modinv32_signed30 *dout) {
    p521_modinv32_signed30 d = {{0}};
    p521_modinv32_signed30 e = {{1}};
    p521_modinv32_signed30 f = modinfo->modulus;
    p521_modinv32_signed30 g = *x;
    p521_modinv32_trans2x2 t;
    int i;
    int32_t zeta = -1;
    for (i = 0; i < P521_MODINV32_CT_ITERS; ++i) {
        zeta = p521_modinv32_divsteps_30(zeta, (uint32_t)f.v[0], (uint32_t)g.v[0], &t);
        p521_modinv32_update_de_30(&d, &e, &t, modinfo);
        p521_modinv32_update_fg_30(&f, &g, &t);
    }
    *dout = d; *x = f;
}
