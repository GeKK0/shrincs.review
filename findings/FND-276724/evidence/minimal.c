#include <stdint.h>
static void subb(uint64_t *diff, uint64_t *bout, uint64_t a, uint64_t b, uint64_t bin) {
    uint64_t lo = (a & 0xffffffffULL) - (b & 0xffffffffULL) - bin;
    uint64_t hi = (a >> 32) - (b >> 32) - (lo >> 63);
    *diff = (lo & 0xffffffffULL) | (hi << 32);
    *bout = hi >> 63;
}
void min_subb(uint64_t *d, uint64_t *b, uint64_t a, uint64_t bb, uint64_t bin) { subb(d, b, a, bb, bin); }
