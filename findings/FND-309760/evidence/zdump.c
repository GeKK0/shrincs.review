#include <stdio.h>
#include <string.h>
#include "secp521r1.h"
#include "p521_impl.h"

static void dump_z(const char *tag, int i, p521_gej *Rj) {
    p521_fe z;
    unsigned char b[66];
    int j;
    z = Rj->z;
    p521_fe_normalize(&z);
    p521_fe_get_bytes(b, &z);
    printf("%s %d ", tag, i);
    for (j = 0; j < 66; j++) printf("%02x", b[j]);
    printf("\n");
}

int main(void) {
    secp521r1_context *ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    unsigned char seed[32];
    unsigned char nb[66];
    p521_scalar k;
    p521_gej Rj;
    int i;

    /* Regime A: one fixed nonce, 50 context randomize seeds */
    memset(nb, 0xA5, sizeof(nb));
    p521_scalar_set_b66_wide(&k, nb);
    for (i = 0; i < 50; i++) {
        memset(seed, i + 1, 32);
        secp521r1_context_randomize(ctx, seed);
        p521_ecmult_gen(&ctx->ecmult_gen_ctx, &Rj, &k);
        dump_z("A", i, &Rj);
    }

    /* Regime B: 50 nonces, one fixed ctx seed */
    memset(seed, 0x77, 32);
    secp521r1_context_randomize(ctx, seed);
    for (i = 0; i < 50; i++) {
        memset(nb, 0, sizeof(nb));
        nb[0] = (unsigned char)i;
        nb[65] = (unsigned char)(i + 1);
        nb[32] = (unsigned char)(0xC3 ^ i);
        p521_scalar_set_b66_wide(&k, nb);
        p521_ecmult_gen(&ctx->ecmult_gen_ctx, &Rj, &k);
        dump_z("B", i, &Rj);
    }

    /* Regime B0: same 50 nonces, DEFAULT (unblinded, proj_blind=1) ctx */
    secp521r1_context_randomize(ctx, NULL);
    for (i = 0; i < 50; i++) {
        memset(nb, 0, sizeof(nb));
        nb[0] = (unsigned char)i;
        nb[65] = (unsigned char)(i + 1);
        nb[32] = (unsigned char)(0xC3 ^ i);
        p521_scalar_set_b66_wide(&k, nb);
        p521_ecmult_gen(&ctx->ecmult_gen_ctx, &Rj, &k);
        dump_z("B0", i, &Rj);
    }
    return 0;
}
