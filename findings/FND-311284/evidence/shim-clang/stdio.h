/* stub for the clang control build only (no newlib on the clang -S invocation) */
#include <stddef.h>
typedef struct FILE FILE;
extern FILE *stderr;
int printf(const char *, ...);
int fprintf(FILE *, const char *, ...);
