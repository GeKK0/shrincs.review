#include "util.h"
#include "field_impl.h"
int w(p521_fe *r, volatile int a) { p521_fe_add_int(r, a); return 0; }
