/* Calls a syscall that Android may block with SIGSYS.
 * The tracer must catch SIGSYS and return -ENOSYS instead of killing us.
 *   zig cc -static -o sigsys_probe sigsys_probe.c
 */
#include <errno.h>
#include <stdio.h>
#include <unistd.h>
#include <sys/syscall.h>

int main(void) {
    long rc = syscall(SYS_getcpu, NULL, NULL, NULL);
    if (rc == -1 && errno == ENOSYS) {
        puts("blocked as expected (ENOSYS)");
        return 0;
    }
    if (rc == 0) {
        puts("getcpu allowed on this host");
        return 0;
    }
    perror("getcpu");
    return 1;
}
