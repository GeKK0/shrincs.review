#include "util.h"
#include "field_impl.h"
int w(p521_fe *r) { p521_fe_add_int(r, 1); return 0; }
