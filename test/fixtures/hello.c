#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
    printf("hello argc=%d argv0=%s\n", argc, argv[0] ? argv[0] : "(null)");
    for (int i = 1; i < argc; ++i) {
        printf("arg[%d]=%s\n", i, argv[i]);
    }
    const char *tag = getenv("ZPROOT_TEST_TAG");
    if (tag) {
        printf("tag=%s\n", tag);
    }
    return argc > 1 && strcmp(argv[1], "--fail") == 0 ? 42 : 0;
}
