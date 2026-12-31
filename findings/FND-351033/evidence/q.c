/* Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch. */
/* The question: does p521_fe_clear (field_impl.h L21-23), called on proj_blind by
 * p521_ecmult_gen_context_clear (ecmult_gen_impl.h L26-31), reset magnitude and normalized as well as the limbs?
 * A context is filled with non-zero bytes and flags, cleared through the pinned function, and every byte of
 * proj_blind is inspected; in a VERIFY build the metadata fields exist and p521_fe_verify is run on the result. */
#include <stdio.h>
#include <string.h>
#include <stddef.h>
#include "assumptions.h"
#include "util.h"
#include "field_impl.h"
#include "scalar_impl.h"
#include "group_impl.h"
#include "ecmult_gen_impl.h"

int main(void) {
    p521_ecmult_gen_context ctx;
    const unsigned char *b = (const unsigned char *)&ctx.proj_blind;
    size_t i, nz = 0, nzall = 0;
    memset(&ctx, 0xAA, sizeof(ctx));
#ifdef VERIFY
    ctx.proj_blind.magnitude = 5; ctx.proj_blind.normalized = 1;
#endif
    p521_ecmult_gen_context_clear(&ctx);
    for (i = 0; i < sizeof(ctx.proj_blind); ++i) nz += b[i] != 0;
    for (i = 0; i < sizeof(ctx); ++i) nzall += ((const unsigned char *)&ctx)[i] != 0;
#ifdef VERIFY
    printf("VERIFY build: proj_blind is %zu bytes (limbs %zu, then magnitude and normalized), %zu non-zero after the clear; magnitude %d, normalized %d; built %d; ",
           sizeof(ctx.proj_blind), sizeof(ctx.proj_blind.n), nz, ctx.proj_blind.magnitude, ctx.proj_blind.normalized, ctx.built);
    p521_fe_verify(&ctx.proj_blind);
    printf("p521_fe_verify accepts it; normalizes to zero %d\n", p521_fe_normalizes_to_zero(&ctx.proj_blind));
#else
    printf("normal build: proj_blind is %zu bytes (limbs only, no metadata fields), %zu non-zero after the clear; built %d\n",
           sizeof(ctx.proj_blind), nz, ctx.built);
#endif
    printf("whole context: %zu bytes, %zu non-zero after the clear, at offsets", sizeof(ctx), nzall);
    for (i = 0; i < sizeof(ctx); ++i) if (((const unsigned char *)&ctx)[i]) printf(" %zu", i);
    printf(" (built at %zu, size %zu; scalar_offset at %zu; ge_offset at %zu; proj_blind at %zu)\n", offsetof(p521_ecmult_gen_context, built), sizeof(ctx.built),
           offsetof(p521_ecmult_gen_context, scalar_offset), offsetof(p521_ecmult_gen_context, ge_offset), offsetof(p521_ecmult_gen_context, proj_blind));
    return 0;
}
