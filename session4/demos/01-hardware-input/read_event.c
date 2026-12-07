#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <unistd.h>
#include <linux/input.h>

int main(int argc, char *argv[]) {
    if (argc < 2) {
        fprintf(stderr, "Usage: sudo %s /dev/input/eventX\n", argv[0]);
        return 1;
    }

    int fd = open(argv[1], O_RDONLY);
    if (fd < 0) {
        perror("open (try running with sudo)");
        return 1;
    }

    printf("Listening to %s for Linux input_event structs (Ctrl+C to quit)...\n", argv[1]);

    struct input_event ev;
    while (read(fd, &ev, sizeof(ev)) == sizeof(ev)) {
        if (ev.type == EV_KEY) {
            printf("[EV_KEY] code=%u value=%d (%s)\n",
                   ev.code, ev.value,
                   ev.value == 1 ? "PRESS" : (ev.value == 0 ? "RELEASE" : "REPEAT"));
        } else if (ev.type == EV_REL) {
            printf("[EV_REL] axis=%u delta=%d\n", ev.code, ev.value);
        }
    }

    close(fd);
    return 0;
}
