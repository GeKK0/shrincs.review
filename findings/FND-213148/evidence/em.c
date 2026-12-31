/* L6: emulation entry points (no CSR use) for pinned p521_scalar_mul, rv32emc. */
#include <stddef.h>
#include <string.h>
#include "assumptions.h"
#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
#define IN  ((unsigned char *)0x20080000)
#define OUT ((unsigned char *)0x20081000)
static p521_scalar ga, gb, gr;
/* em_load: parse inputs (not timed). em_mul: ONLY p521_scalar_mul (timed by the model). em_out: serialize (not timed). */
void em_load(void){ int of; p521_scalar_set_b66(&ga, IN, &of); p521_scalar_set_b66(&gb, IN+66, &of); }
void em_mul(void){ p521_scalar_mul(&gr, &ga, &gb); }
void em_out(void){ p521_scalar_get_b66(OUT, &gr); }
int main(void){return 0;}
