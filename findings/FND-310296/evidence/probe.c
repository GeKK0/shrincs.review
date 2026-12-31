#include <stdio.h>
#include <stdint.h>
#include <inttypes.h>
#include "src/util.h"
#include "src/int128.h"
#ifdef SECP256K1_INT128_NATIVE
#include "src/int128_native_impl.h"
#else
#include "src/int128_struct_impl.h"
#endif
int main(void){
    secp256k1_int128 res;
    secp256k1_i128_mul(&res, INT64_MAX, INT64_MIN);            /* -2^126+2^63 */
    printf("step1 lo=%" PRIu64 " (expect %" PRIu64 ")\n", secp256k1_i128_to_u64(&res), (uint64_t)INT64_MIN);
    secp256k1_i128_accum_mul(&res, INT64_MAX, INT64_MIN);      /* -2^127+2^64 */
    printf("step2 lo=%" PRIu64 " (expect 0)\n", secp256k1_i128_to_u64(&res));
    secp256k1_i128_accum_mul(&res, 2, INT64_MIN);              /* -2^127 = INT128_MIN */
    printf("step3 lo=%" PRIu64 " (expect 0)\n", secp256k1_i128_to_u64(&res));
    secp256k1_i128_rshift(&res, 64);
    printf("step4 to_i64=%" PRId64 " (expect INT64_MIN)\n", secp256k1_i128_to_i64(&res));
    /* the follow-up's missing fixed control: -2^64-1 -> correct lo = UINT64_MAX */
    secp256k1_int128 m; secp256k1_i128_load(&m, (uint64_t)-2, UINT64_MAX); /* = -2^64-1 */
    printf("minus_2p64_minus_1 lo=%" PRIu64 " (correct=UINT64_MAX)\n", secp256k1_i128_to_u64(&m));
    return 0;
}
