#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>

int main() {
    int pid = fork();
    if (pid <= 0) {
        execl("test_process_child", "test_process_child", NULL);
        perror("execl"); // execl doesn't return unless there is a problem
        exit(1);
    }

    return 0;
}
