#include "field_impl.h"
void w_run_mul(p521_fe *r, const p521_fe *a, const p521_fe *b){ p521_fe_mul(r,a,b); }
void w_run_sqr(p521_fe *r, const p521_fe *a){ p521_fe_sqr(r,a); }
p521_fe w_out;
