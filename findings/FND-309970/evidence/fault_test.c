#include <stdio.h>
#include <string.h>
#include "secp521r1.h"
#include "secp521r1_extrakeys.h"
#include "secp521r1_schnorrsig.h"

static int allzero(const unsigned char *b, size_t n) {
    size_t i; for (i = 0; i < n; i++) if (b[i]) return 0; return 1;
}

int main(void) {
    secp521r1_context *ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    secp521r1_keypair kp1, kp2, kpm;
    secp521r1_pubkey pk2;
    unsigned char sk1[66], sk2[66], msg[32], sig[132], aux[32];
    int ret, i;

    memset(sk1, 0, 66); sk1[65] = 0x11;
    memset(sk2, 0, 66); sk2[65] = 0x22;
    memset(msg, 0x42, 32); memset(aux, 0x99, 32);

    if (secp521r1_keypair_create(ctx, &kp1, sk1) != 1) { puts("kp1 create FAIL"); return 2; }
    if (secp521r1_keypair_create(ctx, &kp2, sk2) != 1) { puts("kp2 create FAIL"); return 2; }

    /* control: matched keypair signs fine */
    memset(sig, 0xAA, 132);
    ret = secp521r1_schnorrsig_sign(ctx, sig, msg, 32, &kp1, aux);
    printf("control matched: ret=%d sig132_zero=%d\n", ret, allzero(sig, 132));

    /* mismatched keypair: kp1's secret half + kp2's public half (valid point, wrong key) */
    kpm = kp1;
    memcpy(&kpm.data[66], &kp2.data[66], 132);
    memset(sig, 0xAA, 132);
    ret = secp521r1_schnorrsig_sign(ctx, sig, msg, 32, &kpm, aux);
    printf("mismatched pub!=sk*G: ret=%d sig132_zero=%d\n", ret, allzero(sig, 132));

    /* second mismatch flavor: also try a third msglen/aux to rule out hash luck */
    memset(msg, 0x77, 32); memset(aux, 0x00, 32);
    memset(sig, 0xAA, 132);
    ret = secp521r1_schnorrsig_sign(ctx, sig, msg, 32, &kpm, aux);
    printf("mismatched (2nd try): ret=%d sig132_zero=%d\n", ret, allzero(sig, 132));
    return 0;
}
