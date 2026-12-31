#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
int w1432_siszero(const p521_scalar *a) { return p521_scalar_is_zero(a); }
int w1432_feequal(const p521_fe *a, const p521_fe *b) { return p521_fe_equal(a, b); }
void w1432_scmov(p521_scalar *r, const p521_scalar *a, int f) { p521_scalar_cmov(r, a, f); }
void w1432_memczero(unsigned char *p, size_t l, int f) { secp256k1_memczero(p, l, f); }
int w1432_ok(int ov1, int ov2, const p521_scalar *t) { return (int)(!ov1) & (int)(!ov2) & (int)(!p521_scalar_is_zero(t)); }
int w1432_r_eq(const unsigned char *a, const unsigned char *b) { unsigned char diff = 0; size_t i; for (i = 0; i < 66; i++) diff |= (unsigned char)(a[i] ^ b[i]); return (diff == 0); }
