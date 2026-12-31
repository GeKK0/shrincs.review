/* w1735: isolates the four 21x25 normalize routines as external functions for -S inspection. */
#include "field_impl.h"
void w1735_norm(p521_fe *r) { p521_fe_impl_normalize(r); }
void w1735_norm_weak(p521_fe *r) { p521_fe_impl_normalize_weak(r); }
void w1735_norm_var(p521_fe *r) { p521_fe_impl_normalize_var(r); }
int w1735_ntz(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero(r); }
