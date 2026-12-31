/* L6: time pinned libsecp521r1 p521_scalar_mul on the openE902 RTL (rv32emc, 21x25 / INT64 build). */
#include <stddef.h>
#include <string.h>
#include "assumptions.h"
#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
#define OUT (*(volatile unsigned int *)0x6000fff8)
static void putc_(char c){ OUT = (unsigned char)c; }
static void puthex(unsigned int v){ int i; for(i=28;i>=0;i-=4) putc_("0123456789abcdef"[(v>>i)&15]); }
static unsigned int rd_cyc(void){ unsigned int c; __asm__ volatile("csrr %0, mcycle":"=r"(c)); return c; }
static unsigned int rs = 0x12345678u;
static unsigned int rnd(void){ rs ^= rs << 13; rs ^= rs >> 17; rs ^= rs << 5; return rs; }
static void rnd66(unsigned char *b, int mode){ int i; for(i=0;i<66;i++) b[i]=(unsigned char)rnd(); b[0]&=1;
  if(mode==1){ for(i=0;i<66;i++) b[i] &= 0x11; }
  if(mode==2){ for(i=1;i<66;i++) b[i] |= 0xee; b[0]=1; }
}
int main(void){
  int k; unsigned int c0, c1, c2, c3; p521_scalar a, b, r; unsigned char buf[66]; int of;
  rs = 0x12345678u;
  rnd66(buf,0); p521_scalar_set_b66(&b, buf, &of);
  for (k = 0; k < 9; k++) {
    rnd66(buf, k % 3); p521_scalar_set_b66(&a, buf, &of);
    c0 = rd_cyc(); p521_scalar_mul(&r, &a, &b); c1 = rd_cyc();
    putc_('A'); puthex((unsigned)k); putc_(' '); puthex(c1 - c0); putc_(' '); puthex((unsigned)r.d[0]); putc_(' ');
    c2 = rd_cyc(); p521_scalar_mul(&r, &b, &a); c3 = rd_cyc();
    puthex(c3 - c2); putc_(' '); puthex((unsigned)r.d[0]); putc_('\n');
  }
  OUT = 0xfff;
  return 0;
}
