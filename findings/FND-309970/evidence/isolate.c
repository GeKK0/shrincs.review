#include <stdio.h>
#include <string.h>
#include "secp521r1.h"
#include "secp521r1_extrakeys.h"
#include "secp521r1_schnorrsig.h"
#include "p521_impl.h"

int main(void) {
    secp521r1_context *ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    secp521r1_keypair kp1, kp2, kpm;
    p521_scalar sk; p521_ge pk;
    unsigned char sk1[66], sk2[66], msg[32], sig[132], aux[32];
    int ret;

    memset(sk1, 0, 66); sk1[65] = 0x11;
    memset(sk2, 0, 66); sk2[65] = 0x22;
    memset(msg, 0x42, 32); memset(aux, 0x99, 32);
    secp521r1_keypair_create(ctx, &kp1, sk1);
    secp521r1_keypair_create(ctx, &kp2, sk2);
    kpm = kp1;
    memcpy(&kpm.data[66], &kp2.data[66], 132);

    /* does keypair_load accept the splice? */
    ret = secp521r1_keypair_load(ctx, &sk, &pk, &kpm);
    printf("keypair_load(mismatched)=%d\n", ret);

    /* does the produced signature verify against stored pk? (self-verify path) */
    memset(sig, 0xAA, 132);
    ret = secp521r1_schnorrsig_sign(ctx, sig, msg, 32, &kpm, aux);
    printf("sign(mismatched): ret=%d\n", ret);

    /* cross-check: real kp1 sig verified against kp2's pubkey fails the same way */
    ret = secp521r1_schnorrsig_sign(ctx, sig, msg, 32, &kp1, aux);
    {
        secp521r1_pubkey pk2; int v;
        secp521r1_keypair_pub(ctx, &pk2, &kp2);
        v = secp521r1_schnorrsig_verify(ctx, sig, msg, 32, &pk2);
        printf("kp1-sig vs kp2-pub verify=%d\n", v);
    }
    return 0;
}
