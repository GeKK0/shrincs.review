#include "util.h"
#include "scalar_impl.h"
int wscmov(p521_scalar *r, const p521_scalar *a, int f) { p521_scalar_cmov(r, a, f); return 0; }
