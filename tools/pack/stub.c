/* stub.c: a program that carries another one, compressed: unpacks it into memory (memfd, nothing on disk) and becomes it.
   tools/pack.sh puts it together; packed.S holds the compressed program and its size. */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
#include <zstd.h>

extern const unsigned char packed[], packed_end[];
extern char **environ;

static int fail(const char *what) { fprintf(stderr, "fjerb: cannot start: %s: %s\n", what, strerror(errno)); return 126; }

int main(int argc, char **argv) {
  (void)argc;
  size_t in = packed_end - packed;
  unsigned long long size = ZSTD_getFrameContentSize(packed, in);
  if (size == ZSTD_CONTENTSIZE_ERROR || size == ZSTD_CONTENTSIZE_UNKNOWN) { errno = EINVAL; return fail("damaged program"); }
  int fd = memfd_create("fjerb", MFD_CLOEXEC | 0x0010U /* MFD_EXEC, Linux 6.3 */);
  if (fd < 0 && errno == EINVAL) fd = memfd_create("fjerb", MFD_CLOEXEC);
  if (fd < 0) return fail("memfd_create");
  if (ftruncate(fd, size)) return fail("memory");
  void *out = mmap(0, size, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_POPULATE, fd, 0);
  if (out == MAP_FAILED) return fail("memory");
  if (ZSTD_decompress(out, size, packed, in) != size) { errno = EINVAL; return fail("damaged program"); }
  munmap(out, size);
  fexecve(fd, argv, environ);          /* by /proc or execveat */
  return fail("exec");
}
