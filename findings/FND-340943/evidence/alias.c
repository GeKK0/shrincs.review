/* A 66-byte key that a decoder which folds the reserved bits of byte 0 into x and reduces mod p would accept:
 * for a real key P = (x, y) and its signature, the alias is (0x02 | parity) || (x - 1), i.e. the 528-bit integer
 * 2^521 + x - 1, which is congruent to x mod p = 2^521 - 1. The library built from LIB (pinned, or the D4 copy) parses
 * the alias with secp521r1_ec_pubkey_parse and verifies the real key's signature under it. Prints one line per case. */
#include <stdio.h>
#include <string.h>
#include "secp521r1.h"
#include "secp521r1_extrakeys.h"
#include "secp521r1_schnorrsig.h"

static void hex(const char *l, const unsigned char *b, size_t n) { printf("%s", l); for (size_t i = 0; i < n; i++) printf("%02x", b[i]); printf("\n"); }

int main(void) {
    secp521r1_context *ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    int accepted = 0, total = 0;
    for (int k = 1; k <= 8; k++) {
        unsigned char sk[66] = {0}, pk[66], alias[66], sig[132], msg[32] = {0}, aux[32] = {0};
        size_t len = 66;
        secp521r1_keypair kp; secp521r1_pubkey pub, apub;
        sk[65] = (unsigned char)(k * 37 + 3); sk[64] = (unsigned char)k; msg[0] = (unsigned char)k;
        if (!secp521r1_keypair_create(ctx, &kp, sk) || !secp521r1_keypair_pub(ctx, &pub, &kp) ||
            !secp521r1_ec_pubkey_serialize(ctx, pk, &len, &pub, SECP521R1_EC_PACKED) ||
            !secp521r1_schnorrsig_sign(ctx, sig, msg, sizeof msg, &kp, aux)) { printf("setup failed\n"); return 2; }
        /* alias = pk with x - 1 and reserved bit 1 set (x >= 1 for these keys) */
        memcpy(alias, pk, 66);
        for (int i = 65; i >= 0; i--) { if (alias[i]--) break; }
        alias[0] = (unsigned char)((pk[0] & 0x80) | (alias[0] & 0x01) | 0x02);
        int real_ok = secp521r1_ec_pubkey_parse(ctx, &pub, pk, 66) && secp521r1_schnorrsig_verify(ctx, sig, msg, sizeof msg, &pub);
        int parsed = secp521r1_ec_pubkey_parse(ctx, &apub, alias, 66);
        int alias_ok = parsed && secp521r1_schnorrsig_verify(ctx, sig, msg, sizeof msg, &apub);
        total++; accepted += alias_ok;
        if (k == 1) { hex("key   ", pk, 66); hex("alias ", alias, 66); }
        printf("case %d: real key verifies=%d, alias parses=%d, real signature verifies under alias=%d\n", k, real_ok, parsed, alias_ok);
    }
    {   /* the key of entries 148/149 of pq_script_assets.json: x = 3, the smallest x with no point */
        unsigned char k3[66] = {0}; secp521r1_pubkey p3; k3[65] = 3;
        printf("x = 3 key (no point) parses=%d\n", secp521r1_ec_pubkey_parse(ctx, &p3, k3, 66));
    }
    printf("LIB=%s: alias accepted in %d of %d cases\n", LIBNAME, accepted, total);
    secp521r1_context_destroy(ctx);
    return 0;
}
