#include "util.h"
#include "field_impl.h"
int w(p521_fe *r, const p521_fe *a, const p521_fe *b) { p521_fe_sub2(r, a, b, 1); return 0; }
