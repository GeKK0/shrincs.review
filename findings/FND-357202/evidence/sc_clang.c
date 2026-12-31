#include "scalar_impl.h"
int w_add(p521_scalar *r, const p521_scalar *a, const p521_scalar *b){ return p521_scalar_add(r,a,b); }
void w_half(p521_scalar *r, const p521_scalar *a){ p521_scalar_half(r,a); }
void w_negate(p521_scalar *r, const p521_scalar *a){ p521_scalar_negate(r,a); }
