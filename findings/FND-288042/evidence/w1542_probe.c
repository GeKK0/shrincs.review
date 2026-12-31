#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
int wscmov(p521_scalar *r, const p521_scalar *a, int f) { p521_scalar_cmov(r, a, f); return 0; }
int wfecmov(p521_fe *r, const p521_fe *a, int f) { p521_fe_cmov(r, a, f); return 0; }
int wneg(p521_fe *r, const p521_fe *a, int m) { p521_fe_negate_unchecked(r, a, m); return 0; }
int wsub2(p521_fe *r, const p521_fe *a, const p521_fe *b) { p521_fe_sub2_unchecked(r, a, b, 1); return 0; }
int wnormweak(p521_fe *r) { p521_fe_normalize_weak(r); return 0; }
int wmulint(p521_fe *r, int k) { p521_fe_mul_int_unchecked(r, k); return 0; }
int wiszero(const p521_fe *a) { return p521_fe_is_zero(a); }
