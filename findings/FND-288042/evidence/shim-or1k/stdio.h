#include <stddef.h>
#include <stdarg.h>
typedef struct _f FILE;
extern FILE *stderr;
int printf(const char *, ...);
int fprintf(FILE *, const char *, ...);
