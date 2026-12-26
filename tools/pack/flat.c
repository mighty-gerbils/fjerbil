/* flat.c: flat IN OUT: the static program IN with each part as far from the beginning of the file as it is in memory, so that stub.c can unpack it to where it wants to be.
   The linker may leave a page between them in memory that isn't in the file: here it's zeros. What isn't loaded, such as the names of sections, is left out.
   For another processor: -DFILTER_WORD=4 and -DFILTER_BIG=1, as for filter.h. */
#include <elf.h>
#include <stdio.h>
#include <stdlib.h>
#include "filter.h"
#if FILTER_WORD == 4
typedef Elf32_Ehdr Ehdr; typedef Elf32_Phdr Phdr;
#define CLASS ELFCLASS32
#else
typedef Elf64_Ehdr Ehdr; typedef Elf64_Phdr Phdr;
#define CLASS ELFCLASS64
#endif
/* a field of a header, and one to write */
#define V(x) ((__typeof__(x))(FILTER_BIG == HERE_BIG ? (x) : sizeof(x) == 8 ? __builtin_bswap64(x) : sizeof(x) == 4 ? __builtin_bswap32(x) : __builtin_bswap16(x)))
static int fail(const char *what) { fprintf(stderr, "flat: %s\n", what); return 1; }
int main(int argc, char **argv) {
  (void)filter_part;
  FILE *f = argc == 3 ? fopen(argv[1], "rb") : 0;
  if (!f || fseek(f, 0, SEEK_END)) return fail("flat IN OUT");
  size_t size = ftell(f), end = 0; rewind(f);
  unsigned char *in = malloc(size), *out;
  if (!in || fread(in, 1, size, f) != size) return fail("cannot read it");
  Ehdr *e = (void *)in;
  if (size < sizeof *e || memcmp(in, ELFMAG, SELFMAG) || in[EI_CLASS] != CLASS || in[EI_DATA] != (FILTER_BIG ? ELFDATA2MSB : ELFDATA2LSB) || V(e->e_type) != ET_EXEC) return fail("not a static program for that processor");
  size_t n = V(e->e_phnum), at = V(e->e_phoff), base = 0;
  if (at + n * sizeof(Phdr) > size) return fail("damaged");
  Phdr *p = (void *)(in + at), *first = 0;
  for (size_t i = 0; i < n; i++) if (V(p[i].p_type) == PT_LOAD) { if (!first) { first = &p[i]; base = V(p[i].p_vaddr); } end = V(p[i].p_vaddr) + V(p[i].p_filesz) - base; }
  if (!first || V(first->p_offset) || V(first->p_filesz) < at + n * sizeof *p) return fail("its headers aren't loaded");
  if (end > size + (64 << 20) || !(out = calloc(1, end))) return fail("its parts are far apart");
  for (size_t i = 0; i < n; i++) if (V(p[i].p_type) == PT_LOAD) {
    if (V(p[i].p_vaddr) < base || V(p[i].p_offset) + V(p[i].p_filesz) > size) return fail("damaged");
    memcpy(out + (V(p[i].p_vaddr) - base), in + V(p[i].p_offset), V(p[i].p_filesz));
  }
  e = (void *)out; p = (void *)(out + at); e->e_shoff = 0; e->e_shnum = e->e_shstrndx = 0;
  for (size_t i = 0; i < n; i++) if (p[i].p_vaddr) p[i].p_offset = V((__typeof__(p[i].p_offset))(V(p[i].p_vaddr) - base));
  f = fopen(argv[2], "wb");
  return !f || fwrite(out, 1, end, f) != end || fclose(f) ? fail("cannot write it") : 0;
}
