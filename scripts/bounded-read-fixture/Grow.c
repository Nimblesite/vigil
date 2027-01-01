// [UI-EFFECTS-BOUNDED-READ]: grow only the disposable fixture after its size check.
#include <sys/stat.h>
#include <fcntl.h>
#include <limits.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <stdio.h>

static void replace_path(const char *path) {
    char retired[PATH_MAX];
    if (snprintf(retired, sizeof(retired), "%s.before", path) >= sizeof(retired)) _exit(87);
    if (rename(path, retired)) _exit(87);
    int writer = open(path, O_WRONLY | O_CREAT | O_EXCL, 0600);
    if (writer < 0 || write(writer, "bad", 3) != 3) _exit(87);
    close(writer);
    fprintf(stderr, "FIXTURE_REPLACED_AFTER_STAT\n");
}

static int observed_stat(int fd, struct stat *status) {
    int result = fstat(fd, status);
    static int injected = 0;
    char path[PATH_MAX];
    const char *target = getenv("VIGIL_BOUNDED_FIXTURE");
    if (!result && !injected && target && !fcntl(fd, F_GETPATH, path) && !strcmp(path, target)) {
        injected = 1;
        const char *mode = getenv("VIGIL_BOUNDED_MODE");
        if (mode && !strcmp(mode, "replace")) { replace_path(path); return result; }
        int writer = open(path, O_WRONLY | O_APPEND);
        if (writer < 0 || write(writer, "growth123", 9) != 9) _exit(87);
        close(writer);
        fprintf(stderr, "FIXTURE_GREW_AFTER_STAT\n");
    }
    return result;
}

__attribute__((used)) static struct {
    const void *replacement;
    const void *original;
} interpose __attribute__((section("__DATA,__interpose"))) = { observed_stat, fstat };
