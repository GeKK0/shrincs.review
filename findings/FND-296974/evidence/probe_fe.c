#include "field.h"
#include "field_impl.h"
__attribute__((noinline)) int w1682_f_equal(const p521_fe *a, const p521_fe *b) { return p521_fe_equal(a, b); }
__attribute__((noinline)) int w1682_f_ntz(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero(r); }
__attribute__((noinline)) void w1682_f_norm(p521_fe *r) { p521_fe_impl_normalize(r); }
