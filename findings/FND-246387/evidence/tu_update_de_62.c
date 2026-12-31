/* Compile-only translation unit. The function body is the verbatim slice of the pinned
 * p521/src/modinv64_impl.h (blob b86d0964, L363-418, p521_modinv64_update_de_62) at
 * libsecp521r1 5576d1da (MIT licence), with minimal stubs for the types and the native
 * int128 helpers (src/int128_native_impl.h L49-57 semantics: (int128)a * b). VERIFY_CHECK is
 * empty as in a non-VERIFY build. ude() is a one-line wrapper so the function is emitted. */
typedef long int64_t; typedef unsigned long uint64_t;
#define UINT64_MAX 0xffffffffffffffffUL
#define VERIFY_CHECK(x) ((void)0)
#define P521_MODINV64_LIMBS 9
typedef struct { int64_t v[9]; } p521_modinv64_signed62;
typedef struct { int64_t u, v, q, r; } p521_modinv64_trans2x2;
typedef struct { p521_modinv64_signed62 modulus; uint64_t modulus_inv62; } p521_modinv64_modinfo;
typedef __int128 secp256k1_int128;
static inline void secp256k1_i128_mul(secp256k1_int128 *r, int64_t a, int64_t b){*r=(__int128)a*b;}
static inline void secp256k1_i128_accum_mul(secp256k1_int128 *r, int64_t a, int64_t b){*r+=(__int128)a*b;}
static inline void secp256k1_i128_rshift(secp256k1_int128 *r, unsigned n){*r>>=n;}
static inline uint64_t secp256k1_i128_to_u64(const secp256k1_int128 *a){return (uint64_t)*a;}
static inline int64_t secp256k1_i128_to_i64(const secp256k1_int128 *a){return (int64_t)*a;}

static void p521_modinv64_update_de_62(p521_modinv64_signed62 *d, p521_modinv64_signed62 *e, const p521_modinv64_trans2x2 *t, const p521_modinv64_modinfo* modinfo) {
    const uint64_t M62 = UINT64_MAX >> 2;
    const int64_t u = t->u, v = t->v, q = t->q, r = t->r;
    int64_t md, me, sd, se, di, ei;
    secp256k1_int128 cd, ce;
    int i;
    VERIFY_CHECK(p521_modinv64_mul_cmp_62(d, P521_MODINV64_LIMBS, &modinfo->modulus, -2) > 0); /* d > -2*modulus */
    VERIFY_CHECK(p521_modinv64_mul_cmp_62(d, P521_MODINV64_LIMBS, &modinfo->modulus, 1) < 0);  /* d <    modulus */
    VERIFY_CHECK(p521_modinv64_mul_cmp_62(e, P521_MODINV64_LIMBS, &modinfo->modulus, -2) > 0); /* e > -2*modulus */
    VERIFY_CHECK(p521_modinv64_mul_cmp_62(e, P521_MODINV64_LIMBS, &modinfo->modulus, 1) < 0);  /* e <    modulus */
    VERIFY_CHECK(p521_modinv64_abs(u) <= (((int64_t)1 << 62) - p521_modinv64_abs(v))); /* |u|+|v| <= 2^62 */
    VERIFY_CHECK(p521_modinv64_abs(q) <= (((int64_t)1 << 62) - p521_modinv64_abs(r))); /* |q|+|r| <= 2^62 */

    /* [md,me] start as zero; plus [u,q] if d is negative; plus [v,r] if e is negative. */
    sd = d->v[P521_MODINV64_LIMBS - 1] >> 63;
    se = e->v[P521_MODINV64_LIMBS - 1] >> 63;
    md = (u & sd) + (v & se);
    me = (q & sd) + (r & se);
    /* Begin computing t*[d,e]. */
    di = d->v[0];
    ei = e->v[0];
    secp256k1_i128_mul(&cd, u, di);
    secp256k1_i128_accum_mul(&cd, v, ei);
    secp256k1_i128_mul(&ce, q, di);
    secp256k1_i128_accum_mul(&ce, r, ei);
    /* Correct md,me so that t*[d,e]+modulus*[md,me] has 62 zero bottom bits. */
    md -= (modinfo->modulus_inv62 * secp256k1_i128_to_u64(&cd) + md) & M62;
    me -= (modinfo->modulus_inv62 * secp256k1_i128_to_u64(&ce) + me) & M62;
    /* Update the beginning of computation for t*[d,e]+modulus*[md,me] now md,me are known. */
    secp256k1_i128_accum_mul(&cd, modinfo->modulus.v[0], md);
    secp256k1_i128_accum_mul(&ce, modinfo->modulus.v[0], me);
    /* Verify that the low 62 bits of the computation are indeed zero, and then throw them away. */
    VERIFY_CHECK((secp256k1_i128_to_u64(&cd) & M62) == 0); secp256k1_i128_rshift(&cd, 62);
    VERIFY_CHECK((secp256k1_i128_to_u64(&ce) & M62) == 0); secp256k1_i128_rshift(&ce, 62);
    /* Compute limb i of t*[d,e]+modulus*[md,me], and store it as output limb i-1 (= down shift). */
    for (i = 1; i < P521_MODINV64_LIMBS; ++i) {
        di = d->v[i];
        ei = e->v[i];
        secp256k1_i128_accum_mul(&cd, u, di);
        secp256k1_i128_accum_mul(&cd, v, ei);
        secp256k1_i128_accum_mul(&ce, q, di);
        secp256k1_i128_accum_mul(&ce, r, ei);
        secp256k1_i128_accum_mul(&cd, modinfo->modulus.v[i], md);
        secp256k1_i128_accum_mul(&ce, modinfo->modulus.v[i], me);
        d->v[i - 1] = secp256k1_i128_to_u64(&cd) & M62; secp256k1_i128_rshift(&cd, 62);
        e->v[i - 1] = secp256k1_i128_to_u64(&ce) & M62; secp256k1_i128_rshift(&ce, 62);
    }
    /* What remains is the top limb of t*[d,e]+modulus*[md,me]. */
    d->v[P521_MODINV64_LIMBS - 1] = secp256k1_i128_to_i64(&cd);
    e->v[P521_MODINV64_LIMBS - 1] = secp256k1_i128_to_i64(&ce);

    VERIFY_CHECK(p521_modinv64_mul_cmp_62(d, P521_MODINV64_LIMBS, &modinfo->modulus, -2) > 0); /* d > -2*modulus */
    VERIFY_CHECK(p521_modinv64_mul_cmp_62(d, P521_MODINV64_LIMBS, &modinfo->modulus, 1) < 0);  /* d <    modulus */
    VERIFY_CHECK(p521_modinv64_mul_cmp_62(e, P521_MODINV64_LIMBS, &modinfo->modulus, -2) > 0); /* e > -2*modulus */
    VERIFY_CHECK(p521_modinv64_mul_cmp_62(e, P521_MODINV64_LIMBS, &modinfo->modulus, 1) < 0);  /* e <    modulus */
}

void ude(p521_modinv64_signed62 *d, p521_modinv64_signed62 *e, const p521_modinv64_trans2x2 *t, const p521_modinv64_modinfo *m) { p521_modinv64_update_de_62(d, e, t, m); }
