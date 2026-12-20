#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <unistd.h>

#define KSU_PRIO_MAGIC1 0xdeadbeef
#define KSU_PRIO_MAGIC2 0x5052494f

static int ctl_call(unsigned int op, unsigned long uid) {
    return (int)syscall(__NR_reboot, (int)KSU_PRIO_MAGIC1, (int)KSU_PRIO_MAGIC2, op, (void *)uid);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "Usage: %s reset | add <uid...> | del <uid...>\n", argv[0]);
        return 1;
    }
    if (strcmp(argv[1], "reset") == 0) {
        return ctl_call(0, 0) < 0 ? 1 : 0;
    }
    unsigned int op = 0;
    if (strcmp(argv[1], "add") == 0) {
        op = 1;
    } else if (strcmp(argv[1], "del") == 0) {
        op = 2;
    } else {
        fprintf(stderr, "Unknown command: %s\n", argv[1]);
        return 1;
    }
    for (int i = 2; i < argc; i++) {
        unsigned long uid = strtoul(argv[i], NULL, 10);
        if (uid >= 10000UL && ctl_call(op, uid) < 0)
            return 1;
    }
    return 0;
}
