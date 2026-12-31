#include "util.h"
#include "field_impl.h"
int w(p521_fe *r, const p521_fe *a) { p521_fe_add(r, a); return 0; }
