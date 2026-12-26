/* filter.c: filter IN OUT CODE SIZE CUT …: IN with its code (SIZE bytes from CODE) filtered, each part between two cuts by itself, as the launcher undoes it. It tries that, too */
#include "filter.h"
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv) {
  static unsigned char b[1 << 28], original[1 << 28];
  FILE *f = fopen(argv[1], "rb"); size_t n = f ? fread(b, 1, sizeof b, f) : 0;
  memcpy(original, b, n);
  size_t code = strtoul(argv[3], 0, 10), size = strtoul(argv[4], 0, 10), from = 0;
  if (!n || n == sizeof b || code + size > n) return 1;
  for (int i = 5; i <= argc; i++) {
    size_t to = i < argc ? strtoul(argv[i], 0, 10) : n;
    filter_part(b, from, to, code, size, 1); from = to;
  }
  f = fopen(argv[2], "wb");
  if (!f || fwrite(b, 1, n, f) != n || fclose(f)) return 1;
  from = 0;
  for (int i = 5; i <= argc; i++) {
    size_t to = i < argc ? strtoul(argv[i], 0, 10) : n;
    filter_part(b, from, to, code, size, 0); from = to;
  }
  if (memcmp(b, original, n)) { fprintf(stderr, "filter.c: undone, it is another program\n"); return 1; }
  return 0;
}
