#include "field_impl.h"
extern void w_run_mul(p521_fe *r, const p521_fe *a, const p521_fe *b);
extern void w_run_sqr(p521_fe *r, const p521_fe *a);
volatile unsigned w_marker = 0;
static uint32_t lcg(uint32_t *s){ *s = *s * 1664525u + 1013904223u; return *s; }
static void fill(p521_fe *x, uint32_t seed){
    uint32_t s = seed;
    int i;
    for (i = 0; i < 21; i++) x->n[i] = lcg(&s) & 0x01ffffffu;
    x->n[20] &= 0x001fffffu;
}
int main(void){
    p521_fe a, b, r;
    int k;
    for (k = 0; k < 8; k++) {
        fill(&a, 0x1234567u + (uint32_t)k * 0x9e3779b9u);
        fill(&b, 0x89abcdefu + (uint32_t)k * 0x85ebca6bu);
        w_marker = (unsigned)(k + 1);
        w_run_mul(&r, &a, &b);
        w_marker = (unsigned)(k + 101);
        w_run_sqr(&r, &a);
    }
    w_marker = 999;
    
    return 0;
}
