#include "scalar_impl.h"
extern void w_run_wide(p521_scalar *r, const unsigned char *b);
extern int w_run_high(const p521_scalar *a);
volatile unsigned w_marker = 0;
static uint32_t lcg(uint32_t *s){ *s = *s * 1664525u + 1013904223u; return *s; }
int main(void){
    p521_scalar r, a;
    unsigned char b[66];
    uint32_t s = 0x1234567u;
    int k, i;
    for (k = 0; k < 8; k++) {
        for (i = 0; i < 66; i++) b[i] = (unsigned char)(lcg(&s) >> 24);
        w_marker = (unsigned)(k + 1);
        w_run_wide(&r, b);
        for (i = 0; i < 9; i++) { uint64_t v = 0; int j; for (j = 0; j < 8; j++) v = (v << 8) | (uint64_t)(lcg(&s) >> 24); a.d[i] = v; }
        a.d[8] &= 0x1ffULL;
        w_marker = (unsigned)(k + 201);
        w_run_high(&a);
    }
    w_marker = 999;
    return (int)(r.d[0] & 1);
}
