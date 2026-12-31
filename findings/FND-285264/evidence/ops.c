#include "util.h"
#include "field_impl.h"
int wadd(p521_fe *r, const p521_fe *a) { p521_fe_add(r, a); return 0; }
int wneg(p521_fe *r, const p521_fe *a, int m) { p521_fe_negate_unchecked(r, a, m); return 0; }
int wsub(p521_fe *r, const p521_fe *a, const p521_fe *b, int m) { p521_fe_sub_unchecked(r, a, b, m); return 0; }
int wmul(p521_fe *r, int a) { p521_fe_mul_int_unchecked(r, a); return 0; }
int whalf(p521_fe *r) { p521_fe_half(r); return 0; }
