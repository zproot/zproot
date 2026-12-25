#include <stdio.h>

/* Build: cc -static -o hello hello.c
 * Run:   zproot --rootfs /path/to/rootfs /bin/hello
 */
int main(int argc, char **argv) {
    printf("hello from guest: %s (%d args)\n", argv[0], argc);
    return 0;
}
