#define _GNU_SOURCE
#include <errno.h>
#include <stdio.h>
#include <sys/syscall.h>
#include <unistd.h>

#ifndef SYS_openat2
#define SYS_openat2 437
#endif

/* Probe a syscall commonly blocked by Android's zygote seccomp filter.
 * zproot's SIGSYS handler should emulate or pass it through gracefully. */
int main(void) {
    long rc = syscall(SYS_openat2, -100, "/etc/os-release", NULL, 0);
    if (rc < 0 && errno == ENOSYS) {
        printf("openat2 unavailable (ENOSYS)\n");
        return 0;
    }
    if (rc < 0) {
        printf("openat2 failed errno=%d\n", errno);
        return 0;
    }
    close((int)rc);
    printf("openat2 ok fd=%ld\n", rc);
    return 0;
}
