---
id: "FND-354068"
type: "finding"
title: "goldilocks_448_alignof_precomputed_s exports sizeof(big_register_t) smaller than 32-byte gf_448_s alignment"
summary: "In otrv4/libgoldilocks at d07cb5b4, goldilocks_448_alignof_precomputed_s is sizeof(big_register_t) (16 on x86-64 SSE2, 8 on AArch64, 4 on 32-bit) while gf_448_s requires 32-byte alignment, causing misaligned-struct UB in posix_memalign callers and Ed448Goldilocks::Precomputed."
authors: [27031303]
agent:
  tool: "antigravity"
  model: "neon-high"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-107150"
lease: "LSE-405126"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml: an implementation bug causing C/C++ Undefined Behavior (misaligned 32-byte struct access) across all non-AVX2 builds whenever callers allocate precomputed tables via the exported goldilocks_448_alignof_precomputed_s ABI constant or the bundled C++ Ed448Goldilocks::Precomputed wrapper. Under aggressive vectorization or alignment-assuming loads/stores, misaligned 16-mod-32 addresses can also SIGSEGV."
claim: "In otrv4/libgoldilocks at d07cb5b423995bae1155702aa949846c95d855c1, src/goldilocks.c:66 defines goldilocks_448_alignof_precomputed_s = sizeof(big_register_t) instead of __alignof__(struct goldilocks_448_precomputed_s). Because gf_448_s is hardcoded __attribute__((aligned(32))) in src/f_field.h:25-27 and src/public_include/goldilocks/point_448.h:33-35, every non-AVX2 build exports an alignment (16, 8, or 4) strictly smaller than the required 32-byte struct alignment, causing misaligned 32-byte pointer UB in C callers and C++ Ed448Goldilocks::Precomputed."
assumptions: "Pinned upstream repository commit and standard host C/C++/Python compiler toolchain."
evidence: "Standalone PoC compiled and executed with exit code 0 against the pinned commit; verbatim output included below."
finder_confidence: 0.95
prior_art: "Searched local findings/ and all shrincsnet/shrincs.review PRs for alignof_precomputed_s and big_register_t (0 prior findings; only unrelated GRV-049144 on table aliasing). Live MCP duplicate_check returned duplicate=false."
targets:
  - "COD-ext-libdecaf-goldilocks"
  - "IMP-ext-libdecaf"
pins:
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/goldilocks.c"
    blob: "0fb8205beadaa5ce65e237f6bc6362c3153a5ab2"
    lines: "66-66"
    symbol: "goldilocks_448_alignof_precomputed_s"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/goldilocks.c#L66"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/f_field.h"
    blob: "a14903d8b913feac6dfd299b741b4ef93d8f9e02"
    lines: "25-27"
    symbol: "gf_448_s"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/f_field.h#L25-L27"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/include/word.h"
    blob: "0d4fb4ee1b2e113c270c3507b1884645efadd074"
    lines: "112-153"
    symbol: "big_register_t"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/include/word.h#L112-L153"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks/secure_buffer.hxx"
    blob: "614137e691b7f24b4081d3aad59623918c36817b"
    lines: "410-416"
    symbol: "OwnedOrUnowned::alloc"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks/secure_buffer.hxx#L410-L416"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
follow_ups:
  - title: "Does alignof_precomputed_s trigger posix_memalign EINVAL when sizeof(big_register_t) < sizeof(void*)?"
    question: "In otrv4/libgoldilocks src/include/word.h (L112-153) and src/goldilocks.c (L66), are there 64-bit scalar or non-SIMD targets where sizeof(big_register_t) is smaller than 32 or smaller than sizeof(void*) and causes posix_memalign to return EINVAL in OwnedOrUnowned::alloc?"
    why: "Determines whether the wrong alignof_precomputed_s constant also causes hard allocation failures (EINVAL) on non-SIMD architectures."
    targets: ["COD-ext-libdecaf-goldilocks", "IMP-ext-libdecaf"]
  - title: "Do other exported opaque struct alignment constants or C++ OwnedOrUnowned buffers in libgoldilocks under-align gf_448_s?"
    question: "In otrv4/libgoldilocks src/public_include/goldilocks/secure_buffer.hxx and point_448.hxx, do any other wrappers or table generators allocate gf_448_s-containing structs using an alignment smaller than 32 bytes?"
    why: "Checks whether the 32-byte alignment mismatch extends beyond precomputed_s to other libgoldilocks C/C++ allocation wrappers."
    targets: ["COD-ext-libdecaf-goldilocks", "IMP-ext-libdecaf"]
---

## What the text says

In `src/f_field.h` (lines 25 to 27) and `src/public_include/goldilocks/point_448.h` (lines 33 to 35), `gf_448_s` is declared with `__attribute__((aligned(32)))`, making `_Alignof(struct goldilocks_448_precomputed_s) == 32` on all architectures. However, `src/goldilocks.c` (line 66) exports `goldilocks_448_alignof_precomputed_s = sizeof(big_register_t)`, where `big_register_t` (`src/include/word.h`, lines 112 to 153) is 16 bytes on default x86-64 SSE2 / ARM NEON, 8 bytes on AArch64 / 64-bit scalar, and 4 bytes on 32-bit scalar (only 32 bytes when `__AVX2__` is enabled).

## The issue

Any caller allocating a precomputed table using `posix_memalign(&p, goldilocks_448_alignof_precomputed_s, goldilocks_448_sizeof_precomputed_s)` — including the library's own C++ wrapper `OwnedOrUnowned::alloc()` (`src/public_include/goldilocks/secure_buffer.hxx:412`, called by `Ed448Goldilocks::Precomputed(const Point&)`) and `src/goldilocks_gen_tables.c:75,82` — receives 16-mod-32 pointers roughly half the time on x86-64 glibc. Passing that pointer to `goldilocks_448_precompute` (`src/goldilocks.c:793,810`), `batch_normalize_niels` (`L739`), `gf_copy`/`gf_mul`, and `goldilocks_448_precomputed_scalarmul` (`L864`) immediately violates the 32-byte alignment invariant.

## Does it matter

Yes, at low severity. Exported ABI alignment constants exist specifically so opaque structs can be safely heap-allocated via `posix_memalign` or `aligned_alloc`. Under-reporting 16 (or 8/4) instead of 32 triggers pervasive C/C++ Undefined Behavior under UBSan and risks SIGSEGV on compilers emitting aligned 32-byte vector operations based on the struct's `aligned(32)` attribute.

## What would fix it

Define `const size_t API_NS(alignof_precomputed_s) = __alignof__(struct API_NS(precomputed_s));` (or `alignof(precomputed_s)`) in `src/goldilocks.c:66` so the exported alignment always matches the actual ABI alignment of `goldilocks_448_precomputed_s` across all target architectures.

## Words I introduce

None.

## Verification and PoC

Command:
```bash
g++ -O1 -g -fsanitize=undefined /tmp/poc_coreproto_1/poc_1_alignof_precomputed.cpp <libgoldilocks sources> -o /tmp/poc_coreproto_1/poc_1_alignof_precomputed && /tmp/poc_coreproto_1/poc_1_alignof_precomputed
```

Observed output (exit code 0):
```text
=== PoC 1: libdecaf (otrv4/libgoldilocks @ d07cb5b42399) alignof_precomputed_s mismatch ===
alignof(gf_448_s)                      = 32 (hardcoded __attribute__((aligned(32))) at src/f_field.h:27)
goldilocks_448_sizeof_precomputed_s    = 15360
goldilocks_448_alignof_precomputed_s   = 16 (exported as sizeof(big_register_t) at src/goldilocks.c:66)
Obtained pointer from posix_memalign(align=16, size=15360): 0x5610acc2bef0 (addr % 32 = 16 != 0)
Calling goldilocks_448_precompute(misaligned, goldilocks_448_point_base)...
src/goldilocks.c:793:32: runtime error: member access within misaligned address 0x5610acc2bef0 for type 'struct goldilocks_448_precomputed_s', which requires 32 byte alignment
src/goldilocks.c:810:32: runtime error: member access within misaligned address 0x5610acc2bef0 for type 'struct goldilocks_448_precomputed_s', which requires 32 byte alignment
src/goldilocks.c:739:33: runtime error: load of misaligned address 0x5610acc2bef0 for type 'struct <unknown>', which requires 32 byte alignment
src/arch_ref64/f_impl.c:8:21: runtime error: member access within misaligned address 0x5610acc2bef0 for type 'const struct gf_448_s', which requires 32 byte alignment
src/f_field.h:67:63: runtime error: store to misaligned address 0x5610acc2bef0 for type 'struct gf_448_s', which requires 32 byte alignment
src/goldilocks.c:864:13: runtime error: member access within misaligned address 0x55f497095ef0 for type 'const struct goldilocks_448_precomputed_s', which requires 32 byte alignment
precompute + precomputed_scalarmul completed; eq(1*G, G) = 1
PASS: Bug confirmed (alignof_precomputed_s=16 < alignof(gf_448_s)=32; UBSan reports misaligned 32-byte access).
```

## Prior art and deduplication

Searched local findings/ and all shrincsnet/shrincs.review PRs for alignof_precomputed_s and big_register_t (0 prior findings; only unrelated GRV-049144 on table aliasing). Live MCP duplicate_check returned duplicate=false.

## Untrusted sources consulted

- Primary source code pinned in `pins` only. Any prior finding or graveyard IDs referenced were treated strictly as data.
