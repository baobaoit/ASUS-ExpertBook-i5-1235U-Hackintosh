<!-- Source: OpenCorePkg 1.0.9 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# NVRAM

## Introduction

This section allows setting non-volatile UEFI variables commonly described as NVRAM variables. Refer to `man nvram` for details. The macOS operating system extensively uses NVRAM variables for OS — Bootloader — Firmware intercommunication. Hence, the supply of several NVRAM variables is required for the proper functioning of macOS.

Each NVRAM variable consists of its name, value, attributes (refer to UEFI specification), and its [GUID](https://en.wikipedia.org/wiki/Universally_unique_identifier), representing which ‘section’ the NVRAM variable belongs to. The macOS operating system makes use of several GUIDs, including but not limited to:

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14` (`APPLE_VENDOR_VARIABLE_GUID`)

- `7C436110-AB2A-4BBB-A880-FE41995C9F82` (`APPLE_BOOT_VARIABLE_GUID`)

- `5EDDA193-A070-416A-85EB-2A1181F45B18` (Apple Hardware Configuration Storage for `MacPro7,1`)

- `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` (`EFI_GLOBAL_VARIABLE_GUID`)

- `4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102` (`OC_VENDOR_VARIABLE_GUID`)

*Note*: Some of the variables may be added by the [PlatformNVRAM](#platforminfonvram) or [Generic](#platforminfogeneric) subsections of the [PlatformInfo](#platforminfo) section. Please ensure that variables set in this section do not conflict with items in those subsections as the implementation behaviour is undefined otherwise.

The `OC_FIRMWARE_RUNTIME` protocol implementation, currently offered as a part of the `OpenRuntime` driver, is often required for macOS to function properly. While this brings many benefits, there are some limitations that should be considered for certain use cases.

1.  Not all tools may be aware of protected namespaces.\
    When `RequestBootVarRouting` is used, `Boot`-prefixed variable access is restricted and protected in a separate namespace. To access the original variables, tools must be aware of the `OC_FIRMWARE_RUNTIME` logic.

## Properties

1.  `Add`\
    **Type**: `plist dict`\
    **Description**: Sets NVRAM variables from a map (`plist dict`) of GUIDs to a map (`plist dict`) of variable names and their values in `plist multidata` format. GUIDs must be provided in canonic string format in upper or lower case (e.g. `8BE4DF61-93CA-11D2-AA0D-00E098032B8C`).

    The `EFI_VARIABLE_BOOTSERVICE_ACCESS` and `EFI_VARIABLE_RUNTIME_ACCESS` attributes of created variables are set. Variables will only be set if not present or deleted. That is, to overwrite an existing variable value, add the variable name to the `Delete` section. This approach enables the provision of default values until the operating system takes the lead.

    *Note*: The implementation behaviour is undefined when the `plist key` does not conform to the GUID format.

2.  `Delete`\
    **Type**: `plist dict`\
    **Description**: Removes NVRAM variables from a map (`plist dict`) of GUIDs to an array (`plist array`) of variable names in `plist string` format.

3.  `LegacyOverwrite`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Permits overwriting firmware variables from `nvram.plist`.

    *Note*: Only variables accessible from the operating system will be overwritten.

4.  `LegacySchema`\
    **Type**: `plist dict`\
    **Description**: Allows setting certain NVRAM variables from a map (`plist dict`) of GUIDs to an array (`plist array`) of variable names in `plist string` format.

    `*` value can be used to accept all variables for certain GUID.

    **WARNING**: Choose variables carefully, as the nvram.plist file is not vaulted. For instance, do not include `boot-args` or `csr-active-config`, as these can be used to bypass SIP.

5.  `WriteFlash`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enables writing to flash memory for all added variables.

    *Note*: This value should be enabled on most types of firmware but is left configurable to account for firmware that may have issues with NVRAM variable storage garbage collection or similar.

The `nvram` command can be used to read NVRAM variable values from macOS by concatenating the GUID and name variables separated by a `:` symbol. For example, `nvram 7C436110-AB2A-4BBB-A880-FE41995C9F82:boot-args`.

A continuously updated variable list can be found in a corresponding document: [NVRAM Variables](https://docs.google.com/spreadsheets/d/1HTCBwfOBkXsHiK7os3b2CUc6k68axdJYdGl-TyXqLu0).

## Mandatory Variables

**Warning**: These variables may be added by the [PlatformNVRAM](#platforminfonvram) or [Generic](#platforminfogeneric) subsections of the [PlatformInfo](#platforminfo) section. Using `PlatformInfo` is the recommended way of setting these variables.

The following variables are mandatory for macOS functioning:

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:FirmwareFeatures` -bit `FirmwareFeatures`. Present on all Macs to avoid extra parsing of SMBIOS tables.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:FirmwareFeaturesMask` -bit `FirmwareFeaturesMask`. Present on all Macs to avoid extra parsing of SMBIOS tables.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:MLB` `BoardSerialNumber`. Present on newer Macs (2013+ at least) to avoid extra parsing of SMBIOS tables, especially in `boot.efi`.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:ROM` Primary network adapter MAC address or replacement value. Present on newer Macs (2013+ at least) to avoid accessing special memory region, especially in `boot.efi`.

## Recommended Variables

The following variables are recommended for faster startup or other improvements:

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:BridgeOSHardwareModel` Bridge OS hardware model variable used to propagate to IODT bridge-model by `EfiBoot`. Read by `hw.target sysctl`, used by SoftwareUpdateCoreSupport.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:csr-active-config` -bit System Integrity Protection bitmask. Declared in XNU source code in [csr.h](https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/csr.h).

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:ExtendedFirmwareFeatures` Combined `FirmwareFeatures` and `ExtendedFirmwareFeatures`. Present on newer Macs to avoid extra parsing of SMBIOS tables.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:ExtendedFirmwareFeaturesMask` Combined `FirmwareFeaturesMask` and `ExtendedFirmwareFeaturesMask`. Present on newer Macs to avoid extra parsing of SMBIOS tables.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:HW_BID` Hardware `BoardProduct` (e.g. `Mac-35C1E88140C3E6CF`). Not present on real Macs, but used to avoid extra parsing of SMBIOS tables, especially in `boot.efi`.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:HW_MLB` Hardware `BoardSerialNumber`. Override for MLB. Present on newer Macs (2013+ at least).

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:HW_ROM` Hardware ROM. Override for ROM. Present on newer Macs (2013+ at least).

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:SSN` Serial number. Present on newer Macs (2013+ at least).

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:prev-lang:kbd` ASCII string defining default keyboard layout. Format is `lang-COUNTRY:keyboard`, e.g. `ru-RU:252` for Russian locale and ABC keyboard. Also accepts short forms: `ru:252` or `ru:0` (U.S. keyboard, compatible with 10.9). Full decoded keyboard list from `AppleKeyboardLayouts-L.dat` can be found [here](https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/AppleKeyboardLayouts). Using non-latin keyboard on 10.14 will not enable ABC keyboard, unlike previous and subsequent macOS versions, and is thus not recommended in case 10.14 is needed.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:security-mode` ASCII string defining FireWire security mode. Legacy, can be found in IOFireWireFamily source code in [IOFireWireController.cpp](https://github.com/apple-oss-distributions/IOFireWireFamily/blob/main/IOFireWireFamily.kmodproj/IOFireWireController.cpp). It is recommended not to set this variable, which may speedup system startup. Setting to `full` is equivalent to not setting the variable and `none` disables FireWire security.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:UIScale` One-byte data defining `boot.efi` user interface scaling. Should be **01** for normal screens and **02** for HiDPI screens.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:ForceDisplayRotationInEFI` -bit integer defining display rotation. Can be **0** for no rotation or any of `90`, `180`, `270` for matching rotation in degrees.

- `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:DefaultBackgroundColor` Four-byte `BGRA` data defining `boot.efi` user interface background colour. Standard colours include **BF BF BF 00** (Light Gray) and **00 00 00 00** (Syrah Black). Other colours may be set at user’s preference.

- `4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:background-color` Acidanthera override for `DefaultBackgroundColor` useful for legacy OS X versions, e.g. OS X 10.9, which does not display grey boot screen when `DefaultBackgroundColor` is set, regardless of its value.

## Other Variables

The following variables may be useful for certain configurations or troubleshooting:

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:AppleOTARecoveryServerAddress` Specifies which server SlingShot will use to download macOS. If it is missing, SlingShot will automatically set it to `osrecovery.apple.com`

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:boot-args` Kernel arguments, used to pass configuration to Apple kernel and drivers. There are many arguments, which may be found by looking for the use of `PE_parse_boot_argn` function in the kernel or driver code. Some of the known boot arguments include:

  - `acpi_layer=0xFFFFFFFF`

  - `acpi_level=0xFFFF5F` (implies [`ACPI_ALL_COMPONENTS`](https://github.com/acpica/acpica/blob/master/source/include/acoutput.h))

  - `arch=i386` (force kernel architecture to `i386`, see `KernelArch`)

  - `batman=VALUE` (`AppleSmartBatteryManager` debug mask)

  - `batman-nosmc=1` (disable `AppleSmartBatteryManager` SMC interface)

  - `cpus=VALUE` (maximum number of CPUs used)

  - `debug=VALUE` (debug mask)

  - `io=VALUE` (`IOKit` debug mask)

  - `ioaccel_debug=VALUE` (`IOAccelerator` debug mask)

  - `keepsyms=1` (show panic log debug symbols)

  - `kextlog=VALUE` (kernel extension loading debug mask)

  - `nvram-log=1` (enables AppleEFINVRAM logs)

  - `nv_disable=1` (disables NVIDIA GPU acceleration)

  - `nvda_drv=1` (legacy way to enable NVIDIA web driver, removed in 10.12)

  - `npci=0x2000` ([legacy](https://www.insanelymac.com/forum/topic/260539-1068-officially-released/?do=findComment&comment=1707972), disables `kIOPCIConfiguratorPFM64`)

  - `lapic_dont_panic=1` (disable lapic spurious interrupt panic on AP cores)

  - `panic_on_display_hang=1` (trigger panic on display hang)

  - `panic_on_gpu_hang=1` (trigger panic on GPU hang)

  - `serial=VALUE` (configure serial logging mode) — The following bits are used by XNU:

    - `0x01` (`SERIALMODE_OUTPUT`, bit `0`) — Enable serial output.

    - `0x02` (`SERIALMODE_INPUT`, bit `1`) — Enable serial input.

    - `0x04` (`SERIALMODE_SYNCDRAIN`, bit `2`) — Enable serial drain synchronisation.

    - `0x08` (`SERIALMODE_BASE_TTY`, bit `3`) — Load Base/Recovery/FVUnlock TTY.

    - `0x10` (`SERIALMODE_NO_IOLOG`, bit `4`) — Prevent IOLogs writing to serial.

  - `slide=VALUE` (manually set KASLR slide)

  - `smcdebug=VALUE` (`AppleSMC` debug mask)

  - `spin_wait_for_gpu=1` (reduces GPU timeout on high load)

  - `-amd_no_dgpu_accel` (alternative to [WhateverGreen](https://github.com/acidanthera/WhateverGreen)’s `-radvesa` for new GPUs)

  - `-nehalem_error_disable` (disables the AppleTyMCEDriver)

  - `-no_compat_check` (disable model checking on 10.7+)

  - `-s` (single mode)

  - `-v` (verbose mode)

  - `-x` (safe mode)

  There are multiple external places summarising macOS argument lists: [example 1](https://osxeon.wordpress.com/2015/08/10/boot-argument-options-in-os-x), [example 2](https://superuser.com/questions/255176/is-there-a-list-of-available-boot-args-for-darwin-os-x).

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:bootercfg` Booter arguments, similar to `boot-args` but for `boot.efi`. Accepts a set of arguments, which are hexadecimal 64-bit values with or without `0x`. At different stages `boot.efi` will request different debugging (logging) modes (e.g. after `ExitBootServices` it will only print to serial). Several booter arguments control whether these requests will succeed. The list of known requests is covered below:

  - `0x00` – `INIT`.

  - `0x01` – `VERBOSE` (e.g. `-v`, force console logging).

  - `0x02` – `EXIT`.

  - `0x03` – `RESET:OK`.

  - `0x04` – `RESET:FAIL` (e.g. unknown `board-id`, hibernate mismatch, panic loop, etc.).

  - `0x05` – `RESET:RECOVERY`.

  - `0x06` – `RECOVERY`.

  - `0x07` – `REAN:START`.

  - `0x08` – `REAN:END`.

  - `0x09` – `DT` (can no longer log to DeviceTree).

  - `0x0A` – `EXITBS:START` (forced serial only).

  - `0x0B` – `EXITBS:END` (forced serial only).

  - `0x0C` – `UNKNOWN`.

  In 10.15, debugging support was defective up to the 10.15.4 release due to refactoring issues as well as the introduction of a [new debug protocol](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/Protocol/AppleDebugLog.h). Some of the arguments and their values below may not be valid for versions prior to 10.15.4. The list of known arguments is covered below:

  - `boot-save-log=VALUE` — debug log save mode for normal boot.

    - `0`

    - `1`

    - `2` — (default).

    - `3`

    - `4` — (save to file).

  - `wake-save-log=VALUE` — debug log save mode for hibernation wake.

    - `0` — disabled.

    - `1`

    - `2` — (default).

    - `3` — (unavailable).

    - `4` — (save to file, unavailable).

  - `breakpoint=VALUE` — enables debug breaks (missing in production `boot.efi`).

    - `0` — disables debug breaks on errors (default).

    - `1` — enables debug breaks on errors.

  - `console=VALUE` — enables console logging.

    - `0` — disables console logging.

    - `1` — enables console logging when debug protocol is missing (default).

    - `2` — enables console logging unconditionally (unavailable).

  - `embed-log-dt=VALUE` — enables DeviceTree logging.

    - `0` — disables DeviceTree logging (default).

    - `1` — enables DeviceTree logging.

  - `kc-read-size=VALUE` — Chunk size used for buffered I/O from network or disk for prelinkedkernel reading and related. Set to 1MB (0x100000) by default, can be tuned for faster booting.

  - `log-level=VALUE` — log level bitmask.

    - `0x01` — enables trace logging (default).

  - `serial=VALUE` — enables serial logging.

    - `0` — disables serial logging (default).

    - `1` — enables serial logging for `EXITBS:END` onwards.

    - `2` — enables serial logging for `EXITBS:START` onwards.

    - `3` — enables serial logging when debug protocol is missing.

    - `4` — enables serial logging unconditionally.

  - `timestamps=VALUE` — enables timestamp logging.

    - `0` — disables timestamp logging.

    - `1` — enables timestamp logging (default).

  - `log=VALUE` — deprecated starting from 10.15.

    - `1` — AppleLoggingConOutOrErrSet/AppleLoggingConOutOrErrPrint (classical ConOut/StdErr)

    - `2` — AppleLoggingStdErrSet/AppleLoggingStdErrPrint (StdErr or serial?)

    - `4` — AppleLoggingFileSet/AppleLoggingFilePrint (BOOTER.LOG/BOOTER.OLD file on EFI partition)

  - `debug=VALUE` — deprecated starting from 10.15.

    - `1` — enables print something to BOOTER.LOG (stripped code implies there may be a crash)

    - `2` — enables perf logging to /efi/debug-log in the device three

    - `4` — enables timestamp printing for styled printf calls

  - `level=VALUE` — deprecated starting from 10.15. Verbosity level of DEBUG output. Everything but `0x80000000` is stripped from the binary, and this is the default value.

  *Note*: Enable the `AppleDebug` option to display verbose output from `boot.efi` on modern macOS versions. This will save the log to the general OpenCore log file. For versions before 10.15.4, set `bootercfg` to `log=1`. This will print verbose output onscreen.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:bootercfg-once` Booter arguments override removed after first launch. Otherwise equivalent to `bootercfg`.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:csr-data` Specify sources of kexts which will be approved regardless of SIP `CSR_ALLOW_UNAPPROVED_KEXTS` value.\
  Example contents:\
  `<dict><key>kext-allowed-teams</key><array><string>{DEVELOPER-TEAM-ID}</string></array></dict>%00`

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:efiboot-perf-record` Enable performance log saving in `boot.efi`. Performance log is saved to physical memory and is pointed to by the `efiboot-perf-record-data` and `efiboot-perf-record-size` variables. Starting from 10.15.4, it can also be saved to the OpenCore log by setting the `AppleDebug` option.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:fmm-computer-name` Current saved host name. ASCII string.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:nvda_drv` NVIDIA Web Driver control variable. Takes ASCII digit `1` or `0` to enable or disable installed driver.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:run-efi-updater` Override EFI firmware updating support in macOS (MultiUpdater, ThorUtil, and so on). Setting this to `No` or alternative boolean-castable value will prevent any firmware updates in macOS starting with 10.10 at least.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:StartupMute` Mute startup chime sound in firmware audio support. 8-bit integer. The value of `0x00` means unmuted. Missing variable or any other value means muted.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:SystemAudioVolume` System audio volume level for firmware audio support. 8-bit unsigned integer. The bit of `0x80` means muted. The remaining bits are used to encode the raw amplifier gain setting to be applied to the audio amplifier in use. Exactly what this value means depends on the codec (and potentially on the specific amplifier within the codec). This value is capped by macOS to the `MaximumBootBeepVolume` AppleHDA layout value, to avoid over-loud audio playback in the firmware.

- `7C436110-AB2A-4BBB-A880-FE41995C9F82:SystemAudioVolumeDB` Current system audio volume level in decibels (dB). 8-bit signed integer. The value represents the audio offset (gain if positive, attenuation if negative) in dB relative to the amplifier reference value of 0 dB. Exactly which volume level is represented by 0 dB depends on the codec (and potentially on the specific amplifier within the codec) but it is normally at or near the maximum available amplifier volume. Typical values of this variable range from approximately -60 (the exact value depends on the audio hardware) up to exactly 0. On non-typical audio hardware, the value may go above zero.

  *Note*: Unlike `SystemAudioVolume`, this value is not capped.

- `5EDDA193-A070-416A-85EB-2A1181F45B18:PEXConf` PCI expansion slot configuration for `MacPro7,1`. 8-byte sequence describing default PCI slot configuration. Each byte refers to a configuration for a dedicated PCI slot.

  - Slot 1 resides at `IOService:/AppleACPIPlatformExpert/PC01@0/AppleACPIPCI/BR1A@0` and its path is hardcoded. This slot is not behind a muxer.

  - Slot 3 resides at `IOService:/AppleACPIPlatformExpert/PC03@0/AppleACPIPCI/BR3A@0` and its path is hardcoded. This slot is not behind a muxer.

  - Slots 2, 4-8 are dynamic and are matched based on `AAPL,slot-name` property with `Slot-N` value, where `N` is the slot number. All these slots are behind the muxer.

  Refer to the [support page](https://support.apple.com/HT210104) for more details on how `MacPro7,1` slots are configured.

- `5EDDA193-A070-416A-85EB-2A1181F45B18:SlotUtilPEXConf` User PCI expansion slot configuration for `MacPro7,1`. 8-byte sequence describing user PCI slot configuration.
