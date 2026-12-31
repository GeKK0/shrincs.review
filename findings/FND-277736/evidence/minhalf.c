#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
void w1445_half(p521_scalar *r, const p521_scalar *a) { p521_scalar_half(r, a); }
void w1445_add(p521_scalar *r, const p521_scalar *a, const p521_scalar *b) { p521_scalar_add(r, a, b); }
void w1445_cadd(p521_scalar *r, unsigned int bit, int flag) { p521_scalar_cadd_bit(r, bit, flag); }
void w1445_neg(p521_scalar *r, const p521_scalar *a) { p521_scalar_negate(r, a); }
