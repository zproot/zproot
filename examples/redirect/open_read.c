#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

/* Read a path as seen by the guest; zproot redirects openat to the
 * corresponding file inside --rootfs. */
int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: %s <guest-path>\n", argv[0]);
        return 2;
    }
    int fd = open(argv[1], O_RDONLY);
    if (fd < 0) {
        perror("open");
        return 1;
    }
    char buf[1024];
    ssize_t n;
    while ((n = read(fd, buf, sizeof(buf))) > 0) {
        (void)fwrite(buf, 1, (size_t)n, stdout);
    }
    close(fd);
    return n < 0 ? 1 : 0;
}
