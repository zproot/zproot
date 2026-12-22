/* Shows that execve inside the guest is traced and path-rewritten.
 *   zig cc -static -o exec_echo exec_echo.c
 */
#include <stdio.h>
#include <unistd.h>

int main(void) {
    char *const argv[] = { "/bin/echo", "echo from execve", NULL };
    char *const envp[] = { NULL };
    execve("/bin/echo", argv, envp);
    perror("execve");
    return 1;
}
