#pragma once
#include <stddef.h>
typedef struct _F FILE; extern FILE *stderr;
int printf(const char*,...);
int fprintf(FILE*,const char*,...);
