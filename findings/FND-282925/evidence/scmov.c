#include "util.h"
#include "field_impl.h"
#include "group_impl.h"
void fsc(p521_fe_storage *r, const p521_fe_storage *a, int f) { p521_fe_storage_cmov(r, a, f); }
void gsc(p521_ge_storage *r, const p521_ge_storage *a, int f) { p521_ge_storage_cmov(r, a, f); }
