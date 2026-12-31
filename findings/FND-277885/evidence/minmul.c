#include "util.h"
#include "field_impl.h"
void w1445_femul(p521_fe *r, const p521_fe *a, const p521_fe *b) { p521_fe_mul(r, a, b); }
void w1445_fesqr(p521_fe *r, const p521_fe *a) { p521_fe_sqr(r, a); }
