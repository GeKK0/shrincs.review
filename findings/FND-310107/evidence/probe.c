#include <stdio.h>
#include <stdint.h>
#include <string.h>
void probe_log_mul64(uint64_t a, uint64_t b) {
    fprintf(stderr, "M %016llx %016llx\n", (unsigned long long)a, (unsigned long long)b);
}
#include "scalar_impl.h"
#include "p521_impl.h"
int main(void) {
    p521_scalar e, sk, s;
    unsigned char skb[66], eb[66];
    int i;
    memset(skb, 0, 66);
    for (i = 0; i < 66; i++) skb[i] = (unsigned char)(i * 7 + 3);   /* fixed "key" */
    p521_scalar_set_b66_wide(&sk, skb);
        for (i = 0; i < 6; i++) {
        memset(eb, 0, 66);
        eb[0] = (unsigned char)i; eb[33] = (unsigned char)(0x5a ^ i); eb[65] = (unsigned char)(0xc3 + i);
        p521_scalar_set_b66_wide(&e, eb);
        fprintf(stderr, "SIG %d\n", i);
        p521_scalar_mul(&s, &e, &sk);
    }
    printf("done\n");
    return 0;
}
