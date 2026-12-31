#include "scalar_impl.h"
extern int w_add(p521_scalar *r, const p521_scalar *a, const p521_scalar *b);
extern void w_half(p521_scalar *r, const p521_scalar *a);
extern void w_negate(p521_scalar *r, const p521_scalar *a);
volatile unsigned w_marker = 0;
static uint32_t lcg(uint32_t *s){ *s = *s * 1664525u + 1013904223u; return *s; }
static void fill(p521_scalar *x, uint32_t seed){
    uint32_t s = seed; int i;
    for (i = 0; i < 9; i++) {
        uint64_t v = 0; int j;
        for (j = 0; j < 8; j++) v = (v << 8) | (uint64_t)(lcg(&s) >> 24);
        x->d[i] = v;
    }
    x->d[8] &= 0x1ffULL;
}
int main(void){
    p521_scalar a[8], b[8], r; int k;
    for (k = 0; k < 8; k++) {
        fill(&a[k], 0x1234567u + (uint32_t)k * 0x9e3779b9u);
        fill(&b[k], 0x89abcdefu + (uint32_t)k * 0x85ebca6bu);
    }
    { int j;
      for (j = 0; j < 9; j++) { a[0].d[j] = 0; b[0].d[j] = 0; }
      for (j = 0; j < 9; j++) { a[1].d[j] = ~(uint64_t)0; b[1].d[j] = ~(uint64_t)0; }
      for (j = 0; j < 9; j++) { a[2].d[j] = 0; b[2].d[j] = 0; }
      a[2].d[0] = 1; b[2].d[0] = 1;
      a[1].d[8] &= 0x1ffULL; b[1].d[8] &= 0x1ffULL;
    }
    for (k = 0; k < 8; k++) {
        w_marker = (unsigned)(k + 1);   w_add(&r, &a[k], &b[k]);
        w_marker = (unsigned)(k + 101); w_half(&r, &a[k]);
        w_marker = (unsigned)(k + 201); w_negate(&r, &b[k]);
    }
    w_marker = 999;
    return (int)(r.d[0] & 1);
}
