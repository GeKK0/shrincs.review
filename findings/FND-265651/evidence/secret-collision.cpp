// Does the layer byte of hashsig.cpp's tweak separate two layers at d >= 257?
// The pinned file is compiled in unchanged with its main() renamed; nothing in it is edited.
// We then call its own secret() and thash() at two places that differ only in the layer number.
#define main hashsig_main_unused
#include "/work/pin/notes/000011-bitcoin-upgrade/scripts/frontier/hashsig.cpp"
#undef main
#include <cstdio>

static void show(const char *label, Node x) {
  printf("%-54s", label);
  for (u32 y : x) printf("%08x", y);
  printf("\n");
}

int main(int argc, char **argv) {
  H = atoi(argv[1]), D = atoi(argv[2]), W = 16, L = 35, SUM = 0, K = 10, T_LEAVES = 10240, M = 0, LOGW = lg(W);
  u32 block[16] = {pk_seed[0], pk_seed[1], pk_seed[2], pk_seed[3]};
  copy_n(IV, 8, seeded), compress(seeded, block);
  printf("h=%d d=%d: layer_height(0)=%d, H - layer_height(0)=%d (the guard allows <= 64), top layer=%d\n",
         H, D, layer_height(0), H - layer_height(0), D - 1);

  // WOTS chain secret for chain 0, key 0, tree 0, at the bottom layer and at the top layer.
  Node lo, hi;
  secret<u32>(lo.data(), {0, 0}, WOTS_PRF, 0, 0, 0);
  secret<u32>(hi.data(), {u32(D - 1), 0}, WOTS_PRF, 0, 0, 0);
  show("WOTS chain secret at layer 0, tree 0, chain 0:", lo);
  char buf[80];
  snprintf(buf, sizeof buf, "WOTS chain secret at layer %d, tree 0, chain 0:", D - 1);
  show(buf, hi);
  printf("%-54s%s\n", "the two secrets are equal:", lo == hi ? "YES" : "no");

  // The same for the WOTS public-key hash and for a chain hash.
  Node a, b, in[2] = {{1, 2, 3, 4}, {5, 6, 7, 8}};
  thash<4, u32>(a.data(), {0, 0}, CHAIN, 0, 0, 0, (const u32 *)in);
  thash<4, u32>(b.data(), {u32(D - 1), 0}, CHAIN, 0, 0, 0, (const u32 *)in);
  printf("%-54s%s\n", "the two chain hashes on one input are equal:", a == b ? "YES" : "no");
  return 0;
}
