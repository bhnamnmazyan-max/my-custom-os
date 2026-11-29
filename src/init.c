#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

int main() {
    printf("\n=========================================\n");
    printf("    Welcome to My Custom Linux OS!      \n");
    printf("=========================================\n\n");

    while (1) {
        // اجرای Shell اختصاصی شما
        pid_t pid = fork();
        if (pid == 0) {
            char *args[] = {"/bin/shell", NULL};
            execv(args[0], args);
            perror("Failed to start shell");
            _exit(1);
        } else {
            wait(NULL); // منتظر ماندن تا بسته شدن شل
        }
    }

    return 0;
}