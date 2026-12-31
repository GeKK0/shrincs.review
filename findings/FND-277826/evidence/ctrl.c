/* G0: controlo positivo e negativo do instrumento (mulh vs mulhu, sinais). */
#include <stdint.h>
#include "tb_cxxrtl_io.h"
#include "hazard3_csr.h"

#define N_OPS 1000

static inline uint32_t ciclos(void) { uint32_t c; __asm__ volatile (".option push\n.option arch, +zicsr\ncsrr %0, mcycle\n.option pop" : "=r"(c)); return c; }

#define LOOP(INSTR) \
static uint32_t corre_##INSTR(uint32_t a, uint32_t b) { \
    uint32_t r = 0, t0, t1; \
    t0 = ciclos(); \
    for (int i = 0; i < N_OPS; i++) { \
        __asm__ volatile (#INSTR " %0, %1, %2" : "=r"(r) : "r"(a), "r"(b)); \
    } \
    t1 = ciclos(); \
    __asm__ volatile ("" :: "r"(r)); \
    return t1 - t0; \
}
LOOP(mulh)
LOOP(mulhu)
LOOP(mul)

int main(void) {
    const uint32_t pos = 0x12345678u, neg = 0xEDCBA988u, pos2 = 0x0FEDCBA9u;
    tb_printf("G0 mulh_pp %u\n", corre_mulh(pos, pos2));
    tb_printf("G0 mulh_np %u\n", corre_mulh(neg, pos2));
    tb_printf("G0 mulh_nn %u\n", corre_mulh(neg, neg));
    tb_printf("G0 mulh_pp_rep %u\n", corre_mulh(pos, pos2));
    tb_printf("G0 mulhu_pp %u\n", corre_mulhu(pos, pos2));
    tb_printf("G0 mulhu_np %u\n", corre_mulhu(neg, pos2));
    tb_printf("G0 mul_pp %u\n", corre_mul(pos, pos2));
    tb_printf("G0 mul_np %u\n", corre_mul(neg, pos2));
    return 0;
}
