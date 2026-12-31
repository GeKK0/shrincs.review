/* The test the finding proposes, run against the pinned file and against mutant M7: values whose
 * low 500 bits (every limb below the top in the 21x25 layout) are all ones and whose top bits are
 * below the top mask, read with set_bytes_limit, put through add_int(0)-free paths: normalize,
 * normalize_var and get_bytes must give back the same 66 bytes. Values: 2^500 - 1, 2^520 - 1 + 2^500
 * (top limb TOPM - 1 shifted), and 2^521 - 1 - 2^500 (top limb TOPM - 1). Written for this lease. */
#include <stdio.h>
#include <string.h>
#include "secp521r1.c"
int main(void) {
    unsigned char in[3][66], out[66]; int k, i, bad = 0;
    for (k = 0; k < 3; k++) {
        memset(in[k], 0, 66);
        for (i = 0; i < 500; i++) in[k][65 - i / 8] |= (unsigned char)(1u << (i % 8)); /* low 500 bits */
    }
    in[1][65 - 520 / 8] |= (unsigned char)(1u << (520 % 8));                         /* + 2^520 */
    for (i = 501; i < 521; i++) in[2][65 - i / 8] |= (unsigned char)(1u << (i % 8)); /* all but bit 500 */
    for (k = 0; k < 3; k++) {
        p521_fe a, b;
        if (!p521_fe_set_bytes_limit(&a, in[k])) { printf("value %d refused\n", k); bad++; continue; }
        b = a;
        p521_fe_normalize(&a); p521_fe_get_bytes(out, &a);
        if (memcmp(out, in[k], 66) != 0) { printf("value %d: normalize changed it\n", k); bad++; }
        p521_fe_normalize_var(&b); p521_fe_get_bytes(out, &b);
        if (memcmp(out, in[k], 66) != 0) { printf("value %d: normalize_var changed it\n", k); bad++; }
    }
    printf("%d limbs: 3 values with every lower limb saturated and the top limb below its mask: %d wrong\n", P521_FE_N, bad);
    return bad != 0;
}
