<!-- Source: OpenCorePkg 1.0.8 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# Kernel

## Introduction

This section allows the application of different kinds of kernelspace modifications on Apple Kernel ([XNU](https://github.com/apple-oss-distributions/xnu)). The modifications currently provide driver (kext) injection, kernel and driver patching, and driver blocking.

Kernel and kext changes apply with the following effective order:

- `Block` is processed.

- `Add` and `Force` are processed.

- `Emulate` and `Quirks` are processed.

- `Patch` is processed.

## Properties

1.  `Add`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Load selected kernel extensions (kexts) from the `OC/Kexts` directory.

    To be filled with `plist dict` values, describing each kext. Refer to the [Add Properties](#kernelpropsadd) section below for details.

    *Note 1*: The load order is based on the order in which the kexts appear in the array. Hence, dependencies must appear before kexts that depend on them.

    *Note 2*: To track the dependency order, inspect the `OSBundleLibraries` key in the `Info.plist` file of the kext being added. Any kext included under the key is a dependency that must appear before the kext being added.

    *Note 3*: Kexts may have inner kexts (`Plugins`) included in the bundle. Such `Plugins` must be added separately and follow the same global ordering rules as other kexts.

2.  `Block`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Remove selected kernel extensions (kexts) from the prelinked kernel.

    To be filled with `plist dictionary` values, describing each blocked kext. Refer to the [Block Properties](#kernelpropsblock) section below for details.

3.  `Emulate`\
    **Type**: `plist dict`\
    **Description**: Emulate certain hardware in kernelspace via parameters described in the [Emulate Properties](#kernelpropsemu) section below.

4.  `Force`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Load kernel extensions (kexts) from the system volume if they are not cached.

    To be filled with `plist dict` values, describing each kext. Refer to the [Force Properties](#kernelpropsforce) section below for details. This section resolves the problem of injecting kexts that depend on other kexts, which are not otherwise cached. The issue typically affects older operating systems, where various dependency kexts, such as `IOAudioFamily` or `IONetworkingFamily` may not be present in the kernel cache by default.

    *Note 1*: The load order is based on the order in which the kexts appear in the array. Hence, dependencies must appear before kexts that depend on them.

    *Note 2*: `Force` happens before `Add`.

    *Note 3*: The signature of the “forced” kext is not checked in any way. This makes using this feature extremely dangerous and undesirable for secure boot.

    *Note 4*: This feature may not work on encrypted partitions in newer operating systems.

5.  `Patch`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Perform binary patches in kernel and drivers prior to driver addition and removal.

    To be filled with `plist dictionary` values, describing each patch. Refer to the [Patch Properties](#kernelpropspatch) section below for details.

6.  `Quirks`\
    **Type**: `plist dict`\
    **Description**: Apply individual kernel and driver quirks described in the [Quirks Properties](#kernelpropsquirks) section below.

7.  `Scheme`\
    **Type**: `plist dict`\
    **Description**: Define kernelspace operation mode via parameters described in the [Scheme Properties](#kernelpropsscheme) section below.

## Add Properties

## Block Properties

1.  `Arch`\
    **Type**: `plist string`\
    **Failsafe**: `Any` (Apply to any supported architecture)\
    **Description**: Kext block architecture (`i386`, `x86_64`).

2.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

3.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to block this kernel extension.

4.  `Identifier`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Kext bundle identifier (e.g. `com.apple.driver.AppleTyMCEDriver`).

5.  `MaxKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Blocks kernel extension on specified macOS version or older.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

6.  `MinKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Blocks kernel extension on specified macOS version or newer.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

7.  `Strategy`\
    **Type**: `plist string`\
    **Failsafe**: `Disable` (Forcibly make the kernel driver kmod startup code return failure)\
    **Description**: Determines the behaviour of kernel driver blocking.

    Valid values:

    - `Disable` — Forcibly make the kernel driver kmod startup code return failure.

    - `Exclude` — Remove the kernel driver from the kernel cache by dropping plist entry and filling in zeroes.

    *Note*: It is risky to `Exclude` a kext that is a dependency of others.

    *Note 2*: At this moment `Exclude` is only applied to `prelinkedkernel` and newer mechanisms.

    *Note 3*: In most cases strategy `Exclude` requires the new kext to be injected as a replacement.

## Emulate Properties

1.  `Cpuid1Data`\
    **Type**: `plist data`, 16 bytes\
    **Failsafe**: All zero\
    **Description**: Sequence of `EAX`, `EBX`, `ECX`, `EDX` values to replace `CPUID (1)` call in XNU kernel.

    This property primarily meets three requirements:

    - Enabling support for an unsupported CPU model (e.g. Intel Pentium).

    - Enabling support for a CPU model not yet supported by a specific version of macOS (typically old versions).

    - Enabling XCPM support for an unsupported CPU variant.

    *Note 1*: It may also be the case that the CPU model is supported but there is no power management supported (e.g. virtual machines). In this case, `MinKernel` and `MaxKernel` can be set to restrict CPU virtualisation and dummy power management patches to the particular macOS kernel version.

    *Note 2*: Only the value of `EAX`, which represents the full CPUID, typically needs to be accounted for and remaining bytes should be left as zeroes. The byte order is Little Endian. For example, `C3 06 03 00` stands for CPUID `0x0306C3` (Haswell).

    *Note 3*: For XCPM support it is recommended to use the following combinations. Be warned that one is required to set the correct [frequency vectors](https://github.com/dortania/bugtracker/issues/190) matching the installed CPU.

    - Haswell-E (`0x0306F2`) to Haswell (`0x0306C3`):\
      `Cpuid1Data`: `C3 06 03 00 00 00 00 00 00 00 00 00 00 00 00 00`\
      `Cpuid1Mask`: `FF FF FF FF 00 00 00 00 00 00 00 00 00 00 00 00`

    - Broadwell-E (`0x0406F1`) to Broadwell (`0x0306D4`):\
      `Cpuid1Data`: `D4 06 03 00 00 00 00 00 00 00 00 00 00 00 00 00`\
      `Cpuid1Mask`: `FF FF FF FF 00 00 00 00 00 00 00 00 00 00 00 00`

    - Comet Lake U62 (`0x0A0660`) to Comet Lake U42 (`0x0806EC`):\
      `Cpuid1Data`: `EC 06 08 00 00 00 00 00 00 00 00 00 00 00 00 00`\
      `Cpuid1Mask`: `FF FF FF FF 00 00 00 00 00 00 00 00 00 00 00 00`

    - Rocket Lake (`0x0A0670`) to Comet Lake (`0x0A0655`):\
      `Cpuid1Data`: `55 06 0A 00 00 00 00 00 00 00 00 00 00 00 00 00`\
      `Cpuid1Mask`: `FF FF FF FF 00 00 00 00 00 00 00 00 00 00 00 00`

    - Alder Lake (`0x090672`) to Comet Lake (`0x0A0655`):\
      `Cpuid1Data`: `55 06 0A 00 00 00 00 00 00 00 00 00 00 00 00 00`\
      `Cpuid1Mask`: `FF FF FF FF 00 00 00 00 00 00 00 00 00 00 00 00`

    *Note 4*: Be aware that the following configurations are unsupported by XCPM (at least out of the box):

    - Consumer Ivy Bridge (`0x0306A9`) as Apple disabled XCPM for Ivy Bridge and recommends legacy power management for these CPUs. `_xcpm_bootstrap` should manually be patched to enforce XCPM on these CPUs instead of this option.

    - Low-end CPUs (e.g. Haswell+ Pentium) as they are not supported properly by macOS. Legacy workarounds for older models can be found in the `Special NOTES` section of [acidanthera/bugtracker#365](https://github.com/acidanthera/bugtracker/issues/365).

2.  `Cpuid1Mask`\
    **Type**: `plist data`, 16 bytes\
    **Failsafe**: All zero\
    **Description**: Bit mask of active bits in `Cpuid1Data`.

    When each `Cpuid1Mask` bit is set to 0, the original CPU bit is used, otherwise set bits take the value of `Cpuid1Data`.

3.  `DummyPowerManagement`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.4-12\
    **Description**: Disables `AppleIntelCpuPowerManagement`.

    *Note 1*: This option is a preferred alternative to `NullCpuPowerManagement.kext` for CPUs without native power management driver in macOS.

    *Note 2*: While this option is typically needed to disable `AppleIntelCpuPowerManagement` on unsupported platforms, it can also be used to disable this kext in other situations (e.g. with `Cpuid1Data` left blank).

4.  `MaxKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Emulates CPUID and applies `DummyPowerManagement` on specified macOS version or older.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

5.  `MinKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Emulates CPUID and applies `DummyPowerManagement` on specified macOS version or newer.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

## Force Properties

1.  `Arch`\
    **Type**: `plist string`\
    **Failsafe**: `Any` (Apply to any supported architecture)\
    **Description**: Kext architecture (`i386`, `x86_64`).

2.  `BundlePath`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Kext bundle path (e.g. `System\Library \Extensions \IONetworkingFamily.kext`).

3.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

4.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to load this kernel extension from the system volume when not present in the kernel cache.

5.  `ExecutablePath`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Kext executable path relative to bundle (e.g. `Contents/MacOS/IONetworkingFamily`).

6.  `Identifier`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Kext identifier to perform presence checking before adding (e.g. `com.apple.iokit.IONetworkingFamily`). Only drivers which identifiers are not be found in the cache will be added.

7.  `MaxKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Adds kernel extension on specified macOS version or older.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

8.  `MinKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Adds kernel extension on specified macOS version or newer.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

9.  `PlistPath`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Kext `Info.plist` path relative to bundle (e.g. `Contents/Info.plist`).

## Patch Properties

1.  `Arch`\
    **Type**: `plist string`\
    **Failsafe**: `Any` (Apply to any supported architecture)\
    **Description**: Kext patch architecture (`i386`, `x86_64`).

2.  `Base`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Selects symbol-matched base for patch lookup (or immediate replacement) by obtaining the address of the provided symbol name.

3.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

4.  `Count`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Number of patch occurrences to apply. `0` applies the patch to all occurrences found.

5.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: This kernel patch will not be used unless set to `true`.

6.  `Find`\
    **Type**: `plist data`\
    **Failsafe**: Empty (Immediate replacement at `Base`)\
    **Description**: Data to find. Must be equal to `Replace` in size if set.

7.  `Identifier`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Kext bundle identifier (e.g. `com.apple.driver.AppleHDA`) or `kernel` for kernel patch.

8.  `Limit`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Search entire kext or kernel)\
    **Description**: Maximum number of bytes to search for.

9.  `Mask`\
    **Type**: `plist data`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Data bitwise mask used during find comparison. Allows fuzzy search by ignoring not masked (set to zero) bits. Must be equal to `Replace` in size if set.

10. `MaxKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Patches data on specified macOS version or older.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

11. `MinKernel`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Patches data on specified macOS version or newer.

    *Note*: Refer to the [`Add MaxKernel` description](#kernmatch) for matching logic.

12. `Replace`\
    **Type**: `plist data`\
    **Failsafe**: Empty\
    **Description**: Replacement data of one or more bytes.

13. `ReplaceMask`\
    **Type**: `plist data`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Data bitwise mask used during replacement. Allows fuzzy replacement by updating masked (set to non-zero) bits. Must be equal to `Replace` in size if set.

14. `Skip`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Do not skip any occurrences)\
    **Description**: Number of found occurrences to skip before replacements are applied.

## Quirks Properties

1.  `AppleCpuPmCfgLock`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.4\
    **Description**: Disables `PKG_CST_CONFIG_CONTROL` (`0xE2`) MSR modification in AppleIntelCPUPowerManagement.kext, commonly causing early kernel panic, when it is locked from writing.

    *Note*: AppleIntelCPUPowerManagement.kext is removed as of macOS 13. However, a legacy version can be injected and thus get patched using this quirk.

    Some types of firmware lock the `PKG_CST_CONFIG_CONTROL` MSR register and the bundled `ControlMsrE2` tool can be used to check its state. Note that some types of firmware only have this register locked on some cores. As modern firmware provide a `CFG Lock` setting that allows configuring the `PKG_CST_CONFIG_CONTROL` MSR register lock, this option should be avoided whenever possible.

    On APTIO firmware that do not provide a `CFG Lock` setting in the GUI, it is possible to access the option directly:

    1.  Download [UEFITool](https://github.com/LongSoft/UEFITool/releases) and [IFR-Extractor](https://github.com/LongSoft/Universal-IFR-Extractor/releases).

    2.  Open the firmware image in UEFITool and find `CFG Lock` unicode string. If it is not present, the firmware may not have this option and the process should therefore be discontinued.

    3.  Extract the `Setup.bin` PE32 Image Section (the UEFITool found) through the `Extract Body` menu option.

    4.  Run IFR-Extractor on the extracted file (e.g. `./ifrextract Setup.bin Setup.txt`).

    5.  Find `CFG Lock, VarStoreInfo (VarOffset/VarName):` in `Setup.txt` and remember the offset right after it (e.g. `0x123`).

    6.  Download and run [Modified GRUB Shell](http://brains.by/posts/bootx64.7z) compiled by [brainsucker](https://habr.com/geektimes/post/258090) or use [a newer version](https://github.com/datasone/grub-mod-setup_var) by [datasone](https://github.com/datasone).

    7.  Enter `setup_var 0x123 0x00` command, where `0x123` should be replaced by the actual offset, and reboot.

    **Warning**: Variable offsets are unique not only to each motherboard but even to its firmware version. Never ever try to use an offset without checking.

    On selected platforms, the `ControlMsrE2` tool can also change such hidden options. Pass desired argument: `lock`, `unlock` for `CFG Lock`. Or pass `interactive` to find and modify other hidden options.

    As a last resort, consider [patching the BIOS](https://github.com/LongSoft/UEFITool/blob/master/UEFIPatch/patches.txt) (for advanced users only).

2.  `AppleXcpmCfgLock`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.8 (not required for older)\
    **Description**: Disables `PKG_CST_CONFIG_CONTROL` (`0xE2`) MSR modification in XNU kernel, commonly causing early kernel panic, when it is locked from writing (XCPM power management).

    *Note*: This option should be avoided whenever possible. Refer to the `AppleCpuPmCfgLock` description for details.

3.  `AppleXcpmExtraMsrs`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.8 (not required for older)\
    **Description**: Disables multiple MSR access critical for certain CPUs, which have no native XCPM support.

    This is typically used in conjunction with the `Emulate` section on Haswell-E, Broadwell-E, Skylake-SP, and similar CPUs. More details on the XCPM patches are outlined in [acidanthera/bugtracker#365](https://github.com/acidanthera/bugtracker/issues/365).

    *Note*: Additional not provided patches will be required for Ivy Bridge or Pentium CPUs. It is recommended to use `AppleIntelCpuPowerManagement.kext` for the former.

4.  `AppleXcpmForceBoost`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.8 (not required for older)\
    **Description**: Forces maximum performance in XCPM mode.

    This patch writes `0xFF00` to `MSR_IA32_PERF_CONTROL` (`0x199`), effectively setting maximum multiplier for all the time.

    *Note*: While this may increase the performance, this patch is strongly discouraged on all systems but those explicitly dedicated to scientific or media calculations. Only certain Xeon models typically benefit from the patch.

5.  `CustomPciSerialDevice`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.7\
    **Description**: Performs change of PMIO register base address on a customised PCI serial device.

    The patch changes the PMIO register base address that the XNU kernel uses for serial input and output, from that of the default built-in COM1 serial port `0x3F8`, to the base address stored in the first IO BAR of a specified PCI device or to a specific base address (e.g. `0x2F8` for COM2).

    *Note*: By default, serial logging is disabled. `serial=3` boot argument, which enables serial input and output, should be used for XNU to print logs to the serial port.

    *Note 2*: In addition to this patch, kext `Apple16X50PCI0` should be prevented from attaching to have `kprintf` method working properly. This can be achieved by using [PCIeSerialDisable](https://github.com/joevt/PCIeSerialDisable). In addition, for certain Thunderbolt cards the IOKit personality `IOPCITunnelCompatible` also needs to be set to `true`, which can be done by the `PCIeSerialThunderboltEnable.kext` attached at [acidanthera/bugtracker#2003](https://github.com/acidanthera/bugtracker/issues/2003#issuecomment-1116761087).

    *Note 3*: For this patch to be correctly applied, `Override` must be enabled with all keys properly set in `Custom`, under section `Misc->Serial`.

    *Note 4*: This patch is for PMIO support and is therefore not applied if `UseMmio` under section `Misc->Serial->Custom` is false. For MMIO, there are boot arguments `pcie_mmio_uart=ADDRESS` and `mmio_uart=ADDRESS` that allow the kernel to use MMIO for serial port access.

    *Note 5*: The serial baud rate must be correctly set in both `BaudRate` under section `Misc->Serial->Custom` and via `serialbaud=VALUE` boot argument, both of which should match against each other. The default baud rate is `115200`.

6.  `CustomSMBIOSGuid`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.4\
    **Description**: Performs GUID patching for `UpdateSMBIOSMode` `Custom` mode. Usually relevant for Dell laptops.

7.  `DisableIoMapper`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.8 (not required for older)\
    **Description**: Disables `IOMapper` support in XNU (VT-d), which may conflict with the firmware implementation.

    *Note 1*: This option is a preferred alternative to deleting `DMAR` ACPI table and disabling VT-d in firmware preferences, which does not obstruct VT-d support in other systems in case they need this.

    *Note 2*: Misconfigured IOMMU in the firmware may result in broken devices such as ethernet or Wi-Fi adapters. For instance, an ethernet adapter may cycle in link-up link-down state infinitely and a Wi-Fi adapter may fail to discover networks. Gigabyte is one of the most common OEMs with these issues.

8.  `DisableIoMapperMapping`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 13.3 (not required for older)\
    **Description**: Disables mapping PCI bridge device memory in IOMMU (VT-d).

    This option resolves compatibility issues with Wi-Fi, Ethernet and Thunderbolt devices when AppleVTD is enabled on systems where the native DMAR table contains one or more Reserved Memory Regions and more than 16 GB memory is installed. On some systems, this quirk is only needed when iGPU is enabled.

    *Note 1*: This quirk requires a native DMAR table that does not contain Reserved Memory Regions or a substitute SSDT-DMAR.aml in which Reserved Memory Regions have been removed.

    *Note 2*: This option is not needed on AMD systems.

9.  `DisableLinkeditJettison`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 11\
    **Description**: Disables `__LINKEDIT` jettison code.

    This option lets `Lilu.kext`, and possibly other kexts, function in macOS Big Sur at their best performance levels without requiring the `keepsyms=1` boot argument.

10. `DisableRtcChecksum`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.4\
    **Description**: Disables primary checksum (`0x58`-`0x59`) writing in AppleRTC.

    *Note 1*: This option will not protect other areas from being overwritten, see [RTCMemoryFixup](https://github.com/acidanthera/RTCMemoryFixup) kernel extension if this is desired.

    *Note 2*: This option will not protect areas from being overwritten at firmware stage (e.g. macOS bootloader), see `AppleRtcRam` protocol description if this is desired.

11. `ExtendBTFeatureFlags`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.8-11\
    **Description**: Set `FeatureFlags` to `0x0F` for full functionality of Bluetooth, including Continuity.

    *Note*: This option is a substitution for BT4LEContinuityFixup.kext, which does not function properly due to late patching progress.

12. `ExternalDiskIcons`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.4\
    **Description**: Apply icon type patches to AppleAHCIPort.kext to force internal disk icons for all AHCI disks.

    *Note*: This option should be avoided whenever possible. Modern firmware typically have compatible AHCI controllers.

13. `ForceAquantiaEthernet`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.15.4\
    **Description**: Enable Aquantia AQtion based 10GbE network cards support.

    This option enables Aquantia AQtion based 10GbE network cards support, which used to work natively before macOS 10.15.4.

    *Note*: In order for Aquantia cards to properly function, `DisableIoMapper` must be disabled, `DMAR` ACPI table must not be dropped, and `VT-d` must be enabled in BIOS.

    *Note 2*: While this patch should enable ethernet support for all Aquantia AQtion series, it has only been tested on AQC-107s based 10GbE network cards.

    *Note 3*: To address `AppleVTD` incompatibilities after applying this quirk, the `Reserved Memory Region` section of the corresponding device in the `DMAR` ACPI table might be removed. This table should be disassembled and edited, then recompiled to `AML` with tool `iASL`. For the patched `DMAR` table to be [added](#acpipropsadd), the original one should be [deleted](#acpipropsdelete). More details can be found at [comment on commit 2441455](https://github.com/acidanthera/OpenCorePkg/commit/24414555f2c07e06a3674ec7a2aa1ce4860bbcc7#commitcomment-70530145).

14. `ForceSecureBootScheme`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 11\
    **Description**: Force `x86` scheme for IMG4 verification.

    *Note*: This option is required on virtual machines when using `SecureBootModel` different from `x86legacy`.

15. `IncreasePciBarSize`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.10\
    **Description**: Allows IOPCIFamily to boot with 2 GB PCI BARs.

    Normally macOS restricts PCI BARs to 1 GB. Enabling this option (still) does not let macOS actually use PCI devices with larger BARs.

    *Note*: This option should be avoided whenever possible. A need for this option indicates misconfigured or defective firmware.

16. `LapicKernelPanic`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.6 (64-bit)\
    **Description**: Disables kernel panic on LAPIC interrupts.

17. `LegacyCommpage`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.4 - 10.6\
    **Description**: Replaces the default 64-bit commpage bcopy implementation with one that does not require SSSE3, useful for legacy platforms. This prevents a `commpage no match for last` panic due to no available 64-bit bcopy functions that do not require SSSE3.

18. `PanicNoKextDump`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.13 (not required for older)\
    **Description**: Prevent kernel from printing kext dump in the panic log preventing from observing panic details. Affects 10.13 and above.

19. `PowerTimeoutKernelPanic`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.15 (not required for older)\
    **Description**: Disables kernel panic on setPowerState timeout.

    An additional security measure was added to macOS Catalina (10.15) causing kernel panic on power change timeout for Apple drivers. Sometimes it may cause issues on misconfigured hardware, notably digital audio, which sometimes fails to wake up. For debug kernels `setpowerstate_panic=0` boot argument should be used, which is otherwise equivalent to this quirk.

20. `ProvideCurrentCpuInfo`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.4 (10.14)\
    **Description**: Provides current CPU info to the kernel.

    This quirk works differently depending on the CPU:

    - For Microsoft Hyper-V it provides the correct TSC and FSB values to the kernel, as well as disables CPU topology validation (10.8+).

    - For KVM and other hypervisors it provides precomputed MSR 35h values solving kernel panic with `-cpu host`.

    - For Intel CPUs it adds support for asymmetrical SMP systems (e.g. Intel Alder Lake) by patching core count to thread count along with the supplemental required changes (10.14+). Cache size and cache line size are also provided when using 10.4 as Intel Penryn and newer may only have cache information in CPUID leaf 0x4 which is unsupported by 10.4.

21. `SetApfsTrimTimeout`\
    **Type**: `plist integer`\
    **Failsafe**: `-1`\
    **Requirement**: 10.14 (not required for older)\
    **Description**: Set trim timeout in microseconds for APFS filesystems on SSDs.

    The APFS filesystem is designed in a way that the space controlled via the spaceman structure is either used or free. This may be different in other filesystems where the areas can be marked as used, free, and *unmapped*. All free space is trimmed (unmapped/deallocated) at macOS startup. The trimming procedure for NVMe drives happens in LBA ranges due to the nature of the `DSM` command with up to 256 ranges per command. The more fragmented the memory on the drive is, the more commands are necessary to trim all the free space.

    Depending on the SSD controller and the level of drive fragmenation, the trim procedure may take a considerable amount of time, causing noticeable boot slowdown. The APFS driver explicitly ignores previously unmapped areas and repeatedly trims them on boot. To mitigate against such boot slowdowns, the macOS driver introduced a timeout (`9.999999` seconds) that stops the trim operation when not finished in time.

    On several controllers, such as Samsung, where the deallocation process is relatively slow, this timeout can be reached very quickly. Essentially, it means that the level of fragmentation is high, thus macOS will attempt to trim the same lower blocks that have previously been deallocated, but never have enough time to deallocate higher blocks. The outcome is that trimming on such SSDs will be non-functional soon after installation, resulting in additional wear on the flash.

    One way to workaround the problem is to increase the timeout to an extremely high value, which at the cost of slow boot times (extra minutes) will ensure that all the blocks are trimmed. Setting this option to a high value, such as `4294967295` ensures that all blocks are trimmed. Alternatively, use over-provisioning, if supported, or create a dedicated unmapped partition where the reserve blocks can be found by the controller. Conversely, the trim operation can be mostly disabled by setting a very low timeout value, while `0` entirely disables it. Refer to this [article](https://interface31.ru/tech_it/2015/04/mozhno-li-effektivno-ispolzovat-ssd-bez-podderzhki-trim.html) for details.

    *Note*: The failsafe value `-1` indicates that this patch will not be applied, such that `apfs.kext` will remain untouched.

    *Note 2*: On macOS 12.0 and above, it is no longer possible to specify trim timeout. However, trim can be disabled by setting `0`.

    *Note 3*: Trim operations are *only* affected at booting phase when the startup volume is mounted. Either specifying timeout, or completely disabling trim with `0`, will not affect normal macOS running.

22. `ThirdPartyDrives`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.6 (not required for older)\
    **Description**: Apply vendor patches to IOAHCIBlockStorage.kext to enable native features for third-party drives, such as TRIM on SSDs or hibernation support on 10.15 and newer.

    *Note*: This option may be avoided on user preference. NVMe SSDs are compatible without the change. For AHCI SSDs on modern macOS version there is a dedicated built-in utility called `trimforce`. Starting from 10.15 this utility creates `EnableTRIM` variable in `APPLE_BOOT_VARIABLE_GUID` namespace with `01 00 00 00` value.

23. `XhciPortLimit`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Requirement**: 10.11+ (not required for older)\
    **Description**: Patch various kexts (AppleUSBXHCI.kext, AppleUSBXHCIPCI.kext, IOUSBHostFamily.kext) to remove USB port count limit of 15 ports.

    *Note*: This option should be avoided whenever possible. USB port limit is imposed by the amount of used bits in locationID format and there is no possible way to workaround this without heavy OS modification. The only valid solution is to limit the amount of used ports to 15 (discarding some). More details can be found on [AppleLife.ru](https://applelife.ru/posts/550233).

## Scheme Properties

These properties are particularly relevant for older macOS operating systems. Refer to the [Legacy Apple OS](#legacyapple) section for details on how to install and troubleshoot such macOS installations.

1.  `CustomKernel`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Use customised kernel cache from the `Kernels` directory located at the root of the ESP partition.

    Unsupported platforms including `Atom` and `AMD` require modified versions of XNU kernel in order to boot. This option provides the possibility to using a customised kernel cache which contains such modifications from ESP partition.

2.  `FuzzyMatch`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Use `kernelcache` with different checksums when available.

    On Mac OS X 10.6 and earlier, `kernelcache` filename has a checksum, which essentially is `adler32` from SMBIOS product name and EfiBoot device path. On certain firmware, the EfiBoot device path differs between UEFI and macOS due to ACPI or hardware specifics, rendering `kernelcache` checksum as always different.

    This setting allows matching the latest `kernelcache` with a suitable architecture when the `kernelcache` without suffix is unavailable, improving Mac OS X 10.6 boot performance on several platforms.

3.  `KernelArch`\
    **Type**: `plist string`\
    **Failsafe**: `Auto` (Choose the preferred architecture automatically)\
    **Description**: Prefer specified kernel architecture (`i386`, `i386-user32`, `x86_64`) when available.

    On Mac OS X 10.7 and earlier, the XNU kernel can boot with architectures different from the usual `x86_64`. This setting will use the specified architecture to boot macOS when it is supported by the macOS and the configuration:

    - `i386` — Use `i386` (32-bit) kernel when available.

    - `i386-user32` — Use `i386` (32-bit) kernel when available and force the use of 32-bit userspace on 64-bit capable processors if supported by the operating system.

      - On macOS, 64-bit capable processors are assumed to support `SSSE3`. This is not the case for older 64-bit capable Pentium processors, which cause some applications to crash on Mac OS X 10.6. This behaviour corresponds to the `-legacy` kernel boot argument.

      - This option is unavailable on Mac OS X 10.4 and 10.5 when running on 64-bit firmware due to an uninitialised 64-bit segment in the XNU kernel, which causes AppleEFIRuntime to incorrectly execute 64-bit code as 16-bit code.

    - `x86_64` — Use `x86_64` (64-bit) kernel when available.

    The algorithm used to determine the preferred kernel architecture is set out below.

    1.  `arch` argument in image arguments (e.g. when launched via UEFI Shell) or in `boot-args` variable overrides any compatibility checks and forces the specified architecture, completing this algorithm.

    2.  OpenCore build architecture restricts capabilities to `i386` and `i386-user32` mode for the 32-bit firmware variant.

    3.  Determined EfiBoot version restricts architecture choice:

        - 10.4-10.5 — `i386` or `i386-user32` (only on 32-bit firmware)

        - 10.6 — `i386`, `i386-user32`, or `x86_64`

        - 10.7 — `i386` or `x86_64`

        - 10.8 or newer — `x86_64`

    4.  If `KernelArch` is set to `Auto` and `SSSE3` is not supported by the CPU, capabilities are restricted to `i386-user32` if supported by EfiBoot.

    5.  Board identifier (from SMBIOS) based on EfiBoot version disables `x86_64` support on an unsupported model if any `i386` variant is supported. `Auto` is not consulted here as the list is not overridable in EfiBoot.

    6.  `KernelArch` restricts the support to the explicitly specified architecture (when not set to `Auto`) if the architecture remains present in the capabilities.

    7.  The best supported architecture is chosen in this order: `x86_64`, `i386`, `i386-user32`.

    Unlike Mac OS X 10.7 (where certain board identifiers are treated as `i386` only machines), and Mac OS X 10.5 or earlier (where `x86_64` is not supported by the macOS kernel), Mac OS X 10.6 is very special. The architecture choice on Mac OS X 10.6 depends on many factors including not only the board identifier, but also the macOS product type (client vs server), macOS point release, and amount of RAM. The detection of all these is complicated and impractical, as several point releases had implementation flaws resulting in a failure to properly execute the server detection in the first place. For this reason when `Auto` is set, OpenCore on Mac OS X 10.6 falls back to the `x86_64` architecture when it is supported by the board, as on Mac OS X 10.7. The 32-bit `KernelArch` options can still be configured explicitly however.

    A 64-bit Mac model compatibility matrix corresponding to actual EfiBoot behaviour on Mac OS X 10.6.8 and 10.7.5 is outlined below.

    <div class="center">

    | **Model** | **10.6 (minimal)** | **10.6 (client)** | **10.6 (server)** | **10.7 (any)** |
    |:---|:--:|:--:|:--:|:--:|
    | Macmini | 4,x (Mid 2010) | 5,x (Mid 2011) | 4,x (Mid 2010) | 3,x (Early 2009) |
    | MacBook | Unsupported | Unsupported | Unsupported | 5,x (2009/09) |
    | MacBookAir | Unsupported | Unsupported | Unsupported | 2,x (Late 2008) |
    | MacBookPro | 4,x (Early 2008) | 8,x (Early 2011) | 8,x (Early 2011) | 3,x (Mid 2007) |
    | iMac | 8,x (Early 2008) | 12,x (Mid 2011) | 12,x (Mid 2011) | 7,x (Mid 2007) |
    | MacPro | 3,x (Early 2008) | 5,x (Mid 2010) | 3,x (Early 2008) | 3,x (Early 2008) |
    | Xserve | 2,x (Early 2008) | 2,x (Early 2008) | 2,x (Early 2008) | 2,x (Early 2008) |

    </div>

    *Note*: `3+2` and `6+4` hotkeys to choose the preferred architecture are unsupported as they are handled by EfiBoot and hence, difficult to detect.

4.  `KernelCache`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Prefer specified kernel cache type (`Auto`, `Cacheless`, `Mkext`, `Prelinked`) when available.

    Different variants of macOS support different kernel caching variants designed to improve boot performance. This setting prevents the use of faster kernel caching variants if slower variants are available for debugging and stability reasons. That is, by specifying `Mkext`, `Prelinked` will be disabled for e.g. 10.6 but not for 10.7.

    The list of available kernel caching types and its current support in OpenCore is listed below.

    <div class="center">

    | **macOS** | **i386 NC** | **i386 MK** | **i386 PK** | **x86_64 NC** | **x86_64 MK** | **x86_64 PK** | **x86_64 KC** |
    |:---|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
    | 10.4 | YES | YES (V1) | NO (V1) | — | — | — | — |
    | 10.5 | YES | YES (V1) | NO (V1) | — | — | — | — |
    | 10.6 | YES | YES (V2) | YES (V2) | YES | YES (V2) | YES (V2) | — |
    | 10.7 | YES | — | YES (V3) | YES | — | YES (V3) | — |
    | 10.8-10.9 | — | — | — | YES | — | YES (V3) | — |
    | 10.10-10.15 | — | — | — | — | — | YES (V3) | — |
    | 11+ | — | — | — | — | — | YES (V3) | YES |

    </div>

    *Note*: The first version (V1) of the 32-bit `prelinkedkernel` is unsupported due to the corruption of kext symbol tables by the tools. On this version, the `Auto` setting will block `prelinkedkernel` booting. This also results in the `keepsyms=1` boot argument being non-functional for kext frames on these systems.
