#include <stdint.h>
void min_cmov(uint64_t *r, const uint64_t *a, int flag) {
    uint64_t mask0, mask1;
    volatile int vflag = flag;
    int i;
    mask0 = (uint64_t)vflag + ~((uint64_t)0);
    mask1 = ~mask0;
    for (i = 0; i < 9; i++) {
        r[i] = (r[i] & mask0) | (a[i] & mask1);
    }
}
