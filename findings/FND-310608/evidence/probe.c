#include "p521_impl.h"
#include <stdio.h>
#include <string.h>

static int g_fail_at;
static int g_ncalls;
static int cb_fail_at(p521_scalar *sc, p521_ge *pt, size_t idx, void *data) {
    (void)data;
    ++g_ncalls;
    if ((int)idx == g_fail_at) return 0;
    p521_scalar_set_int(sc, (unsigned int)(idx + 1));
    *pt = p521_ge_const_g;
    return 1;
}

static int g_bigfail;
static int cb_fail_big(p521_scalar *sc, p521_ge *pt, size_t idx, void *data) {
    (void)data;
    ++g_ncalls;
    if ((int)idx >= g_bigfail) return 0;
    p521_scalar_set_int(sc, (unsigned int)(idx + 1));
    *pt = p521_ge_const_g;
    return 1;
}

static void dump(const char *tag, const p521_gej *r) {
    unsigned char h[32];
    /* fingerprint r via its raw struct bytes */
    memcpy(h, r, 32);
    printf("%s r[0..8]=%02x%02x%02x%02x%02x%02x%02x%02x\n", tag,
        h[0],h[1],h[2],h[3],h[4],h[5],h[6],h[7]);
}

int main(void) {
    unsigned char sentinel[sizeof(p521_gej)];
    p521_gej r;
    int ret;
    memset(sentinel, 0xA5, sizeof(sentinel));

    /* --- simple path (scratch==NULL), cb fails at idx 3 of n=5 --- */
    memset(&r, 0xA5, sizeof(r));
    g_ncalls = 0; g_fail_at = 3;
    ret = p521_ecmult_multi_var(&default_error_callback, NULL, &r, NULL, cb_fail_at, NULL, 5);
    printf("simple: ret=%d r_unmutated=%d cb_calls=%d\n",
        ret, memcmp(&r, sentinel, sizeof(r)) == 0, g_ncalls);

    /* control: no failure -> r written exactly once, equals sum */
    g_ncalls = 0; g_fail_at = -1;
    ret = p521_ecmult_multi_var(&default_error_callback, NULL, &r, NULL, cb_fail_at, NULL, 5);
    dump("simple-ok:", &r);
    printf("simple-ok: ret=%d cb_calls=%d\n", ret, g_ncalls);

    /* --- chunked path: scratch big enough for >=2 points; fail in chunk 2 --- */
    {
        secp256k1_scratch *sc = secp256k1_scratch_create(&default_error_callback, 64*1024*1024);
        int ret2;
        memset(&r, 0xA5, sizeof(r));
        g_ncalls = 0; g_bigfail = 600;   /* inside 2nd chunk if max_chunk < 600 */
        ret2 = p521_ecmult_multi_var(&default_error_callback, sc, &r, NULL, cb_fail_big, NULL, 800);
        printf("chunk: ret=%d r_unmutated=%d cb_calls=%d\n",
            ret2, memcmp(&r, sentinel, sizeof(r)) == 0, g_ncalls);
        g_ncalls = 0; g_bigfail = 100000;
        ret2 = p521_ecmult_multi_var(&default_error_callback, sc, &r, NULL, cb_fail_big, NULL, 800);
        dump("chunk-ok:", &r);
        printf("chunk-ok: ret=%d cb_calls=%d\n", ret2, g_ncalls);
        secp256k1_scratch_destroy(&default_error_callback, sc);
    }
    return 0;
}
