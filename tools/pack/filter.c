/* filter.c: filter IN OUT CODE SIZE DATA SIZE BASE SPAN CUT …: IN with its code and data (SIZE bytes from CODE and DATA) filtered, each part between two cuts by itself, as the launcher undoes it. It tries that, too */
#include "filter.h"
#include <stdio.h>
#include <stdlib.h>
static unsigned char b[1 << 28], original[1 << 28];
static void all(size_t n, char **cuts, const struct places *w, int encode) {
  for (size_t from = 0, to; from < n; from = to) { to = *cuts ? strtoul(*cuts++, 0, 10) : n; filter_part(b, from, to, w, encode); }
}
int main(int argc, char **argv) {
  if (argc < 9) return 1;
  FILE *f = fopen(argv[1], "rb"); size_t n = f ? fread(b, 1, sizeof b, f) : 0, x[6];
  memcpy(original, b, n);
  for (int i = 0; i < 6; i++) x[i] = strtoul(argv[3 + i], 0, 10);
  struct places w = { x[0], x[1], x[2], x[3], x[4], x[5] };
  if (!n || n == sizeof b || w.code + w.code_size > n || w.data + w.data_size > n) return 1;
  all(n, argv + 9, &w, 1);
  f = fopen(argv[2], "wb");
  if (!f || fwrite(b, 1, n, f) != n || fclose(f)) return 1;
  all(n, argv + 9, &w, 0);
  if (memcmp(b, original, n)) { fprintf(stderr, "filter.c: undone, it is another program\n"); return 1; }
  return 0;
}
