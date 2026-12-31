#include "src/util.h"
#include "p521/src/scalar_impl.h"

void probe_mul64(uint64_t *hi, uint64_t *lo, uint64_t a, uint64_t b) {
    p521_mul64(hi, lo, a, b);
}
