/* stub.c: a program that carries another one, compressed: unpacks it into memory (memfd, nothing on disk) and becomes it.
   It is compressed in a few frames, one after the other, and each processor that we have takes the next one.
   Calls in it were changed to compress better: filter.h.
   On a BSD, which doesn't execute what is only in memory, it does itself what the system does for a program: become().
   tools/pack.sh puts it together; packed.S holds the frames. */
#define _GNU_SOURCE
#ifdef __FreeBSD__
#include <sys/param.h>
#include <sys/cpuset.h>
#include <pthread_np.h>
#endif
#include <errno.h>
#include <pthread.h>
#include <sched.h>
#include <stdatomic.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#include <zstd.h>
#include "filter.h"
#ifndef __linux__
#include "become.h"
#endif

#ifndef MFD_EXEC
#define MFD_EXEC 0x0010U              /* Linux 6.3 */
#endif
#ifndef MADV_POPULATE_WRITE
#define MADV_POPULATE_WRITE 23        /* Linux 5.14 */
#endif
#define FRAMES 16
#define THREADS 4

extern const unsigned char packed[], packed_end[];
extern char **environ;

static struct { const unsigned char *in; size_t length; unsigned char *out; size_t size; } frame[FRAMES];
static int frames;
static unsigned char *program;
static atomic_int next, wrong;        /* wrong: an errno */

static void say(const char *s) { if (write(2, s, strlen(s)) < 0) return; }   /* printf would be 10 KB */
static int fail(const char *what) { int e = errno; say("fjerb: cannot start: "); say(what); say(": "); say(strerror(e)); say("\n"); return 126; }

static void *unpack(void *unused) {
  (void)unused;
  ZSTD_DCtx *context = ZSTD_createDCtx();
  if (!context) { wrong = ENOMEM; return 0; }
  for (int i; (i = next++) < frames;) {
    if (ZSTD_decompressDCtx(context, frame[i].out, frame[i].size, frame[i].in, frame[i].length) != frame[i].size) wrong = EINVAL;
    size_t from = frame[i].out - program;
    filter_part(program, from, from + frame[i].size, CODE, CODE_SIZE, 0);   /* pack.sh says where the code is */
  }
  return 0;
}

int main(int argc, char **argv) {
  (void)argc;
  size_t total = 0;
  for (const unsigned char *in = packed; in < packed_end; frames++) {
    size_t length = ZSTD_findFrameCompressedSize(in, packed_end - in);
    unsigned long long size = ZSTD_getFrameContentSize(in, packed_end - in);
    if (frames == FRAMES || ZSTD_isError(length) || size == ZSTD_CONTENTSIZE_ERROR || size == ZSTD_CONTENTSIZE_UNKNOWN) { errno = EINVAL; return fail("damaged program"); }
    frame[frames].in = in; frame[frames].length = length; frame[frames].size = size;
    in += length; total += size;
  }
  int fd = memfd_create("fjerb", MFD_CLOEXEC | MFD_EXEC);
  if (fd < 0 && errno == EINVAL) fd = memfd_create("fjerb", MFD_CLOEXEC);
  if (fd < 0) return fail("memfd_create");
  if (ftruncate(fd, total)) return fail("memory");
  unsigned char *out = mmap(0, total, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
  if (out == MAP_FAILED) return fail("memory");
  program = out;
  size_t at = 0;
  for (int i = 0; i < frames; i++) { frame[i].out = out + at; at += frame[i].size; }

  cpu_set_t cpus;
  int threads = sched_getaffinity(0, sizeof cpus, &cpus) ? 1 : CPU_COUNT(&cpus);
  if (threads > frames) threads = frames;
  if (threads > THREADS) threads = THREADS;
  /* Large pages, or all pages at once, instead of a fault for each. Only faster: it doesn't matter when the kernel says no. */
#ifdef __linux__
  madvise(out, total, threads > 1 ? MADV_HUGEPAGE : MADV_POPULATE_WRITE);
#endif
  pthread_t others[THREADS];
  int started = 0;
  while (started < threads - 1 && !pthread_create(&others[started], 0, unpack, 0)) started++;
  unpack(0);                          /* all of it, when there are no others */
  while (started) pthread_join(others[--started], 0);
  if (wrong) { errno = wrong; return fail(wrong == EINVAL ? "damaged program" : "memory"); }
#ifdef __linux__
  munmap(out, total);
  fexecve(fd, argv, environ);         /* by /proc or execveat */
#else
  become(fd, out, total, argv);
#endif
  return fail("exec");
}
