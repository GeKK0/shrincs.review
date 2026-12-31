/* Minimal translation unit: the pinned scalar code only, no -D flags.
 * Build from the p521/ directory of rbitcoin-org/libsecp521r1 at
 * 5576d1da62415864b2046e0e208ad63f89d95258 with -Iinclude -Isrc -I../src. */
#include "scalar_impl.h"

int a2_sc_gte_n(const uint64_t *a) {
    return p521_sc_gte_n(a);
}

int a2_scalar_add(p521_scalar *r, const p521_scalar *a, const p521_scalar *b) {
    return p521_scalar_add(r, a, b);
}
