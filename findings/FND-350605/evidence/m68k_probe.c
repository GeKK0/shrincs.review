/* The pinned p521_fe_normalizes_to_zero (field.h L113-116, 9x58 impl field_9x58_impl.h L139-157), unmodified
 * headers, wrapped in one non-inlined function so that its code can be read and its executed instructions counted.
 * Built for m68k with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (the 9x58 backend on a target without __int128) or without
 * it (the default there, 21x25). main() takes an input class and calls the probe once on an element of it:
 *   rand   limbs from a fixed pseudo-random sequence, within the magnitude-1 bound (a typical secret-derived value)
 *   zero   all limbs 0                             (value 0: the z0 == 0 term true)
 *   p      every limb at its mask                  (value p: the z1 == M and t8 == TOPM terms true)
 *   z1hi   every limb with its high 32-bit word at the mask's high word, low words random, not p
 *   t8hi   the top limb's high word at TOPM's, the other limbs random
 *   small  value 5                                 (z0's high word 0, its low word not)
 * It prints the verdict; the instruction count comes from qemu's exec trace of the probe's address range. */
#include <stdio.h>
#include <string.h>
#include "field_impl.h"
__attribute__((noinline)) int nz_probe(const p521_fe *r) { return p521_fe_normalizes_to_zero(r); }
static unsigned long long s = 0x123456789abcdefULL;
static unsigned long long rnd(void) { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; }
int main(int argc, char **argv) {
    p521_fe a; int i; const char *c = argc > 1 ? argv[1] : "rand"; int seed = argc > 2 ? argv[2][0] : 0;
    while (seed-- > 0) rnd();
    memset(&a, 0, sizeof(a));
#if P521_FE_N == 9
    for (i = 0; i < 9; i++) a.n[i] = rnd() & (i == 8 ? P521_FE_TOPM : P521_FE_M);
    if (!strcmp(c, "zero")) for (i = 0; i < 9; i++) a.n[i] = 0;
    if (!strcmp(c, "p")) for (i = 0; i < 9; i++) a.n[i] = (i == 8 ? P521_FE_TOPM : P521_FE_M);
    if (!strcmp(c, "z1hi")) { for (i = 0; i < 8; i++) a.n[i] = (P521_FE_M & 0xffffffff00000000ULL) | (rnd() & 0xfffffffeULL); }
    if (!strcmp(c, "t8hi")) a.n[8] = (P521_FE_TOPM & 0xffffffff00000000ULL) | (rnd() & 0xfffffffeULL);
    if (!strcmp(c, "small")) { for (i = 0; i < 9; i++) a.n[i] = 0; a.n[0] = 5; }
#else
    for (i = 0; i < 21; i++) a.n[i] = (uint32_t)rnd() & (i == 20 ? P521_FE_TOPM : P521_FE_M);
    if (!strcmp(c, "zero")) for (i = 0; i < 21; i++) a.n[i] = 0;
    if (!strcmp(c, "p")) for (i = 0; i < 21; i++) a.n[i] = (i == 20 ? P521_FE_TOPM : P521_FE_M);
    if (!strcmp(c, "z1hi")) { for (i = 0; i < 20; i++) a.n[i] = P521_FE_M & ~1u; }
    if (!strcmp(c, "t8hi")) a.n[20] = P521_FE_TOPM;
    if (!strcmp(c, "small")) { for (i = 0; i < 21; i++) a.n[i] = 0; a.n[0] = 5; }
#endif
#ifdef VERIFY
    a.magnitude = 1; a.normalized = 0;
#endif
    printf("%s: normalizes_to_zero = %d\n", c, nz_probe(&a));
    return 0;
}
