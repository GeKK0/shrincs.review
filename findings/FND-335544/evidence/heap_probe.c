/* The same two questions as the main driver, but with every 66-byte buffer obtained from
 * malloc at exactly 66 bytes, so that a write one byte short or one byte long is a real
 * memory error rather than a change to a neighbouring stack byte. Built under the address,
 * undefined-behaviour, memory and integer sanitizers and under Valgrind.
 *
 * It squeezes 66 bytes from the hash into such a buffer, reduces it with the pinned
 * p521_scalar_set_b66_wide, and compares the result with a reduction done here by plain
 * shift-and-subtract long division, which shares no code with the library. It also reads
 * every byte of the buffer back afterwards, so that an unwritten byte shows up under the
 * memory sanitizer as a use of uninitialised memory.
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

static int be_cmp(const unsigned char *a, const unsigned char *b, int n) {
    int i;
    for (i = 0; i < n; i++) if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    return 0;
}

static void be_sub(unsigned char *a, const unsigned char *b, int n) {
    int i, borrow = 0;
    for (i = n - 1; i >= 0; i--) {
        int d = (int)a[i] - (int)b[i] - borrow;
        if (d < 0) { d += 256; borrow = 1; } else borrow = 0;
        a[i] = (unsigned char)d;
    }
}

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
        if (carry || be_cmp(rem, n, 66) >= 0) be_sub(rem, n, 66);
    }
    memcpy(r, rem, 66);
}

int main(int argc, char **argv) {
    long cases = argc > 1 ? atol(argv[1]) : 1000;
    long i, j, mismatch = 0, differ = 0, sum = 0;
    unsigned char n[66];
    unsigned long long st = 0x51217ea1dea10003ull;

    {
        p521_scalar one, minus1;
        p521_scalar_set_int(&one, 1);
        p521_scalar_negate(&minus1, &one);
        p521_scalar_get_b66(n, &minus1);
        for (j = 65; j >= 0; j--) if (++n[j]) break;
    }

    printf("=== %ld cases, every buffer a 66-byte allocation of its own\n", cases);
    for (i = 0; i < cases; i++) {
        unsigned char *buf = (unsigned char *)malloc(66);
        unsigned char *out = (unsigned char *)malloc(66);
        unsigned char *want = (unsigned char *)malloc(66);
        unsigned char *msk = (unsigned char *)malloc(66);
        unsigned char *want_msk = (unsigned char *)malloc(66);
        unsigned char seed[32];
        p521_shake256 sh;
        p521_scalar s;
        char tag[24];

        if (!buf || !out || !want || !msk || !want_msk) { printf("    out of memory\n"); return 2; }
        for (j = 0; j < 32; j++) {
            st = st * 6364136223846793005ull + 1442695040888963407ull;
            seed[j] = (unsigned char)(st >> 33);
        }
        sprintf(tag, "probe/heap/%ld", i % 97);

        /* the hash writes the buffer; nothing else does, so every byte read back below was
           either written here or is uninitialised memory the sanitizer will name */
        p521_shake256_v4_init(&sh, tag, strlen(tag), 66);
        p521_shake256_v4_write_frame(&sh, seed, 32);
        p521_shake256_v4_finish(&sh, buf, 66);

        for (j = 0; j < 66; j++) sum += buf[j];   /* reads all 66, including the last */

        p521_scalar_set_b66_wide(&s, buf);
        p521_scalar_get_b66(out, &s);
        be_mod(want, buf, n);
        if (memcmp(out, want, 66) != 0) {
            if (mismatch < 3) {
                printf("    MISMATCH case %ld, hi=%d\n", i, buf[0] >> 1);
            }
            mismatch++;
        }
        memcpy(msk, buf, 66);
        msk[0] = (unsigned char)(msk[0] & 0x01);
        be_mod(want_msk, msk, n);
        if (memcmp(want, want_msk, 66) != 0) differ++;

        free(buf); free(out); free(want); free(msk); free(want_msk);
    }

    printf("    disagreements with the independent reduction : %ld\n", mismatch);
    printf("    cases where masking instead of folding would change the answer : %ld of %ld\n",
           differ, cases);
    printf("    checksum of every byte read back (so the reads are not optimised away): %ld\n", sum);
    printf("=== %s\n", mismatch ? "HEAP RUN FAILED" : "HEAP RUN PASSED");
    return mismatch ? 1 : 0;
}
