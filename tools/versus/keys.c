// Presses the letter "a" again and again in a hidden gamescope, and prints when it did.
//
//     cc keys.c -o keys $(pkg-config --cflags --libs libei-1.0) && LIBEI_SOCKET=gamescope-0-ei ./keys COUNT [FIRST...]
//
// The times are microseconds of the normal clock, because that's what WAYLAND_DEBUG prints too. FIRST are key codes
// that get pressed before the letters, like 23 for the "i" that starts typing in Vim.
#include <libei.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>

static struct ei_device *board;

static void hear(struct ei *ei, int ms) {
    struct pollfd p = {ei_get_fd(ei), POLLIN, 0};
    poll(&p, 1, ms);
    ei_dispatch(ei);
    for (struct ei_event *e; (e = ei_get_event(ei)); ei_event_unref(e)) {
        switch (ei_event_get_type(e)) {
        case EI_EVENT_SEAT_ADDED:
            ei_seat_bind_capabilities(ei_event_get_seat(e), EI_DEVICE_CAP_KEYBOARD, EI_DEVICE_CAP_POINTER, NULL);
            break;
        case EI_EVENT_DEVICE_RESUMED:
            if (ei_device_has_capability(ei_event_get_device(e), EI_DEVICE_CAP_KEYBOARD)) board = ei_device_ref(ei_event_get_device(e));
            break;
        case EI_EVENT_DISCONNECT: fprintf(stderr, "keys: gamescope hung up\n"); exit(1);
        default: break;
        }
    }
}

static long long now(void) { struct timespec t; clock_gettime(CLOCK_REALTIME, &t); return t.tv_sec * 1000000LL + t.tv_nsec / 1000; }

static void key(struct ei *ei, int code, int down) {
    ei_device_keyboard_key(board, code, down);
    ei_device_frame(board, ei_now(ei));
    ei_dispatch(ei);
}

int main(int n, char **v) {
    struct ei *ei = ei_new_sender(NULL);
    ei_configure_name(ei, "keys");
    if (ei_setup_backend_socket(ei, NULL)) { fprintf(stderr, "keys: no gamescope here\n"); return 1; }
    for (int i = 0; i < 100 && !board; i++) hear(ei, 50);
    if (!board) { fprintf(stderr, "keys: no keyboard\n"); return 1; }
    ei_device_start_emulating(board, 1);
    for (int i = 2; i < n; i++) { key(ei, atoi(v[i]), 1); usleep(20000); key(ei, atoi(v[i]), 0); usleep(400000); }
    srand(7);
    for (int i = 0, count = atoi(v[1]); i < count; i++) {
        long long t = now();
        key(ei, 30, 1);
        printf("%lld\n", t);
        // Between 45 and 65 ms apart, so the keys don't fall into step with the screen.
        usleep(25000);
        key(ei, 30, 0);
        usleep(20000 + rand() % 20000);
        hear(ei, 0);
    }
    return 0;
}
