/* stub.c: a program that carries another one, compressed: unpacks it into memory (memfd, nothing on disk) and becomes it.
   It is compressed in a few frames, one after the other, and each processor that we have takes the next one.
   Calls and addresses in it were changed to compress better: filter.h.
   tools/pack.sh puts it together; packed.S holds the frames. */
#define _GNU_SOURCE
#include <errno.h>
#include <sched.h>
#include <stdatomic.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>
#define ZSTD_STATIC_LINKING_ONLY
#include <zstd.h>
#include "filter.h"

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
static const struct places places = { PLACES };
static atomic_int next, wrong;        /* wrong: an errno */

static void say(const char *s) { if (write(2, s, strlen(s)) < 0) return; }   /* printf would be 10 KB */
static int fail(const char *what) { int e = errno; say("fjerb: cannot start: "); say(what); say(": "); say(strerror(e)); say("\n"); return 126; }

/* No pthread and no malloc: 12 KB less. The others are processes that share our memory; they call nothing that sets errno. */
void free(void *p) { (void)p; }         /* zstd names it */
static struct { _Alignas(16) char stack[128 << 10], context[256 << 10]; int id; } worker[THREADS];

static int unpack(void *own) {
  ZSTD_DCtx *context = ZSTD_initStaticDCtx(own, sizeof worker[0].context);
  if (!context) { wrong = ENOMEM; return 0; }
  for (int i; (i = next++) < frames;) {
    if (ZSTD_decompressDCtx(context, frame[i].out, frame[i].size, frame[i].in, frame[i].length) != frame[i].size) wrong = EINVAL;
    size_t from = frame[i].out - program;
    filter_part(program, from, from + frame[i].size, &places, 0);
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
  madvise(out, total, threads > 1 ? MADV_HUGEPAGE : MADV_POPULATE_WRITE);
  int started = 0;
  while (started < threads - 1 && (worker[started].id = clone(unpack, worker[started].context, CLONE_VM | CLONE_FS | CLONE_FILES, worker[started].context)) > 0) started++;
  unpack(worker[THREADS - 1].context);     /* all of it, when there are no others */
  while (started--) while (waitpid(worker[started].id, 0, __WALL) < 0 && errno == EINTR);
  if (wrong) { errno = wrong; return fail(wrong == EINVAL ? "damaged program" : "memory"); }
  munmap(out, total);
  fexecve(fd, argv, environ);         /* by /proc or execveat */
  return fail("exec");
}
