/* Minimal guest program. Build statically so it needs no loader:
 *   zig cc -static -o hello hello.c
 * Run:
 *   zproot --rootfs /path/to/rootfs ./hello
 */
#include <stdio.h>

int main(void) {
    puts("hello from zproot guest");
    return 0;
}
