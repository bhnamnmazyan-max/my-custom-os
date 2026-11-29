#include <stdio.h>
#include <string.h>
#include <unistd.h>

int main() {
    char command[256];

    while (1) {
        printf("my_os> ");
        if (fgets(command, sizeof(command), stdin) == NULL) break;

        // حذف کاراکتر newline از انتهای دستور
        command[strcspn(command, "\n")] = 0;

        if (strcmp(command, "exit") == 0) {
            printf("Exiting shell...\n");
            break;
        } else if (strcmp(command, "hello") == 0) {
            printf("Hello from your custom OS Shell!\n");
        } else if (strlen(command) > 0) {
            printf("Unknown command: %s\n", command);
        }
    }

    return 0;
}