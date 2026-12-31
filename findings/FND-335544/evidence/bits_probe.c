/* The question: when a caller asks p521_shake256_v4_finish for 66 bytes (528 bits) and uses
 * the result as a 521-bit P-521 value, what happens to the 7 excess bits of out[0] -- are
 * they masked, reduced, or checked -- and does any 66-byte buffer suffer an off-by-one?
 *
 * This drives the pinned code itself. It is built from the same headers the project's own
 * tests use, so the functions under review are the pinned ones and not a copy.
 *
 * It prints, for every case, the 66 input bytes and the 66 bytes the library produces, so
 * that an independent big-integer check can verify each line: for the wide reduction the
 * output must equal the whole 528-bit input modulo the group order, and for the masked path
 * it must equal the input with its top 7 bits cleared. Nothing here judges the arithmetic;
 * the checking is done outside, against a different implementation of integers.
 *
 * It also places each 66-byte buffer inside a larger block with known bytes either side, so
 * that a write one byte short or one byte long is visible.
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

static void put(const char *what, const unsigned char *b) {
    int i;
    printf("%s ", what);
    for (i = 0; i < 66; i++) printf("%02x", b[i]);
    printf("\n");
}

/* One case of the wide reduction: the path the seven unmasked callers take. */
static void wide_case(const char *name, const unsigned char *in) {
    p521_scalar s;
    unsigned char out[66];
    p521_scalar_set_b66_wide(&s, in);
    p521_scalar_get_b66(out, &s);
    printf("WIDE %s\n", name);
    put("  in ", in);
    put("  out", out);
}

/* One case of the masked path: the three Silent Payments callers, which clear the top
   7 bits and then reject a value that is zero or at least the order. */
static void masked_case(const char *name, const unsigned char *in) {
    p521_scalar s;
    unsigned char buf[66], out[66];
    int overflow = 0, zero;
    memcpy(buf, in, 66);
    buf[0] &= 0x01;                 /* exactly what the three callers write */
    p521_scalar_set_b66(&s, buf, &overflow);
    zero = p521_scalar_is_zero(&s);
    p521_scalar_get_b66(out, &s);
    printf("MASKED %s overflow=%d zero=%d\n", name, overflow, zero);
    put("  in ", in);
    put("  msk", buf);
    put("  out", out);
}

int main(void) {
    unsigned char in[66];
    int i, j;
    unsigned long long st = 0x521b17c0ffee0001ull;

    printf("=== the order and the constant the fold uses, as the library holds them\n");
    {
        p521_scalar one, minus1;
        unsigned char b[66];
        p521_scalar_set_int(&one, 1);
        p521_scalar_negate(&minus1, &one);
        p521_scalar_get_b66(b, &minus1);
        put("ORDER-MINUS-1", b);
    }

    printf("\n=== every value the 7 excess bits can take, with the low 521 bits at both ends\n");
    printf("    (128 values of the top 7 bits, each with the low bits all zero, all one, and\n");
    printf("     one fixed pattern; if the bits were masked away rather than reduced, every\n");
    printf("     group of three below would repeat the hi = 0 group)\n");
    for (i = 0; i < 128; i++) {
        char nm[64];
        /* low 521 bits = 0 */
        memset(in, 0, 66);
        in[0] = (unsigned char)(i << 1);
        sprintf(nm, "hi=%d lo=0", i);
        wide_case(nm, in);
        /* low 521 bits all one */
        memset(in, 0xff, 66);
        in[0] = (unsigned char)((i << 1) | 0x01);
        sprintf(nm, "hi=%d lo=2^521-1", i);
        wide_case(nm, in);
        /* a fixed pattern in the low bits */
        for (j = 0; j < 66; j++) in[j] = (unsigned char)(0x5a + j);
        in[0] = (unsigned char)((i << 1) | (in[0] & 0x01));
        sprintf(nm, "hi=%d lo=pattern", i);
        wide_case(nm, in);
    }

    printf("\n=== the boundaries the order itself sits on\n");
    {
        p521_scalar one, minus1, zero_s;
        unsigned char nb[66];
        p521_scalar_set_int(&one, 1);
        p521_scalar_negate(&minus1, &one);
        p521_scalar_get_b66(nb, &minus1);          /* n - 1 */
        wide_case("n-1", nb);
        /* n itself: add one to n-1 by hand, big-endian */
        memcpy(in, nb, 66);
        for (j = 65; j >= 0; j--) { if (++in[j]) break; }
        wide_case("n", in);
        for (j = 65; j >= 0; j--) { if (++in[j]) break; }
        wide_case("n+1", in);
        memset(in, 0, 66); wide_case("0", in);
        memset(in, 0, 66); in[65] = 1; wide_case("1", in);
        memset(in, 0, 66); in[0] = 0x02; wide_case("2^521", in);
        memset(in, 0, 66); in[0] = 0x02; in[65] = 1; wide_case("2^521+1", in);
        memset(in, 0xff, 66); in[0] = 0x01; wide_case("2^521-1", in);
        memset(in, 0xff, 66); wide_case("2^528-1", in);
        p521_scalar_set_int(&zero_s, 0);
        (void)zero_s;
    }

    printf("\n=== the masked path the three Silent Payments callers take\n");
    {
        unsigned char nb[66];
        p521_scalar one, minus1;
        p521_scalar_set_int(&one, 1);
        p521_scalar_negate(&minus1, &one);
        p521_scalar_get_b66(nb, &minus1);
        masked_case("n-1", nb);
        memcpy(in, nb, 66);
        for (j = 65; j >= 0; j--) { if (++in[j]) break; }
        masked_case("n", in);
        memset(in, 0xff, 66); masked_case("2^528-1", in);
        memset(in, 0, 66); masked_case("0", in);
        memset(in, 0, 66); in[0] = 0xfe; masked_case("only the 7 excess bits set", in);
        memset(in, 0, 66); in[0] = 0xff; masked_case("the excess bits and bit 520", in);
    }

    printf("\n=== a random run over both paths\n");
    for (i = 0; i < 2000; i++) {
        char nm[32];
        for (j = 0; j < 66; j++) {
            st = st * 6364136223846793005ull + 1442695040888963407ull;
            in[j] = (unsigned char)(st >> 33);
        }
        sprintf(nm, "random-%d", i);
        wide_case(nm, in);
        if ((i % 4) == 0) masked_case(nm, in);
    }

    printf("\n=== whether a 66-byte squeeze writes exactly 66 bytes\n");
    printf("    (the buffer sits inside a larger block whose bytes either side are known;\n");
    printf("     a write one short or one long shows as a changed guard or an unwritten byte)\n");
    {
        int bad = 0, outside = 0;
        for (i = 0; i < 64; i++) {
            unsigned char block[80];
            p521_shake256 sh;
            unsigned char tagbuf[8];
            memset(block, 0xa5, sizeof(block));
            sprintf((char *)tagbuf, "t%d", i);
            p521_shake256_v4_init(&sh, (const char *)tagbuf, strlen((const char *)tagbuf), 66);
            p521_shake256_v4_write_frame(&sh, block, 4);
            p521_shake256_v4_finish(&sh, block + 7, 66);
            for (j = 0; j < 7; j++) if (block[j] != 0xa5) outside++;
            for (j = 7 + 66; j < 80; j++) if (block[j] != 0xa5) outside++;
            /* the last byte of the window must have been written: it is 0xa5 only by
               chance, about one time in 256, so a run of 64 that never changes it would
               mean the last byte is not written at all */
            if (block[7 + 65] == 0xa5) bad++;
        }
        printf("    64 squeezes: guard bytes changed outside the 66-byte window: %d\n", outside);
        printf("    squeezes whose last window byte stayed at the fill value: %d of 64\n", bad);
    }

    printf("\n=== done\n");
    return 0;
}
