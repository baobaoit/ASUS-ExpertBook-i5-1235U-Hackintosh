<!-- Source: OpenCorePkg 1.0.8 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# Booter

## Introduction

This section allows the application of different types of UEFI modifications to operating system bootloaders, primarily the Apple bootloader (`boot.efi`). The modifications currently provide various patches and environment alterations for different firmware types. Some of these features were originally implemented as part of [](https://github.com/acidanthera/AptioFixPkg), which is no longer maintained. Refer to the [Tips and Tricks](#troubleshootingtricks) section for instructions on migration.

Booter changes apply with the following effective order:

- `Quirks` are processed.

- `Patch` is processed.

If this is used for the first time on customised firmware, the following requirements should be met before starting:

- Most up-to-date UEFI firmware (check the motherboard vendor website).

- `Fast Boot` and `Hardware Fast Boot` disabled in firmware settings if present.

- `Above 4G Decoding` or similar enabled in firmware settings if present. Note that on some motherboards, notably the ASUS WS-X299-PRO, this option results in adverse effects and must be disabled. While no other motherboards with the same issue are known, this option should be checked first whenever erratic boot failures are encountered.

- `DisableIoMapper` quirk enabled, or `VT-d` disabled in firmware settings if present, or ACPI DMAR table deleted.

- **No** ‘slide‘ boot argument present in NVRAM or anywhere else. It is not necessary unless the system cannot be booted at all or `No slide values are usable! Use custom slide!` message can be seen in the log.

- `CFG Lock` (MSR `0xE2` write protection) disabled in firmware settings if present. Refer to the [ControlMsrE2](#kernelpropsquirks) notes for details.

- `CSM` (Compatibility Support Module) disabled in firmware settings if present. On NVIDIA 6xx/AMD 2xx or older, GOP ROM may have to be flashed first. Use [GopUpdate](https://www.win-raid.com/t892f16-AMD-and-Nvidia-GOP-update-No-requests-DIY.html) (see the second post) or [AMD UEFI GOP MAKER](http://www.insanelymac.com/forum/topic/299614-asus-eah6450-video-bios-uefi-gop-upgrade-and-gop-uefi-binary-in-efi-for-many-ati-cards/page-1#entry2042163) in case of any potential confusion.

- `EHCI/XHCI Hand-off` enabled in firmware settings `only` if boot stalls unless USB devices are disconnected.

- `VT-x`, `Hyper Threading`, `Execute Disable Bit` enabled in firmware settings if present.

- While it may not be required, sometimes `Thunderbolt support`, `Intel SGX`, and `Intel Platform Trust` may have to be disabled in firmware settings present.

When debugging sleep issues, Power Nap and automatic power off (which appear to sometimes cause wake to black screen or boot loop issues on older platforms) may be temporarily disabled. The specific issues may vary, but ACPI tables should typically be looked at first.

Here is an example of a defect found on some [Z68 motherboards](http://www.insanelymac.com/forum/topic/329624-need-cmos-reset-after-sleep-only-after-login/#entry2534645). To turn Power Nap and the others off, run the following commands in Terminal:

```
sudo pmset autopoweroff 0
sudo pmset powernap 0
sudo pmset standby 0
```

*Note*: These settings may be reset by hardware changes and in certain other circumstances. To view their current state, use the `pmset -g` command in Terminal.

## Properties

1.  `MmioWhitelist`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: To be filled with `plist dict` values, describing addresses critical for particular firmware functioning when `DevirtualiseMmio` quirk is in use. Refer to the [MmioWhitelist Properties](#booterpropsmmio) section below for details.

2.  `Patch`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Perform binary patches in booter.

    To be filled with `plist dictionary` values, describing each patch. Refer to the [Patch Properties](#booterpropspatch) section below for details.

3.  `Quirks`\
    **Type**: `plist dict`\
    **Description**: Apply individual booter quirks described in the [Quirks Properties](#booterpropsquirks) section below.

## MmioWhitelist Properties

1.  `Address`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Exceptional MMIO address, which memory descriptor should be left virtualised (unchanged) by `DevirtualiseMmio`. This means that the firmware will be able to directly communicate with this memory region during operating system functioning, because the region this value is in will be assigned a virtual address.

    The addresses written here must be part of the memory map, have `EfiMemoryMappedIO` type and `EFI_MEMORY_RUNTIME` attribute (highest bit) set. The debug log can be used to find the list of the candidates.

2.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

3.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Exclude MMIO address from the devirtualisation procedure.

## Patch Properties

1.  `Arch`\
    **Type**: `plist string`\
    **Failsafe**: `Any` (Apply to any supported architecture)\
    **Description**: Booter patch architecture (`i386`, `x86_64`).

2.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

3.  `Count`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Apply to all occurrences found)\
    **Description**: Number of patch occurrences to apply.

4.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to activate this booter patch.

5.  `Find`\
    **Type**: `plist data`\
    **Failsafe**: Empty\
    **Description**: Data to find. Must be equal to `Replace` in size if set.

6.  `Identifier`\
    **Type**: `plist string`\
    **Failsafe**: `Any` (Match any booter)\
    **Description**: `Apple` for macOS booter (typically `boot.efi`); or a name with a suffix, such as `bootmgfw.efi`, for a specific booter.

7.  `Limit`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Search the entire booter)\
    **Description**: Maximum number of bytes to search for.

8.  `Mask`\
    **Type**: `plist data`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Data bitwise mask used during find comparison. Allows fuzzy search by ignoring not masked (set to zero) bits. Must be equal to `Find` in size if set.

9.  `Replace`\
    **Type**: `plist data`\
    **Failsafe**: Empty\
    **Description**: Replacement data of one or more bytes.

10. `ReplaceMask`\
    **Type**: `plist data`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Data bitwise mask used during replacement. Allows fuzzy replacement by updating masked (set to non-zero) bits. Must be equal to `Replace` in size if set.

11. `Skip`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Do not skip any occurrences)\
    **Description**: Number of found occurrences to skip before replacements are applied.

## Quirks Properties

1.  `AllowRelocationBlock`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Allows booting macOS through a relocation block.

    The relocation block is a scratch buffer allocated in the lower 4 GB used for loading the kernel and related structures by EfiBoot on firmware where the lower memory region is otherwise occupied by (assumed) non-runtime data. Right before kernel startup, the relocation block is copied back to lower addresses. Similarly, all the other addresses pointing to the relocation block are also carefully adjusted. The relocation block can be used when:

    - No better slide exists (all the memory is used)

    - `slide=0` is forced (by an argument or safe mode)

    - KASLR (slide) is unsupported (this is Mac OS X 10.7 or older)

    This quirk typically requires `ProvideCustomSlide` and `AvoidRuntimeDefrag` to be enabled to function correctly. Hibernation is not supported when booting with a relocation block, which will only be used if required when the quirk is enabled.

    *Note*: While this quirk is required to run older macOS versions on platforms with used lower memory, it is not compatible with some hardware and macOS 11. In such cases, consider using `EnableSafeModeSlide` instead.

2.  `AvoidRuntimeDefrag`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Protect from boot.efi runtime memory defragmentation.

    This option fixes UEFI runtime services (date, time, NVRAM, power control, etc.) support on firmware that uses SMM backing for certain services such as variable storage. SMM may try to access memory by physical addresses in non-SMM areas but this may sometimes have been moved by boot.efi. This option prevents boot.efi from moving such data.

    *Note*: Most types of firmware, apart from Apple and VMware, need this quirk.

3.  `ClearTaskSwitchBit`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Clear task switch bit during UEFI runtime services calls.

    This quirk resolves FPU-related crashes in UEFI runtime services when using either the 32-bit kernel on a 64-bit UEFI implementation, or the 64-bit kernel on a 32-bit UEFI implementation by removing the task switch (`TS`) bit from `CR0` register during their execution. These crashes occur if there is any FPU/SSE instruction usage in UEFI runtime services as XNU is unable to handle exceptions from mixed-mode code. This quirk requires `OC_FIRMWARE_RUNTIME` protocol implemented in `OpenRuntime.efi`.

    *Note*: This quirk should only be required when running older macOS versions when the 32-bit kernel is used on a 64-bit UEFI implementation, such as Microsoft Hyper-V.

4.  `DevirtualiseMmio`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Remove runtime attribute from certain MMIO regions.

    This quirk reduces the stolen memory footprint in the memory map by removing the runtime bit for known memory regions. This quirk may result in an increase of KASLR slides available but without additional measures, it is not necessarily compatible with the target board. This quirk typically frees between 64 and 256 megabytes of memory, present in the debug log, and on some platforms, is the only way to boot macOS, which otherwise fails with allocation errors at the bootloader stage.

    This option is useful on all types of firmware, except for some very old ones such as Sandy Bridge. On certain firmware, a list of addresses that need virtual addresses for proper NVRAM and hibernation functionality may be required. Use the `MmioWhitelist` section for this.

5.  `DisableSingleUser`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Disable single user mode.

    This is a security option that restricts the activation of single user mode by ignoring the `CMD+S` hotkey and the `-s` boot argument. The behaviour with this quirk enabled is supposed to match T2-based model behaviour. Refer to this [archived article](https://web.archive.org/web/20200517125051/https://support.apple.com/en-us/HT201573) to understand how to use single user mode with this quirk enabled.

    *Note*: When Apple Secure Boot is enabled single user mode is always disabled.

6.  `DisableVariableWrite`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Protect from macOS NVRAM write access.

    This is a security option that restricts NVRAM access in macOS. This quirk requires `OC_FIRMWARE_RUNTIME` protocol implemented in `OpenRuntime.efi`.

    *Note*: This quirk can also be used as an ad hoc workaround for defective UEFI runtime services implementations that are unable to write variables to NVRAM and results in operating system failures.

7.  `DiscardHibernateMap`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Reuse original hibernate memory map.

    This option forces the XNU kernel to ignore a newly supplied memory map and assume that it did not change after waking from hibernation. This behaviour is required by Windows to work. Windows mandates [preserving](https://docs.microsoft.com/en-us/windows-hardware/design/device-experiences/oem-uefi#hibernation-state-s4-transition-requirements) runtime memory size and location after S4 wake.

    *Note*: This may be used to workaround defective memory map implementations on older, rare legacy hardware. Examples of such hardware are Ivy Bridge laptops with Insyde firmware such as the Acer V3-571G. Do not use this option without a full understanding of the implications.

8.  `EnableSafeModeSlide`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Patch bootloader to have KASLR enabled in safe mode.

    This option is relevant to users with issues booting to safe mode (e.g. by holding `shift` or with using the `-x` boot argument). By default, safe mode forces `0` slide as if the system was launched with the `slide=0` boot argument.

    - This quirk attempts to patch the `boot.efi` file to remove this limitation and to allow using other values (from `1` to `255` inclusive).

    - This quirk requires enabling `ProvideCustomSlide`.

    *Note*: The need for this option is dependent on the availability of safe mode. It can be enabled when booting to safe mode fails.

9.  `EnableWriteUnprotector`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Permit write access to UEFI runtime services code.

    This option bypasses `W^X` permissions in code pages of UEFI runtime services by removing write protection (`WP`) bit from `CR0` register during their execution. This quirk requires `OC_FIRMWARE_RUNTIME` protocol implemented in `OpenRuntime.efi`.

    *Note*: This quirk may potentially weaken firmware security. Please use `RebuildAppleMemoryMap` if the firmware supports memory attributes table (MAT). Refer to the `OCABC: MAT support is 1/0` log entry to determine whether MAT is supported.

10. `FixupAppleEfiImages`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Fix permissions and section errors in macOS `boot.efi` images.

    Mac OS X `boot.efi` images contain `W^X` permissions errors in all versions, and 10.4 and 10.5 32-bit versions also contain illegal overlapping sections. Modern, strict PE loaders will refuse to load such images unless additional mitigations are applied. The image loader which matters here is the one provided by the system firmware, or by OpenDuet if OpenDuet is providing the UEFI compatibility layer. Image loaders which enforce these stricter rules include the loader provided with current versions of OpenDuet, the loader in OVMF if compiled from [audk](https://github.com/acidanthera/audk), and possibly the image loaders of some very recent 3rd party firmware (e.g. Microsoft).

    This quirk detects these issues and pre-processes such images in memory so that a stricter loader will accept them.

    On a system with such a modern, stricter loader this quirk is required to load Mac OS X 10.4 to macOS 10.12, and is required for all newer macOS when `SecureBootModel` is set to `Disabled`.

    *Note 1*: The quirk is never applied during the Apple secure boot path for newer macOS. The Apple secure boot path in OpenCore includes its own separate mitigations for `boot.efi` `W^X` issues.

    *Note 2*: When enabled, and when not processing for Apple secure boot, this quirk is applied to:

    - All images from Apple Fat binaries (32-bit and 64-bit versions in one image).

    - All Apple-signed images.

    - All images at `\System\Library\CoreServices\boot.efi` within their filesystem.

    *Note 3*: Pre-processing in memory is incompatible with UEFI secure boot, as the image loaded is not the image on disk, so you cannot sign files which are loaded in this way based on their original disk image contents. Certain firmware will offer to register the hash of new, unknown images for future secure boot - this would still work. On the other hand, it is not particularly realistic to want to start these early, insecure images with secure boot anyway.

11. `ForceBooterSignature`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set macOS `boot-signature` to OpenCore launcher.

    Booter signature, essentially a SHA-1 hash of the loaded image, is used by Mac EFI to verify the authenticity of the bootloader when waking from hibernation. This option forces macOS to use OpenCore launcher SHA-1 hash as a booter signature to let OpenCore shim hibernation wake on Mac EFI firmware.

    *Note*: OpenCore launcher path is determined from `LauncherPath` property.

12. `ForceExitBootServices`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Retry `ExitBootServices` with new memory map on failure.

    Try to ensure that the `ExitBootServices` call succeeds. If required, an outdated `MemoryMap` key argument can be used by obtaining the current memory map and retrying the `ExitBootServices` call.

    *Note*: The need for this quirk is determined by early boot crashes of the firmware. Do not use this option without a full understanding of the implications.

13. `ProtectMemoryRegions`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Protect memory regions from incorrect access.

    Some types of firmware incorrectly map certain memory regions:

    - The CSM region can be marked as boot services code, or data, which leaves it as free memory for the XNU kernel.

    - MMIO regions can be marked as reserved memory and stay unmapped. They may however be required to be accessible at runtime for NVRAM support.

    This quirk attempts to fix the types of these regions, e.g. ACPI NVS for CSM or MMIO for MMIO.

    *Note*: The need for this quirk is determined by artifacts, sleep wake issues, and boot failures. This quirk is typically only required by very old firmware.

14. `ProtectSecureBoot`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Protect UEFI Secure Boot variables from being written.

    Reports security violation during attempts to write to `db`, `dbx`, `PK`, and `KEK` variables from the operating system.

    *Note*: This quirk attempts to avoid issues with NVRAM implementations with fragmentation issues, such as on the `MacPro5,1` as well as on certain Insyde firmware without garbage collection or with defective garbage collection.

15. `ProtectUefiServices`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Protect UEFI services from being overridden by the firmware.

    Some modern firmware, including on virtual machines such as VMware, may update pointers to UEFI services during driver loading and related actions. Consequently, this directly obstructs other quirks that affect memory management, such as `DevirtualiseMmio`, `ProtectMemoryRegions`, or `RebuildAppleMemoryMap`, and may also obstruct other quirks depending on the scope of such.

    GRUB Shim makes similar on-the-fly changes to various UEFI image services, which are also protected against by this quirk.

    *Note 1*: On VMware, the need for this quirk may be determined by the appearance of the “Your Mac OS guest might run unreliably with more than one virtual core.” message.

    *Note 2*: This quirk is needed for correct operation if OpenCore is chainloaded from GRUB with BIOS Secure Boot enabled.

16. `ProvideCustomSlide`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Provide custom KASLR slide on low memory.

    This option performs memory map analysis of the firmware and checks whether all slides (from `1` to `255`) can be used. As `boot.efi` generates this value randomly with `rdrand` or pseudo randomly `rdtsc`, there is a chance of boot failure when it chooses a conflicting slide. In cases where potential conflicts exist, this option forces macOS to select a pseudo random value from the available values. This also ensures that the `slide=` argument is never passed to the operating system (for security reasons).

    *Note*: The need for this quirk is determined by the `OCABC: Only N/256 slide values are usable!` message in the debug log.

17. `ProvideMaxSlide`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Provide maximum KASLR slide when higher ones are unavailable.

    This option overrides the maximum slide of 255 by a user specified value between 1 and 254 (inclusive) when `ProvideCustomSlide` is enabled. It is assumed that modern firmware allocates pool memory from top to bottom, effectively resulting in free memory when slide scanning is used later as temporary memory during kernel loading. When such memory is not available, this option stops the evaluation of higher slides.

    *Note*: The need for this quirk is determined by random boot failures when `ProvideCustomSlide` is enabled and the randomized slide falls into the unavailable range. When `AppleDebug` is enabled, the debug log typically contains messages such as `AAPL: [EB|‘LD:LKC] } Err(0x9)`. To find the optimal value, append `slide=X`, where `X` is the slide value, to the `boot-args` and select the largest one that does not result in boot failures.

18. `RebuildAppleMemoryMap`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Generate macOS compatible Memory Map.

    The Apple kernel has several limitations on parsing the UEFI memory map:

    - The Memory map size must not exceed 4096 bytes as the Apple kernel maps it as a single 4K page. As some types of firmware can have very large memory maps, potentially over 100 entries, the Apple kernel will crash on boot.

    - The Memory attributes table is ignored. `EfiRuntimeServicesCode` memory statically gets `RX` permissions while all other memory types get `RW` permissions. As some firmware drivers may write to global variables at runtime, the Apple kernel will crash at calling UEFI runtime services unless the driver `.data` section has a `EfiRuntimeServicesData` type.

    - Apple kernel Memory map entry consolidation may work incorrectly for low memory descriptors, which are initially marked as [preallocated](https://github.com/apple-oss-distributions/xnu/blob/rel/xnu-792/osfmk/i386/i386_vm_init.c#L282) by Apple kernel, but then may get consolidated and lose their preallocation status due to a [bug](https://github.com/apple-oss-distributions/xnu/blob/rel/xnu-792/osfmk/i386/i386_vm_init.c#L339). Since Apple kernel later [frees low memory](https://github.com/apple-oss-distributions/xnu/blob/rel/xnu-792/osfmk/i386/pmap.c#L1204), this may result in use-after-free errors and various kinds of kernel panics at boot time. The issue was [fixed](https://github.com/apple-oss-distributions/xnu/blob/rel/xnu-1699/osfmk/i386/i386_vm_init.c#L450) in Mac OS X 10.7 kernel.

    To workaround these limitations, this quirk applies memory attribute table permissions to the memory map passed to the Apple kernel and optionally attempts to unify contiguous slots of similar types if the resulting memory map exceeds 4 KB.

    *Note 1*: Since several types of firmware come with incorrect memory protection tables, this quirk often comes paired with `SyncRuntimePermissions`.

    *Note 2*: The need for this quirk is determined by early boot failures. This quirk replaces `EnableWriteUnprotector` on firmware supporting Memory Attribute Tables (MAT).

19. `ResizeAppleGpuBars`\
    **Type**: `plist integer`\
    **Failsafe**: `-1`\
    **Description**: Reduce GPU PCI BAR sizes for compatibility with macOS.

    This quirk reduces GPU PCI BAR sizes for Apple macOS up to the specified value or lower if it is unsupported. The specified value follows PCI Resizable BAR spec. While Apple macOS supports a theoretical 1 GB maximum, in practice all non-default values may not work correctly. For this reason the only supported value for this quirk is the minimal supported BAR size, i.e. `0`. Use `-1` to disable this quirk.

    For development purposes one may take risks and try other values. Consider a GPU with 2 BARs:

    - `BAR0` supports sizes from 256 MB to 8 GB. Its value is 4 GB.

    - `BAR1` supports sizes from 2 MB to 256 MB. Its value is 256 MB.

    *Example 1*: Setting `ResizeAppleGpuBars` to 1 GB will change `BAR0` to 1 GB and leave `BAR1` unchanged.\
    *Example 2*: Setting `ResizeAppleGpuBars` to 1 MB will change `BAR0` to 256 MB and `BAR0` to 2 MB.\
    *Example 3*: Setting `ResizeAppleGpuBars` to 16 GB will make no changes.

    *Note*: See `ResizeGpuBars` quirk for general GPU PCI BAR size configuration and more details about the technology.

20. `SetupVirtualMap`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Setup virtual memory at `SetVirtualAddresses`.

    Some types of firmware access memory by virtual addresses after a `SetVirtualAddresses` call, resulting in early boot crashes. This quirk workarounds the problem by performing early boot identity mapping of assigned virtual addresses to physical memory.

    *Note 1*: The need for this quirk is determined by early boot failures.

    *Note 2*: This quirk is not compatible with 32-bit kernels.

21. `SignalAppleOS`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Report macOS being loaded through OS Info for any OS.

    This quirk is useful on Mac firmware, which loads different operating systems with different hardware configurations. For example, it is supposed to enable Intel GPU in Windows and Linux in some dual-GPU MacBook models.

22. `SyncRuntimePermissions`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Update memory permissions for the runtime environment.

    Some types of firmware fail to properly handle runtime permissions:

    - They incorrectly mark `OpenRuntime` as not executable in the memory map.

    - They incorrectly mark `OpenRuntime` as not executable in the memory attributes table.

    - They lose entries from the memory attributes table after `OpenRuntime` is loaded.

    - They mark items in the memory attributes table as read-write-execute.

    This quirk attempts to update the memory map and memory attributes table to correct this.

    *Note*: The need for this quirk is indicated by early boot failures (note: includes halt at black screen as well as more obvious crash). Particularly likely to affect early boot of Windows or Linux (but not always both) on affected systems. Only firmware released after 2017 is typically affected.
