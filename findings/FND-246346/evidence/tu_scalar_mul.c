/* Compile-only translation unit. The body is made of slices of the pinned p521/src/scalar_impl.h (blob 8278df4b, L24-149 and L288-333)
 * at libsecp521r1 5576d1da with the P521_SC_* constants and minimal stubs; tweak_mul at the end mirrors
 * p521_eckey_privkey_tweak_mul (eckey_impl.h L124-128). SECP256K1_WIDEMUL_INT64 is the rv32 default (src/util.h L323-343). */
#include <stdint.h>
typedef unsigned int size_t; void *memset(void*,int,size_t);
#define SECP256K1_INLINE inline
#define VERIFY_CHECK(x) ((void)0)
#define P521_SCALAR_VERIFY(x) ((void)0)
typedef struct { uint64_t d[9]; } p521_scalar;
static void secp256k1_memclear_explicit(void *p, size_t n){ memset(p,0,n); __asm__ volatile(""::"r"(p):"memory"); }
#define P521_SC_N {0xbb6fb71e91386409ULL, 0x3bb5c9b8899c47aeULL, 0x7fcc0148f709a5d0ULL, 0x51868783bf2f966bULL, 0xfffffffffffffffaULL, 0xffffffffffffffffULL, 0xffffffffffffffffULL, 0xffffffffffffffffULL, 0x00000000000001ffULL}
#define P521_SC_NC {0x449048e16ec79bf7ULL, 0xc44a36477663b851ULL, 0x8033feb708f65a2fULL, 0xae79787c40d06994ULL, 0x0000000000000005ULL} /* 2^521 - n */
#define P521_SC_HALF_N {0x5db7db8f489c3204ULL, 0x1ddae4dc44ce23d7ULL, 0xbfe600a47b84d2e8ULL, 0x28c343c1df97cb35ULL, 0xfffffffffffffffdULL, 0xffffffffffffffffULL, 0xffffffffffffffffULL, 0xffffffffffffffffULL, 0x00000000000000ffULL} /* (n - 1) / 2 */
static const uint64_t p521_sc_n[9] = P521_SC_N;
static const uint64_t p521_sc_nc[5] = P521_SC_NC; /* 2^521 - n */
static const uint64_t p521_sc_half_n[9] = P521_SC_HALF_N;

/* Constant-time 64-bit add with carry-in (0 or 1): *sum = a + b + cin, *cout in {0, 1}.
 * Uses 32-bit halves when native 128-bit integers are unavailable so 32-bit compilers
 * (e.g. i686-gcc) never lower 64-bit '<' carry tests into secret-dependent branches. */
static SECP256K1_INLINE void p521_u64_addc(uint64_t *sum, uint64_t *cout, uint64_t a, uint64_t b, uint64_t cin) {
#if defined(SECP256K1_WIDEMUL_INT128) && defined(SECP256K1_INT128_NATIVE)
    secp256k1_uint128 t = (secp256k1_uint128)a + b + cin;
    *sum = (uint64_t)t;
    *cout = (uint64_t)(t >> 64);
#else
    uint64_t lo = (a & 0xffffffffULL) + (b & 0xffffffffULL) + cin;
    uint64_t hi = (a >> 32) + (b >> 32) + (lo >> 32);
    *sum = (lo & 0xffffffffULL) | (hi << 32);
    *cout = hi >> 32;
#endif
}

/* Constant-time 64-bit 3-way add: *sum = a + b + c (arbitrary c), *cout in {0, 1, 2}. */
static SECP256K1_INLINE void p521_u64_add3(uint64_t *sum, uint64_t *cout, uint64_t a, uint64_t b, uint64_t c) {
#if defined(SECP256K1_WIDEMUL_INT128) && defined(SECP256K1_INT128_NATIVE)
    secp256k1_uint128 t = (secp256k1_uint128)a + b + c;
    *sum = (uint64_t)t;
    *cout = (uint64_t)(t >> 64);
#else
    uint64_t lo = (a & 0xffffffffULL) + (b & 0xffffffffULL) + (c & 0xffffffffULL);
    uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
    *sum = (lo & 0xffffffffULL) | (hi << 32);
    *cout = hi >> 32;
#endif
}

/* Constant-time 64-bit subtract with borrow-in (0 or 1): *diff = a - b - bin, *bout in {0, 1}. */
static SECP256K1_INLINE void p521_u64_subb(uint64_t *diff, uint64_t *bout, uint64_t a, uint64_t b, uint64_t bin) {
#if defined(SECP256K1_WIDEMUL_INT128) && defined(SECP256K1_INT128_NATIVE)
    secp256k1_uint128 t = (secp256k1_uint128)a - b - bin;
    *diff = (uint64_t)t;
    *bout = (uint64_t)(t >> 127);
#else
    uint64_t lo = (a & 0xffffffffULL) - (b & 0xffffffffULL) - bin;
    uint64_t hi = (a >> 32) - (b >> 32) - (lo >> 63);
    *diff = (lo & 0xffffffffULL) | (hi << 32);
    *bout = hi >> 63;
#endif
}

/* Constant-time check: returns 1 iff a >= n (9 x 64-bit words). */
static int p521_sc_gte_n(const uint64_t *a) {
    uint64_t borrow = 0;
    int i;
    for (i = 0; i < 9; i++) {
        uint64_t dummy;
        p521_u64_subb(&dummy, &borrow, a[i], p521_sc_n[i], borrow);
    }
    return (int)(1 - borrow);
}

#ifdef VERIFY
static void p521_scalar_verify(const p521_scalar *r) {
    VERIFY_CHECK(!p521_sc_gte_n(r->d));
}
#endif

/* Constant-time conditional subtraction of n: if cond == 1, r = a - n; else r = a. */
static void p521_sc_csub_n(uint64_t *r, const uint64_t *a, int cond) {
    volatile int vcond = cond;
    uint64_t mask = -(uint64_t)vcond;
    uint64_t borrow = 0;
    int i;
    VERIFY_CHECK(cond == 0 || cond == 1);
    for (i = 0; i < 9; i++) {
        uint64_t ai = a[i];
        uint64_t diff;
        p521_u64_subb(&diff, &borrow, ai, p521_sc_n[i], borrow);
        r[i] = (ai & ~mask) | (diff & mask);
    }
}

/* Portable 64x64 -> 128 bit multiply helper (works under INT128 native/struct and INT64). */
static SECP256K1_INLINE void p521_mul64(uint64_t *hi, uint64_t *lo, uint64_t a, uint64_t b) {
#if defined(SECP256K1_WIDEMUL_INT128) && defined(SECP256K1_INT128_NATIVE)
    secp256k1_uint128 p = (secp256k1_uint128)a * b;
    *lo = (uint64_t)p;
    *hi = (uint64_t)(p >> 64);
#elif defined(SECP256K1_WIDEMUL_INT128)
    secp256k1_uint128 p;
    secp256k1_u128_mul(&p, a, b);
    *lo = secp256k1_u128_to_u64(&p);
    *hi = secp256k1_u128_hi_u64(&p);
#else
    uint32_t a0 = (uint32_t)a, a1 = (uint32_t)(a >> 32);
    uint32_t b0 = (uint32_t)b, b1 = (uint32_t)(b >> 32);
    uint64_t p00 = (uint64_t)a0 * b0;
    uint64_t p01 = (uint64_t)a0 * b1;
    uint64_t p10 = (uint64_t)a1 * b0;
    uint64_t p11 = (uint64_t)a1 * b1;
    uint64_t mid = (p00 >> 32) + (p01 & 0xffffffffULL) + (p10 & 0xffffffffULL);
    *lo = (p00 & 0xffffffffULL) | (mid << 32);
    *hi = p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
#endif
}

/* Constant-time schoolbook multiply-accumulate: acc[0..an+bn-1] += a[0..an-1] * b[0..bn-1].
 * Caller must zero acc before calling (or preload it with an addend). */
static void p521_mul_acc(uint64_t *acc, int acc_len, const uint64_t *a, int an, const uint64_t *b, int bn) {
    int i, j;
    for (i = 0; i < an; i++) {
        uint64_t carry = 0;
        for (j = 0; j < bn; j++) {
            uint64_t hi, lo, sum, cout;
            p521_mul64(&hi, &lo, a[i], b[j]);
            p521_u64_add3(&sum, &cout, acc[i + j], lo, carry);
            acc[i + j] = sum;
            carry = hi + cout;
        }
        for (j = i + bn; j < acc_len; j++) {
            uint64_t sum, cout;
            p521_u64_add3(&sum, &cout, acc[j], carry, 0);
            acc[j] = sum;
            carry = cout;
        }
        VERIFY_CHECK(carry == 0);
    }
}
static void p521_scalar_mul(p521_scalar *r, const p521_scalar *a, const p521_scalar *b) {
    uint64_t prod[18];
    uint64_t h0[9], m1[14], h1[5], m2[10];
    int i, ge;
    P521_SCALAR_VERIFY(a);
    P521_SCALAR_VERIFY(b);

    memset(prod, 0, sizeof(prod));
    p521_mul_acc(prod, 18, a->d, 9, b->d, 9);

    /* Split prod = L0 + 2^521 * H0. */
    memset(m1, 0, sizeof(m1));
    for (i = 0; i < 8; i++) m1[i] = prod[i];
    m1[8] = prod[8] & 0x1ffULL;
    for (i = 0; i < 8; i++) {
        h0[i] = (prod[i + 8] >> 9) | (prod[i + 9] << 55);
    }
    h0[8] = prod[16] >> 9;

    /* m1 = L0 + H0 * NC (< 2^780). */
    p521_mul_acc(m1, 14, h0, 9, p521_sc_nc, 5);

    /* Split m1 = L1 + 2^521 * H1 (H1 < 2^259, fits in 5 words). */
    memset(m2, 0, sizeof(m2));
    for (i = 0; i < 8; i++) m2[i] = m1[i];
    m2[8] = m1[8] & 0x1ffULL;
    for (i = 0; i < 4; i++) {
        h1[i] = (m1[i + 8] >> 9) | (m1[i + 9] << 55);
    }
    h1[4] = m1[12] >> 9;

    /* m2 = L1 + H1 * NC (< 2^521 + 2^518 < 2*n). */
    p521_mul_acc(m2, 10, h1, 5, p521_sc_nc, 5);
    VERIFY_CHECK(m2[9] == 0);

    ge = p521_sc_gte_n(m2);
    p521_sc_csub_n(r->d, m2, ge);

    secp256k1_memclear_explicit(prod, sizeof(prod));
    secp256k1_memclear_explicit(h0, sizeof(h0));
    secp256k1_memclear_explicit(m1, sizeof(m1));
    secp256k1_memclear_explicit(h1, sizeof(h1));
    secp256k1_memclear_explicit(m2, sizeof(m2));
    P521_SCALAR_VERIFY(r);
}

void tweak_mul(p521_scalar *key, const p521_scalar *tweak){ p521_scalar_mul(key,key,tweak); }
