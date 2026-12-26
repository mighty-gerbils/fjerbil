/* freebsd.h: threads of freebsd.c, for stub.c. ended: 0 until the thread has */
#include <stddef.h>
int new_thread(int (*f)(void *), void *arg, char *stack, size_t size, long *ended);   /* 0: none was made */
void wait_thread(long *ended);
