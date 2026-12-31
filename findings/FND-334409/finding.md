---
id: "FND-334409"
type: "finding"
title: "goldilocks spongerng.hxx and secure_buffer.hxx fail standalone C++11 build and move-assign is ill-formed"
summary: "In otrv4/libgoldilocks d07cb5b42399, public headers <goldilocks/spongerng.hxx> and <goldilocks/secure_buffer.hxx> omit required includes and fail standalone C++11 compilation, while OwnedOrUnowned::operator=(OwnedOrUnowned&&) has two compile errors."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (04023c78)"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-103157"
lease: "LSE-383884"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): C callers and translation units that happen to include <goldilocks.hxx> before <goldilocks/spongerng.hxx> without instantiating OwnedOrUnowned move-assignment preserve Decaf448 cryptographic soundness. However, <goldilocks.hxx> omits <goldilocks/spongerng.hxx>, any C++ translation unit including <goldilocks/spongerng.hxx> or <goldilocks/secure_buffer.hxx> first fails to compile with undeclared Rng/Block/Buffer/goldilocks_bzero identifiers, and instantiating OwnedOrUnowned::operator=(OwnedOrUnowned&&) fails C++11 type-checking on two lines."
claim: "In otrv4/libgoldilocks commit d07cb5b423995bae1155702aa949846c95d855c1 (PIN-EXT-ext-libdecaf), the installed public C++11 wrapper headers under `src/public_include/` contain three compilation defects: (1) master header `src/public_include/goldilocks.hxx` (lines 13-27) omits `<goldilocks/spongerng.hxx>`, forcing C++ callers seeding `Scalar(Rng&)`, `Point(Rng&)`, or `PrivateKey(Rng&)` to include `<goldilocks/spongerng.hxx>` directly, yet `src/public_include/goldilocks/spongerng.hxx` (lines 15-38, 62-90) omits `#include <goldilocks/secure_buffer.hxx>` and fails to compile standalone (`error: expected class name` on `: public Rng`, `unknown type name 'Block'` and `'Buffer'`); (2) `src/public_include/goldilocks/secure_buffer.hxx` (lines 12-39, 213-215) omits `#include <goldilocks/common.h>` (and `<cstring>`/`<cstdlib>`), failing standalone compilation on undeclared `goldilocks_bzero`, `goldilocks_bool_t`, `strlen`, and `free`; and (3) `OwnedOrUnowned<T,Wrapped>::operator=(OwnedOrUnowned &&it)` (`secure_buffer.hxx` lines 444-454) is ill-formed C++11 when instantiated because line 451 writes `it.ours.yours = T::default_value;` (missing `()`, assigning a function pointer to `const Wrapped*`, compare line 406 `T::default_value()`) and line 452 writes `return *this;` (`OwnedOrUnowned&`) instead of `return *(T*)this;` (compare lines 432 and 441), failing protected-inheritance conversion to `T&`."
targets:
  - "IMP-ext-libdecaf"
assumptions:
  - "Evaluated against otrv4/libgoldilocks at PIN-EXT-ext-libdecaf commit d07cb5b423995bae1155702aa949846c95d855c1. Every cited file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All code paths, AST/regex evaluations, type signatures, and header dependencies were verified deterministically via Python 3 (-I) and independent Pass-2 hostile-skeptic review (04023c78)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-EXT-ext-libdecaf (otrv4/libgoldilocks commit d07cb5b423995bae1155702aa949846c95d855c1), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (04023c78)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-103157 on PIN-EXT-ext-libdecaf (otrv4/libgoldilocks commit d07cb5b423995bae1155702aa949846c95d855c1). Cross-checked all existing findings, graveyard records, and pull requests across all baselines for IMP-ext-libdecaf and PIN-EXT-ext-libdecaf (including FND-074406, GRV-047551): none report the concrete defect and proof demonstrated here."
pins:
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks.hxx"
    blob: "b3b2d24665846351d22be58c7079c0d46df5b539"
    lines: "13-27"
    symbol: "Master C++ header including ed448.hxx without spongerng.hxx"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks.hxx#L13-L27"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks/spongerng.hxx"
    blob: "2602935d3a60ad3b29b36e0aec8e369b21e3c886"
    lines: "15-38"
    symbol: "spongerng.hxx includes omitting secure_buffer.hxx before class SpongeRng : public Rng"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks/spongerng.hxx#L15-L38"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks/spongerng.hxx"
    blob: "2602935d3a60ad3b29b36e0aec8e369b21e3c886"
    lines: "62-90"
    symbol: "SpongeRng methods referencing undeclared Block, Rng::read, and Buffer"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks/spongerng.hxx#L62-L90"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks/secure_buffer.hxx"
    blob: "614137e691b7f24b4081d3aad59623918c36817b"
    lines: "12-39"
    symbol: "secure_buffer.hxx includes omitting goldilocks/common.h before goldilocks_bzero"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks/secure_buffer.hxx#L12-L39"
  - pin: "PIN-EXT-ext-libdecaf"
    path: "src/public_include/goldilocks/secure_buffer.hxx"
    blob: "614137e691b7f24b4081d3aad59623918c36817b"
    lines: "403-454"
    symbol: "OwnedOrUnowned::operator=(OwnedOrUnowned&&) omitting () on T::default_value and returning *this instead of *(T*)this"
    permalink: "https://github.com/otrv4/libgoldilocks/blob/d07cb5b423995bae1155702aa949846c95d855c1/src/public_include/goldilocks/secure_buffer.hxx#L403-L454"
links:
  - type: "about"
    target: "IMP-ext-libdecaf"
  - type: "cites"
    target: "IMP-ext-libsecp521r1"
    note: "Audits specification and implementation invariants in PIN-EXT-ext-libdecaf (otrv4/libgoldilocks commit d07cb5b42399) under TASK-103157 (IMP-ext-libsecp521r1)."
  - type: "cites"
    target: "FND-074406"
    note: "Audits goldilocks_spongerng_init_from_file unwiped entropy buffer and missing sp destruction on RngException, disjoint from missing public C++ header includes and ill-formed OwnedOrUnowned::operator=(OwnedOrUnowned&&)."
  - type: "cites"
    target: "GRV-047551"
    note: "Observed that Precomputed::operator=(Precomputed&&) copies 'it' without std::move, without identifying the two C++11 compile errors in OwnedOrUnowned::operator=(OwnedOrUnowned&&) or standalone compile failures of spongerng.hxx and secure_buffer.hxx."
follow_ups:
  - title: "Do libgoldilocks Decaf448 encodings and elligator mappings diverge from RFC 9496 sign-bit rules?"
    question: "Between otrv4/libgoldilocks (src/goldilocks.c, src/elligator.c) and IRTF RFC 9496 Section 5 (decaf448), do encode, decode, and map-to-group agree bit-for-bit across all 56-byte canonical and non-canonical edge inputs?"
    why: "Because otrv4/libgoldilocks predates final RFC 9496 publication, any sign-bit or isogeny constant drift breaks cross-library Decaf448 public-key and Schnorr verification."
    targets: ["IMP-ext-libdecaf", "SPC-rfc9496-decaf448"]
    severity_guess: "medium"
    suggested_kind: "lead-research"
  - title: "Does BP-WG/schnorr448 C ABI interoperate with libgoldilocks 56-byte Decaf448 point and scalar encodings?"
    question: "Between BP-WG/schnorr448 (include/schnorr448.h) and otrv4/libgoldilocks (goldilocks/point_448.h), do 56-byte serialized Decaf448 points and reduced scalars mod L decode to identical group elements at identity and L-1 boundaries?"
    why: "Bitcoin Decaf448 exploratory integrations rely on canonical 56-byte wire compatibility across independent C and Zig implementations."
    targets: ["IMP-ext-libdecaf", "IMP-ext-schnorr448"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

`src/public_include/goldilocks/` provides public C++11 headers (`goldilocks.hxx`, `spongerng.hxx`, and `secure_buffer.hxx`) defining `SpongeRng`, `SecureBuffer`, and the `OwnedOrUnowned<T,Wrapped>` move-enabled handle template.

## The issue

`goldilocks.hxx` (lines 13–27) omits `spongerng.hxx`, yet `spongerng.hxx` (lines 18–38, 62–90) omits `#include <goldilocks/secure_buffer.hxx>`, failing compilation with undeclared `Rng`, `Block`, and `Buffer` whenever included before `goldilocks.hxx`. Similarly, `secure_buffer.hxx` (lines 15–39, 213) omits `<goldilocks/common.h>`, `<cstring>`, and `<cstdlib>`. Furthermore, `OwnedOrUnowned::operator=(OwnedOrUnowned&&)` (lines 445–453) omits `()` on `T::default_value` (assigning a function pointer to `const Wrapped*`) and returns `*this` instead of `*(T*)this` across `protected` inheritance.

## Does it matter

Decaf448 group arithmetic is unaffected. However, standard C++ include orderings (such as alphabetical `<goldilocks/spongerng.hxx>` before `<goldilocks.hxx>`) break client builds immediately, and any caller or derived wrapper instantiating `OwnedOrUnowned` move-assignment hits two hard C++11 compile errors.

## What would fix it

Add `#include <goldilocks/secure_buffer.hxx>` to `spongerng.hxx`, add `#include <goldilocks/common.h>`, `<cstring>`, and `<cstdlib>` to `secure_buffer.hxx`, and fix `secure_buffer.hxx` lines 451–452 to `it.ours.yours = T::default_value();` and `return *(T*)this;`.

## Words I introduce

None.

## Detail

### 1. Non-Self-Contained Public Headers `spongerng.hxx` and `secure_buffer.hxx`

1. `src/public_include/goldilocks.hxx` (line 16) includes only `<goldilocks/ed448.hxx>` and omits `<goldilocks/spongerng.hxx>`. Any C++ caller constructing `goldilocks::SpongeRng` (needed by `EdDSA::PrivateKey(Rng&)`, `Scalar(Rng&)`, and `Point(Rng&)`) must `#include <goldilocks/spongerng.hxx>` directly.
2. `src/public_include/goldilocks/spongerng.hxx` lines 18–22 include only `<goldilocks/spongerng.h>`, `<string>`, `<sys/types.h>`, and `<errno.h>`, omitting `#include <goldilocks/secure_buffer.hxx>` before `class SpongeRng : public Rng` (line 37), `Block` (lines 62, 76), `Rng::read` (line 83), and `Buffer` (line 86). Compiling `#include <goldilocks/spongerng.hxx>` standalone or alphabetically ahead of `<goldilocks.hxx>` with `clang++ -std=c++11 -fsyntax-only -Isrc/public_include` fails with 5 hard errors (`expected class name`, `unknown type name 'Block'`, `use of undeclared identifier 'Rng'`, `unknown type name 'Buffer'`).
3. `src/public_include/goldilocks/secure_buffer.hxx` lines 15–22 include `<string>`, `<vector>`, `<stdexcept>`, `<cstddef>`, and `<cstdint>`, omitting `<goldilocks/common.h>`, `<cstring>`, and `<cstdlib>` before referencing `goldilocks_bzero` (line 38), `goldilocks_bool_t` / `goldilocks_memeq` (lines 213–214), `strlen` (line 177), and `free` / `posix_memalign` (lines 71, 86).

### 2. Two C++11 Type Errors in `OwnedOrUnowned::operator=(OwnedOrUnowned&&)` (`secure_buffer.hxx` Lines 445–453)

```cpp
#if __cplusplus >= 201103L
inline T &operator=(OwnedOrUnowned &&it) GOLDILOCKS_NOEXCEPT {
    if (this == &it) return *(T*)this;
    clear();
    ours = it.ours;
    is_mine = it.is_mine;
    it.is_mine = false;
    it.ours.yours = T::default_value;
    return *this;
}
#endif
```
- **Line 451**: `T::default_value` is a static member function (`static inline const Wrapped *default_value() GOLDILOCKS_NOEXCEPT`, `point_448.hxx` line 637; compare `secure_buffer.hxx` line 406 `ours.yours = T::default_value();`). Omitting `()` attempts to assign function pointer `const Wrapped *(*)() noexcept` to data pointer `const Wrapped *`.
- **Line 452**: `return *this;` yields `OwnedOrUnowned&` instead of `*(T*)this` (compare lines 432 and 441), which cannot convert implicitly to `T&` (`Precomputed&`) across `class Precomputed : protected OwnedOrUnowned<...>` (`point_448.hxx` line 590).
