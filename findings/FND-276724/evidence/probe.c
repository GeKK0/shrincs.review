#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
void w1432_subb(uint64_t *d, uint64_t *b, uint64_t a, uint64_t bb, uint64_t bin) { p521_u64_subb(d, b, a, bb, bin); }
int w1432_gte(const uint64_t *a) { return p521_sc_gte_n(a); }
void w1432_csub(uint64_t *r, const uint64_t *a, int cond) { p521_sc_csub_n(r, a, cond); }
int w1432_sadd(p521_scalar *r, const p521_scalar *a, const p521_scalar *b) { return p521_scalar_add(r, a, b); }
int w1432_ishigh(const p521_scalar *a) { return p521_scalar_is_high(a); }
