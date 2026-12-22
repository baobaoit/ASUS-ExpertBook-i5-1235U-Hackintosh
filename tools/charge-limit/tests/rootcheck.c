// rootcheck - checks that BBAsusChargeLimit.kext itself refuses bad requests, without the chargelimit command.
//   ./rootcheck        a normal user may neither set nor refresh
//   sudo ./rootcheck   root may not set 79; never sends an accepted value
// Exit codes: 0 all refused as expected, 1 not, 3 kext not running
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <stdio.h>
#include <unistd.h>

// 1 when the kext answers with the expected error
static int expect(io_service_t s, const char *key, int value, kern_return_t want) {
    CFStringRef name = CFStringCreateWithCString(NULL, key, kCFStringEncodingUTF8);
    CFNumberRef number = CFNumberCreate(NULL, kCFNumberIntType, &value);
    kern_return_t got = IORegistryEntrySetCFProperty(s, name, number);
    CFRelease(number);
    CFRelease(name);
    printf("%s: %s=%d -> 0x%x, expected 0x%x\n", got == want ? "ok" : "FAIL", key, value, got, want);
    return got == want;
}

int main(void) {
    io_service_t s = IOServiceGetMatchingService(MACH_PORT_NULL, IOServiceMatching("BBAsusChargeLimit"));
    if (!s) {
        fprintf(stderr, "BBAsusChargeLimit.kext is not running\n");
        return 3;
    }
    int ok;
    if (geteuid() == 0) {
        ok = expect(s, "SetChargeLimit", 79, kIOReturnBadArgument);
    } else {
        ok = expect(s, "SetChargeLimit", 100, kIOReturnNotPrivileged);
        ok &= expect(s, "Refresh", 1, kIOReturnNotPrivileged);
    }
    IOObjectRelease(s);
    return ok ? 0 : 1;
}
