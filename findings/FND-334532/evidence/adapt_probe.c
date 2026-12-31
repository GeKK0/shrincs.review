/* The question: on a failed completion, are all 132 bytes of sig132 zeroed, or only the
 * 66-byte s half? This drives the real library through its public entry point and checks
 * every one of the 132 byte positions, rather than the 132 bytes as a block, so that a
 * partial wipe would be reported by index and not merely as "not equal".
 *
 * It covers, in order: the four combinations of the two failure causes the question names;
 * the boundary scalars the project's own tests use for the order; every byte position of
 * the two inputs driven to a failing value; aliasing of the output with each input; and a
 * random run whose size the caller gives.
 *
 * Built against the pinned library as the project builds it, linked to the archive the
 * project's own Makefile produces.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "secp521r1.h"
#include "secp521r1_schnorrsig.h"

#define FILLS 4
static const unsigned char fill_byte[FILLS] = { 0x00, 0xff, 0x77, 0xa5 };

static unsigned char n_bytes[66];
static unsigned char n_plus_1[66];
static unsigned char n_minus_1[66];
static unsigned char zero66[66];
static unsigned char max66[66];
static unsigned char good_a[66];
static unsigned char good_b[66];

static int failures = 0;
static long calls = 0, fail_calls = 0, ok_calls = 0;
/* How often each of the 132 byte positions was left non-zero after a failing call. */
static long nonzero_at[132];
static long partial_wipes = 0;   /* a call that zeroed some bytes but not all */
static long full_wipes = 0;

static void hex(unsigned char *out, const char *h, size_t len) {
    size_t i;
    for (i = 0; i < len; i++) {
        unsigned int v;
        sscanf(h + 2 * i, "%2x", &v);
        out[i] = (unsigned char)v;
    }
}

/* One call. Returns the library's own return value. Records which bytes survived. */
static int one(const secp521r1_context *ctx, const unsigned char *presig,
               const unsigned char *secret, unsigned char fill, const char *what,
               int expect_valid) {
    unsigned char sig[132];
    int r, i, nz = 0;

    memset(sig, fill, sizeof(sig));
    r = secp521r1_adaptor_adapt(ctx, sig, presig, secret);
    calls++;

    if (r != 0) {
        ok_calls++;
        if (expect_valid == 0) {
            printf("    MISMATCH %s: the call succeeded where a failure was expected\n", what);
            failures++;
        }
        return r;
    }
    fail_calls++;
    if (expect_valid == 1) {
        printf("    MISMATCH %s: the call failed where success was expected\n", what);
        failures++;
    }
    for (i = 0; i < 132; i++) {
        if (sig[i] != 0) { nonzero_at[i]++; nz++; }
    }
    if (nz == 0) {
        full_wipes++;
    } else {
        /* A partial wipe is the defect the question asks about: report it in full. */
        int first = -1, last = -1;
        for (i = 0; i < 132; i++) if (sig[i] != 0) { if (first < 0) first = i; last = i; }
        printf("    NOT FULLY ZEROED %s (fill 0x%02x): %d of 132 bytes survived, first at "
               "index %d, last at index %d\n", what, fill, nz, first, last);
        partial_wipes++;
        failures++;
    }
    return r;
}

/* Every fill pattern, for one pair of inputs. */
static void all_fills(const secp521r1_context *ctx, const unsigned char *presig,
                      const unsigned char *secret, const char *what, int expect_valid) {
    int f;
    for (f = 0; f < FILLS; f++) {
        one(ctx, presig, secret, fill_byte[f], what, expect_valid);
    }
}

int main(int argc, char **argv) {
    secp521r1_context *ctx;
    unsigned char presig[132];
    unsigned char sig[132];
    long rounds = (argc > 1) ? atol(argv[1]) : 1000;
    long i;
    int k;
    unsigned int seed = 0x521adu;

    ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    if (ctx == NULL) { printf("no context\n"); return 2; }

    memset(zero66, 0, 66);
    memset(max66, 0xff, 66);
    hex(n_bytes,
        "01ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
        "fffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409", 66);
    memcpy(n_plus_1, n_bytes, 66);  n_plus_1[65] = (unsigned char)(n_plus_1[65] + 1);
    memcpy(n_minus_1, n_bytes, 66); n_minus_1[65] = (unsigned char)(n_minus_1[65] - 1);
    memset(good_a, 0, 66); good_a[65] = 0x07;
    memset(good_b, 0, 66); good_b[64] = 0x13; good_b[65] = 0x37;

    printf("=== the two causes of failure the question names, in all four combinations\n");
    printf("    (the s half of the pre-signature is bytes 66..131 of presig132; the output\n");
    printf("     sig132 is filled with a pattern before every call, and every one of its\n");
    printf("     132 byte positions is checked afterwards)\n");
    {
        struct { const unsigned char *z; const unsigned char *t; const char *name; int valid; } c[4] = {
            { NULL, NULL, "z in range, secret valid   -> success expected", 1 },
            { NULL, NULL, "z overflows, secret valid  -> failure expected", 0 },
            { NULL, NULL, "z in range, secret invalid -> failure expected", 0 },
            { NULL, NULL, "z overflows, secret invalid-> failure expected", 0 }
        };
        c[0].z = good_a; c[0].t = good_b;
        c[1].z = n_plus_1; c[1].t = good_b;
        c[2].z = good_a; c[2].t = zero66;
        c[3].z = n_plus_1; c[3].t = zero66;
        for (k = 0; k < 4; k++) {
            memset(presig, 0x5a, 66);              /* the R half, any bytes */
            memcpy(presig + 66, c[k].z, 66);       /* the s half, the scalar z */
            printf("  -- %s\n", c[k].name);
            all_fills(ctx, presig, c[k].t, c[k].name, c[k].valid);
        }
    }

    printf("\n=== the boundary scalars, as the project's own tests name them\n");
    {
        struct { const unsigned char *v; const char *name; int z_valid; } b[6] = {
            /* z == 0 is a valid pre-signature scalar: the file's own note at line 263
               says 0 <= s < n is valid in Schnorr, so only the adaptor secret rejects 0 */
            { NULL, "0", 1 }, { NULL, "n - 1", 1 }, { NULL, "n", 0 },
            { NULL, "n + 1", 0 }, { NULL, "2^521", 0 }, { NULL, "2^528 - 1", 0 }
        };
        unsigned char two521[66];
        memset(two521, 0, 66); two521[0] = 0x02;
        b[0].v = zero66; b[1].v = n_minus_1; b[2].v = n_bytes; b[3].v = n_plus_1;
        b[4].v = two521; b[5].v = max66;
        for (k = 0; k < 6; k++) {
            /* as the pre-signature's scalar, with a valid secret: fails unless z < n */
            memset(presig, 0x5a, 66);
            memcpy(presig + 66, b[k].v, 66);
            printf("  -- z = %s, secret valid\n", b[k].name);
            all_fills(ctx, presig, good_b, b[k].name, b[k].z_valid);
            /* as the adaptor secret, with a valid z: fails unless 0 < t < n */
            memset(presig, 0x5a, 66);
            memcpy(presig + 66, good_a, 66);
            printf("  -- secret = %s, z valid\n", b[k].name);
            all_fills(ctx, presig, b[k].v, b[k].name, (k == 1) ? 1 : 0);
        }
    }

    printf("\n=== each byte position of the inputs driven to a failing value\n");
    printf("    (the secret set to zero one byte at a time is still a valid secret until\n");
    printf("     every byte is zero, so this walks the top byte of z instead, which makes\n");
    printf("     z >= n, and checks the wipe at each of the 66 positions)\n");
    {
        long before = failures;
        for (k = 0; k < 66; k++) {
            memset(presig, 0x5a, 66);
            memcpy(presig + 66, n_bytes, 66);
            presig[66 + k] = 0xff;             /* at or above n however the byte lands */
            one(ctx, presig, good_b, 0x77, "a byte of z raised", 0);
        }
        printf("    66 positions walked, new failures: %ld\n", failures - before);
    }

    printf("\n=== the output aliasing each input\n");
    {
        unsigned char buf[132];
        int nz, j;
        /* sig132 == presig132 */
        memset(buf, 0x5a, 66);
        memcpy(buf + 66, n_plus_1, 66);
        k = secp521r1_adaptor_adapt(ctx, buf, buf, good_b);
        calls++;
        nz = 0; for (j = 0; j < 132; j++) if (buf[j] != 0) nz++;
        printf("    sig132 == presig132, failing: returned %d, bytes left non-zero: %d\n", k, nz);
        if (k == 0 && nz != 0) { printf("    NOT FULLY ZEROED in the aliased case\n"); failures++; }
        /* sig132 == presig132, succeeding: the input is overwritten by design */
        memset(buf, 0x5a, 66);
        memcpy(buf + 66, good_a, 66);
        k = secp521r1_adaptor_adapt(ctx, buf, buf, good_b);
        calls++;
        printf("    sig132 == presig132, succeeding: returned %d, R half preserved: %s\n",
               k, (memcmp(buf, "\x5a\x5a\x5a\x5a", 4) == 0) ? "yes" : "no");
        /* the secret inside the output buffer */
        memset(buf, 0x5a, 66);
        memcpy(buf + 66, n_plus_1, 66);
        memcpy(sig, buf, 132);
        memcpy(sig + 66, good_b, 66);
        k = secp521r1_adaptor_adapt(ctx, sig, buf, sig + 66);
        calls++;
        nz = 0; for (j = 0; j < 132; j++) if (sig[j] != 0) nz++;
        printf("    the secret read from inside sig132, failing: returned %d, bytes left "
               "non-zero: %d\n", k, nz);
        if (k == 0 && nz != 0) { printf("    NOT FULLY ZEROED with the secret aliased\n"); failures++; }
    }

    printf("\n=== a random run, both causes mixed\n");
    for (i = 0; i < rounds; i++) {
        unsigned char secret[66];
        int j, expect_fail;
        for (j = 0; j < 132; j++) { seed = seed * 1103515245u + 12345u; presig[j] = (unsigned char)(seed >> 16); }
        for (j = 0; j < 66; j++)  { seed = seed * 1103515245u + 12345u; secret[j] = (unsigned char)(seed >> 16); }
        /* a sixth of the cases are driven to each cause on purpose */
        if ((i % 6) == 0) memcpy(presig + 66, n_plus_1, 66);
        if ((i % 6) == 1) memset(secret, 0, 66);
        if ((i % 6) == 2) memcpy(secret, n_bytes, 66);
        /* presig[66] is the top byte of z: random bytes almost always overflow, since
           n's top byte is 0x01, so most random cases fail at the overflow test */
        expect_fail = -1;   /* unknown: the library decides, only the wipe is judged */
        {
            unsigned char s[132];
            int r, nz = 0;
            memset(s, fill_byte[i & 3], 132);
            r = secp521r1_adaptor_adapt(ctx, s, presig, secret);
            calls++;
            if (r == 0) {
                fail_calls++;
                for (j = 0; j < 132; j++) if (s[j] != 0) { nonzero_at[j]++; nz++; }
                if (nz) {
                    int first = -1, last = -1;
                    for (j = 0; j < 132; j++) if (s[j] != 0) { if (first < 0) first = j; last = j; }
                    printf("    NOT FULLY ZEROED random case %ld (fill 0x%02x): %d of 132 bytes "
                           "survived, first at index %d, last at index %d\n",
                           i, fill_byte[i & 3], nz, first, last);
                    partial_wipes++; failures++;
                } else full_wipes++;
            } else {
                ok_calls++;
            }
            (void)expect_fail;
        }
    }

    printf("\n=== totals\n");
    printf("    calls                : %ld\n", calls);
    printf("    returned failure     : %ld\n", fail_calls);
    printf("    returned success     : %ld\n", ok_calls);
    printf("    failing calls whose 132 bytes were all zero : %ld\n", full_wipes);
    printf("    failing calls that left any byte non-zero   : %ld\n", partial_wipes);
    {
        int worst = -1;
        for (k = 0; k < 132; k++) if (nonzero_at[k]) { worst = k; break; }
        printf("    first byte position ever left non-zero after a failure: %s\n",
               worst < 0 ? "none of the 132" : "see above");
    }
    printf("    mismatches and partial wipes : %d\n", failures);
    secp521r1_context_destroy(ctx);
    if (failures) { printf("PROBE FAILED\n"); return 1; }
    printf("PROBE PASSED: every failing call left all 132 bytes zero\n");
    return 0;
}
