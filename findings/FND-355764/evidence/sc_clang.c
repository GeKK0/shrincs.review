#include "scalar_impl.h"
void w_run_wide(p521_scalar *r, const unsigned char *b){ p521_scalar_set_b66_wide(r, b); }
int w_run_high(const p521_scalar *a){ return p521_scalar_is_high(a); }
