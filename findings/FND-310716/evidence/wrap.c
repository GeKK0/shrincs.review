#include "scalar_impl.h"
void w721(p521_scalar *r, const unsigned char *bin) {
    p521_scalar_set_b66_wide(r, bin);
}
