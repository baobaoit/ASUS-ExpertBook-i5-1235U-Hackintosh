// chargelimit - command line control for BBAsusChargeLimit.kext
//   chargelimit get [--json]     read the limit (refreshes from the EC when run as root)
//   sudo chargelimit set <80|100>  set, verify and save the limit
//   sudo chargelimit apply       re-apply the saved limit (used by the LaunchDaemon)
// Exit codes: 0 ok, 1 failed, 2 usage, 3 kext not loaded, 4 needs root
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define CONFIG "/Library/Preferences/io.github.baobaoit.chargelimit"

enum { OK, FAILED, USAGE, NO_KEXT, NEED_ROOT };

static int usage(void) {
    fprintf(stderr, "usage: chargelimit get [--json]\n"
                    "       sudo chargelimit set <80|100>\n"
                    "       sudo chargelimit apply\n");
    return USAGE;
}

// 80, 100, or -1; only the exact text counts
static int parsePercent(const char *text) {
    return !strcmp(text, "80") ? 80 : !strcmp(text, "100") ? 100 : -1;
}

// 80, 100, 0 when nothing is saved, or -1 when the file is damaged or unreadable
static int readChoice(void) {
    int fd = open(CONFIG, O_RDONLY);
    if (fd < 0) return errno == ENOENT ? 0 : -1;
    char text[8];   // longer than any valid content, so extra bytes are noticed
    size_t used = 0;
    ssize_t n;
    while (used < sizeof text - 1 && (n = read(fd, text + used, sizeof text - 1 - used)) > 0) used += (size_t)n;
    int failed = used < sizeof text - 1 && n < 0;
    close(fd);
    if (failed) return -1;
    if (used && text[used - 1] == '\n') used--;
    text[used] = 0;
    return strlen(text) == used ? parsePercent(text) : -1;   // a NUL byte is damage too
}

// Replaces the saved choice in one step, so a failure keeps the previous one
static int saveChoice(int percent) {
    char temp[] = CONFIG ".XXXXXX", text[8];
    int length = snprintf(text, sizeof text, "%d\n", percent);
    int fd = mkstemp(temp);
    if (fd < 0) return 0;
    int ok = write(fd, text, (size_t)length) == length && !fchown(fd, 0, 0) && !fchmod(fd, 0644) && !fsync(fd);
    if (close(fd)) ok = 0;
    if (ok && !rename(temp, CONFIG)) return 1;
    int error = errno;
    unlink(temp);
    errno = error;
    return 0;
}

static io_service_t findKext(int waitSeconds) {
    for (;;) {
        io_service_t s = IOServiceGetMatchingService(MACH_PORT_NULL, IOServiceMatching("BBAsusChargeLimit"));
        if (s || waitSeconds-- <= 0) return s;
        sleep(1);
    }
}

static kern_return_t sendNumber(io_service_t s, CFStringRef key, int value) {
    CFNumberRef n = CFNumberCreate(NULL, kCFNumberIntType, &value);
    kern_return_t kr = IORegistryEntrySetCFProperty(s, key, n);
    CFRelease(n);
    return kr;
}

static int readNumber(io_service_t s, CFStringRef key, long long *out) {
    CFTypeRef v = IORegistryEntryCreateCFProperty(s, key, NULL, 0);
    int ok = v && CFGetTypeID(v) == CFNumberGetTypeID() && CFNumberGetValue(v, kCFNumberLongLongType, out);
    if (v) CFRelease(v);
    return ok;
}

static int get(io_service_t s, int json) {
    int fresh = geteuid() == 0;
    if (fresh) {
        kern_return_t kr = sendNumber(s, CFSTR("Refresh"), 1);
        if (kr) {
            fprintf(stderr, "EC read failed: 0x%x\n", kr);
            return FAILED;
        }
    }
    long long limit, raw;
    if (!readNumber(s, CFSTR("ChargeLimit"), &limit) || !readNumber(s, CFSTR("ECRaw"), &raw)) {
        fprintf(stderr, "no value from the EC; try again with sudo\n");
        return FAILED;
    }
    unsigned r = (unsigned)raw;
    char value[24];
    if (limit) snprintf(value, sizeof value, "%lld%s", limit, json ? "" : "%");
    else snprintf(value, sizeof value, "%s", json ? "null" : "unknown");
    if (json)
        printf("{\"limit\":%s,\"raw\":\"%08x\",\"fresh\":%s}\n", value, r, fresh ? "true" : "false");
    else
        printf("limit: %s%s\nEC: %08x\n", value, fresh ? "" : " (last known; use sudo to re-read)", r);
    return OK;
}

static int set(io_service_t s, int percent) {
    kern_return_t kr = sendNumber(s, CFSTR("SetChargeLimit"), percent);
    if (kr) {
        fprintf(stderr, "setting %d%% failed: 0x%x%s\n", percent, kr,
                kr == kIOReturnIOError ? " (the EC did not keep the value)" : "");
        return FAILED;
    }
    return OK;
}

int main(int argc, char **argv) {
    if (argc < 2) return usage();
    int isGet = !strcmp(argv[1], "get"), isSet = !strcmp(argv[1], "set"), isApply = !strcmp(argv[1], "apply");
    int json = isGet && argc == 3 && !strcmp(argv[2], "--json");
    if (!(isGet && (argc == 2 || json)) && !(isSet && argc == 3) && !(isApply && argc == 2)) return usage();

    int percent = 0;
    if (isSet && (percent = parsePercent(argv[2])) < 0) {
        fprintf(stderr, "the limit must be 80 or 100\n");
        return USAGE;
    }
    if (!isGet && geteuid() != 0) {
        fprintf(stderr, "needs root: run with sudo\n");
        return NEED_ROOT;
    }
    if (isApply) {
        percent = readChoice();
        if (percent == 0) return OK;   // nothing saved yet
        if (percent < 0) {
            fprintf(stderr, "no valid limit in %s\n", CONFIG);
            return FAILED;
        }
    }

    io_service_t s = findKext(isApply ? 30 : 0);
    if (!s) {
        fprintf(stderr, "BBAsusChargeLimit.kext is not running (check the kext and SSDT-CHGLIMIT)\n");
        return NO_KEXT;
    }
    int result = isGet ? get(s, json) : set(s, percent);
    IOObjectRelease(s);

    if (isGet || result != OK) return result;
    if (isSet && !saveChoice(percent)) {
        fprintf(stderr, "the %d%% limit is active but not saved: writing %s failed: %s\n", percent, CONFIG, strerror(errno));
        return FAILED;
    }
    printf("limit set to %d%% (EC verified%s)\n", percent, isSet ? ", saved" : "");
    return OK;
}
