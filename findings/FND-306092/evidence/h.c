/* freestanding harness around the unmodified pinned library; op + two 66-byte operands on stdin */
#include <stddef.h>
void *memset(void*d,int c,size_t n){unsigned char*p=d;while(n--)*p++=(unsigned char)c;return d;}
void *memcpy(void*d,const void*s,size_t n){unsigned char*p=d;const unsigned char*q=s;while(n--)*p++=*q++;return d;}
void *memmove(void*d,const void*s,size_t n){unsigned char*p=d;const unsigned char*q=s;if(p<q)while(n--)*p++=*q++;else{p+=n;q+=n;while(n--)*--p=*--q;}return d;}
int memcmp(const void*a,const void*b,size_t n){const unsigned char*p=a,*q=b;for(;n;n--,p++,q++)if(*p!=*q)return *p-*q;return 0;}
size_t strlen(const char*s){size_t n=0;while(s[n])n++;return n;}
#include "secp521r1.c"
FILE*stderr; int fprintf(FILE*f,const char*s,...){return 0;} int fputs(const char*s,FILE*f){return 0;}
long sys3(long n,long a,long b,long c);
void abort(void){sys3(118,9,0,0);for(;;);} void*malloc(size_t n){(void)n;return 0;} void free(void*p){(void)p;}
#define NI __attribute__((noinline))
static NI void win_start(void){__asm__ volatile("nop");} static NI void win_end(void){__asm__ volatile("");}
unsigned char in[133],r[66];
unsigned long long __udivdi3(unsigned long long a,unsigned long long b){(void)a;(void)b;abort();return 0;} /* only public schnorr_verify uses it; never called here */
void cmain(void){
  int i,of; const unsigned char*a=in+1,*b=in+67; p521_fe fa,fb,fr; p521_scalar sa,sb,sr; p521_sha512 h; size_t got=0;
  while(got<133){long k=sys3(12,0,(long)(in+got),133-got); if(k<=0)break; got+=k;}
  switch(in[0]){
   case 'm':case 'q':case 'v': p521_fe_impl_set_bytes_mod(&fa,a);p521_fe_impl_set_bytes_mod(&fb,b);
     win_start(); if(in[0]=='m')p521_fe_impl_mul(&fr,&fa,&fb); else if(in[0]=='q')p521_fe_impl_sqr(&fr,&fa); else p521_fe_impl_inv(&fr,&fa); win_end();
     p521_fe_impl_normalize(&fr);p521_fe_impl_get_bytes(r,&fr);break;
   case 's':case 'i':case 'a':case 'n':case 'h': p521_scalar_set_b66(&sa,a,&of);p521_scalar_set_b66(&sb,b,&of);
     win_start(); if(in[0]=='s')p521_scalar_mul(&sr,&sa,&sb); else if(in[0]=='i')p521_scalar_inverse(&sr,&sa); else if(in[0]=='a')(void)p521_scalar_add(&sr,&sa,&sb); else if(in[0]=='n')p521_scalar_negate(&sr,&sa); else p521_scalar_half(&sr,&sa); win_end();
     p521_scalar_get_b66(r,&sr);break;
   case '5': p521_sha512_initialize(&h); p521_sha512_write(&h,a,66); win_start(); p521_sha512_finalize(&h,r); win_end(); break;
   case 'c': for(i=0;i<66;i++)r[i]=0; p521_fe_impl_set_bytes_mod(&fa,a);p521_fe_impl_set_bytes_mod(&fb,b); win_start(); p521_fe_impl_cmov(&fa,&fb,in[1]&1?0:1); p521_fe_impl_normalize(&fa); win_end(); p521_fe_impl_get_bytes(r,&fa);break;
  }
  sys3(13,1,(long)r,66); sys3(118,0,0,0);
}
