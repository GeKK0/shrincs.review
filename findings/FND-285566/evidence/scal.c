#include "util.h"
#include "scalar_impl.h"
int wcmov(p521_scalar *r, const p521_scalar *a, int flag) { p521_scalar_cmov(r, a, flag); return 0; }
int whigh(const p521_scalar *a) { return p521_scalar_is_high(a); }
int wzero(const p521_scalar *a) { return p521_scalar_is_zero(a); }
int wneg(p521_scalar *r, const p521_scalar *a) { p521_scalar_negate(r, a); return 0; }
