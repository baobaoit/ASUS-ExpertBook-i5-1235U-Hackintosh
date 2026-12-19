<!-- Source: OpenCorePkg 1.0.8 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# ACPI

## Introduction

ACPI (Advanced Configuration and Power Interface) is an open standard to discover and configure computer hardware. The [ACPI specification](https://uefi.org/specifications) defines standard tables (e.g. `DSDT`, `SSDT`, `FACS`, `DMAR`) and various methods (e.g. `_DSM`, `_PRW`) for implementation. Modern hardware needs few changes to maintain ACPI compatibility and some options for such changes are provided as part of OpenCore.

To compile and disassemble ACPI tables, the [iASL compiler](https://github.com/acpica/acpica) developed by [ACPICA](https://www.acpica.org) can be used. A GUI front-end to iASL compiler can be downloaded from [Acidanthera/MaciASL](https://github.com/acidanthera/MaciASL/releases).

ACPI changes apply globally (to every operating system) with the following effective order:

- `Delete` is processed.

- `Quirks` are processed.

- `Patch` is processed.

- `Add` is processed.

*Note*: `RebaseRegions` and `SyncTableIds` quirks are special and are processed after all other ACPI changes since they can only be applied on the final ACPI configuration including all the patches and added tables.

Applying the changes globally resolves the problems of incorrect operating system detection (consistent with the ACPI specification, not possible before the operating system boots), operating system chainloading, and difficult ACPI debugging. Hence, more attention may be required when writing changes to `_OSI`.

Applying the patches early makes it possible to write so called “proxy” patches, where the original method is patched in the original table and is implemented in the patched table.

There are several sources of ACPI tables and workarounds. Commonly used ACPI tables are provided with OpenCore, VirtualSMC, VoodooPS2, and WhateverGreen releases. Besides those, several third-party instructions may be found on the AppleLife [Laboratory](https://applelife.ru/forums/xakintosh.67) and [DSDT](https://applelife.ru/forums/dsdt.129) subforums (e.g. [Battery register splitting](https://applelife.ru/posts/498967) guide). A slightly more user-friendly explanation of some tables included with OpenCore can also be found in [Dortania](https://dortania.github.io)’s [Getting started with ACPI](https://dortania.github.io/Getting-Started-With-ACPI) guide. For more exotic cases, there are several alternatives such as [daliansky](https://github.com/daliansky)’s [ACPI sample collection](https://github.com/daliansky/OC-little) ([English Translation by 5T33Z0 et al](https://github.com/5T33Z0/OC-Little-Translated)). Please note however, that suggested solutions from third parties may be outdated or may contain errors.

## Properties

1.  `Add`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Load selected tables from the `OC/ACPI` directory.

    To be filled with `plist dict` values, describing each add entry. Refer to the [Add Properties](#acpipropsadd) section below for details.

2.  `Delete`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Remove selected tables from the ACPI stack.

    To be filled with `plist dict` values, describing each delete entry. Refer to the [Delete Properties](#acpipropsdelete) section below for details.

3.  `Patch`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Perform binary patches in ACPI tables before table addition or removal.

    To be filled with `plist dictionary` values describing each patch entry. Refer to the [Patch Properties](#acpipropspatch) section below for details.

4.  `Quirks`\
    **Type**: `plist dict`\
    **Description**: Apply individual ACPI quirks described in the [Quirks Properties](#acpipropsquirks) section below.

## Add Properties

1.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

2.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to add this ACPI table.

3.  `Path`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: File paths meant to be loaded as ACPI tables. Example values include `DSDT.aml`, `SubDir/SSDT-8.aml`, `SSDT-USBX.aml`, etc.

    The ACPI table load order follows the item order in the array. ACPI tables are loaded from the `OC/ACPI` directory.

    **Note**: All tables apart from tables with a `DSDT` table identifier (determined by parsing data, not by filename) insert new tables into the ACPI stack. `DSDT` tables perform a replacement of DSDT tables instead.

## Delete Properties

1.  `All`\
    **Type**: `plist boolean`\
    **Failsafe**: `false` (Only delete the first matched table)\
    **Description**: Set to `true` to delete all ACPI tables matching the condition.

2.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

3.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to remove this ACPI table.

4.  `OemTableId`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: All zero (Match any table OEM ID)\
    **Description**: Match table OEM ID equal to this value.

5.  `TableLength`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Match any table size)\
    **Description**: Match table size equal to this value.

6.  `TableSignature`\
    **Type**: `plist data`, 4 bytes\
    **Failsafe**: All zero (Match any table signature)\
    **Description**: Match table signature equal to this value.

    *Note*: Do not use table signatures when the sequence must be replaced in multiple places. This is particularly relevant when performing different types of renames.

## Patch Properties

1.  `Base`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Selects ACPI path base for patch lookup (or immediate replacement) by obtaining the offset to the provided path.

    Only fully-qualified absolute paths are supported (e.g. `\_SB.PCI0.LPCB.HPET`). Currently supported object types are: `Device`, `Field`, `Method`.

    *Note*: Use with care, not all OEM tables can be parsed. Use `ACPIe` utility to debug. `ACPIe` compiled with `DEBUG=1 make` command produces helpful ACPI lookup tracing.

2.  `BaseSkip`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Do not skip any occurrences)\
    **Description**: Number of found `Base` occurrences to skip before finds and replacements are applied.

3.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

4.  `Count`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Apply patch to all occurrences found)\
    **Description**: Number of occurrences to patch.

5.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to apply this ACPI patch.

6.  `Find`\
    **Type**: `plist data`\
    **Failsafe**: Empty\
    **Description**: Data to find. Must be equal to `Replace` in size if set.

    *Note*: Can be empty, when `Base` is specified, immediate replacement after `Base` lookup happens in this case.

7.  `Limit`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Search entire ACPI table)\
    **Description**: Maximum number of bytes to search for.

8.  `Mask`\
    **Type**: `plist data`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Data bitwise mask used during find comparison. Allows fuzzy search by ignoring not masked (set to zero) bits. Must be equal to `Replace` in size if set.

9.  `OemTableId`\
    **Type**: `plist data`, 8 bytes\
    **Failsafe**: All zero (Match any table OEM ID)\
    **Description**: Match table OEM ID equal to this value.

10. `Replace`\
    **Type**: `plist data`\
    **Failsafe**: Empty\
    **Description**: Replacement data of one or more bytes.

11. `ReplaceMask`\
    **Type**: `plist data`\
    **Failsafe**: Empty (Ignored)\
    **Description**: Data bitwise mask used during replacement. Allows fuzzy replacement by updating masked (set to non-zero) bits. Must be equal to `Replace` in size if set.

12. `Skip`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Do not skip any occurrences)\
    **Description**: Number of found occurrences to skip before replacements are applied.

13. `TableLength`\
    **Type**: `plist integer`\
    **Failsafe**: `0` (Match any table size)\
    **Description**: Match table size equal to this value.

14. `TableSignature`\
    **Type**: `plist data`, 4 bytes\
    **Failsafe**: All zero (Match any table signature)\
    **Description**: Match table signature equal to this value.

In most cases, ACPI patches are not useful and are harmful:

- Avoid renaming devices with ACPI patches. This may fail or perform improper renaming of unrelated devices (e.g. `EC` and `EC0`), be unnecessary, or even fail to rename devices in certain tables. For ACPI consistency it is much safer to rename devices at the I/O Registry level, as done by [WhateverGreen](https://github.com/acidanthera/WhateverGreen).

- Avoid patching `_OSI` to support a higher feature set level whenever possible. While this enables a number of workarounds on APTIO firmware, it typically results in a need for additional patches. These are not usually needed on modern firmware and smaller patches work well on firmware that does. However, laptop vendors often rely on this method to determine the availability of functions such as modern I2C input support, thermal adjustment and custom feature additions.

- Avoid patching embedded controller event `_Qxx` just to enable brightness keys. The conventional process to find these keys typically involves significant modifications to DSDT and SSDT files and in addition, the debug kext is not stable on newer systems. Please use the built-in brightness key discovery in [BrightnessKeys](https://github.com/acidanthera/BrightnessKeys) instead.

- Avoid making ad hoc changes such as renaming `_PRW` or `_DSM` whenever possible.

Some cases where patching is actually useful include:

- Refreshing `HPET` (or another device) method header to avoid compatibility checks by `_OSI` on legacy hardware. `_STA` method with `if ((OSFL () == Zero)) { If (HPTE) ... Return (Zero)` content may be forced to always return 0xF by replacing `A0 10 93 4F 53 46 4C 00` with `A4 0A 0F A3 A3 A3 A3 A3`.

- To provide a custom method implementation within an SSDT, to inject shutdown fixes on certain computers for instance, the original method can be replaced with a dummy name by patching `_PTS` with `ZPTS` and adding a callback to the original method.

The Tianocore [AcpiAml.h](https://github.com/acidanthera/audk/blob/master/MdePkg/Include/IndustryStandard/AcpiAml.h) source file may help with better understanding ACPI opcodes.

*Note*: Patches of different `Find` and `Replace` lengths are unsupported as they may corrupt ACPI tables and make the system unstable due to area relocation. If such changes are needed, the utilisation of “proxy” patching or the padding of `NOP` to the remaining area could be considered.

## Quirks Properties

1.  `FadtEnableReset`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Provide reset register and flag in FADT table to enable reboot and shutdown.

    Mainly required on legacy hardware and a few newer laptops. Can also fix power-button shortcuts. Not recommended unless required.

2.  `NormalizeHeaders`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Cleanup ACPI header fields to workaround macOS ACPI implementation flaws that result in boot crashes. Reference: [Debugging AppleACPIPlatform on 10.13](https://alextjam.es/debugging-appleacpiplatform/) by Alex James (also known as theracermaster). The issue was fixed in macOS Mojave (10.14).

3.  `RebaseRegions`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Attempt to heuristically relocate ACPI memory regions. Not recommended.

    ACPI tables are often generated dynamically by the underlying firmware implementation. Among the position-independent code, ACPI tables may contain the physical addresses of MMIO areas used for device configuration, typically grouped by region (e.g. `OperationRegion`). Changing firmware settings or hardware configuration, upgrading or patching the firmware inevitably leads to changes in dynamically generated ACPI code, which sometimes results in the shift of the addresses in the aforementioned `OperationRegion` constructions.

    For this reason, the application of modifications to ACPI tables is extremely risky. The best approach is to make as few changes as possible to ACPI tables and to avoid replacing any tables, particularly DSDT tables. When this cannot be avoided, ensure that any custom DSDT tables are based on the most recent DSDT tables or attempt to remove reads and writes for the affected areas.

    When nothing else helps, this option could be tried to avoid stalls at `PCI Configuration Begin` phase of macOS booting by attempting to fix the ACPI addresses. It is not a magic bullet however, and only works with the most typical cases. Do not use unless absolutely required as it can have the opposite effect on certain platforms and result in boot failures.

4.  `ResetHwSig`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Reset `FACS` table `HardwareSignature` value to `0`.

    This works around firmware that fail to maintain hardware signature across the reboots and cause issues with waking from hibernation.

5.  `ResetLogoStatus`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Reset `BGRT` table `Displayed` status field to `false`.

    This works around firmware that provide a `BGRT` table but fail to handle screen updates afterwards.

6.  `SyncTableIds`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Sync table identifiers with the `SLIC` table.

    This works around patched tables becoming incompatible with the `SLIC` table causing licensing issues in older Windows operating systems.
