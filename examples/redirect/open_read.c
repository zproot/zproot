/* Opens an absolute guest path so the tracer rewrites it under the rootfs.
 *   zig cc -static -o open_read open_read.c
 */
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>

int main(void) {
    char buf[128];
    int fd = open("/etc/os-release", O_RDONLY);
    if (fd < 0) { perror("open /etc/os-release"); return 1; }
    ssize_t n = read(fd, buf, sizeof(buf) - 1);
    close(fd);
    if (n < 0) { perror("read"); return 1; }
    buf[n] = 0;
    fputs(buf, stdout);
    return 0;
}
