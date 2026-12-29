/* stub.c: a program that carries another one, compressed: unpacks it into memory, nothing on disk, and becomes it.
   It is compressed in a few frames, one after the other, and each processor that we have takes the next one.
   Calls and addresses in it were changed to compress better: filter.h.
   Linux on any processor, and FreeBSD on x86-64 and ARM64, with freebsd.c instead of the C library.
   tools/pack.sh puts it together; packed.S holds the frames. */
#define _GNU_SOURCE
#include <elf.h>
#include <errno.h>
#include <fcntl.h>
#ifdef __FreeBSD__
#include <sys/param.h>
#include <sys/cpuset.h>
#include <pthread_np.h>
#endif
#include <sched.h>
#include <stdatomic.h>
#include <string.h>
#include <sys/mman.h>
#ifdef __linux__
#include <sys/wait.h>
#endif
#include <unistd.h>
#define ZSTD_STATIC_LINKING_ONLY
#include <zstd.h>
#include "filter.h"

#ifdef __FreeBSD__
#include "freebsd.h"
#define MAP_FIXED_NOREPLACE (MAP_FIXED | MAP_EXCL)
typedef Elf64_Auxinfo auxv;
#else
#include <link.h>
typedef ElfW(auxv_t) auxv;
#endif
#if FILTER_WORD == 4
typedef Elf32_Ehdr Ehdr; typedef Elf32_Phdr Phdr;
#else
typedef Elf64_Ehdr Ehdr; typedef Elf64_Phdr Phdr;
#endif

#ifndef MFD_EXEC
#define MFD_EXEC 0x0010U              /* Linux 6.3 */
#endif
#ifndef MAP_FIXED_NOREPLACE
#define MAP_FIXED_NOREPLACE 0x100000  /* Linux 4.17 */
#endif
#ifndef MADV_POPULATE_WRITE
#define MADV_POPULATE_WRITE 23        /* Linux 5.14 */
#endif
#define FRAMES 16
#define THREADS 4

extern const unsigned char packed[];
extern const unsigned long long packed_size;   // not the address of its end: that can be odd, and code for s390x can't name an odd one
extern char **environ;

static struct { const unsigned char *in; size_t length; unsigned char *out; size_t size; } frame[FRAMES];
static int frames;
static unsigned char *program;
static const struct places places = { PLACES };
static atomic_int next, wrong;        /* wrong: an errno */

static void say(const char *s) { if (write(2, s, strlen(s)) < 0) return; }   /* printf would be 10 KB, the names of errors 2.5 */
static int fail(const char *what) {
  char number[] = " (error 000)\n";
  int e = errno;
  number[8] += e / 100 % 10; number[9] += e / 10 % 10; number[10] += e % 10;
  say("fjerb: cannot start: "); say(what); say(number);
  return 126;
}

/* No pthread and no malloc: 12 KB less. The others are processes that share our memory, errno too: so waitpid is asked until it knows no such process. */
void free(void *p) { (void)p; }         /* zstd names it */
static struct { _Alignas(16) char stack[128 << 10], context[256 << 10]; long id; } worker[THREADS];

static int unpack(void *own) {
  ZSTD_DCtx *context = ZSTD_initStaticDCtx(own, sizeof worker[0].context);
  if (!context) { wrong = ENOMEM; return 0; }
  for (int i; (i = next++) < frames;) {
    /* All its pages at once instead of a fault for each. Only faster: it doesn't matter when the kernel says no. MADV_HUGEPAGE is slower when free memory is scattered: the kernel tidies up first */
#ifdef __linux__
    madvise((void *)((uintptr_t)frame[i].out & -(uintptr_t)PAGE), frame[i].size, MADV_POPULATE_WRITE);
#endif
    if (ZSTD_decompressDCtx(context, frame[i].out, frame[i].size, frame[i].in, frame[i].length) != frame[i].size) wrong = EINVAL;
    size_t from = frame[i].out - program;
    filter_part(program, from, from + frame[i].size, &places, 0);
#if defined(__powerpc64__)             /* it was data until now. GCC does nothing about that here */
    for (unsigned char *at = (unsigned char *)((uintptr_t)frame[i].out & -128ul); at < frame[i].out + frame[i].size; at += 128) __asm__ volatile("dcbst 0,%0; sync; icbi 0,%0" :: "r"(at) : "memory");
    __asm__ volatile("sync; isync" ::: "memory");
#elif !defined(__x86_64__) && !defined(__i386__)
    __builtin___clear_cache((char *)frame[i].out, (char *)frame[i].out + frame[i].size);
#endif
  }
  return 0;
}

static int begin(int i) {              /* its stack ends where its context starts */
#ifdef __linux__
  return (worker[i].id = clone(unpack, worker[i].context, CLONE_VM | CLONE_FS | CLONE_FILES, worker[i].context)) > 0;
#else
  return new_thread(unpack, worker[i].context, worker[i].stack, sizeof worker[i].stack, &worker[i].id);
#endif
}
static void end(int i) {
#ifdef __linux__
  while (waitpid(worker[i].id, 0, __WALL) < 0 && errno != ECHILD);
#else
  wait_thread(&worker[i].id);
#endif
}

/* The program where it wants to be, instead of a file in memory that the kernel would start: no second start, and what it writes to while it starts
   (nearly all of its data: addresses) isn't copied again, page by page. pack.sh says where: BASE is the address of the file's first byte. It has to be the same for all parts. */
static int there(size_t total) {   /* 0: not allowed here, such as SELinux without execmem */
  const Ehdr *e = (const void *)program;
  const Phdr *p = (const void *)(program + e->e_phoff);
  unsigned char *end = program;       /* of what is in the file; after it are zeros, or things the program doesn't want */
  for (int i = 0; i < e->e_phnum; i++) if (p[i].p_type == PT_LOAD) {
    uintptr_t from = p[i].p_vaddr & -(uintptr_t)PAGE, to = p[i].p_vaddr + p[i].p_filesz;
    if (p[i].p_vaddr - p[i].p_offset != BASE) return 0;
    if ((unsigned char *)to > end) end = (unsigned char *)to;
    if (!(p[i].p_flags & PF_W) && mprotect((void *)from, to - from, PROT_READ | (p[i].p_flags & PF_X ? PROT_EXEC : 0))) return 0;
  }
  memset(end, 0, program + total - end);
  return 1;
}
static void start(char **argv) {      /* as the kernel does: the stack is still as it gave it to us, with our own addresses in it */
  const Ehdr *e = (const void *)program;
  char **p = environ;
  while (*p++) ;
  for (auxv *a = (void *)p; a->a_type != AT_NULL; a++) switch (a->a_type) {
    case AT_PHDR: a->a_un.a_val = (uintptr_t)(program + e->e_phoff); break;
    case AT_PHNUM: a->a_un.a_val = e->e_phnum; break;
    case AT_ENTRY: a->a_un.a_val = e->e_entry; break;
  }
  void *stack = argv - 1; uintptr_t entry = e->e_entry;
#if defined(__FreeBSD__) && defined(__x86_64__)   /* where the arguments are is in a register there */
  __asm__ volatile("mov %0, %%rdi; mov %1, %%rsp; xor %%esi, %%esi; xor %%edx, %%edx; xor %%ebp, %%ebp; jmp *%2" :: "r"(stack), "r"((((uintptr_t)stack - 8) & -16ul) + 8), "a"(entry) : "rdi", "rsi", "rdx", "memory");
#elif defined(__FreeBSD__) && defined(__aarch64__)
  __asm__ volatile("mov x0, %0; mov sp, %1; mov x1, 0; mov x2, 0; mov x29, 0; mov x30, 0; br %2" :: "r"(stack), "r"((uintptr_t)stack & -16ul), "r"(entry) : "x0", "x1", "x2", "x30", "memory");
#elif defined(__x86_64__)
  __asm__ volatile("mov %0, %%rsp; xor %%edx, %%edx; xor %%ebp, %%ebp; jmp *%1" :: "r"(stack), "a"(entry) : "rdx", "memory");
#elif defined(__aarch64__)
  __asm__ volatile("mov sp, %0; mov x0, 0; mov x29, 0; mov x30, 0; br %1" :: "r"(stack), "r"(entry) : "x0", "x30", "memory");
#elif defined(__i386__)
  __asm__ volatile("mov %0, %%esp; xor %%edx, %%edx; xor %%ebp, %%ebp; jmp *%1" :: "r"(stack), "a"(entry) : "edx", "memory");
#elif defined(__arm__)
  __asm__ volatile("mov sp, %0; mov r0, #0; mov lr, #0; bx %1" :: "r"(stack), "r"(entry) : "r0", "lr", "memory");
#elif defined(__riscv)
  __asm__ volatile("mv sp, %0; li a0, 0; li ra, 0; jr %1" :: "r"(stack), "r"(entry) : "a0", "memory");
#elif defined(__powerpc64__)          /* a function there finds its data by its own address, in r12 */
  __asm__ volatile("mr 1, %0; mr 12, %1; mtctr 12; li 3, 0; mtlr 3; bctr" :: "b"(stack), "b"(entry) : "3", "12", "ctr", "memory");
#elif defined(__s390x__)
  __asm__ volatile("lgr %%r15, %0; lghi %%r14, 0; br %1" :: "a"(stack), "a"(entry) : "memory");
#elif defined(__loongarch64)
  __asm__ volatile("move $sp, %0; move $a0, $zero; move $ra, $zero; jr %1" :: "r"(stack), "r"(entry) : "$a0", "memory");
#else
#error "how does a program start there?"
#endif
  __builtin_unreachable();
}

int main(int argc, char **argv) {
  (void)argc;
  size_t total = 0;
  const unsigned char *packed_end = packed + packed_size;
  for (const unsigned char *in = packed; in < packed_end; frames++) {
    size_t length = ZSTD_findFrameCompressedSize(in, packed_end - in);
    unsigned long long size = ZSTD_getFrameContentSize(in, packed_end - in);
    if (frames == FRAMES || ZSTD_isError(length) || size == ZSTD_CONTENTSIZE_ERROR || size == ZSTD_CONTENTSIZE_UNKNOWN) { errno = EINVAL; return fail("damaged program"); }
    frame[frames].in = in; frame[frames].length = length; frame[frames].size = size;
    in += length; total += size;
  }
  /* SPAN: with the zeros after it. Where something is already, or on an old kernel, it's another address */
  program = mmap((void *)BASE, SPAN, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_FIXED_NOREPLACE, -1, 0);
#ifdef __linux__
  if (program == MAP_FAILED) program = mmap(0, SPAN, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
#endif
  if (program == MAP_FAILED) return fail("memory");
  size_t at = 0;
  for (int i = 0; i < frames; i++) { frame[i].out = program + at; at += frame[i].size; }

  cpu_set_t cpus;
  int threads = sched_getaffinity(0, sizeof cpus, &cpus) ? 1 : CPU_COUNT(&cpus);
  if (threads > frames) threads = frames;
  if (threads > THREADS) threads = THREADS;
  int started = 0;
  while (started < threads - 1 && begin(started)) started++;
  unpack(worker[THREADS - 1].context);     /* all of it, when there are no others */
  while (started--) end(started);
  if (wrong) { errno = wrong; return fail(wrong == EINVAL ? "damaged program" : "memory"); }
  if (program == (void *)BASE && there(total)) start(argv);
#ifndef __linux__
  return fail("memory");
#else
  /* Not allowed: a file in memory, that the kernel starts */
  int fd = memfd_create("fjerb", MFD_CLOEXEC | MFD_EXEC);
  if (fd < 0 && errno == EINVAL) fd = memfd_create("fjerb", MFD_CLOEXEC);
  if (fd < 0) return fail("memfd_create");
  for (size_t done = 0; done < total;) {
    ssize_t n = write(fd, program + done, total - done);
    if (n < 0) { if (errno == EINTR) continue; return fail("memory"); }
    done += n;
  }
  fexecve(fd, argv, environ);         /* by /proc or execveat */
  if (errno == ENOENT && !fcntl(fd, F_SETFD, 0)) fexecve(fd, argv, environ);   /* an emulator (qemu-user) has to open it by its name after that */
  return fail("exec");
#endif
}
