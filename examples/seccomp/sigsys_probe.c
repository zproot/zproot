#define _GNU_SOURCE
#include <errno.h>
#include <stdio.h>
#include <sys/syscall.h>
#include <unistd.h>

#ifndef SYS_openat2
#define SYS_openat2 437
#endif

/* Issue a syscall frequently filtered by Android's seccomp policy.
 * A SIGSYS handler in the tracer can emulate the blocked operation. */
int main(void) {
    long fd = syscall(SYS_openat2, -100, "/etc/os-release", NULL, 0);
    if (fd < 0) {
        printf("openat2 blocked/failed: errno=%d\n", errno);
        return 0;
    }
    close((int)fd);
    printf("openat2 succeeded: fd=%ld\n", fd);
    return 0;
}
