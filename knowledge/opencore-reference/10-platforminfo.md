<!-- Source: OpenCorePkg 1.0.9 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# PlatformInfo

Platform information consists of several identification fields generated or filled manually to be compatible with macOS services. The base part of the configuration may be obtained from [`AppleModels`](https://github.com/acidanthera/OpenCorePkg/blob/master/AppleModels), which itself generates a set of interfaces based on a database in [YAML](https://yaml.org/spec/1.2/spec.html) format. These fields are written to three destinations:

- [SMBIOS](https://www.dmtf.org/standards/smbios)

- [Data Hub](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Intel/Protocol/DataHub.h)

- NVRAM

Most of the fields specify the overrides in SMBIOS, and their field names conform to EDK2 [SmBios.h](https://github.com/acidanthera/audk/blob/master/MdePkg/Include/IndustryStandard/SmBios.h) header file. However, several important fields reside in Data Hub and NVRAM. Some of the values can be found in more than one field and/or destination, so there are two ways to control their update process: manual, where all the values are specified (the default), and semi-automatic, where (`Automatic`) only certain values are specified, and later used for system configuration.

The [dmidecode](http://www.nongnu.org/dmidecode) utility can be used to inspect SMBIOS contents and a version with macOS specific enhancements can be downloaded from [Acidanthera/dmidecode](https://github.com/acidanthera/dmidecode/releases).

## Properties

1.  `Automatic`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Generate PlatformInfo based on the `Generic` section instead of using values from the `DataHub`, `NVRAM`, and `SMBIOS` sections.

    Enabling this option is useful when `Generic` section is flexible enough:

    - When enabled `SMBIOS`, `DataHub`, and `PlatformNVRAM` data is unused.

    - When disabled `Generic` section is unused.

    **Warning**: Setting this option to `false` is strongly discouraged when intending to update platform information. A `false` setting is typically only valid for minor corrections to SMBIOS values on legacy Apple hardware. In all other cases, setting `Automatic` to `false` may lead to hard-to-debug errors resulting from inconsistent or invalid settings.

2.  `CustomMemory`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Use custom memory configuration defined in the `Memory` section. This completely replaces any existing memory configuration in SMBIOS, and is only active when `UpdateSMBIOS` is set to `true`.

3.  `DataHub`\
    **Type**: `plist dictionary`\
    **Description**: Update Data Hub fields in non-`Automatic` mode.

    *Note*: This section is ignored and may be removed when `Automatic` is `true`.

4.  `Generic`\
    **Type**: `plist dictionary`\
    **Description**: Update all fields in `Automatic` mode.

    *Note*: This section is ignored but may not be removed when `Automatic` is `false`.

5.  `Memory`\
    **Type**: `plist dictionary`\
    **Description**: Define custom memory configuration.

    *Note*: This section is ignored and may be removed when `CustomMemory` is `false`.

6.  `PlatformNVRAM`\
    **Type**: `plist dictionary`\
    **Description**: Update platform NVRAM fields in non-`Automatic` mode.

    *Note*: This section is ignored and may be removed when `Automatic` is `true`.

7.  `SMBIOS`\
    **Type**: `plist dictionary`\
    **Description**: Update SMBIOS fields in non-`Automatic` mode.

    *Note*: This section is ignored and may be removed when `Automatic` is `true`.

8.  `UpdateDataHub`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Update Data Hub fields. These fields are read from the `Generic` or `DataHub` sections depending on the setting of the `Automatic` property.

    *Note*: The implementation of the Data Hub protocol in EFI firmware on virtually all systems, including Apple hardware, means that existing Data Hub entries cannot be overridden. New entries are added to the end of the Data Hub instead, with macOS ignoring old entries. This can be worked around by replacing the Data Hub protocol using the `ProtocolOverrides` section. Refer to the `DataHub` protocol override description for details.

9.  `UpdateNVRAM`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Update NVRAM fields related to platform information.

    These fields are read from the `Generic` or `PlatformNVRAM` sections depending on the setting of the `Automatic` property. All the other fields are to be specified with the `NVRAM` section.

    If `UpdateNVRAM` is set to `false`, the aforementioned variables can be updated with the [`NVRAM`](#nvram) section. If `UpdateNVRAM` is set to `true`, the behaviour is undefined when any of the fields are present in the `NVRAM` section.

10. `UpdateSMBIOS`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Update SMBIOS fields. These fields are read from the `Generic` or `SMBIOS` sections depending on the setting of the `Automatic` property.

11. `UpdateSMBIOSMode`\
    **Type**: `plist string`\
    **Failsafe**: `Create`\
    **Description**: Update SMBIOS fields approach:

    - `TryOverwrite` — `Overwrite` if new size is \<= than the page-aligned original and there are no issues with legacy region unlock. `Create` otherwise. Has issues on some types of firmware.

    - `Create` — Replace the tables with newly allocated EfiReservedMemoryType at AllocateMaxAddress without any fallbacks.

    - `Overwrite` — Overwrite existing gEfiSmbiosTableGuid and gEfiSmbiosTable3Guid data if it fits new size. Abort with unspecified state otherwise.

    - `Custom` — Write SMBIOS tables (`gEfiSmbios(3)TableGuid`) to `gOcCustomSmbios(3)TableGuid` to workaround firmware overwriting SMBIOS contents at ExitBootServices. Otherwise equivalent to `Create`. Requires patching AppleSmbios.kext and AppleACPIPlatform.kext to read from another GUID: `"EB9D2D31"` - `"EB9D2D35"` (in ASCII), done automatically by `CustomSMBIOSGuid` quirk.

    *Note*: A side effect of using the `Custom` approach that it makes SMBIOS updates exclusive to macOS, avoiding a collision with existing Windows activation and custom OEM software but potentially obstructing the operation of Apple-specific tools.

12. `UseRawUuidEncoding`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Use raw encoding for SMBIOS UUIDs.

    Each UUID `AABBCCDD-EEFF-GGHH-IIJJ-KKLLMMNNOOPP` is essentially a hexadecimal 16-byte number. It can be encoded in two ways:

    - `Big Endian` — by writing all the bytes as they are without making any order changes (`{AA BB CC DD EE FF GG HH II JJ KK LL MM NN OO PP}`). This method is also known as [RFC 4122](https://tools.ietf.org/html/rfc4122) encoding or `Raw` encoding.

    - `Little Endian` — by interpreting the bytes as numbers and using Little Endian byte representation (`{DD CC BB AA FF EE HH GG II JJ KK LL MM NN OO PP}`).

    The SMBIOS specification did not explicitly specify the encoding format for the UUID up to SMBIOS 2.6, where it stated that `Little Endian` encoding shall be used. This led to the confusion in both firmware implementations and system software as different vendors used different encodings prior to that.

    - Apple uses the `Big Endian` format everywhere but it ignores SMBIOS UUID within macOS.

    - `dmidecode` uses the `Big Endian` format for SMBIOS 2.5.x or lower and the `Little Endian` format for 2.6 and newer. Acidanthera [dmidecode](https://github.com/acidanthera/dmidecode) prints all three.

    - Windows uses the `Little Endian` format everywhere, but this only affects the visual representation of the values.

    OpenCore always sets a recent SMBIOS version (currently 3.2) when generating the modified DMI tables. If `UseRawUuidEncoding` is enabled, the `Big Endian` format is used to store the `SystemUUID` data. Otherwise, the `Little Endian` format is used.

    *Note*: This preference does not affect UUIDs used in DataHub and NVRAM as they are not standardised and are added by Apple. Unlike SMBIOS, they are always stored in the `Big Endian` format.

## DataHub Properties

1.  `ARTFrequency`\
    **Type**: `plist integer`, 64-bit\
    **Failsafe**: `0` (Automatic)\
    **Description**: Sets `ARTFrequency` in `gEfiProcessorSubClassGuid`.

    This value contains CPU ART frequency, also known as crystal clock frequency. Its existence is exclusive to the Skylake generation and newer. The value is specified in Hz, and is normally 24 MHz for the client Intel segment, 25 MHz for the server Intel segment, and 19.2 MHz for Intel Atom CPUs. macOS till 10.15 inclusive assumes 24 MHz by default.

    *Note*: On Intel Skylake X ART frequency may be a little less (approx. 0.25%) than 24 or 25 MHz due to special EMI-reduction circuit as described in [Acidanthera Bugtracker](https://github.com/acidanthera/bugtracker/issues/448#issuecomment-524914166).

2.  `BoardProduct`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `board-id` in `gEfiMiscSubClassGuid`. The value found on Macs is equal to SMBIOS `BoardProduct` in ASCII.

3.  `BoardRevision`\
    **Type**: `plist data`, 1 byte\
    **Failsafe**: `0`\
    **Description**: Sets `board-rev` in `gEfiMiscSubClassGuid`. The value found on Macs seems to correspond to internal board revision (e.g. `01`).

4.  `ChassisType`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `chassis-type` in `gEfiMiscSubClassGuid`. Required for enclosure type identification in macOS 11+. Set to `Tower` and enclosure will be identified as a Tower, or to `Rack Mount` and enclosure will be identified as a Rack.

    *Note*: Should be used only with `MacPro7,1` SMBIOS.

5.  `DevicePathsSupported`\
    **Type**: `plist integer`, 32-bit\
    **Failsafe**: `0` (Not installed)\
    **Description**: Sets `DevicePathsSupported` in `gEfiMiscSubClassGuid`. Must be set to `1` for AppleACPIPlatform.kext to append SATA device paths to `Boot####` and `efi-boot-device-data` variables. Set to `1` on all modern Macs.

6.  `FSBFrequency`\
    **Type**: `plist integer`, 64-bit\
    **Failsafe**: `0` (Automatic)\
    **Description**: Sets `FSBFrequency` in `gEfiProcessorSubClassGuid`.

    Sets CPU FSB frequency. This value equals to CPU nominal frequency divided by CPU maximum bus ratio and is specified in Hz. Refer to `MSR_NEHALEM_PLATFORM_INFO` (`CEh`) MSR value to determine maximum bus ratio on modern Intel CPUs.

    *Note*: This value is not used on Skylake and newer but is still provided to follow suit.

7.  `InitialTSC`\
    **Type**: `plist integer`, 64-bit\
    **Failsafe**: `0`\
    **Description**: Sets `InitialTSC` in `gEfiProcessorSubClassGuid`. Sets initial TSC value, normally 0.

8.  `PlatformName`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `name` in `gEfiMiscSubClassGuid`. The value found on Macs is `platform` in ASCII.

9.  `SmcBranch`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `RBr` in `gEfiMiscSubClassGuid`. Custom property read by `VirtualSMC` or `FakeSMC` to generate SMC `RBr` key.

10. `SmcPlatform`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `RPlt` in `gEfiMiscSubClassGuid`. Custom property read by `VirtualSMC` or `FakeSMC` to generate SMC `RPlt` key.

11. `SmcRevision`\
    **Type**: `plist data`, 6 bytes\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `REV` in `gEfiMiscSubClassGuid`. Custom property read by `VirtualSMC` or `FakeSMC` to generate SMC `REV` key.

12. `StartupPowerEvents`\
    **Type**: `plist integer`, 64-bit\
    **Failsafe**: `0`\
    **Description**: Sets `StartupPowerEvents` in `gEfiMiscSubClassGuid`. The value found on Macs is power management state bitmask, normally 0. Known bits read by `X86PlatformPlugin.kext`:

    - `0x00000001` — Shutdown cause was a `PWROK` event (Same as `GEN_PMCON_2` bit 0)

    - `0x00000002` — Shutdown cause was a `SYS_PWROK` event (Same as `GEN_PMCON_2` bit 1)

    - `0x00000004` — Shutdown cause was a `THRMTRIP#` event (Same as `GEN_PMCON_2` bit 3)

    - `0x00000008` — Rebooted due to a SYS_RESET# event (Same as `GEN_PMCON_2` bit 4)

    - `0x00000010` — Power Failure (Same as `GEN_PMCON_3` bit 1 `PWR_FLR`)

    - `0x00000020` — Loss of RTC Well Power (Same as `GEN_PMCON_3` bit 2 `RTC_PWR_STS`)

    - `0x00000040` — General Reset Status (Same as `GEN_PMCON_3` bit 9 `GEN_RST_STS`)

    - `0xffffff80` — SUS Well Power Loss (Same as `GEN_PMCON_3` bit 14)

    - `0x00010000` — Wake cause was a ME Wake event (Same as PRSTS bit 0, `ME_WAKE_STS`)

    - `0x00020000` — Cold Reboot was ME Induced event (Same as `PRSTS` bit 1 `ME_HRST_COLD_STS`)

    - `0x00040000` — Warm Reboot was ME Induced event (Same as `PRSTS` bit 2 `ME_HRST_WARM_STS`)

    - `0x00080000` — Shutdown was ME Induced event (Same as `PRSTS` bit 3 `ME_HOST_PWRDN`)

    - `0x00100000` — Global reset ME Watchdog Timer event (Same as `PRSTS` bit 6)

    - `0x00200000` — Global reset PowerManagement Watchdog Timer event (Same as `PRSTS` bit 15)

13. `SystemProductName`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `Model` in `gEfiMiscSubClassGuid`. The value found on Macs is equal to SMBIOS `SystemProductName` in Unicode.

14. `SystemSerialNumber`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `SystemSerialNumber` in `gEfiMiscSubClassGuid`. The value found on Macs is equal to SMBIOS `SystemSerialNumber` in Unicode.

15. `SystemUUID`\
    **Type**: `plist string`, GUID\
    **Failsafe**: Empty (Not installed)\
    **Description**: Sets `system-id` in `gEfiMiscSubClassGuid`. The value found on Macs is equal to SMBIOS `SystemUUID` (with swapped byte order).

## Generic Properties

1.  `AdviseFeatures`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Updates `FirmwareFeatures` with supported bits.

    Added bits to `FirmwareFeatures`:

    - `FW_FEATURE_SUPPORTS_CSM_LEGACY_MODE` (`0x1`) - Without this bit, it is not possible to reboot to Windows installed on a drive with an EFI partition that is not the first partition on the disk.

    - `FW_FEATURE_SUPPORTS_UEFI_WINDOWS_BOOT` (`0x20000000`) - Without this bit, it is not possible to reboot to Windows installed on a drive with an EFI partition that is the first partition on the disk.

    - `FW_FEATURE_SUPPORTS_APFS` (`0x00080000`) - Without this bit, it is not possible to install macOS on an APFS disk.

    - `FW_FEATURE_SUPPORTS_LARGE_BASESYSTEM` (`0x800000000`) - Without this bit, it is not possible to install macOS versions with large BaseSystem images, such as macOS 12.

    *Note*: On most newer firmwares these bits are already set, the option may be necessary when "upgrading" the firmware with new features.

2.  `DeviceColors`\
    **Type**: `plist multidata`, 3 bytes\
    **Failsafe**: Empty\
    **Description**: Specifies icon in “About This Mac” in macOS 13+.

    *Note 1*: Values are in BGR format.

    *Note 2*: This will only work with:

    - MacBook models from 2015+

    - MacBook Pro models from 2016+

    - MacBook Air models from 2018+

    - Mac Pro 2019

    Possible values:

    - `DF E1 E1` — Silver or Tower for `MacPro7,1`

    - `A0 9D 9D` — Space Gray

    - `9F 9E 9B` — Space Gray v2 (probably used in some MacBook 12" models)

    - `BF D7 EB` — Gold

    - `9A B4 D9` — Gold v2 (used in MacBook 12" and MacBook Air manufactured in 2018+)

    - `C3 C9 E8` — Rose Gold

    - `E0 E2 E2` — Rack for `MacPro7,1`

    If empty, the value is chosen automatically: Silver for `MacBook8,1+, MacBookAir8,1+, MacBookPro13,1+, MacPro7,1` and Rack for `MacPro7,1` if `ChassisType` is Rack, for other models nothing is set.

    *Note 3*: Values were extracted from `/System/Library/Displays/Contents/Resources/Overrides/Icons.plist`

3.  `MLB`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified or not installed)\
    **Description**: Refer to SMBIOS `BoardSerialNumber`.

    Specify special string value `OEM` to extract current value from NVRAM (`MLB` variable) or SMBIOS and use it throughout the sections. This feature can only be used on Mac-compatible firmware.

4.  `MaxBIOSVersion`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Sets `BIOSVersion` to `9999.999.999.999.999`, recommended for legacy Macs when using `Automatic` PlatformInfo, to avoid BIOS updates in unofficially supported macOS versions.

5.  `ProcessorType`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Automatic)\
    **Description**: Refer to SMBIOS `ProcessorType`.

6.  `ROM`\
    **Type**: `plist multidata`, 6 bytes\
    **Failsafe**: Empty (OEM specified or not installed)\
    **Description**: Refer to `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:ROM`.

    Specify special string value `OEM` to extract current value from NVRAM (`ROM` variable) and use it throughout the sections. This feature can only be used on Mac-compatible firmware.

7.  `SpoofVendor`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Sets SMBIOS vendor fields to `Acidanthera`.

    It can be dangerous to use “Apple” in SMBIOS vendor fields for reasons outlined in the `SystemManufacturer` description. However, certain firmware may not provide valid values otherwise, which could obstruct the operation of some software.

8.  `SystemMemoryStatus`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Indicates whether system memory is upgradable in `PlatformFeature`. This controls the visibility of the Memory tab in “About This Mac”.

    Valid values:

    - `Auto` — use the original `PlatformFeature` value.

    - `Upgradable` — explicitly unset `PT_FEATURE_HAS_SOLDERED_SYSTEM_MEMORY` (`0x2`) in `PlatformFeature`.

    - `Soldered` — explicitly set `PT_FEATURE_HAS_SOLDERED_SYSTEM_MEMORY` (`0x2`) in `PlatformFeature`.

    *Note*: On certain Mac models, such as the `MacBookPro10,x` and any `MacBookAir`, SPMemoryReporter.spreporter will ignore `PT_FEATURE_HAS_SOLDERED_SYSTEM_MEMORY` and assume that system memory is non-upgradable.

9.  `SystemProductName`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified or not installed)\
    **Description**: Refer to SMBIOS `SystemProductName`.

    This value may also contain the value of the DataHub `chassis-type` property in short form, for example: `MacPro7,1@tower` — equivalent to `Tower` or `MacPro7,1@rack` — equivalent to `Rack Mount`

    *Note 1*: If used with `MacPro7,1` without `@` in automatic mode, it will be interpreted as a tower. *Note 2*: Value after `@` will be ignored in Custom mode.

10. `SystemSerialNumber`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified or not installed)\
    **Description**: Refer to SMBIOS `SystemSerialNumber`.

    Specify special string value `OEM` to extract current value from NVRAM (`SSN` variable) or SMBIOS and use it throughout the sections. This feature can only be used on Mac-compatible firmware.

11. `SystemUUID`\
    **Type**: `plist string`, GUID\
    **Failsafe**: Empty (OEM specified or not installed)\
    **Description**: Refer to SMBIOS `SystemUUID`.

    Specify special string value `OEM` to extract current value from NVRAM (`system-id` variable) or SMBIOS and use it throughout the sections. Since not every firmware implementation has valid (and unique) values, this feature is not applicable to some setups, and may provide unexpected results. It is highly recommended to specify the UUID explicitly. Refer to `UseRawUuidEncoding` to determine how SMBIOS value is parsed.

## Memory Properties

1.  `DataWidth`\
    **Type**: `plist integer`, 16-bit\
    **Failsafe**: `0xFFFF` (unknown)\
    **SMBIOS**: Memory Device (Type 17) — Data Width\
    **Description**: Specifies the data width, in bits, of the memory. A `DataWidth` of `0` and a `TotalWidth` of `8` indicates that the device is being used solely to provide 8 error-correction bits.

2.  `Devices`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Specifies the custom memory devices to be added.

    To be filled with `plist dictionary` values, describing each memory device. Refer to the [Memory Devices Properties](#platforminfomemorydevice) section below. This should include all memory slots, even if unpopulated.

3.  `ErrorCorrection`\
    **Type**: `plist integer`, 8-bit\
    **Failsafe**: `0x03`\
    **SMBIOS**: Physical Memory Array (Type 16) — Memory Error Correction\
    **Description**: Specifies the primary hardware error correction or detection method supported by the memory.

    - `0x01` — Other

    - `0x02` — Unknown

    - `0x03` — None

    - `0x04` — Parity

    - `0x05` — Single-bit ECC

    - `0x06` — Multi-bit ECC

    - `0x07` — CRC

4.  `FormFactor`\
    **Type**: `plist integer`, 8-bit\
    **Failsafe**: `0x02`\
    **SMBIOS**: Memory Device (Type 17) — Form Factor\
    **Description**: Specifies the form factor of the memory. On Macs, this should typically be DIMM or SODIMM. Commonly used form factors are listed below.

    When `CustomMemory` is `false`, this value is automatically set based on Mac product name.

    When `Automatic` is `true`, the original value from the the corresponding Mac model will be set if available. Otherwise, the value from `OcMacInfoLib` will be set. When `Automatic` is `false`, a user-specified value will be set if available. Otherwise, the original value from the firmware will be set. If no value is provided, the failsafe value will be set.

    - `0x01` — Other

    - `0x02` — Unknown

    - `0x09` — DIMM

    - `0x0D` — SODIMM

    - `0x0F` — FB-DIMM

5.  `MaxCapacity`\
    **Type**: `plist integer`, 64-bit\
    **Failsafe**: `0`\
    **SMBIOS**: Physical Memory Array (Type 16) — Maximum Capacity\
    **Description**: Specifies the maximum amount of memory, in bytes, supported by the system.

6.  `TotalWidth`\
    **Type**: `plist integer`, 16-bit\
    **Failsafe**: `0xFFFF` (unknown)\
    **SMBIOS**: Memory Device (Type 17) — Total Width\
    **Description**: Specifies the total width, in bits, of the memory, including any check or error-correction bits. If there are no error-correction bits, this value should be equal to `DataWidth`.

7.  `Type`\
    **Type**: `plist integer`, 8-bit\
    **Failsafe**: `0x02`\
    **SMBIOS**: Memory Device (Type 17) — Memory Type\
    **Description**: Specifies the memory type. Commonly used types are listed below.

    - `0x01` — Other

    - `0x02` — Unknown

    - `0x0F` — SDRAM

    - `0x12` — DDR

    - `0x13` — DDR2

    - `0x14` — DDR2 FB-DIMM

    - `0x18` — DDR3

    - `0x1A` — DDR4

    - `0x1B` — LPDDR

    - `0x1C` — LPDDR2

    - `0x1D` — LPDDR3

    - `0x1E` — LPDDR4

8.  `TypeDetail`\
    **Type**: `plist integer`, 16-bit\
    **Failsafe**: `0x4`\
    **SMBIOS**: Memory Device (Type 17) — Type Detail\
    **Description**: Specifies additional memory type information.

    - `Bit 0` — Reserved, set to 0

    - `Bit 1` — Other

    - `Bit 2` — Unknown

    - `Bit 7` — Synchronous

    - `Bit 13` — Registered (buffered)

    - `Bit 14` — Unbuffered (unregistered)

### Memory Device Properties

1.  `AssetTag`\
    **Type**: `plist string`\
    **Failsafe**: `Unknown`\
    **SMBIOS**: Memory Device (Type 17) — Asset Tag\
    **Description**: Specifies the asset tag of this memory device.

2.  `BankLocator`\
    **Type**: `plist string`\
    **Failsafe**: `Unknown`\
    **SMBIOS**: Memory Device (Type 17) — Bank Locator\
    **Description**: Specifies the physically labeled bank where the memory device is located.

3.  `DeviceLocator`\
    **Type**: `plist string`\
    **Failsafe**: `Unknown`\
    **SMBIOS**: Memory Device (Type 17) — Device Locator\
    **Description**: Specifies the physically-labeled socket or board position where the memory device is located.

4.  `Manufacturer`\
    **Type**: `plist string`\
    **Failsafe**: `Unknown`\
    **SMBIOS**: Memory Device (Type 17) — Manufacturer\
    **Description**: Specifies the manufacturer of this memory device.

    For empty slot this must be set to `NO DIMM` for macOS System Profiler to correctly display memory slots on certain Mac models, e.g. `MacPro7,1`. `MacPro7,1` imposes additional requirements on the memory layout:

    - The amount of installed sticks must one of the following: 4, 6, 8, 10, 12. Using any different value will cause an error in the System Profiler.

    - The amount of memory slots must equal to 12. Using any different value will cause an error in the System Profiler.

    - Memory sticks must be installed in dedicated memory slots as explained on the [support page](https://support.apple.com/HT210103). SMBIOS memory devices are mapped to the following slots: `8, 7, 10, 9, 12, 11, 5, 6, 3, 4, 1, 2`.

5.  `PartNumber`\
    **Type**: `plist string`\
    **Failsafe**: `Unknown`\
    **SMBIOS**: Memory Device (Type 17) — Part Number\
    **Description**: Specifies the part number of this memory device.

6.  `SerialNumber`\
    **Type**: `plist string`\
    **Failsafe**: `Unknown`\
    **SMBIOS**: Memory Device (Type 17) — Serial Number\
    **Description**: Specifies the serial number of this memory device.

7.  `Size`\
    **Type**: `plist integer`, 32-bit\
    **Failsafe**: `0`\
    **SMBIOS**: Memory Device (Type 17) — Size\
    **Description**: Specifies the size of the memory device, in megabytes. `0` indicates this slot is not populated.

8.  `Speed`\
    **Type**: `plist integer`, 16-bit\
    **Failsafe**: `0`\
    **SMBIOS**: Memory Device (Type 17) — Speed\
    **Description**: Specifies the maximum capable speed of the device, in megatransfers per second (MT/s). `0` indicates an unknown speed.

## PlatformNVRAM Properties

1.  `BID`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Specifies the value of NVRAM variable `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:HW_BID`.

2.  `FirmwareFeatures`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: Empty (Not installed)\
    **Description**: This variable comes in pair with `FirmwareFeaturesMask`. Specifies the values of NVRAM variables:

    - `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:FirmwareFeatures`

    - `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:ExtendedFirmwareFeatures`

3.  `FirmwareFeaturesMask`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: Empty (Not installed)\
    **Description**: This variable comes in pair with `FirmwareFeatures`. Specifies the values of NVRAM variables:

    - `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:FirmwareFeaturesMask`

    - `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:ExtendedFirmwareFeaturesMask`

4.  `MLB`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Specifies the values of NVRAM variables `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:HW_MLB` and `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:MLB`.

5.  `ROM`\
    **Type**: `plist data`, 6 bytes\
    **Failsafe**: Empty (Not installed)\
    **Description**: Specifies the values of NVRAM variables `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:HW_ROM` and `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:ROM`.

6.  `SystemSerialNumber`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Specifies the values of NVRAM variables `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:HW_SSN` and `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:SSN`.

7.  `SystemUUID`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Not installed)\
    **Description**: Specifies the value of NVRAM variable `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:system-id` for boot services only. The value found on Macs is equal to SMBIOS `SystemUUID`.

## SMBIOS Properties

1.  `BIOSReleaseDate`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: BIOS Information (Type 0) — BIOS Release Date\
    **Description**: Firmware release date. Similar to `BIOSVersion`. May look like `12/08/2017`.

2.  `BIOSVendor`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: BIOS Information (Type 0) — Vendor\
    **Description**: BIOS Vendor. All rules of `SystemManufacturer` do apply.

3.  `BIOSVersion`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: BIOS Information (Type 0) — BIOS Version\
    **Description**: Firmware version. This value gets updated and takes part in update delivery configuration and macOS version compatibility. This value could look like `MM71.88Z.0234.B00.1809171422` in older firmware and is described in [BiosId.h](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/Guid/BiosId.h). In newer firmware, it should look like `236.0.0.0.0` or `220.230.16.0.0 (iBridge: 16.16.2542.0.0,0)`. iBridge version is read from `BridgeOSVersion` variable, and is only present on macs with T2.

        Apple ROM Version
         BIOS ID:      MBP151.88Z.F000.B00.1811142212
         Model:        MBP151
         EFI Version:  220.230.16.0.0
         Built by:     root@quinoa
         Date:         Wed Nov 14 22:12:53 2018
         Revision:     220.230.16 (B&I)
         ROM Version:  F000_B00
         Build Type:   Official Build, RELEASE
         Compiler:     Apple LLVM version 10.0.0 (clang-1000.2.42)
         UUID:         E5D1475B-29FF-32BA-8552-682622BA42E1
         UUID:         151B0907-10F9-3271-87CD-4BF5DBECACF5

4.  `BoardAssetTag`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: Baseboard (or Module) Information (Type 2) — Asset Tag\
    **Description**: Asset tag number. Varies, may be empty or `Type2 - Board Asset Tag`.

5.  `BoardLocationInChassis`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: Baseboard (or Module) Information (Type 2) — Location in Chassis\
    **Description**: Varies, may be empty or `Part Component`.

6.  `BoardManufacturer`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: Baseboard (or Module) Information (Type 2) - Manufacturer\
    **Description**: Board manufacturer. All rules of `SystemManufacturer` do apply.

7.  `BoardProduct`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: Baseboard (or Module) Information (Type 2) - Product\
    **Description**: Mac Board ID (`board-id`). May look like `Mac-7BA5B2D9E42DDD94` or `Mac-F221BEC8` in older models.

8.  `BoardSerialNumber`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: Baseboard (or Module) Information (Type 2) — Serial Number\
    **Description**: Board serial number in defined format. Known formats are described in [macserial](https://github.com/acidanthera/macserial/blob/master/FORMAT.md).

9.  `BoardType`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (OEM specified)\
    **SMBIOS**: Baseboard (or Module) Information (Type 2) — Board Type\
    **Description**: Either `0xA` (Motherboard (includes processor, memory, and I/O) or `0xB` (Processor/Memory Module). Refer to Table 15 – Baseboard: Board Type for details.

10. `BoardVersion`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: Baseboard (or Module) Information (Type 2) - Version\
    **Description**: Board version number. Varies, may match `SystemProductName` or `SystemProductVersion`.

11. `ChassisAssetTag`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Enclosure or Chassis (Type 3) — Asset Tag Number\
    **Description**: Chassis type name. Varies, could be empty or `MacBook-Aluminum`.

12. `ChassisManufacturer`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Enclosure or Chassis (Type 3) — Manufacturer\
    **Description**: Board manufacturer. All rules of `SystemManufacturer` do apply.

13. `ChassisSerialNumber`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Enclosure or Chassis (Type 3) — Version\
    **Description**: Should match `SystemSerialNumber`.

14. `ChassisType`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (OEM specified)\
    **SMBIOS**: System Enclosure or Chassis (Type 3) — Type\
    **Description**: Chassis type. Refer to Table 17 — System Enclosure or Chassis Types for details.

15. `ChassisVersion`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Enclosure or Chassis (Type 3) — Version\
    **Description**: Should match `BoardProduct`.

16. `FirmwareFeatures`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: `0` (OEM specified on Apple hardware, 0 otherwise)\
    **SMBIOS**: `APPLE_SMBIOS_TABLE_TYPE128` - `FirmwareFeatures` and `ExtendedFirmwareFeatures`\
    **Description**: 64-bit firmware features bitmask. Refer to [AppleFeatures.h](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/IndustryStandard/AppleFeatures.h) for details. Lower 32 bits match `FirmwareFeatures`. Upper 64 bits match `ExtendedFirmwareFeatures`.

17. `FirmwareFeaturesMask`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: `0` (OEM specified on Apple hardware, 0 otherwise)\
    **SMBIOS**: `APPLE_SMBIOS_TABLE_TYPE128` - `FirmwareFeaturesMask` and `ExtendedFirmwareFeaturesMask`\
    **Description**: Supported bits of extended firmware features bitmask. Refer to [AppleFeatures.h](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/IndustryStandard/AppleFeatures.h) for details. Lower 32 bits match `FirmwareFeaturesMask`. Upper 64 bits match `ExtendedFirmwareFeaturesMask`.

18. `PlatformFeature`\
    **Type**: `plist integer`, 32-bit\
    **Failsafe**: `0xFFFFFFFF` (OEM specified on Apple hardware, do not provide the table otherwise)\
    **SMBIOS**: `APPLE_SMBIOS_TABLE_TYPE133` - `PlatformFeature`\
    **Description**: Platform features bitmask (Missing on older Macs). Refer to [AppleFeatures.h](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/IndustryStandard/AppleFeatures.h) for details.

19. `ProcessorType`\
    **Type**: `plist integer`, 16-bit\
    **Failsafe**: `0` (Automatic)\
    **SMBIOS**: `APPLE_SMBIOS_TABLE_TYPE131` - `ProcessorType`\
    **Description**: Combined of Processor Major and Minor types.

    Automatic value generation attempts to provide the most accurate value for the currently installed CPU. When this fails, please raise an [issue](https://github.com/acidanthera/bugtracker/issues) and provide `sysctl machdep.cpu` and [`dmidecode`](https://github.com/acidanthera/dmidecode) output. For a full list of available values and their limitations (the value will only apply if the CPU core count matches), refer to the Apple SMBIOS definitions header [here](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/IndustryStandard/AppleSmBios.h).

20. `SmcVersion`\
    **Type**: `plist data`, 16 bytes\
    **Failsafe**: All zero (OEM specified on Apple hardware, do not provide the table otherwise)\
    **SMBIOS**: `APPLE_SMBIOS_TABLE_TYPE134` - `Version`\
    **Description**: ASCII string containing SMC version in upper case. Missing on T2 based Macs.

21. `SystemFamily`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Information (Type 1) — Family\
    **Description**: Family name. May look like `iMac Pro`.

22. `SystemManufacturer`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Information (Type 1) — Manufacturer\
    **Description**: OEM manufacturer of the particular board. Use failsafe unless strictly required. Do not override to contain `Apple Inc.` on non-Apple hardware, as this confuses numerous services present in the operating system, such as firmware updates, eficheck, as well as kernel extensions developed in Acidanthera, such as Lilu and its plugins. In addition it will also make some operating systems such as Linux unbootable.

23. `SystemProductName`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Information (Type 1), Product Name\
    **Description**: Preferred Mac model used to mark the device as supported by the operating system. This value must be specified by any configuration for later automatic generation of the related values in this and other SMBIOS tables and related configuration parameters. If `SystemProductName` is not compatible with the target operating system, `-no_compat_check` boot argument may be used as an override.

    *Note*: If `SystemProductName` is unknown, and related fields are unspecified, default values should be assumed as being set to `MacPro6,1` data. The list of known products can be found in `AppleModels`.

24. `SystemSKUNumber`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Information (Type 1) — SKU Number\
    **Description**: Mac Board ID (`board-id`). May look like `Mac-7BA5B2D9E42DDD94` or `Mac-F221BEC8` in older models. Sometimes it can be just empty.

25. `SystemSerialNumber`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Information (Type 1) — Serial Number\
    **Description**: Product serial number in defined format. Known formats are described in [macserial](https://github.com/acidanthera/OpenCorePkg/blob/master/Utilities/macserial/FORMAT.md).

26. `SystemUUID`\
    **Type**: `plist string`, GUID\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Information (Type 1) — UUID\
    **Description**: A UUID is an identifier that is designed to be unique across both time and space. It requires no central registration process.

27. `SystemVersion`\
    **Type**: `plist string`\
    **Failsafe**: Empty (OEM specified)\
    **SMBIOS**: System Information (Type 1) — Version\
    **Description**: Product iteration version number. May look like `1.1`.
