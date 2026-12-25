#include <stdio.h>
#include <unistd.h>

/* Demonstrates execve interception: zproot rewrites the path argument
 * before the kernel resolves it inside the guest rootfs. */
int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "usage: %s <guest-program> [args...]\n", argv[0]);
        return 2;
    }
    execv(argv[1], &argv[1]);
    perror("execv");
    return 1;
}
