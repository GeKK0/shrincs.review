/* w1745: isolates 9x58 helpers as external functions for -S inspection. */
#include "field_impl.h"
void w1745_norm(p521_fe *r) { p521_fe_impl_normalize(r); }
void w1745_norm_weak(p521_fe *r) { p521_fe_impl_normalize_weak(r); }
void w1745_norm_var(p521_fe *r) { p521_fe_impl_normalize_var(r); }
int  w1745_ntz(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero(r); }
int  w1745_ntzv(const p521_fe *r) { return p521_fe_impl_normalizes_to_zero_var(r); }
void w1745_sbm(p521_fe *r, const unsigned char *a) { p521_fe_impl_set_bytes_mod(r, a); }
int  w1745_sbl(p521_fe *r, const unsigned char *a) { return p521_fe_impl_set_bytes_limit(r, a); }
void w1745_gb(unsigned char *r, const p521_fe *a) { p521_fe_impl_get_bytes(r, a); }
