// SPDX-License-Identifier: GPL-2.0
// Standalone userspace test. Runs the range test only inside a private child process.
#define _GNU_SOURCE
#include <unistd.h>
#include <fcntl.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
int main(void)
{
    pid_t pid = fork();
    int status;
    if (pid < 0) return 1;
    if (!pid) {
        int a = open("/dev/null", O_RDONLY);
        int b = dup(a);
        if (a < 0 || b < 0 || a >= b) _exit(2);
        if (syscall(__NR_close_range, (unsigned)b, UINT_MAX, 4U)) {
            perror("close_range CLOEXEC");
            _exit(3);
        }
        if (fcntl(a, F_GETFD) != 0 || fcntl(b, F_GETFD) != FD_CLOEXEC) _exit(4);
        if (syscall(__NR_close_range, (unsigned)b, (unsigned)b, 0U)) _exit(5);
        if (fcntl(b, F_GETFD) != -1 || errno != EBADF) _exit(6);
        _exit(0);
    }
    if (waitpid(pid, &status, 0) != pid || !WIFEXITED(status)) return 1;
    if (!WEXITSTATUS(status)) puts("PASS: running kernel supports this close_range test");
    return WEXITSTATUS(status);
}
