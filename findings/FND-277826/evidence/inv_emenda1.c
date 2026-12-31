/* Medição: ciclos de p521_scalar_inverse e p521_fe_inv (SafeGCD de tempo constante) por entrada. */
#include <stdint.h>
#include <string.h>
#include "tb_cxxrtl_io.h"

#include "scalar_impl.h"
#include "field_impl.h"

#define N_ALEAT 256
#define SEMENTE 20261226u

static inline uint32_t ciclos(void) {
    uint32_t c;
    __asm__ volatile (".option push\n.option arch, +zicsr\ncsrr %0, mcycle\n.option pop" : "=r"(c));
    return c;
}

static uint64_t estado = SEMENTE;
static uint8_t byte_aleat(void) {
    estado = estado * 6364136223846793005ull + 1442695040888963407ull;
    return (uint8_t)(estado >> 56);
}

static void entrada(int idx, unsigned char b[66]) {
    memset(b, 0, 66);
    if (idx == 0) { b[65] = 1; return; }
    if (idx == 1) { b[65] = 2; return; }
    if (idx == 2) { memset(b, 0xff, 66); b[0] = 0x01; b[65] = 0xfe; return; } /* p - 1 = 2^521 - 2 */
    for (int i = 0; i < 66; i++) b[i] = byte_aleat();
    b[0] &= 0x01;
}

int main(void) {
    unsigned char b[66];
    int falhas = 0;
    for (int idx = 0; idx < N_ALEAT + 3; idx++) {
        entrada(idx, b);

        p521_scalar s, si, prod;
        int ovf = 0;
        p521_scalar_set_b66(&s, b, &ovf);
        if (p521_scalar_is_zero(&s)) p521_scalar_set_int(&s, 3);
        uint32_t t0 = ciclos();
        p521_scalar_inverse(&si, &s);
        uint32_t t1 = ciclos();
        p521_scalar_mul(&prod, &s, &si);
        int ok_s = p521_scalar_is_one(&prod);

        p521_fe f, fi, fp, um;
        p521_fe_set_bytes_mod(&f, b);
        p521_fe_normalize(&f);
        if (p521_fe_is_zero(&f)) p521_fe_set_int(&f, 3);
        uint32_t t2 = ciclos();
        p521_fe_inv(&fi, &f);
        uint32_t t3 = ciclos();
        p521_fe_mul(&fp, &f, &fi);
        p521_fe_normalize(&fp);
        p521_fe_set_int(&um, 1);
        int ok_f = p521_fe_equal(&fp, &um);

        /* C0 (Emenda 1): duas chamadas pelo MESMO ponto de chamada; compara-se a 1.a com a 2.a. */
        uint32_t rep[2];
        for (int k = 0; k < 2; k++) {
            uint32_t a0 = ciclos();
            p521_scalar_inverse(&si, &s);
            uint32_t a1 = ciclos();
            rep[k] = a1 - a0;
        }

        if (!ok_s || !ok_f) falhas++;
        tb_printf("R %d %u %u %u %u %d %d\n", idx, t1 - t0, t3 - t2, rep[0], rep[1], ok_s, ok_f);
    }
    tb_printf("FIM falhas %d\n", falhas);
    return 0;
}
