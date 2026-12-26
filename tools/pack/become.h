/* become.h: start a static program that is in memory (fd, and mapped at file), without the system's exec: FreeBSD's fexecve wants a file on a disk.
   Its parts go where its ELF header wants them; the launcher itself was linked for another address (pack.sh), and stays.
   The new program gets our own stack back as it was at the start: arguments, environment, and what the system told us, but for where the program is. */
#include <elf.h>
#include <sys/param.h>
#if __SIZEOF_POINTER__ != 8
#error "64 bits only"
#endif
#define UP(x) (((x) + PAGE_SIZE - 1) & ~(uint64_t)(PAGE_SIZE - 1))
#define DOWN(x) ((x) & ~(uint64_t)(PAGE_SIZE - 1))

static int become(int fd, unsigned char *file, size_t size, char **argv) {
  Elf64_Ehdr *e = (Elf64_Ehdr *)file;
  Elf64_Phdr *part = (Elf64_Phdr *)(file + e->e_phoff);
  uint64_t headers = 0;
  if (e->e_type != ET_EXEC) { errno = ENOEXEC; return -1; }
  for (int i = 0; i < e->e_phnum; i++) {
    Elf64_Phdr p = part[i];
    if (p.p_type != PT_LOAD) continue;
    int may = (p.p_flags & PF_R ? PROT_READ : 0) | (p.p_flags & PF_W ? PROT_WRITE : 0) | (p.p_flags & PF_X ? PROT_EXEC : 0);
    uint64_t start = DOWN(p.p_vaddr), end = p.p_vaddr + p.p_filesz, all = UP(p.p_vaddr + p.p_memsz);
    if (p.p_filesz && mmap((void *)start, end - start, may, MAP_PRIVATE | MAP_FIXED | MAP_EXCL, fd, DOWN(p.p_offset)) == MAP_FAILED) return -1;
    uint64_t mapped = p.p_filesz ? UP(end) : start;
    if (all > mapped && mmap((void *)mapped, all - mapped, may, MAP_PRIVATE | MAP_ANON | MAP_FIXED | MAP_EXCL, -1, 0) == MAP_FAILED) return -1;
    if (p.p_memsz > p.p_filesz && p.p_filesz) memset((void *)end, 0, mapped - end);
    if (may & PROT_EXEC) __builtin___clear_cache((char *)start, (char *)end);   /* ARM: it was written as data */
    if (e->e_phoff >= p.p_offset && e->e_phoff < p.p_offset + p.p_filesz) headers = p.p_vaddr + e->e_phoff - p.p_offset;
  }
  uint64_t *stack = (uint64_t *)argv - 1, *w = (uint64_t *)argv, entry = e->e_entry, count = e->e_phnum;
  while (*w++) {}                     /* arguments */
  while (*w++) {}                     /* environment */
  for (Elf64_Auxinfo *a = (Elf64_Auxinfo *)w; a->a_type != AT_NULL; a++)
    switch (a->a_type) {
      case AT_PHDR: a->a_un.a_val = headers; break;
      case AT_PHNUM: a->a_un.a_val = count; break;
      case AT_ENTRY: a->a_un.a_val = entry; break;
      case AT_BASE: a->a_un.a_val = 0; break;
    }
  munmap(file, size); close(fd);
#if defined(__x86_64__)               /* as exec_setregs of FreeBSD does */
  __asm__ volatile("mov %0, %%rdi\n mov %1, %%rsp\n xor %%esi, %%esi\n xor %%edx, %%edx\n xor %%ebp, %%ebp\n jmp *%2"
    :: "r"(stack), "r"((((uint64_t)stack - 8) & ~15ul) + 8), "a"(entry) : "rdi", "rsi", "rdx", "memory");
#elif defined(__aarch64__)
  __asm__ volatile("mov x0, %0\n mov sp, %1\n mov x1, xzr\n mov x2, xzr\n mov x29, xzr\n mov x30, xzr\n br %2"
    :: "r"(stack), "r"((uint64_t)stack & ~15ul), "r"(entry) : "x0", "x1", "x2", "x30", "memory");
#endif
  __builtin_unreachable();
}
