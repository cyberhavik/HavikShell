// SPDX-License-Identifier: MIT
// The compressed archive is appended to this executable at build time.
#include <fcntl.h>
#include <stdio.h>
#include <unistd.h>
#include "launch.h"
int main(int argc, char **argv) {
    int fd=open("/proc/self/exe",O_RDONLY);
    if (fd<0 || lseek(fd,-(off_t)PAYLOAD_SIZE,SEEK_END)<0 || dup2(fd,3)<0) {
        perror("Cannot open HavikShell payload");
        return 1;
    }
    if (fd!=3) close(fd);
    char *args[argc+4];
    args[0]="/bin/bash"; args[1]="-c"; args[2]=launch;
    for (int i=0;i<=argc;i++) args[i+3]=argv[i];
    execv(args[0],args);
    perror("HavikShell requires Bash");
    return 1;
}
