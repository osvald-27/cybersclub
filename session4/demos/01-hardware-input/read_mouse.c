#include <stdio.h>
#include <stdint.h>
#include <fcntl.h>
#include <unistd.h>

int main(void) {
    const char *device = "/dev/input/mice";
    int fd = open(device, O_RDONLY);
    if (fd < 0) {
        perror("Failed to open /dev/input/mice (try running with sudo)");
        return 1;
    }

    printf("Listening to %s... Move or click your mouse (Ctrl+C to quit)\n", device);

    uint8_t packet[3];
    while (1) {
        /* Read one 3-byte mouse packet */
        ssize_t bytes = read(fd, packet, sizeof(packet));
        if (bytes < 3) {
            perror("Read error");
            break;
        }

        /* Byte 0 holds button states in the lowest 3 bits */
        int left   = packet[0] & 0x01;
        int right  = (packet[0] & 0x02) >> 1;
        int middle = (packet[0] & 0x04) >> 2;

        /* Bytes 1 and 2 are signed 8-bit relative movements */
        int8_t dx = (int8_t)packet[1];
        int8_t dy = (int8_t)packet[2];

        printf("Buttons [L:%d M:%d R:%d] | Move dX:%4d  dY:%4d\n",
               left, middle, right, dx, dy);
    }

    close(fd);
    return 0;
}
