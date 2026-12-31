/* Variants, run: each constant-time site with a 64-bit equality (see variants.sh), unmodified pinned headers, in a
 * non-inlined wrapper, called once on an input of the class given; qemu's exec trace of the wrapper's address range
 * counts its executed instructions (var.sh). Classes: "rand" (random limbs) and inputs that make the high 32-bit
 * word of a compared 64-bit word equal to the constant it is compared with. */
#include <stdio.h>
#include <string.h>
#include "field_impl.h"
#include "scalar_impl.h"
__attribute__((noinline)) void w_normalize(p521_fe *r) { p521_fe_impl_normalize(r); }
__attribute__((noinline)) int w_is_zero(const p521_fe *r) { return p521_fe_impl_is_zero(r); }
__attribute__((noinline)) int w_set_bytes_limit(p521_fe *r, const unsigned char *a) { return p521_fe_impl_set_bytes_limit(r, a); }
__attribute__((noinline)) int w_scalar_is_zero(const p521_scalar *a) { return p521_scalar_is_zero(a); }
__attribute__((noinline)) int w_scalar_eq(const p521_scalar *a, const p521_scalar *b) { return p521_scalar_eq(a, b); }
static unsigned long long s = 0x9e3779b97f4a7c15ULL;
static unsigned long long rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; }
int main(int argc, char **argv) {
    const char *fn = argv[1], *c = argv[2]; p521_fe a; p521_scalar x, y; unsigned char b[66]; int i, ret = 0;
    memset(&a, 0, sizeof(a));
    for (i = 0; i < P521_FE_N; i++) a.n[i] = rnd() & (i == P521_FE_N - 1 ? P521_FE_TOPM : P521_FE_M);
    for (i = 0; i < 66; i++) b[i] = (unsigned char)rnd();
    b[0] &= 1;
    for (i = 0; i < (int)(sizeof(x.d) / sizeof(x.d[0])); i++) x.d[i] = rnd();
    y = x;
    if (!strcmp(fn, "normalize")) {
        /* hi: the top limb at TOPM and every other limb's high word at the mask's: the t8 == TOPM test's high
         * words equal and the m == M test's too, value still below p */
        if (!strcmp(c, "hi")) { for (i = 0; i < P521_FE_N - 1; i++) a.n[i] = P521_FE_M & ~(uint64_t)0xff; a.n[P521_FE_N - 1] = P521_FE_TOPM; }
        if (!strcmp(c, "top")) a.n[P521_FE_N - 1] = P521_FE_TOPM;
        w_normalize(&a); ret = (int)(a.n[0] & 1);
    } else if (!strcmp(fn, "is_zero")) {
        if (!strcmp(c, "small")) { memset(a.n, 0, sizeof(a.n)); a.n[0] = 5; }
        if (!strcmp(c, "zero")) memset(a.n, 0, sizeof(a.n));
        ret = w_is_zero(&a);
    } else if (!strcmp(fn, "set_bytes_limit")) {
        if (!strcmp(c, "allones")) { b[0] = 1; for (i = 1; i < 66; i++) b[i] = 0xff; b[65] = 0xfe; } /* p - 1 */
        if (!strcmp(c, "small")) { memset(b, 0, 66); b[65] = 5; }
        ret = w_set_bytes_limit(&a, b);
    } else if (!strcmp(fn, "scalar_is_zero")) {
        if (!strcmp(c, "small")) { memset(&x, 0, sizeof(x)); x.d[0] = 5; }
        if (!strcmp(c, "zero")) memset(&x, 0, sizeof(x));
        ret = w_scalar_is_zero(&x);
    } else if (!strcmp(fn, "scalar_eq")) {
        if (!strcmp(c, "diff")) y.d[0] ^= 1;          /* differ only in the lowest bit of word 0 */
        if (!strcmp(c, "diffhi")) y.d[0] ^= 1ULL << 63; /* differ in the high half of word 0 */
        ret = w_scalar_eq(&x, &y);
    }
    printf("%s %s: returns %d\n", fn, c, ret);
    return 0;
}
