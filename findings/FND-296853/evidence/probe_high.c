#include "field.h"
#include "field_impl.h"
#include "scalar.h"
#include "scalar_impl.h"
__attribute__((noinline)) int w_isz(const p521_scalar *a) { return p521_scalar_is_zero(a); }
__attribute__((noinline)) int w_ish(const p521_scalar *a) { return p521_scalar_is_high(a); }
__attribute__((noinline)) void w_neg(p521_scalar *r, const p521_scalar *a) { p521_scalar_negate(r, a); }
__attribute__((noinline)) int w_cneg(p521_scalar *r, int f) { return p521_scalar_cond_negate(r, f); }
__attribute__((noinline)) int w_eq(const p521_scalar *a, const p521_scalar *b) { return p521_scalar_eq(a, b); }
__attribute__((noinline)) int w_is1(const p521_scalar *a) { return p521_scalar_is_one(a); }
__attribute__((noinline)) void w_ish_obs(const p521_scalar *a, p521_scalar *r, int *hi) {
    *hi = p521_scalar_is_high(a);
    if (*hi) p521_scalar_negate(r, a);
}
