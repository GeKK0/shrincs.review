/* ASan harness: faithful copy of build() + globals from
   anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9
   notes/000002-fast-p521-p384/code/small/tools/order64/search.c
   lines 13-49, with the plan loader from main() lines 88-101. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

enum { M = 8000 };
typedef struct { int n, inplace, cell, loads, store, nout, nin, npred, nsucc, nh, out[2], in[4], h[6], *pred, *succ; uint32_t base, d[6], dc; } ins;
static ins I[M]; static int N, H, C, room0, top, vecp[M], adr[M];
static int *uses[M], nuses[M], ubuf[M * 6], first[M];
static uint32_t bufs[2][10240];

static int build(const int *o, uint32_t *w) {
  static int at[M], spilled[M], up[M], cat[M], cl[M], fr[2][64], slots[4096];
  int fh[2] = {0, 0}, ft[2] = {0, 0}, sh = 0, st = 0, room = room0, k = 0, in[2][32];
  static const int g[] = {2, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 21, 22, 23, 24, 25, 26, 30};
  for (int i = 0; i < 24; i++) fr[0][ft[0]++ & 63] = g[i];
  for (int i = 0; i < 32; i++) fr[1][ft[1]++ & 63] = i, in[0][i] = in[1][i] = -1;
  for (int h = 0; h < H; h++) nuses[h] = 0, up[h] = 0, at[h] = -1, spilled[h] = -1;
  for (int i = 0; i < N; i++) { ins *s = I + o[i]; for (int j = 0; j < s->nh; j++) uses[s->h[j]][nuses[s->h[j]]++] = i; if (s->cell >= 0) cl[s->cell] = s->loads; }
#define SLOT_() (sh == st ? (room += 16, room - 16) : slots[sh++ & 4095])
#define MOVE(ld, x) (w[k++] = (vecp[x] ? (ld ? 0x3dc00000u : 0x3d800000u) | spilled[x] / 16 << 10 : (ld ? 0xf9400000u : 0xf9000000u) | spilled[x] / 8 << 10) | 28 << 5 | at[x])
#define TAKE(x, now) do { int v = vecp[x]; if (fh[v] == ft[v]) { int l = -1; \
    for (int r = 0; r < 32; r++) { int y = in[v][r]; if (y < 0 || adr[y] || uses[y][up[y]] <= now) continue; if (l < 0 || uses[y][up[y]] > uses[l][up[l]]) l = y; } \
    if (l < 0) return -1; spilled[l] = SLOT_(); MOVE(0, l); fr[v][ft[v]++ & 63] = at[l]; in[v][at[l]] = -1; at[l] = -1; } \
    at[x] = fr[v][fh[v]++ & 63]; in[v][at[x]] = x; } while (0)
#define RELEASE(x) do { if (++up[x] == nuses[x]) { fr[vecp[x]][ft[vecp[x]]++ & 63] = at[x]; in[vecp[x]][at[x]] = -1; } } while (0)
  for (int i = 0; i < N; i++) {
    ins *s = I + o[i]; int num[6], fresh = s->inplace ? 0 : s->nout;
    for (int j = 0; j < s->nin; j++) { int x = s->in[j];
      if (spilled[x] >= 0) { int sl = spilled[x]; TAKE(x, i); MOVE(1, x); slots[st++ & 4095] = sl; spilled[x] = -1; }
      num[fresh + j] = at[x]; }
    for (int j = fresh; j < s->nh; j++) RELEASE(s->h[j]);
    for (int j = 0; j < fresh; j++) { TAKE(s->out[j], i); num[j] = at[s->out[j]]; }
    for (int j = 0; j < fresh; j++) RELEASE(s->out[j]);
    uint32_t x = s->base; for (int j = 0; j < s->n; j++) x += s->d[j] * num[j];
    if (s->cell >= 0) { if (s->store) cat[s->cell] = SLOT_(); else if (--cl[s->cell] == 0) slots[st++ & 4095] = cat[s->cell]; x += s->dc * (cat[s->cell] / 16); }
    w[k++] = x;
  }
  return room > top || k > 10000 ? -1 : k;
}

static int cnt[M];

int main(int argc, char **argv) {
  if (argc < 2) { fprintf(stderr, "usage: %s plan.txt\n", argv[0]); return 2; }
  FILE *f = fopen(argv[1], "r"); if (!f) { perror("open"); return 2; }
  int ok = fscanf(f, "%d %d %d %d %d", &N, &H, &C, &room0, &top);
  for (int h = 0; h < H; h++) ok = fscanf(f, "%d %d", vecp + h, adr + h);
  for (int i = 0; i < N; i++) { ins *s = I + i;
    ok = fscanf(f, "%d %d %d %d %d %d %d %d", &s->n, &s->inplace, &s->cell, &s->loads, &s->store, &s->nout, &s->nin, &s->npred);
    for (int j = 0; j < s->nout; j++) ok = fscanf(f, "%d", s->out + j);
    for (int j = 0; j < s->nin; j++) ok = fscanf(f, "%d", s->in + j);
    s->pred = malloc(4 * s->npred + 4); for (int j = 0; j < s->npred; j++) ok = fscanf(f, "%d", s->pred + j), I[s->pred[j]].nsucc++;
    for (int j = 0; j < s->nout + s->nin; j++) { int x = j < s->nout ? s->out[j] : s->in[j - s->nout], seen = 0; for (int q = 0; q < s->nh; q++) seen |= s->h[q] == x; if (!seen) s->h[s->nh++] = x, cnt[x]++; }
  }
  for (int i = 0; i < N; i++) I[i].succ = malloc(4 * I[i].nsucc + 4), I[i].nsucc = 0;
  for (int h = 0, a = 0; h < H; h++) uses[h] = ubuf + a, a += cnt[h];
  static int cur[M]; for (int i = 0; i < N; i++) ok = fscanf(f, "%d", cur + i);
  printf("loaded N=%d H=%d C=%d room0=%d top=%d first order ids %d %d %d\n", N, H, C, room0, top, cur[0], cur[1], cur[2]);
  printf("bufs at %p, bufs[1] at %p, end at %p\n", (void*)bufs, (void*)bufs[1], (void*)(bufs[1]+10240));
  fflush(stdout);
  int k = build(cur, bufs[1]);   /* as install(try) in search.c L130 with buf = bufs[1] */
  printf("build returned %d (room0=%d top=%d)\n", k, room0, top);
  (void)ok;
  return 0;
}
