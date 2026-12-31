/* Move 13: p521_fe_set_bytes_limit, the entry point where the p test meets outside bytes, given
 * what a careless caller would pass: 0, 1, p-1, p, p+1, p+2, 2^521, 2^521+1, 2^528-1 (66 bytes of
 * 0xff), and p with one byte changed in each position; it must refuse every value >= p and
 * accept the others, and an accepted one must read back as the same bytes. Both layouts.
 * Written for this lease. */
#include <stdio.h>
#include <string.h>
#include "secp521r1.c"
static void be_add(unsigned char *b, int v) { int i = 65; while (v && i >= 0) { int s = b[i] + v; b[i] = (unsigned char)s; v = s >> 8; i--; } }
static int ge_p(const unsigned char *b) { int i; if (b[0] > 1) return 1; if (b[0] < 1) return 0; for (i = 1; i < 66; i++) if (b[i] != 0xff) return 0; return 1; }
int main(void) {
    unsigned char p[66], b[66], back[66]; int i, k, bad = 0, n = 0, refused = 0;
    memset(p, 0xff, 66); p[0] = 0x01;
    for (k = 0; k < 9 + 66; k++) {
        p521_fe r; int ok, want;
        switch (k) {
        case 0: memset(b, 0, 66); break;
        case 1: memset(b, 0, 66); b[65] = 1; break;
        case 2: memcpy(b, p, 66); b[65] = 0xfe; break;
        case 3: memcpy(b, p, 66); break;
        case 4: memcpy(b, p, 66); be_add(b, 1); break;
        case 5: memcpy(b, p, 66); be_add(b, 2); break;
        case 6: memset(b, 0, 66); b[0] = 2; break;
        case 7: memset(b, 0, 66); b[0] = 2; b[65] = 1; break;
        case 8: memset(b, 0xff, 66); break;
        default: memcpy(b, p, 66); b[k - 9] ^= 0x10; break;
        }
        want = !ge_p(b);
        ok = p521_fe_impl_set_bytes_limit(&r, b);
        n++; refused += !ok;
        if (ok) { p521_fe_impl_get_bytes(back, &r); if (memcmp(back, b, 66) != 0) { bad++; printf("readback differs at case %d\n", k); } }
        if (ok != want) { bad++; printf("case %d: returned %d, should be %d\n", k, ok, want); }
    }
    printf("%d limbs: %d inputs, %d refused as >= p, wrong %d\n", P521_FE_N, n, refused, bad);
    return bad != 0;
}
