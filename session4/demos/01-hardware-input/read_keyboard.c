#include <stdio.h>
#include <unistd.h>
#include <termios.h>

int main(void) {
    struct termios orig, raw;

    /* 1. Save current terminal settings */
    tcgetattr(STDIN_FILENO, &orig);
    raw = orig;

    /* 2. Disable canonical mode (Enter-key wait) and automatic echo */
    raw.c_lflag &= ~(ICANON | ECHO);
    tcsetattr(STDIN_FILENO, TCSANOW, &raw);

    printf("Listening to stdin... Press any key ('q' to quit)\n");

    char c;
    while (read(STDIN_FILENO, &c, 1) == 1) {
        if (c == 'q') break;

        printf("Key char: '%c' | ASCII code: %d\n",
               (c >= 32 && c <= 126) ? c : ' ', (unsigned char)c);
    }

    /* 3. Restore original terminal settings before exiting */
    tcsetattr(STDIN_FILENO, TCSANOW, &orig);
    return 0;
}
