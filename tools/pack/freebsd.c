/* freebsd.c: what stub.c and zstd want of the C library, for FreeBSD on x86-64 and ARM64. With the library itself the launcher was 685 KB: starting, memory, threads and messages of errors each bring a lot. */
#include <sys/types.h>
#include <sys/param.h>
#include <sys/cpuset.h>
#include <sys/mman.h>
#include <sys/syscall.h>
#include <sys/thr.h>
#include <sys/umtx.h>
#include <fcntl.h>
#include <pthread.h>
#include <sched.h>
#include <stdint.h>
#include <unistd.h>

int main(int, char **);
char **environ;
static int failed;
int *__error(void) { return &failed; }   /* errno */

/* Without this the system doesn't know whose program it is */
__asm__(".section .note.tag,\"a\",%note\n .balign 4\n .long 8, 4, 1\n .asciz \"FreeBSD\"\n .long " __XSTRING(__FreeBSD_version) "\n .previous");

#if defined(__x86_64__)
__asm__(".globl _start\n_start: xor %ebp, %ebp\n and $-16, %rsp\n call begin\n");
static long call(long n, long a, long b, long c, long d, long e, long f) {
  register long r10 __asm__("r10") = d, r8 __asm__("r8") = e, r9 __asm__("r9") = f;
  unsigned char wrong;
  __asm__ volatile("syscall" : "+a"(n), "=@ccc"(wrong), "+d"(c), "+r"(r10), "+r"(r8), "+r"(r9) : "D"(a), "S"(b) : "rcx", "r11", "memory");
  if (wrong) { failed = n; return -1; }
  return n;
}
void *memcpy(void *to, const void *from, size_t n) { void *r = to; __asm__ volatile("rep movsb" : "+D"(to), "+S"(from), "+c"(n) :: "memory"); return r; }
void *memset(void *to, int v, size_t n) { void *r = to; __asm__ volatile("rep stosb" : "+D"(to), "+c"(n) : "a"(v) : "memory"); return r; }
#elif defined(__aarch64__)
__asm__(".globl _start\n_start: mov x29, xzr\n mov x30, xzr\n b begin\n");
static long call(long n, long a, long b, long c, long d, long e, long f) {
  register long x8 __asm__("x8") = n, x0 __asm__("x0") = a, x1 __asm__("x1") = b, x2 __asm__("x2") = c, x3 __asm__("x3") = d, x4 __asm__("x4") = e, x5 __asm__("x5") = f;
  int wrong;
  __asm__ volatile("svc 0\n cset %w1, cs" : "+r"(x0), "=r"(wrong), "+r"(x1), "+r"(x8) : "r"(x2), "r"(x3), "r"(x4), "r"(x5) : "cc", "memory");
  if (wrong) { failed = x0; return -1; }
  return x0;
}
void *memcpy(void *to, const void *from, size_t n) {
  unsigned char *t = to; const unsigned char *f = from;
  for (; n >= 16; n -= 16, t += 16, f += 16) __asm__ volatile("ldp x9, x10, [%0]\n stp x9, x10, [%1]" :: "r"(f), "r"(t) : "x9", "x10", "memory");
  for (; n; n--) { *t++ = *f++; __asm__ volatile("" ::: "memory"); }   /* or the compiler makes a call of memcpy of this */
  return to;
}
void *memset(void *to, int v, size_t n) {
  for (unsigned char *t = to; n; n--) { *t++ = v; __asm__ volatile("" ::: "memory"); }
  return to;
}
#endif
void *memmove(void *to, const void *from, size_t n) {
  if ((uintptr_t)to - (uintptr_t)from >= n) return memcpy(to, from, n);
  while (n--) { ((unsigned char *)to)[n] = ((const unsigned char *)from)[n]; __asm__ volatile("" ::: "memory"); }
  return to;
}
size_t strlen(const char *s) { size_t n = 0; while (s[n]) { n++; __asm__ volatile("" ::: "memory"); } return n; }

void _exit(int code) { call(SYS_exit, code, 0, 0, 0, 0, 0); __builtin_unreachable(); }
__attribute__((used)) static void begin(long *start) { environ = (char **)start + *start + 2; _exit(main(*start, (char **)start + 1)); }
ssize_t write(int fd, const void *p, size_t n) { return call(SYS_write, fd, (long)p, n, 0, 0, 0); }
int close(int fd) { return call(SYS_close, fd, 0, 0, 0, 0, 0); }
int ftruncate(int fd, off_t n) { return call(SYS_ftruncate, fd, n, 0, 0, 0, 0); }
void *mmap(void *at, size_t n, int may, int how, int fd, off_t from) { return (void *)call(SYS_mmap, (long)at, n, may, how, fd, from); }
int munmap(void *at, size_t n) { return call(SYS_munmap, (long)at, n, 0, 0, 0, 0); }
int memfd_create(const char *name, unsigned flags) { (void)name; (void)flags; return call(SYS_shm_open2, (long)SHM_ANON, O_RDWR | O_CLOEXEC, 0, SHM_GROW_ON_WRITE, 0, 0); }
int sched_getaffinity(pid_t who, size_t n, cpu_set_t *set) { (void)who; return call(SYS_cpuset_getaffinity, CPU_LEVEL_WHICH, CPU_WHICH_TID, -1, n, (long)set, 0); }
char *strerror(int e) { static char s[] = "error 000"; s[6] += e / 100 % 10; s[7] += e / 10 % 10; s[8] += e % 10; return s; }

/* zstd asks for memory once for each thread, and nothing is given back */
void *malloc(size_t n) { void *p = mmap(0, n, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0); return p == MAP_FAILED ? 0 : p; }
void *calloc(size_t n, size_t size) { return malloc(n * size); }
void free(void *p) { (void)p; }

/* Threads as the system has them. ended becomes 1 when the thread has, and wakes who waits */
struct pthread { void *(*f)(void *); void *arg; long ended; };
static void thread(void *it) { struct pthread *t = it; t->f(t->arg); call(SYS_thr_exit, (long)&t->ended, 0, 0, 0, 0, 0); }
#define STACK (1 << 20)               /* only what is used becomes memory */
int pthread_create(pthread_t *made, const pthread_attr_t *unused, void *(*f)(void *), void *arg) {
  (void)unused;
  char *stack = malloc(STACK);
  if (!stack) return failed;
  struct pthread *t = (struct pthread *)stack;
  t->f = f; t->arg = arg;
  long id;
  struct thr_param p = { .start_func = thread, .arg = t, .stack_base = stack + sizeof *t, .stack_size = STACK - sizeof *t, .child_tid = &id, .parent_tid = &id };
  if (call(SYS_thr_new, (long)&p, sizeof p, 0, 0, 0, 0)) return failed;
  *made = t;
  return 0;
}
int pthread_join(pthread_t t, void **unused) {
  (void)unused;
  while (!__atomic_load_n(&t->ended, __ATOMIC_ACQUIRE)) call(SYS__umtx_op, (long)&t->ended, UMTX_OP_WAIT, 0, 0, 0, 0);
  return 0;
}
