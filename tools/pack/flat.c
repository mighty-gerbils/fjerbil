/* flat.c: flat IN OUT: the static program IN with each part as far from the beginning of the file as it is in memory, so that stub.c can unpack it to where it wants to be.
   The linker may leave a page between them in memory that isn't in the file: here it's zeros. What isn't loaded, such as the names of sections, is left out. */
#include <elf.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int fail(const char *what) { fprintf(stderr, "flat: %s\n", what); return 1; }
int main(int argc, char **argv) {
  FILE *f = argc == 3 ? fopen(argv[1], "rb") : 0;
  if (!f || fseek(f, 0, SEEK_END)) return fail("flat IN OUT");
  size_t size = ftell(f), end = 0; rewind(f);
  unsigned char *in = malloc(size), *out;
  if (!in || fread(in, 1, size, f) != size) return fail("cannot read it");
  Elf64_Ehdr *e = (void *)in; Elf64_Phdr *p = (void *)(in + e->e_phoff), *first = 0;
  if (size < sizeof *e || memcmp(in, ELFMAG, SELFMAG) || in[EI_CLASS] != ELFCLASS64 || e->e_type != ET_EXEC) return fail("not a static program of 64 bits");
  for (int i = 0; i < e->e_phnum; i++) if (p[i].p_type == PT_LOAD) { if (!first) first = &p[i]; end = p[i].p_vaddr + p[i].p_filesz - first->p_vaddr; }
  if (!first || first->p_offset || first->p_filesz < e->e_phoff + e->e_phnum * sizeof *p) return fail("its headers aren't loaded");
  Elf64_Addr base = first->p_vaddr;
  if (end > size + (64 << 20) || !(out = calloc(1, end))) return fail("its parts are far apart");
  for (int i = 0; i < e->e_phnum; i++) if (p[i].p_type == PT_LOAD) {
    if (p[i].p_vaddr < base || p[i].p_offset + p[i].p_filesz > size) return fail("damaged");
    memcpy(out + (p[i].p_vaddr - base), in + p[i].p_offset, p[i].p_filesz);
  }
  e = (void *)out; p = (void *)(out + e->e_phoff); e->e_shoff = 0; e->e_shnum = e->e_shstrndx = 0;
  for (int i = 0; i < e->e_phnum; i++) if (p[i].p_vaddr) p[i].p_offset = p[i].p_vaddr - base;
  f = fopen(argv[2], "wb");
  return !f || fwrite(out, 1, end, f) != end || fclose(f) ? fail("cannot write it") : 0;
}
