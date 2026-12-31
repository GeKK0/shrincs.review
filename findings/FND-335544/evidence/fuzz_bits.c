/* A fuzzer for the one question, run against a reference that shares no code with the
 * library: the 528-bit input is reduced modulo the group order here by plain bit-by-bit
 * shift-and-subtract long division on bytes, which is slow and obviously right, and the
 * result is compared with what the pinned p521_scalar_set_b66_wide produces.
 *
 * The order itself is not written in as a constant: it is read out of the library, as
 * p521_scalar_get_b66 of -1, plus one. So if the library's own idea of the order were wrong
 * this would not notice -- that is not the question being asked here; the question is what
 * happens to the top 7 bits, and the reference answers it by reducing the whole 528-bit
 * value including them.
 *
 * Each case also records whether masking the 7 bits away instead of folding them in would
 * have given a different answer, which is the measurement the question actually asks for.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "assumptions.h"
#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
#include "group_impl.h"
#include "shake256_impl.h"

/* --- 66-byte big-endian arithmetic, independent of the library ------------------------ */

static int be_cmp(const unsigned char *a, const unsigned char *b, int n) {
    int i;
    for (i = 0; i < n; i++) {
        if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    }
    return 0;
}

/* a -= b, both n bytes, a >= b */
static void be_sub(unsigned char *a, const unsigned char *b, int n) {
    int i, borrow = 0;
    for (i = n - 1; i >= 0; i--) {
        int d = (int)a[i] - (int)b[i] - borrow;
        if (d < 0) { d += 256; borrow = 1; } else { borrow = 0; }
        a[i] = (unsigned char)d;
    }
}

/* r = a mod n, where a is 66 bytes and n is 66 bytes, by shift-and-subtract over all 528
   bits: the remainder is built one bit at a time, which needs nothing but compare and
   subtract. */
static void be_mod(unsigned char *r, const unsigned char *a, const unsigned char *n) {
    unsigned char rem[66];
    int bit, i;
    memset(rem, 0, 66);
    for (bit = 0; bit < 528; bit++) {
        int carry = (a[bit >> 3] >> (7 - (bit & 7))) & 1;
        for (i = 65; i >= 0; i--) {
            int nc = (rem[i] >> 7) & 1;
            rem[i] = (unsigned char)((rem[i] << 1) | carry);
            carry = nc;
        }
        /* the remainder is always below n, which is below 2^521, so doubling it cannot
           carry out of 66 bytes; the carry is read and tested all the same, so that a run
           in which it ever fired would show up as a wrong answer rather than silently. */
        if (carry || be_cmp(rem, n, 66) >= 0) {
            be_sub(rem, n, 66);
        }
    }
    memcpy(r, rem, 66);
}

int main(int argc, char **argv) {
    long cases = argc > 1 ? atol(argv[1]) : 20000;
    unsigned char n[66], in[66], want[66], got[66], masked_in[66], want_masked[66];
    long i, j, mismatch = 0, differ = 0, same = 0, hi_zero = 0;
    long hi_hist[128];
    unsigned long long st = 0x66b1a5c0ffee0007ull;

    memset(hi_hist, 0, sizeof(hi_hist));
    {   /* the order, read out of the library */
        p521_scalar one, minus1;
        p521_scalar_set_int(&one, 1);
        p521_scalar_negate(&minus1, &one);
        p521_scalar_get_b66(n, &minus1);
        for (j = 65; j >= 0; j--) { if (++n[j]) break; }
    }
    printf("=== the order this run reduces by, read out of the library itself\n    n = 0x");
    for (i = 0; i < 66; i++) printf("%02x", n[i]);
    printf("\n");
    printf("=== cases: %ld random 66-byte values, each reduced twice\n", cases);

    for (i = 0; i < cases; i++) {
        p521_scalar s;
        int hi;
        for (j = 0; j < 66; j++) {
            st = st * 6364136223846793005ull + 1442695040888963407ull;
            in[j] = (unsigned char)(st >> 33);
        }
        /* a quarter of the cases get an extreme low half, to put the single conditional
           subtraction of the fold under pressure */
        if ((i & 3) == 1) { memset(in + 1, 0xff, 65); }
        if ((i & 3) == 2) { memset(in + 1, 0x00, 65); }

        hi = in[0] >> 1;
        hi_hist[hi]++;
        if (hi == 0) hi_zero++;

        p521_scalar_set_b66_wide(&s, in);
        p521_scalar_get_b66(got, &s);
        be_mod(want, in, n);
        if (memcmp(got, want, 66) != 0) {
            if (mismatch < 4) {
                printf("    MISMATCH case %ld\n      in   0x", i);
                for (j = 0; j < 66; j++) printf("%02x", in[j]);
                printf("\n      got  0x");
                for (j = 0; j < 66; j++) printf("%02x", got[j]);
                printf("\n      want 0x");
                for (j = 0; j < 66; j++) printf("%02x", want[j]);
                printf("\n");
            }
            mismatch++;
        }
        /* what masking the 7 bits away would have given instead */
        memcpy(masked_in, in, 66);
        masked_in[0] &= 0x01;
        be_mod(want_masked, masked_in, n);
        if (memcmp(want, want_masked, 66) == 0) same++; else differ++;
    }

    printf("\n=== results\n");
    printf("    cases where the library disagreed with the independent reduction : %ld\n", mismatch);
    printf("    cases where masking the 7 bits away would change the answer      : %ld\n", differ);
    printf("    cases where it would not (the 7 bits were all zero or folded to the\n");
    printf("      same residue)                                                  : %ld\n", same);
    printf("    cases whose 7 bits were all zero                                 : %ld\n", hi_zero);
    {
        long seen = 0;
        for (i = 0; i < 128; i++) if (hi_hist[i]) seen++;
        printf("    distinct values of the 7 bits seen                               : %ld of 128\n", seen);
    }
    printf("\n=== %s\n", mismatch ? "FUZZ FAILED" : "FUZZ PASSED");
    return mismatch ? 1 : 0;
}
