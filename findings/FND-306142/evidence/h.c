/* freestanding MSP430X harness: unmodified pinned library; runs p521_sha512_transform on 1 block built from KEY[] */
#include <stddef.h>
void *memset(void*d,int c,size_t n){unsigned char*p=d;while(n--)*p++=(unsigned char)c;return d;}
void *memcpy(void*d,const void*s,size_t n){unsigned char*p=d;const unsigned char*q=s;while(n--)*p++=*q++;return d;}
void *memmove(void*d,const void*s,size_t n){return memcpy(d,s,n);}
int memcmp(const void*a,const void*b,size_t n){const unsigned char*p=a,*q=b;for(;n;n--,p++,q++)if(*p!=*q)return *p-*q;return 0;}
size_t strlen(const char*s){size_t n=0;while(s[n])n++;return n;}
#include "secp521r1.c"
FILE*stderr; int fprintf(FILE*f,const char*s,...){return 0;} int fputs(const char*s,FILE*f){return 0;}
void sys_exit(int); void sys_write(int fd,const void*b,int n);
void abort(void){sys_exit(9);for(;;);} void*malloc(size_t n){(void)n;return 0;} void free(void*p){(void)p;}
#include "key.h"
#define NI __attribute__((noinline))
NI void win_start(void){__asm__ volatile("nop");} NI void win_end(void){__asm__ volatile("nop\n nop");}
unsigned char out[64];
void cmain(void){ p521_sha512 h; int i; p521_sha512_initialize(&h);
  win_start(); p521_sha512_transform(h.s,KEY); win_end();
  for(i=0;i<8;i++)secp256k1_write_be64(out+8*i,h.s[i]);
  sys_write(1,out,64); sys_exit(0); for(;;); }
