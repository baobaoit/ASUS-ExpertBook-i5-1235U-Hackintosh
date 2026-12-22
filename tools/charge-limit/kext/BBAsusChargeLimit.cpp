// BBAsusChargeLimit.kext - bridge from user space to the SSDT-CHGLIMIT methods.
// Writes to the EC only when a root process sets "SetChargeLimit" (80 or 100).
#include <IOKit/IOService.h>
#include <IOKit/IOLib.h>
#include <IOKit/IOLocks.h>
#include <IOKit/acpi/IOACPIPlatformDevice.h>
#include <sys/kauth.h>
#include <mach/kmod.h>

class BBAsusChargeLimit : public IOService {
    OSDeclareDefaultStructors(BBAsusChargeLimit)

    IOACPIPlatformDevice *acpi {nullptr};
    IOLock *lock {nullptr};

    IOReturn refresh(UInt32 &raw);
    IOReturn apply(UInt32 percent);

public:
    bool start(IOService *provider) override;
    void free() override;
    IOReturn setProperties(OSObject *properties) override;
};

OSDefineMetaClassAndStructors(BBAsusChargeLimit, IOService)

// Percentage the EC registers stand for, or 0 when they match no known setting.
// All four must match what SRSC writes; bits 5:0 of the mode register are not part of the limit.
static UInt32 decode(UInt32 raw) {
    switch (raw & 0xFFC0FFFF) {
        case 0x50805050: return 80;
        case 0x64005F64: return 100;
        default:         return 0;
    }
}

bool BBAsusChargeLimit::start(IOService *provider) {
    acpi = OSDynamicCast(IOACPIPlatformDevice, provider);
    if (!acpi || !IOService::start(provider))
        return false;

    lock = IOLockAlloc();
    if (!lock || acpi->validateObject("GETL") != kIOReturnSuccess ||
        acpi->validateObject("SETL") != kIOReturnSuccess) {
        IOLog("BBAsusChargeLimit: SSDT-CHGLIMIT methods not found\n");
        stop(provider);
        return false;
    }

    UInt32 raw = 0;
    refresh(raw);   // read only; an error here is retried on the next request
    registerService();
    return true;
}

void BBAsusChargeLimit::free() {
    if (lock) {
        IOLockFree(lock);
        lock = nullptr;
    }
    IOService::free();
}

IOReturn BBAsusChargeLimit::refresh(UInt32 &raw) {
    IOReturn ret = acpi->evaluateInteger("GETL", &raw);
    if (ret == kIOReturnSuccess && raw == 0xFFFFFFFF)
        ret = kIOReturnTimeout;
    if (ret != kIOReturnSuccess) {
        removeProperty("ChargeLimit");
        removeProperty("ECRaw");
        return ret;
    }
    setProperty("ChargeLimit", decode(raw), 32);
    setProperty("ECRaw", raw, 32);
    return kIOReturnSuccess;
}

IOReturn BBAsusChargeLimit::apply(UInt32 percent) {
    OSNumber *arg = OSNumber::withNumber(percent, 32);
    if (!arg)
        return kIOReturnNoMemory;

    OSObject *params[] = {arg};
    UInt32 status = 0xFF, raw = 0;
    IOReturn ret = acpi->evaluateInteger("SETL", &status, params, 1);
    arg->release();
    if (ret == kIOReturnSuccess && status != 0)
        ret = status == 2 ? kIOReturnTimeout : kIOReturnBadArgument;

    // Always read back, so the kept reading is right even after a failed attempt.
    // Report success only if the EC really holds the new value.
    IOReturn readBack = refresh(raw);
    if (ret == kIOReturnSuccess)
        ret = readBack;
    if (ret == kIOReturnSuccess && decode(raw) != percent)
        ret = kIOReturnIOError;
    IOLog("BBAsusChargeLimit: set %u -> 0x%x, EC 0x%08x\n", percent, ret, raw);
    return ret;
}

IOReturn BBAsusChargeLimit::setProperties(OSObject *properties) {
    OSDictionary *dict = OSDynamicCast(OSDictionary, properties);
    if (!dict)
        return kIOReturnBadArgument;

    if (!kauth_cred_issuser(kauth_cred_get()))
        return kIOReturnNotPrivileged;

    UInt32 percent = 0;
    if (OSObject *value = dict->getObject("SetChargeLimit")) {
        OSNumber *number = OSDynamicCast(OSNumber, value);
        if (!number || (number->unsigned64BitValue() != 80 && number->unsigned64BitValue() != 100))
            return kIOReturnBadArgument;
        percent = number->unsigned32BitValue();
    } else if (!dict->getObject("Refresh")) {
        return kIOReturnUnsupported;
    }

    UInt32 raw = 0;
    IOLockLock(lock);
    IOReturn ret = percent ? apply(percent) : refresh(raw);
    IOLockUnlock(lock);
    return ret;
}

// Module info that Xcode would normally generate
extern "C" {
extern kern_return_t _start(kmod_info_t *ki, void *data);
extern kern_return_t _stop(kmod_info_t *ki, void *data);
__attribute__((visibility("default"))) KMOD_EXPLICIT_DECL(io.github.baobaoit.BBAsusChargeLimit, "1.0.0", _start, _stop)
__private_extern__ kmod_start_func_t *_realmain = 0;
__private_extern__ kmod_stop_func_t *_antimain = 0;
__private_extern__ int _kext_apple_cc = __APPLE_CC__;
}
