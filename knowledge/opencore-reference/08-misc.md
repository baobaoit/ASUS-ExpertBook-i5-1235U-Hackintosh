<!-- Source: OpenCorePkg 1.0.9 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# Misc

## Introduction

This section contains miscellaneous configuration options affecting OpenCore operating system loading behaviour in addition to other options that do not readily fit into other sections.

OpenCore broadly follows the “bless” model, also known as the “Apple Boot Policy”. The primary purpose of the “bless” model is to allow embedding boot options within the file system (and be accessible through a specialised driver) as well as supporting a broader range of predefined boot paths as compared to the removable media list set out in the UEFI specification.

Partitions can only booted by OpenCore when they meet the requirements of a predefined `Scan policy`. This policy sets out which specific file systems a partition must have, and which specific device types a partition must be located on, to be made available by OpenCore as a boot option. Refer to the `ScanPolicy` property for details.

The scan process starts with enumerating all available partitions, filtered based on the `Scan policy`. Each partition may generate multiple primary and alternate options. Primary options represent operating systems installed on the media, while alternate options represent recovery options for the operating systems on the media.

- Alternate options may exist without primary options and vice versa.

- Options may not necessarily represent operating systems on the same partition.

- Each primary and alternate option can be an auxiliary option or not.

  - Refer to the `HideAuxiliary` section for details.

### Boot Algorithm

The algorithm to determine boot options behaves as follows:

1.  Obtain all available partition handles filtered based on the `Scan policy` (and driver availability).

2.  Obtain all available boot options from the `BootOrder` UEFI variable.

3.  For each boot option found:

    - Retrieve the device path of the boot option.

    - Perform fixups (e.g. NVMe subtype correction) and expansion (e.g. for Boot Camp) of the device path.

    - On failure, if it is an OpenCore custom entry device path, pre-construct the corresponding custom entry and succeed.

    - Obtain the device handle by locating the device path of the resulting device path (ignore it on failure).

    - Locate the device handle in the list of partition handles (ignore it if missing).

    - For disk device paths (not specifying a bootloader), execute “bless” (may return \> 1 entry).

    - For file device paths, check for presence on the file system directly.

    - Exclude entries if there is a `.contentVisibility` file at a relevant location (see below) with `Disabled` contents (ASCII) (and if the current `InstanceIentifier` matches an `Instance-List` if present, see below).

    - Mark device handle as *used* in the list of partition handles if any.

    - Register the resulting entries as primary options and determine their types.\
      The option will become auxiliary for some types (e.g. Apple HFS recovery) or if its `.contentVisibility` file contains `Auxiliary` (and if the current `InstanceIentifier` matches an `Instance-List` if present, see below).

4.  For each partition handle:

    - If the partition handle is marked as *unused*, execute “bless” primary option list retrieval.\
      In case a `BlessOverride` list is set, both standard and custom “bless” paths will be found.

    - On the OpenCore boot partition, exclude OpenCore bootstrap files using header checks.

    - Register the resulting entries as primary options and determine their types if found.\
      The option will become auxiliary for some types (e.g. Apple HFS recovery).

    - If a partition already has any primary options of the “Apple Recovery” type, proceed to the next handle.

    - Lookup alternate entries by “bless” recovery option list retrieval and predefined paths.

    - Register the resulting entries as alternate auxiliary options and determine their types if found.

5.  Custom entries and tools, except such pre-constructed previously, are added as primary options without any checks with respect to `Auxiliary`.

6.  System entries, such as `Reset NVRAM`, are added as primary auxiliary options.

A `.contentVisibility` file may be placed next to the bootloader (such as `boot.efi`), or in the boot folder (for DMG folder based boot items). Example locations, as seen from within macOS, are:

- `/System/Volumes/Preboot/{GUID}/System/Library/CoreServices/.contentVisibility`

- `/Volumes/{ESP}/EFI/BOOT/.contentVisibility`

In addition a `.contentVisibility` file may be placed in the instance-specific (for macOS) or absolute root folders related to a boot entry, for example:

- `/System/Volumes/Preboot/{GUID}/.contentVisibility`

- `/System/Volumes/Preboot/.contentVisibility`

- `/Volumes/{ESP}/.contentVisibility` (*not recommended*)

These root folder locations are supported specifically for macOS, because non-Apple files next to the Apple bootloader are removed by macOS updates. It is supported but not recommended to place a `.contentVisibility` file in a non-macOS root location (such as the last location shown above), because it will hide all entries on the drive.

The `.contentVisibility` file, when present, may optionally target only specific instances of OpenCore. Its contents are `[{Instance-List}:](Disabled|Auxiliary)`. If a colon (`:`) is present, the preceding `Instance-List` it is a comma separated list of `InstanceIdentifier` values (example: `OCA,OCB:Disabled`). When this list is present, the specified visibility is only applied if the `InstanceIdentifier` of the current instance of OpenCore is present in the list. When the list is not present, the specified visibility is applied for all instances of OpenCore.

*Note 1*: For any instance of OpenCore with no `InstanceIdentifier` value, the specified visibility from a `.contentVisibility` file with an `Instance-List` will never be applied.

*Note 2*: Visibilities with a visibility list will be treated as invalid, and so ignored, in earlier versions of OpenCore - which may be useful when comparing behaviour of older and newer versions.

*Note 3*: Avoid extraneous spaces in the `.contentVisibility` file: these will not be treated as whitespace, but as part of the adjacent token.

The display order of the boot options in the OpenCore picker and the boot process are determined separately from the scanning algorithm.

The display order is as follows:

- Alternate options follow corresponding primary options. That is, Apple recovery options will follow the relevant macOS option whenever possible.

- Options will be listed in file system handle firmware order to maintain an established order across reboots regardless of the operating system chosen for loading.

- Custom entries, tools, and system entries will be added after all other options.

- Auxiliary options will only be displayed upon entering “Extended Mode” in the OpenCore picker (typically by pressing the `Space` key).

The boot process is as follows:

- Look up the first valid primary option in the `BootNext` UEFI variable.

- On failure, look up the first valid primary option in the `BootOrder` UEFI variable.

- Mark the option as the default option to boot.

- Boot option through the picker or without it depending on the `ShowPicker` option.

- Show picker on failure otherwise.

*Note 1*: This process will only work reliably when the `RequestBootVarRouting` option is enabled or the firmware does not control UEFI boot options (`OpenDuetPkg` or custom BDS). When `LauncherOption` is not enabled, other operating systems may overwrite OpenCore settings and this property should therefore be enabled when planning to use other operating systems.

*Note 2*: UEFI variable boot options boot arguments will be removed, if present, as they may contain arguments that can compromise the operating system, which is undesirable when secure boot is enabled.

*Note 3*: Some operating systems, such as Windows, may create a boot option and mark it as the topmost option upon first boot or after NVRAM resets from within OpenCore. When this happens, the default boot entry choice will remain changed until the next manual reconfiguration.

## Properties

1.  `BlessOverride`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Add custom scanning paths through the bless model.

    To be filled with `plist string` entries containing absolute UEFI paths to customised bootloaders such as `\EFI\debian\grubx64.efi` for the Debian bootloader. This allows non-standard boot paths to be automatically discovered by the OpenCore picker. Designwise, they are equivalent to predefined blessed paths, such as `\System\Library\CoreServices\boot.efi` or `\EFI\Microsoft\Boot\bootmgfw.efi`, but unlike predefined bless paths, they have the highest priority.

2.  `Boot`\
    **Type**: `plist dict`\
    **Description**: Apply the boot configuration described in the [Boot Properties](#miscbootprops) section below.

3.  `Debug`\
    **Type**: `plist dict`\
    **Description**: Apply debug configuration described in the [Debug Properties](#miscdebugprops) section below.

4.  `Entries`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Add boot entries to OpenCore picker.

    To be filled with `plist dict` values, describing each load entry. Refer to the [Entry Properties](#miscentryprops) section below for details.

5.  `Security`\
    **Type**: `plist dict`\
    **Description**: Apply the security configuration described in the [Security Properties](#miscsecurityprops) section below.

6.  `Serial`\
    **Type**: `plist dict`\
    **Description**: Perform serial port initialisation and configure PCD values required by `BaseSerialPortLib16550` for serial ports to properly function. Values are listed and described in the [Serial Properties](#miscserialprops) and [Serial Custom Properties](#miscserialcustprops) section below.

    By enabling `Init`, this section ensures that the serial port is initialised when it is not done by firmware. In order for OpenCore to print logs to the serial port, bit `3` (i.e. serial logging) for `Target` under section `Misc->Debug` must be set.

    When debugging with serial ports, `BaseSerialPortLib16550` only recognises internal ones provided by the motherboard by default. If the option `Override` is enabled, this section will override the PCD values listed in [BaseSerialPortLib16550.inf](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/Library/BaseSerialPortLib16550/BaseSerialPortLib16550.inf) such that external serial ports (e.g. from a PCI card) will also function properly. Specifically, when troubleshooting macOS, in addition to overriding these PCD values, it is also necessary to turn the `CustomPciSerialDevice` kernel quirk on in order for the XNU to use such exterior serial ports.

    Refer to [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec) for the explanations of each key.

7.  `Tools`<span id="misctools" label="misctools"></span>\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Add tool entries to the OpenCore picker.

    To be filled with `plist dict` values, describing each load entry. Refer to the [Entry Properties](#miscentryprops) section below for details.

    *Note*: Certain UEFI tools, such as UEFI Shell, can be very dangerous and **MUST NOT** appear in production configurations, particularly in vaulted configurations as well as those protected by secure boot, as such tools can be used to bypass the secure boot chain. Refer to the [UEFI](#uefitools) section for examples of UEFI tools.

## Boot Properties

1.  `ConsoleAttributes`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Sets specific attributes for the console.

    The text renderer supports colour arguments as a sum of foreground and background colours based on the UEFI specification. The value for black background and for black foreground, `0`, is reserved.

    List of colour values and names:

    - `0x00` — `EFI_BLACK`

    - `0x01` — `EFI_BLUE`

    - `0x02` — `EFI_GREEN`

    - `0x03` — `EFI_CYAN`

    - `0x04` — `EFI_RED`

    - `0x05` — `EFI_MAGENTA`

    - `0x06` — `EFI_BROWN`

    - `0x07` — `EFI_LIGHTGRAY`

    - `0x08` — `EFI_DARKGRAY`

    - `0x09` — `EFI_LIGHTBLUE`

    - `0x0A` — `EFI_LIGHTGREEN`

    - `0x0B` — `EFI_LIGHTCYAN`

    - `0x0C` — `EFI_LIGHTRED`

    - `0x0D` — `EFI_LIGHTMAGENTA`

    - `0x0E` — `EFI_YELLOW`

    - `0x0F` — `EFI_WHITE`

    - `0x00` — `EFI_BACKGROUND_BLACK`

    - `0x10` — `EFI_BACKGROUND_BLUE`

    - `0x20` — `EFI_BACKGROUND_GREEN`

    - `0x30` — `EFI_BACKGROUND_CYAN`

    - `0x40` — `EFI_BACKGROUND_RED`

    - `0x50` — `EFI_BACKGROUND_MAGENTA`

    - `0x60` — `EFI_BACKGROUND_BROWN`

    - `0x70` — `EFI_BACKGROUND_LIGHTGRAY`

    *Note*: This option may not work well with the `System` text renderer. Setting a background different from black could help with testing GOP functionality.

2.  `HibernateMode`\
    **Type**: `plist string`\
    **Failsafe**: `None`\
    **Description**: Hibernation detection mode. The following modes are supported:

    - `None` — Ignore hibernation state.

    - `Auto` — Use RTC and NVRAM detection.

    - `RTC` — Use RTC detection.

    - `NVRAM` — Use NVRAM detection.

    *Note*: If the firmware can handle hibernation itself (valid for Mac EFI firmware), then `None` should be specified to hand-off hibernation state as is to OpenCore.

3.  `HibernateSkipsPicker`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Do not show picker if waking from macOS hibernation.

    Limitations:

    - Only supports macOS hibernation wake, Windows and Linux are currently out of scope.

    - Should only be used on systems with reliable hibernation wake in macOS, otherwise users may not be able to visually see boot loops that may occur.

    - Highly recommended to pair this option with `PollAppleHotKeys`, allows to enter picker in case of issues with hibernation wake.

    - Visual indication for hibernation wake is currently out of scope.

4.  `HideAuxiliary`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to hide auxiliary entries from the picker menu.

    An entry is considered auxiliary when at least one of the following applies:

    - Entry is macOS recovery.

    - Entry is macOS Time Machine.

    - Entry is explicitly marked as `Auxiliary`.

    - Entry is system (e.g. `Reset NVRAM`).

    To display all entries, the picker menu can be reloaded into “Extended Mode” by pressing the `Spacebar` key. Hiding auxiliary entries may increase boot performance on multi-disk systems.

5.  `InstanceIdentifier`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: An optional identifier for the current instance of OpenCore.

    This should typically be a short alphanumeric string. The current use of this value is to optionally target `.contentVisibility` files to specific instances of OpenCore, as explained in the [Boot Algorithm](#bootalgorithm) section.

6.  `LauncherOption`\
    **Type**: `plist string`\
    **Failsafe**: `Disabled`\
    **Description**: Register the launcher option in the firmware preferences for persistence.

    Valid values:

    - `Disabled` — do nothing.

    - `Full` — create or update the top priority boot option in UEFI variable storage at bootloader startup.

      - For this option to work, `RequestBootVarRouting` is required to be enabled.

    - `Short` — create a short boot option instead of a complete one.

      - This variant is useful for some older types of firmware, typically from Insyde, that are unable to manage full device paths.

    - `System` — create no boot option but assume specified custom option is blessed.

      - This variant is useful when relying on `ForceBooterSignature` quirk and OpenCore launcher path management happens through `bless` utilities without involving OpenCore.

    This option allows integration with third-party operating system installation and upgrades (which may overwrite the `\EFI\BOOT\BOOTx64.efi` file). The BOOTx64.efi file is no longer used for bootstrapping OpenCore if a custom option is created. The custom path used for bootstrapping can be specified by using the `LauncherPath` option.

    *Note 1*: Some types of firmware may have NVRAM implementation flaws, no boot option support, or other incompatibilities. While unlikely, the use of this option may result in boot failures and should only be used exclusively on boards known to be compatible. Refer to [acidanthera/bugtracker#1222](https://github.com/acidanthera/bugtracker/issues/1222) for some known issues affecting Haswell and other boards.

    *Note 2*: While NVRAM resets executed from OpenCore would not typically erase the boot option created in `Bootstrap`, executing NVRAM resets prior to loading OpenCore will erase the boot option. Therefore, for significant implementation updates, such as was the case with OpenCore 0.6.4, an NVRAM reset should be executed with `Bootstrap` disabled, after which it can be re-enabled.

    *Note 3*: Some versions of Intel Visual BIOS (e.g. on Intel NUC) have an unfortunate bug whereby if any boot option is added referring to a path on a USB drive, from then on that is the only boot option which will be shown when any USB drive is inserted. If OpenCore is started from a USB drive on this firmware with `LauncherOption` set to `Full` or `Short`, this applies and only the OpenCore boot entry will be seen afterwards, when any other USB is inserted (this highly non-standard BIOS behaviour affects other software as well). The best way to avoid this is to leave `LauncherOption` set to `Disabled` or `System` on any version of OpenCore which will be started from a USB drive on this firmware. If the problem has already occurred the quickest reliable fix is:

    - Enable the system UEFI Shell in Intel Visual BIOS

    - With power off, insert an OpenCore USB

    - Power up and select the system UEFI Shell

    - Since the system shell does not include `bcfg`, use the system shell to start OpenCore’s OpenShell (e.g. by entering the command `FS2:\EFI\OC\Tools\OpenShell.efi` , but you will need to work out which drive is correct for OpenCore and modify the drive number `FS#:` accordingly)

    - Within OpenShell, use `bcfg boot dump` to display the NVRAM boot options and then use `bcfg boot rm #` (where `#` is the number of the OpenCore boot entry) to remove the OpenCore entry

    It is alternatively possible to start OpenShell directly from the OpenCore boot menu, if you have a working configured OpenCore for the system. In that case, and if OpenCore has `RequestBootVarRouting` enabled, it will be necessary to run the command `\EFI\OC\Tools\OpenControl.efi disable` before using `bcfg`. (After `OpenControl disable`, it is necessary to either reboot or run `OpenControl restore`, before booting an operating system.) It is also possible to use `efibootmgr` within Linux to remove the offending entry, if you have a working version of Linux on the machine. Linux must be started either not via OpenCore, or via OpenCore with `RequestBootVarRouting` disabled for this to work.

7.  `LauncherPath`\
    **Type**: `plist string`\
    **Failsafe**: `Default`\
    **Description**: Launch path for the `LauncherOption` property.

    `Default` points to `OpenCore.efi`. User specified paths, e.g. `\EFI\SomeLauncher.efi`, can be used to provide custom loaders, which are supposed to load `OpenCore.efi` themselves.

8.  `PickerAttributes`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Sets specific attributes for the OpenCore picker.

    Different OpenCore pickers may be configured through the attribute mask containing OpenCore-reserved (`BIT0`~`BIT15`) and OEM-specific (`BIT16`~`BIT31`) values.

    Current OpenCore values include:

    - `0x0001` — `OC_ATTR_USE_VOLUME_ICON`, provides custom icons for boot entries:

      OpenCore will attempt loading a volume icon by searching as follows, and will fallback to the default icon on failure:

      - `.VolumeIcon.icns` file at `Preboot` volume in per-volume directory (`/System/Volumes/Preboot/{GUID}/` when mounted at the default location within macOS) for APFS (if present).

      - `.VolumeIcon.icns` file at the `Preboot` volume root (`/System/Volumes/Preboot/`, when mounted at the default location within macOS) for APFS (otherwise).

      - `.VolumeIcon.icns` file at the volume root for other filesystems.

      *Note 1*: The Apple picker partially supports placing a volume icon file at the operating system’s `Data` volume root, `/System/Volumes/Data/`, when mounted at the default location within macOS. This approach is flawed: the file is neither accessible to OpenCanopy nor to the Apple picker when FileVault 2, which is meant to be the default choice, is enabled. Therefore, OpenCanopy does not attempt supporting Apple’s approach. A volume icon file may be placed at the root of the `Preboot` volume for compatibility with both OpenCanopy and the Apple picker, or use the `Preboot` per-volume location as above with OpenCanopy as a preferred alternative to Apple’s approach.

      *Note 2*: Be aware that using a volume icon on any drive overrides the normal OpenCore picker behaviour for that drive of selecting the appropriate icon depending on whether the drive is internal or external.

    - `0x0002` — `OC_ATTR_USE_DISK_LABEL_FILE`, use custom prerendered titles for boot entries from `.disk_label` (`.disk_label_2x`) file next to the bootloader for all filesystems. These labels can be generated via the `disklabel` utility or the `bless --folder {FOLDER_PATH} --label {LABEL_TEXT}` command. When prerendered labels are disabled or missing, use label text in `.contentDetails` (or `.disk_label.contentDetails`) file next to bootloader if present instead, otherwise the entry name itself will be rendered.

    - `0x0004` — `OC_ATTR_USE_GENERIC_LABEL_IMAGE`, provides predefined label images for boot entries without custom entries. This may however give less detail for the actual boot entry.

    - `0x0008` — `OC_ATTR_HIDE_THEMED_ICONS`, prefers builtin icons for certain icon categories to match the theme style. For example, this could force displaying the builtin Time Machine icon. Requires `OC_ATTR_USE_VOLUME_ICON`.

    - `0x0010` — `OC_ATTR_USE_POINTER_CONTROL`, enables pointer control in the OpenCore picker when available. For example, this could make use of mouse or trackpad to control UI elements.

    - `0x0020` — `OC_ATTR_SHOW_DEBUG_DISPLAY`, enable display of additional timing and debug information, in Builtin picker in `DEBUG` and `NOOPT` builds only.

    - `0x0040` — `OC_ATTR_USE_MINIMAL_UI`, use minimal UI display, no Shutdown or Restart buttons, affects OpenCanopy and builtin picker.

    - `0x0080` — `OC_ATTR_USE_FLAVOUR_ICON`<span id="oc-attr-use-flavour-icon" label="oc-attr-use-flavour-icon"></span>, provides flexible boot entry content description, suitable for picking the best media across different content sets:

      When enabled, the entry icon in OpenCanopy and the audio assist entry sound in OpenCanopy and builtin boot picker are chosen by something called content flavour. To determine content flavour the following algorithm is used:

      - For a Tool the value is read from `Flavour` field.

      - For an automatically discovered entry, including for boot entry protocol entries such as those generated by the OpenLinuxBoot driver, it is read from the `.contentFlavour` file next to the bootloader, if present.

      - For a custom entry specified in the `Entries` section it is read from the `.contentFlavour` file next to the bootloader if `Flavour` is `Auto`, otherwise it is specified via the `Flavour` value itself.

      - If read flavour is `Auto` or there is no `.contentFlavour`, entry flavour is chosen based on the entry type (e.g. Windows automatically gets Windows flavour).

      The Flavour value is a sequence of `:` separated names limited to 64 characters of printable 7-bit ASCII. This is designed to support up to approximately five names. Each name refers to a flavour, with the first name having the highest priority and the last name having the lowest priority. Such a structure allows describing an entry in a more specific way, with icons selected flexibly depending on support by the audio-visual pack. A missing audio or icon file means the next flavour should be tried, and if all are missing the choice happens based on the type of the entry. Example flavour values: `BigSur:Apple`, `Windows10:Windows`. `OpenShell:UEFIShell:Shell`.

      Using flavours means that you can switch between icon sets easily, with the flavour selecting the best available icons from each set. E.g. specifying icon flavour `Debian:Linux` will use the icon `Debian.icns` if provided, then will try `Linux.icns`, then will fall back to the default for an OS, which is `HardDrive.icns`.

      Things to keep in mind:

      - For security reasons `Ext<Flavour>.icns` and `<Flavour>.icns` are both supported, and only `Ext<Flavour>.icns` will be used if the entry is on an external drive (followed by default fallback `ExtHardDrive.icns`).

      - Where both apply `.VolumeIcon.icns` takes precedence over `.contentFlavour`.

      - In order to allow icons and audio assist to work correctly for tools (e.g. for UEFI Shell), system default boot entry icons (see `Docs/Flavours.md`) specified in the `Flavour` setting for `Tools` or `Entries` will continue to apply even when flavour is disabled. Non-system icons will be ignored in this case. In addition, the flavours `UEFIShell` and `NVRAMReset` are given special processing, identifying their respective tools to apply correct audio-assist, default builtin labels, etc.

      - A list of recommended flavours is provided in `Docs/Flavours.md`.

    - `0x0100` — `OC_ATTR_USE_REVERSED_UI`, reverse position of Shutdown and Restart buttons, affects OpenCanopy and builtin picker. The reversed setting matches older macOS, and since it was the previous default in OpenCore it may better match some custom backgrounds. Only applicable when `OC_ATTR_USE_MINIMAL_UI` is not set.

    - `0x0200` — `OC_ATTR_REDUCE_MOTION`, reduce password and menu animation in `OpenCanopy`, leaving only animations which communicate information not otherwise provided.

      *Note*: These same animations, plus additional animations whose information is provided by voice-over, are automatically disabled when `PickerAudioAssist` is enabled.

9.  `PickerAudioAssist`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable screen reader by default in the OpenCore picker.

    For the macOS bootloader, screen reader preference is set in the `preferences.efires` archive in the `isVOEnabled.int32` file and is controlled by the operating system. For OpenCore screen reader support, this option is an independent equivalent. Toggling screen reader support in both the OpenCore picker and the macOS bootloader FileVault 2 login window can also be done by using the `Command` + `F5` key combination.

    *Note*: The screen reader requires working audio support. Refer to the [`UEFI Audio Properties`](#uefiaudioprops) section for details.

10. `PickerMode`\
    **Type**: `plist string`\
    **Failsafe**: `Builtin`\
    **Description**: Choose picker used for boot management.

    `PickerMode` describes the underlying boot management with an optional user interface responsible for handling boot options.

    The following values are supported:

    - `Builtin` — boot management is handled by OpenCore, a simple text-only user interface is used.

    - `External` — an external boot management protocol is used if available. Otherwise, the `Builtin` mode is used.

    - `Apple` — Apple boot management is used if available. Otherwise, the `Builtin` mode is used.

    Upon success, the `External` mode may entirely disable all boot management in OpenCore except for policy enforcement. In the `Apple` mode, it may additionally bypass policy enforcement. Refer to the [OpenCanopy](#ueficanopy) plugin for an example of a custom user interface.

    The OpenCore built-in picker contains a set of actions chosen during the boot process. The list of supported actions is similar to Apple BDS and typically can be accessed by holding `action hotkeys` during the boot process.

    The following actions are currently considered:

    - `Default` — this is the default option, and it lets the built-in OpenCore picker load the default boot option as specified in the [Startup Disk](https://support.apple.com/HT202796) preference pane.

    - `ShowPicker` — this option forces the OpenCore picker to be displayed. This can typically be achieved by holding the `OPT` key during boot. Setting `ShowPicker` to `true` will make `ShowPicker` the default option.

    - `BootApple` — this options performs booting to the first Apple operating system found unless the chosen default operating system is one from Apple. Hold the `X` key down to choose this option.

    - `BootAppleRecovery` — this option performs booting into the Apple operating system recovery partition. This is either that related to the default chosen operating system, or first one found when the chosen default operating system is not from Apple or does not have a recovery partition. Hold the `CMD+R` hotkey combination down to choose this option.

    *Note 1*: On non-Apple firmware `KeySupport`, `OpenUsbKbDxe`, or similar drivers are required for key handling. However, not all of the key handling functions can be implemented on several types of firmware.

    *Note 2*: In addition to `OPT`, OpenCore supports using both the `Escape` and `Zero` keys to enter the OpenCore picker when `ShowPicker` is disabled. `Escape` exists to support co-existence with the Apple picker (including OpenCore `Apple` picker mode) and to support firmware that fails to report held `OPT` key, as on some PS/2 keyboards. In addition, `Zero` is provided to support systems on which `Escape` is already assigned to some other pre-boot firmware feature. In systems which do not require `KeySupport`, pressing and holding one of these keys from after power on until the picker appears should always be successful. The same should apply when using `KeySupport` mode if it is correctly configured for the system, i.e. with a long enough `KeyForgetThreshold`. If pressing and holding the key is not successful to reliably enter the picker, multiple repeated keypresses may be tried instead.

    *Note 3*: On Macs with problematic GOP, it may be difficult to re-bless OpenCore if its bless status is lost. The `BootKicker` utility can be used to work around this problem, if set up as a Tool in OpenCore with `FullNvramAccess` enabled. It will launch the Apple picker, which allows selection of an item to boot next (with `Enter`), or next and from then on until the next change (with `CTRL+Enter`). Note that after the selection is made, the system *will reboot* before the chosen entry is booted. While this behaviour might seem surprising, it can be used both to switch which OpenCore installation is blessed, with `CTRL+Enter`, e.g. from a recovery OpenCore installation on CD (selected with the `C` key on boot) back to the main installation of OpenCore on the hard drive, if this is lost after an NVRAM reset. It can also be used, even when the native picker cannot be shown normally (unsupported GPU), to do a one-shot boot without OpenCore, e.g. to another OS or tool, or to an earlier version of macOS.

11. `PickerVariant`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Choose specific icon set to be used for boot management.

    An icon set is a directory path relative to `Resources\Image`, where the icons and an optional manifest are located. It is recommended for the artists to use provide their sets in the `Vendor\Set` format, e.g. `Acidanthera\GoldenGate`.

    Sample resources provided as a part of [OcBinaryData repository](https://github.com/acidanthera/OcBinaryData) provide the following icon set:

    - `Acidanthera\GoldenGate` — macOS 11 styled icon set.

    - `Acidanthera\Syrah` — OS X 10.10 styled icon set.

    - `Acidanthera\Chardonnay` — Mac OS X 10.4 styled icon set.

    For convenience purposes there also are predefined aliases:

    - `Auto` — Automatically select one set of icons based on the `background-color` and `DefaultBackground` colours: `Acidanthera\GoldenGate` for Syrah Black and `Acidanthera\Chardonnay` for Light Gray. `background-color` variable has priority.

    - `Default` — `Acidanthera\GoldenGate`.

12. `PollAppleHotKeys`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable `modifier hotkey` handling in the OpenCore picker.

    In addition to `action hotkeys`, which are partially described in the `PickerMode` section and are typically handled by Apple BDS, modifier keys handled by the operating system bootloader (`boot.efi`) also exist. These keys allow changing the behaviour of the operating system by providing different boot modes.

    On certain firmware, using modifier keys may be problematic due to driver incompatibilities. To workaround this problem, this option allows registering certain hotkeys in a more permissive manner from within the OpenCore picker. Such extensions include support for tapping on key combinations before selecting the boot item, and for reliable detection of the `Shift` key when selecting the boot item, in order to work around the fact that hotkeys which are continuously held during boot cannot be reliably detected on many PS/2 keyboards.

    This list of known `modifier hotkeys` includes:

    - `CMD+C+MINUS` — disable board compatibility checking.

    - `CMD+K` — boot release kernel, similar to `kcsuffix=release`.

    - `CMD+S` — single user mode.

    - `CMD+S+MINUS` — disable KASLR slide, requires disabled SIP.

    - `CMD+V` — verbose mode.

    - `Shift+Enter`, `Shift+Index` — safe mode, may be used in combination with `CTRL+Enter`, `CTRL+Index`.

13. `ShowPicker`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Show a simple picker to allow boot entry selection.

14. `TakeoffDelay`\
    **Type**: `plist integer`, 32 bit\
    **Failsafe**: `0`\
    **Description**: Delay in microseconds executed before handling the OpenCore picker startup and `action hotkeys`.

    Introducing a delay may give extra time to hold the right `action hotkey` sequence to, for instance, boot into recovery mode. On most systems, the appearance of the initial boot logo is a good indication of the time from which hotkeys can be held down. Earlier than this, the key press may not be registered. On some platforms, setting this option to a minimum of `5000-10000` microseconds is also required to access `action hotkeys` due to the nature of the keyboard driver.

    If the boot chime is configured (see audio configuration options) then at the expense of slower startup, an even longer delay of half to one second (`500000-1000000`) may be used to create behaviour similar to a real Mac, where the chime itself can be used as a signal for when hotkeys can be pressed. The boot chime is inevitably later in the boot sequence in OpenCore than on Apple hardware, due to the fact that non-native drivers have to be loaded and connected first. Configuring the boot chime and adding this longer additional delay can also be useful in systems where fast boot time and/or slow monitor signal synchronisation may cause the boot logo not to be shown at all on some boots or reboots.

15. `Timeout`\
    **Type**: `plist integer`, 32 bit\
    **Failsafe**: `0`\
    **Description**: Timeout in seconds in the OpenCore picker before automatic booting of the default boot entry. Set to `0` to disable.

## Debug Properties

1.  `AppleDebug`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable writing the `boot.efi` debug log to the OpenCore log.

    *Note*: This option only applies to 10.15.4 and newer.

2.  `ApplePanic`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Save macOS kernel panic output to the OpenCore root partition.

    The file is saved as `panic-YYYY-MM-DD-HHMMSS.txt`. It is strongly recommended to set the `keepsyms=1` boot argument to see debug symbols in the panic log. In cases where it is not present, the `kpdescribe.sh` utility (bundled with OpenCore) may be used to partially recover the stacktrace.

    Development and debug kernels produce more useful kernel panic logs. Consider downloading and installing the `KernelDebugKit` from [developer.apple.com](https://developer.apple.com) when debugging a problem. To activate a development kernel, the boot argument `kcsuffix=development` should be added. Use the `uname -a` command to ensure that the current loaded kernel is a development (or a debug) kernel.

    In cases where the OpenCore kernel panic saving mechanism is not used, kernel panic logs may still be found in the `/Library/Logs/DiagnosticReports` directory.

    Starting with macOS Catalina, kernel panics are stored in JSON format and thus need to be preprocessed before passing to `kpdescribe.sh`:

    ```
    cat Kernel.panic | grep macOSProcessedStackshotData |
      python3 -c 'import json,sys;print(json.load(sys.stdin)["macOSPanicString"])'
    ```

3.  `DisableWatchDog`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Some types of firmware may not succeed in booting the operating system quickly, especially in debug mode. This results in the watchdog timer aborting the process. This option turns off the watchdog timer.

4.  `DisplayDelay`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Delay in microseconds executed after every printed line visible onscreen (i.e. console).

5.  `DisplayLevel`\
    **Type**: `plist integer`, 64 bit\
    **Failsafe**: `0`\
    **Description**: EDK II debug level bitmask (sum) showed onscreen. Unless `Target` enables console (onscreen) printing, onscreen debug output will not be visible.

    The following levels are supported (discover more in [DebugLib.h](https://github.com/acidanthera/audk/blob/master/MdePkg/Include/Library/DebugLib.h)):

    - `0x00000002` (bit `1`) — `DEBUG_WARN` in `DEBUG`, `NOOPT`, `RELEASE`.

    - `0x00000040` (bit `6`) — `DEBUG_INFO` in `DEBUG`, `NOOPT`.

    - `0x00400000` (bit `22`) — `DEBUG_VERBOSE` in custom builds.

    - `0x80000000` (bit `31`) — `DEBUG_ERROR` in `DEBUG`, `NOOPT`, `RELEASE`.

6.  `LogModules`\
    **Type**: `plist string`\
    **Failsafe**: `*`\
    **Description**: Filter log entries by module.

    This option filters logging generated by specific modules, both in the log and onscreen. Two modes are supported:

    - `+` — Positive filtering: Only present selected modules.

    - `-` — Negative filtering: Exclude selected modules.

    When multiple log line identifiers are selected, comma (`,`) should be used as the splitter. For instance, `+OCCPU,OCA,OCB` means only `OCCPU`, `OCA`, `OCB` should be logged, while `-OCCPU,OCA,OCB` indicates these modules should be filtered out (i.e. not logged). Since there may be lines in the log with no valid prefix (i.e. log lines which are not generated by parts of OpenCore, but by other loaded drivers) then the special module name question mark (`?`) can be included in the list to include (with positive filtering) or exclude (with negative filtering) these non-standard lines. When no `+` or `-` symbol is specified, positive filtering (`+`) will be used. `*` alone as the option value indicates all modules being logged.

    *Note 1*: Acronyms of libraries can be found in the [`Libraries`](#oc-mod-libs) section below.

    *Note 2*: Messages printed before the configuration of the log protocol cannot be filtered from the early on screen log, but on being de-buffered from the early log buffer, will be filtered as requested for other log targets.

    *Note 3*: To avoid missing key issues, warning and error log messages are not filtered.

7.  `SysReport`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Produce system report on ESP folder.

    This option will create a `SysReport` directory in the ESP partition unless already present. The directory will contain ACPI, SMBIOS, and audio codec dumps. Audio codec dumps require an audio backend driver to be loaded.

    *Note*: To maintain system integrity, the `SysReport` option is **not** available in `RELEASE` builds. Use a `DEBUG` build if this option is required.

8.  `Target`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: A bitmask (sum) of enabled logging targets. Logging output is hidden by default and this option must be set when such output is required, such as when debugging.

    The following logging targets are supported:

    - `0x01` (bit `0`) — Enable logging, otherwise all log is discarded.

    - `0x02` (bit `1`) — Enable basic console (onscreen) logging.

    - `0x04` (bit `2`) — Enable logging to Data Hub.

    - `0x08` (bit `3`) — Enable serial port logging.

    - `0x10` (bit `4`) — Enable UEFI variable logging.

    - `0x20` (bit `5`) — Enable `non-volatile` UEFI variable logging.

    - `0x40` (bit `6`) — Enable logging to file.

    - `0x80` (bit `7`) — In combination with `0x40`, enable faster but unsafe (see Warning 2 below) file logging.

    Console logging prints less than the other variants. Depending on the build type (`RELEASE`, `DEBUG`, or `NOOPT`) different amount of logging may be read (from least to most).

    To obtain Data Hub logs, use the following command in macOS (Note that Data Hub logs do not log kernel and kext patches):

    ```
    ioreg -lw0 -p IODeviceTree | grep boot-log | sort | sed 's/.*<\(.*\)>.*/\1/' | xxd -r -p
    ```

    UEFI variable log does not include some messages and has no performance data. To maintain system integrity, the log size is limited to 32 kilobytes. Some types of firmware may truncate it much earlier or drop completely if they have no memory. Using the `non-volatile` flag will cause the log to be written to NVRAM flash after every printed line.

    To obtain UEFI variable logs, use the following command in macOS:

    ```
    nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:boot-log |
      awk '{gsub(/%0d%0a%00/,"");gsub(/%0d%0a/,"\n")}1'
    ```

    **Warning 1**: Certain firmware appear to have defective NVRAM garbage collection. As a result, they may not be able to always free space after variable deletion. Do not enable `non-volatile` NVRAM logging on such devices unless specifically required.

    While the OpenCore boot log already contains basic version information including build type and date, this information may also be found in the `opencore-version` NVRAM variable even when boot logging is disabled.

    File logging will create a file named `opencore-YYYY-MM-DD-HHMMSS.txt` (in UTC) under the EFI volume root with log contents (the upper case letter sequence is replaced with date and time from the firmware). Please be warned that some file system drivers present in firmware are not reliable and may corrupt data when writing files through UEFI. Log writing is attempted in the safest manner and thus, is very slow. Ensure that `DisableWatchDog` is set to `true` when a slow drive is used. Try to avoid frequent use of this option when dealing with flash drives as large I/O amounts may speed up memory wear and render the flash drive unusable quicker.

    **Warning 2**: It is possible to enable fast file logging, which requires a fully compliant firmware FAT32 driver. On drivers with incorrect FAT32 write support (e.g. APTIO IV, but maybe others) this setting can result in corruption up to and including an unusable ESP filesystem, therefore be prepared to recreate the ESP partition and all of its contents if testing this option. This option can increase logging speed significantly on some suitable firmware, but may make little speed difference on some others.

    When interpreting the log, note that the lines are prefixed with a tag describing the relevant location (module) of the log line allowing better attribution of the line to the functionality.

    The list of currently used tags is as follows.

    **Drivers and tools**:

    - `BMF` — OpenCanopy, bitmap font

    - `BS` — Bootstrap

    - `GSTT` — GoptStop

    - `HDA` — AudioDxe

    - `KKT` — KeyTester

    - `LNX` — OpenLinuxBoot

    - `NETB` — OpenNetworkBoot

    - `MMDD` — MmapDump

    - `OCPAVP` — PavpProvision

    - `OCRST` — ResetSystem

    - `OCUI` — OpenCanopy

    - `OC` — OpenCore main, also OcMainLib

    - `OLB` — OpenLegacyBoot

    - `VMOPT` — VerifyMemOpt

    <span id="oc-mod-libs" label="oc-mod-libs"></span> **Libraries**:

    - `AAPL` — OcLogAggregatorLib, Apple EfiBoot logging

    - `OCABC` — OcAfterBootCompatLib

    - `OCAE` — OcAppleEventLib

    - `OCAK` — OcAppleKernelLib

    - `OCAU` — OcAudioLib

    - `OCA` — OcAcpiLib

    - `OCBP` — OcAppleBootPolicyLib

    - `OCB` — OcBootManagementLib

    - `OCLBT` — OcBlitLib

    - `OCCL` — OcAppleChunkListLib

    - `OCCPU` — OcCpuLib

    - `OCC` — OcConsoleLib

    - `OCDC` — OcDriverConnectionLib

    - `OCDH` — OcDataHubLib

    - `OCDI` — OcAppleDiskImageLib

    - `OCDM` — OcDeviceMiscLib

    - `OCFS` — OcFileLib

    - `OCFV` — OcFirmwareVolumeLib

    - `OCHS` — OcHashServicesLib

    - `OCHII` — OcHiiDatabaseLib, OcHiiServicesLib

    - `OCI4` — OcAppleImg4Lib

    - `OCIC` — OcImageConversionLib

    - `OCII` — OcInputLib

    - `OCJS` — OcApfsLib

    - `OCKM` — OcAppleKeyMapLib

    - `OCL` — OcLogAggregatorLib

    - `OCM` — OcMiscLib

    - `OCMCO` — OcMachoLib

    - `OCME` — OcHeciLib

    - `OCMM` — OcMemoryLib

    - `OCPE` — OcPeCoffLib, OcPeCoffExtLib

    - `OCPI` — OcFileLib, partition info

    - `OCPNG` — OcPngLib

    - `OCRAM` — OcAppleRamDiskLib

    - `OCRTC` — OcRtcLib

    - `OCSB` — OcAppleSecureBootLib

    - `OCSMB` — OcSmbiosLib

    - `OCSMC` — OcSmcLib

    - `OCST` — OcStorageLib

    - `OCS` — OcSerializedLib

    - `OCSTI` — OcSimpleTextInputLib

    - `OCTPL` — OcTemplateLib

    - `OCUC` — OcUnicodeCollationLib

    - `OCUT` — OcAppleUserInterfaceThemeLib

    - `OCVAR` — OcVariableLib

    - `OCXML` — OcXmlLib

## Entry Properties

1.  `Arguments`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used as boot arguments (load options) of the specified entry.

2.  `Auxiliary`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` to hide this entry when `HideAuxiliary` is also set to `true`. Press the `Spacebar` key to enter “Extended Mode” and display the entry when hidden.

3.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide a human readable reference for the entry. Whether this value is used is implementation defined.

4.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set to `true` activate this entry.

5.  `Flavour`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Specify the content flavour for this entry. See [`OC_ATTR_USE_FLAVOUR_ICON`](#oc-attr-use-flavour-icon) flag for documentation.

6.  `FullNvramAccess`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Disable `OpenRuntime` NVRAM protection during usage of a tool.

    This disables all of the NVRAM protections provided by `OpenRuntime.efi`, during the time a tool is in use. It should normally be avoided, but may be required for instance if a tool needs to access NVRAM directly without the redirections put in place by `RequestBootVarRouting`.

    *Note*: This option is only valid for `Tools` and cannot be specified for `Entries` (is always `false`).

7.  `Name`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Human readable entry name displayed in the OpenCore picker.

8.  `Path`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Entry location depending on entry type.

    - `Entries` specify external boot options, and therefore take device paths in the `Path` key. Care should be exercised as these values are not checked. Example: `PciRoot(0x0)/Pci(0x1,0x1)/.../\EFI\COOL.EFI`

    - `Tools` specify internal boot options, which are part of the bootloader vault, and therefore take file paths relative to the `OC/Tools` directory. Example: `OpenShell.efi`.

9.  `RealPath`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Pass full path to the tool when launching.

    This should typically be disabled as passing the tool directory may be unsafe with tools that accidentally attempt to access files without checking their integrity. Reasons to enable this property may include cases where tools cannot work without external files or may need them for enhanced functionality such as `memtest86` (for logging and configuration), or `Shell` (for automatic script execution).

    *Note*: This option is only valid for `Tools` and cannot be specified for `Entries` (is always `true`).

10. `TextMode`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Run the entry in text mode instead of graphics mode.

    This setting may be beneficial for some older tools that require text output as all the tools are launched in graphics mode by default. Refer to the [Output Properties](#uefioutputprops) section below for information on text modes.

## Security Properties

1.  `AllowSetDefault`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Allow `CTRL+Enter` and `CTRL+Index` handling to set the default boot option in the OpenCore picker.

    *Note 1*: May be used in combination with `Shift+Enter` or `Shift+Index` when `PollAppleHotKeys` is enabled.

    *Note 2*: In order to support systems with unresponsive modifiers during preboot (which includes `V1` and `V2` `KeySupport` mode on some firmware) OpenCore also allows holding the `=/+` key in order to trigger ‘set default’ mode.

2.  `ApECID`\
    **Type**: `plist integer`, 64 bit\
    **Failsafe**: `0`\
    **Description**: Apple Enclave Identifier.

    Setting this value to any non-zero 64-bit integer will allow using personalised Apple Secure Boot identifiers. To use this setting, generate a random 64-bit number with a cryptographically secure random number generator. As an alternative, the first 8 bytes of `SystemUUID` can be used for `ApECID`, this is found in macOS 11 for Macs without the T2 chip.

    With this value set and `SecureBootModel` valid (and not `Disabled`), it is possible to achieve [`Full Security`](https://support.apple.com/en-us/HT208330) of Apple Secure Boot.

    To start using personalised Apple Secure Boot, the operating system must be reinstalled or personalised. Until the operating system is personalised, only macOS DMG recovery can be loaded. In cases where DMG recovery is missing, it can be downloaded by using the `macrecovery` utility and saved in `com.apple.recovery.boot` as explained in the [Tips and Tricks](#reinstallmacos) section. Note that [DMG loading](#securedmgloading) needs to be set to `Signed` to use any DMG with Apple Secure Boot.

    To personalise an existing operating system, use the `bless` command after loading to macOS DMG recovery. Mount the system volume partition, unless it has already been mounted, and execute the following command:

    ```
    bless --folder "/Volumes/Macintosh HD/System/Library/CoreServices" \
      --bootefi --personalize
    ```

    On macOS 11 and newer the dedicated `x86legacy` model always uses `ApECID`. When this configuration setting is left as `0` first 8 bytes of `system-id` variable are used instead.

    On macOS versions before macOS 11, which introduced a dedicated `x86legacy` model for models without the T2 chip, personalised Apple Secure Boot may not work as expected. When reinstalling the operating system, the macOS Installer from macOS 10.15 and older will often run out of free memory on the `/var/tmp` partition when trying to install macOS with the personalised Apple Secure Boot. Soon after downloading the macOS installer image, an `Unable to verify macOS` error message will appear.

    To workaround this issue, allocate a dedicated RAM disk of 2 MBs for macOS personalisation by entering the following commands in the macOS recovery terminal before starting the installation:

    ```
    disk=$(hdiutil attach -nomount ram://4096)
    diskutil erasevolume HFS+ SecureBoot $disk
    diskutil unmount $disk
    mkdir /var/tmp/OSPersonalizationTemp
    diskutil mount -mountpoint /var/tmp/OSPersonalizationTemp $disk
    ```

3.  `AuthRestart`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable `VirtualSMC`-compatible authenticated restart.

    Authenticated restart is a way to reboot FileVault 2 enabled macOS without entering the password. A dedicated terminal command can be used to perform authenticated restarts: `sudo fdesetup authrestart`. It is also used when installing operating system updates.

    VirtualSMC performs authenticated restarts by splitting and saving disk encryption keys between NVRAM and RTC, which despite being removed as soon as OpenCore starts, may be considered a security risk and thus is optional.

4.  `BlacklistAppleUpdate`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Ignore boot options trying to update Apple peripheral firmware (e.g. `MultiUpdater.efi`).

    *Note*: Certain operating systems, such as macOS Big Sur, are [incapable](https://github.com/acidanthera/bugtracker/issues/1255) of disabling firmware updates by using the `run-efi-updater` NVRAM variable.

5.  <span id="securedmgloading" label="securedmgloading"></span> `DmgLoading`\
    **Type**: `plist string`\
    **Failsafe**: `Signed`\
    **Description**: Define Disk Image (DMG) loading policy used for macOS Recovery.

    Valid values:

    - `Disabled` — loading DMG images will fail. The `Disabled` policy will still let the macOS Recovery load in most cases as typically, there are `boot.efi` files compatible with Apple Secure Boot. Manually downloaded DMG images stored in `com.apple.recovery.boot` directories will not load, however.

    - `Signed` — only Apple-signed DMG images will load. Due to the design of Apple Secure Boot, the `Signed` policy will let any Apple-signed macOS Recovery load regardless of the Apple Secure Boot state, which may not always be desired. While using signed DMG images is more desirable, verifying the image signature may slightly slow the boot time down (by up to 1 second).

    - `Any` — any DMG images will mount as normal filesystems. The `Any` policy is strongly discouraged and will result in boot failures when Apple Secure Boot is active.

6.  `EnablePassword`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable password protection to facilitate sensitive operations.

    Password protection ensures that sensitive operations such as booting a non-default operating system (e.g. macOS recovery or a tool), resetting NVRAM storage, trying to boot into a non-default mode (e.g. verbose mode or safe mode) are not allowed without explicit user authentication by a custom password. Currently, password and salt are hashed with 5000000 iterations of SHA-512.

    *Note*: This functionality is still under development and is not ready for production environments.

7.  `ExposeSensitiveData`\
    **Type**: `plist integer`\
    **Failsafe**: `0x6`\
    **Description**: Sensitive data exposure bitmask (sum) to operating system.

    - `0x01` — Expose the printable booter path as a UEFI variable.

    - `0x02` — Expose the OpenCore version as a UEFI variable.

    - `0x04` — Expose the OpenCore version in the OpenCore picker menu title.

    - `0x08` — Expose OEM information as a set of UEFI variables.

    The exposed booter path points to OpenCore.efi or its booter depending on the load order. To obtain the booter path, use the following command in macOS:

    ```
    nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:boot-path
    ```

    To use a booter path to mount a booter volume, use the following command in macOS:

    ```
    u=$(nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:boot-path | sed 's/.*GPT,\([^,]*\),.*/\1/'); \
      if [ "$u" != "" ]; then sudo diskutil mount $u ; fi
    ```

    To obtain the current OpenCore version, use the following command in macOS:

    ```
    nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:opencore-version
    ```

    If the OpenCore version is not exposed the variable will contain `UNK-000-0000-00-00` sequence.

    To obtain OEM information, use the following commands in macOS:

    ```
    nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:oem-product # SMBIOS Type1 ProductName
    nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:oem-vendor  # SMBIOS Type2 Manufacturer
    nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:oem-board   # SMBIOS Type2 ProductName
    ```

8.  `HaltLevel`\
    **Type**: `plist integer`, 64 bit\
    **Failsafe**: `0x80000000` (`DEBUG_ERROR`)\
    **Description**: EDK II debug level bitmask (sum) causing CPU to halt (stop execution) after obtaining a message of `HaltLevel`. Possible values match `DisplayLevel` values.

    *Note 1*: A halt will only occur if bit `0` (i.e. enable logging) for `Target` under section `Misc->Debug` is set.

    *Note 2*: A halt will only occur after the configuration is loaded and logging is configured. If any log messages occur at the specified halt level in early log (i.e. before this), they will cause a halt when they are flushed to the log once it has been configured.

9.  `PasswordHash`\
    **Type**: `plist data` 64 bytes\
    **Failsafe**: all zero\
    **Description**: Password hash used when `EnablePassword` is set.

10. `PasswordSalt`\
    **Type**: `plist data`\
    **Failsafe**: empty\
    **Description**: Password salt used when `EnablePassword` is set.

11. `ScanPolicy`\
    **Type**: `plist integer`, 32 bit\
    **Failsafe**: `0x10F0103`\
    **Description**: Define operating system detection policy.

    This value allows preventing scanning (and booting) untrusted sources based on a bitmask (sum) of a set of flags. As it is not possible to reliably detect every file system or device type, this feature cannot be fully relied upon in open environments, and additional measures are to be applied.

    Third party drivers may introduce additional security (and performance) consideratons following the provided scan policy. The active Scan policy is exposed in the `scan-policy` variable of `4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102` GUID for UEFI Boot Services only.

    - `0x00000001` (bit `0`) — `OC_SCAN_FILE_SYSTEM_LOCK`, restricts scanning to only known file systems defined as a part of this policy. File system drivers may not be aware of this policy. Hence, to avoid mounting of undesired file systems, drivers for such file systems should not be loaded. This bit does not affect DMG mounting, which may have any file system. Known file systems are prefixed with `OC_SCAN_ALLOW_FS_`.

    - `0x00000002` (bit `1`) — `OC_SCAN_DEVICE_LOCK`, restricts scanning to only known device types defined as a part of this policy. It is not always possible to detect protocol tunneling, so be aware that on some systems, it may be possible for e.g. USB HDDs to be recognised as SATA instead. Cases like this must be reported. Known device types are prefixed with `OC_SCAN_ALLOW_DEVICE_`.

    - `0x00000100` (bit `8`) — `OC_SCAN_ALLOW_FS_APFS`, allows scanning of APFS file system.

    - `0x00000200` (bit `9`) — `OC_SCAN_ALLOW_FS_HFS`, allows scanning of HFS file system.

    - `0x00000400` (bit `10`) — `OC_SCAN_ALLOW_FS_ESP`, allows scanning of EFI System Partition file system.

    - `0x00000800` (bit `11`) — `OC_SCAN_ALLOW_FS_NTFS`, allows scanning of NTFS (Msft Basic Data) file system.

    - `0x00001000` (bit `12`) — `OC_SCAN_ALLOW_FS_LINUX_ROOT`, allows scanning of Linux Root file systems.

    - `0x00002000` (bit `13`) — `OC_SCAN_ALLOW_FS_LINUX_DATA`, allows scanning of Linux Data file systems.

    - `0x00004000` (bit `14`) — `OC_SCAN_ALLOW_FS_XBOOTLDR`, allows scanning the Extended Boot Loader Partition as defined by the [Boot Loader Specification](https://systemd.io/BOOT_LOADER_SPECIFICATION/).

    - `0x00010000` (bit `16`) — `OC_SCAN_ALLOW_DEVICE_SATA`, allow scanning SATA devices.

    - `0x00020000` (bit `17`) — `OC_SCAN_ALLOW_DEVICE_SASEX`, allow scanning SAS and Mac NVMe devices.

    - `0x00040000` (bit `18`) — `OC_SCAN_ALLOW_DEVICE_SCSI`, allow scanning SCSI devices.

    - `0x00080000` (bit `19`) — `OC_SCAN_ALLOW_DEVICE_NVME`, allow scanning NVMe devices.

    - `0x00100000` (bit `20`) — `OC_SCAN_ALLOW_DEVICE_ATAPI`, allow scanning CD/DVD devices and old SATA.

    - `0x00200000` (bit `21`) — `OC_SCAN_ALLOW_DEVICE_USB`, allow scanning USB devices.

    - `0x00400000` (bit `22`) — `OC_SCAN_ALLOW_DEVICE_FIREWIRE`, allow scanning FireWire devices.

    - `0x00800000` (bit `23`) — `OC_SCAN_ALLOW_DEVICE_SDCARD`, allow scanning card reader devices.

    - `0x01000000` (bit `24`) — `OC_SCAN_ALLOW_DEVICE_PCI`, allow scanning devices directly connected to PCI bus (e.g. VIRTIO).

    *Note*: Given the above description, a value of `0xF0103` is expected to do the following:

    - Permit scanning SATA, SAS, SCSI, and NVMe devices with APFS file systems.

    - Prevent scanning any devices with HFS or FAT32 file systems.

    - Prevent scanning APFS file systems on USB, CD, and FireWire drives.

    The combination reads as:

    - `OC_SCAN_FILE_SYSTEM_LOCK`

    - `OC_SCAN_DEVICE_LOCK`

    - `OC_SCAN_ALLOW_FS_APFS`

    - `OC_SCAN_ALLOW_DEVICE_SATA`

    - `OC_SCAN_ALLOW_DEVICE_SASEX`

    - `OC_SCAN_ALLOW_DEVICE_SCSI`

    - `OC_SCAN_ALLOW_DEVICE_NVME`

12. <span id="secureapplesb" label="secureapplesb"></span> `SecureBootModel`\
    **Type**: `plist string`\
    **Failsafe**: `Default`\
    **Description**: Apple Secure Boot hardware model.

    Sets Apple Secure Boot hardware model and policy. Specifying this value defines which operating systems will be bootable. Operating systems shipped before the specified model was released will not boot.

    Valid values:

    - `Default` — Matching model for current SMBIOS.

    - `Disabled` — No model, Secure Boot will be disabled.

    - `j137` — `iMacPro1,1 (December 2017). Minimum macOS 10.13.2 (17C2111)`

    - `j680` — `MacBookPro15,1 (July 2018). Minimum macOS 10.13.6 (17G2112)`

    - `j132` — `MacBookPro15,2 (July 2018). Minimum macOS 10.13.6 (17G2112)`

    - `j174` — `Macmini8,1 (October 2018). Minimum macOS 10.14 (18A2063)`

    - `j140k` — `MacBookAir8,1 (October 2018). Minimum macOS 10.14.1 (18B2084)`

    - `j780` — `MacBookPro15,3 (May 2019). Minimum macOS 10.14.5 (18F132)`

    - `j213` — `MacBookPro15,4 (July 2019). Minimum macOS 10.14.5 (18F2058)`

    - `j140a` — `MacBookAir8,2 (July 2019). Minimum macOS 10.14.5 (18F2058)`

    - `j152f` — `MacBookPro16,1 (November 2019). Minimum macOS 10.15.1 (19B2093)`

    - `j160` — `MacPro7,1 (December 2019). Minimum macOS 10.15.1 (19B88)`

    - `j230k` — `MacBookAir9,1 (March 2020). Minimum macOS 10.15.3 (19D2064)`

    - `j214k` — `MacBookPro16,2 (May 2020). Minimum macOS 10.15.4 (19E2269)`

    - `j223` — `MacBookPro16,3 (May 2020). Minimum macOS 10.15.4 (19E2265)`

    - `j215` — `MacBookPro16,4 (June 2020). Minimum macOS 10.15.5 (19F96)`

    - `j185` — `iMac20,1 (August 2020). Minimum macOS 10.15.6 (19G2005)`

    - `j185f` — `iMac20,2 (August 2020). Minimum macOS 10.15.6 (19G2005)`

    - `x86legacy` — `Macs without T2 chip and VMs. Minimum macOS 11.0.1 (20B29)`

    *Warning*: Not all Apple Secure Boot models are supported on all hardware configurations.

    Apple Secure Boot appeared in macOS 10.13 on models with T2 chips. Prior to macOS 12 `PlatformInfo` and `SecureBootModel` were independent, allowing Apple Secure Boot can be used with any SMBIOS with and without T2. Starting with macOS 12 `SecureBootModel` must match the SMBIOS Mac model. `Default` model derives the model based on SMBIOS board identifier, either set automatically via the `Generic` section or set manually via the `SMBIOS` section. If there is no board identifier override the model will be derived heuristically from OEM SMBIOS.

    Setting `SecureBootModel` to any valid value but `Disabled` is equivalent to [`Medium Security`](https://support.apple.com/en-us/HT208330) of Apple Secure Boot. The `ApECID` value must also be specified to achieve `Full Security`. Check `ForceSecureBootScheme` when using Apple Secure Boot on a virtual machine.

    Note that enabling Apple Secure Boot is demanding on invalid configurations, faulty macOS installations, and on unsupported setups.

    Things to consider:

    1.  As with T2 Macs, all unsigned kernel extensions as well as several signed kernel extensions, including NVIDIA Web Drivers, cannot be installed.

    2.  The list of cached kernel extensions may be different, resulting in a need to change the list of `Added` or `Forced` kernel extensions. For example, `IO80211Family` cannot be injected in this case.

    3.  System volume alterations on operating systems with sealing, such as macOS 11, may result in the operating system being unbootable. Do not try to disable system volume encryption unless Apple Secure Boot is disabled.

    4.  Boot failures might occur when the platform requires certain settings, but they have not been enabled because the associated issues were not discovered earlier. Be extra careful with `IgnoreInvalidFlexRatio` or `HashServices`.

    5.  Operating systems released before Apple Secure Boot was released (e.g. macOS 10.12 or earlier), will still boot until UEFI Secure Boot is enabled. This is so because Apple Secure Boot treats these as incompatible and they are then handled by the firmware (as Microsoft Windows is).

    6.  On older CPUs (e.g. before Sandy Bridge), enabling Apple Secure Boot might cause slightly slower loading (by up to 1 second).

    7.  As the `Default` value will increase with time to support the latest major released operating system, it is not recommended to use the `ApECID` and the `Default` settings together.

    8.  Installing macOS with Apple Secure Boot enabled is not possible while using HFS+ target volumes. This may include HFS+ formatted drives when no spare APFS drive is available.

    The installed operating system may have sometimes outdated Apple Secure Boot manifests on the `Preboot` partition, resulting in boot failures. This is likely to be the case when an “OCB: Apple Secure Boot prohibits this boot entry, enforcing!” message is logged.

    When this happens, either reinstall the operating system or copy the manifests (files with `.im4m` extension, such as `boot.efi.j137.im4m`) from `/usr/standalone/i386` to `/Volumes/Preboot/<UUID>/System/Library/CoreServices`. Here, `<UUID>` is the system volume identifier. On HFS+ installations, the manifests should be copied to `/System/Library/CoreServices` on the system volume.

    For more details on how to configure Apple Secure Boot with UEFI Secure Boot, refer to the [UEFI Secure Boot](#uefisecureboot) section.

13. <span id="securevaulting" label="securevaulting"></span> `Vault`\
    **Type**: `plist string`\
    **Failsafe**: `Secure`\
    **Description**: Enables the OpenCore vaulting mechanism.

    Valid values:

    - `Optional` — require nothing, no vault is enforced, insecure.

    - `Basic` — require `vault.plist` file present in `OC` directory. This provides basic filesystem integrity verification and may protect from unintentional filesystem corruption.

    - `Secure` — require `vault.sig` signature file for `vault.plist` in `OC` directory. This includes `Basic` integrity checking but also attempts to build a trusted bootchain.

    The `vault.plist` file should contain SHA-256 hashes for all files used by OpenCore. The presence of this file is highly recommended to ensure that unintentional file modifications (including filesystem corruption) do not go unnoticed. To create this file automatically, use the [`create_vault.sh`](https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/CreateVault) script. Notwithstanding the underlying file system, the path names and cases between `config.plist` and `vault.plist` must match.

    The `vault.sig` file should contain a raw 256 byte RSA-2048 signature from a SHA-256 hash of `vault.plist`. The signature is verified against the public key embedded into `OpenCore.efi`.

    To embed the public key, either one of the following should be performed:

    - Provide public key during the `OpenCore.efi` compilation in [`OpenCoreVault.c`](https://github.com/acidanthera/OpenCorePkg/blob/master/Library/OcMainLib/OpenCoreVault.c) file.

    - Binary patch `OpenCore.efi` replacing zeroes with the public key between `=BEGIN OC VAULT=` and `==END OC VAULT==` ASCII markers.

    The RSA public key 520 byte format description can be found in Chromium OS documentation. To convert the public key from X.509 certificate or from PEM file use [RsaTool](https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/CreateVault).

    The steps to binary patch `OpenCore.efi` are:

    - Create `vault.plist`.

    - Create a new RSA key (always do this to avoid loading old configuration).

    - Embed RSA key into `OpenCore.efi`.

    - Create `vault.sig`.

    A script to do this is privided in OpenCore releases:

    ```
    /Utilities/CreateVault/sign.command /Volumes/EFI/EFI/OC
    ```

    *Note 1*: While it may appear obvious, an external method is required to verify `OpenCore.efi` and `BOOTx64.efi` for secure boot path. For this, it is recommended to enable UEFI SecureBoot using a custom certificate and to sign `OpenCore.efi` and `BOOTx64.efi` with a custom key. More details on customising secure boot on modern firmware can be found in the [Taming UEFI SecureBoot](https://habr.com/post/273497/) paper (in Russian).

    *Note 2*: Regardless of this option, `vault.plist` is always used when present, and both `vault.plist` and `vault.sig` are used and required when a public key is embedded into `OpenCore.efi`, and errors will abort the boot process in either case. Setting this option allows OpenCore to warn the user if the configuration is not as required to achieve an expected higher security level.

## Serial Properties

1.  `Custom`\
    **Type**: `plist dict`\
    **Description**: Update serial port properties in `BaseSerialPortLib16550`.

    This section lists the PCD values that are used by the `BaseSerialPortLib16550`. When option `Override` is set to `false`, this dictionary is optional.

2.  `Init`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Perform serial port initialisation.

    This option will perform serial port initialisation within OpenCore prior to enabling (any) debug logging.

    Refer to the [`Debugging`](#troubleshootingdebug) section for details.

3.  `Override`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Override serial port properties. When this option is set to `false`, no keys from `Custom` will be overridden.

    This option will override serial port properties listed in the [`Serial Custom Properties`](#miscserialcustprops) section below.

### Serial Custom Properties

1.  `BaudRate`\
    **Type**: `plist integer`\
    **Failsafe**: `115200`\
    **Description**: Set the baud rate for serial port.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialBaudRate` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

2.  `ClockRate`\
    **Type**: `plist integer`\
    **Failsafe**: `1843200`\
    **Description**: Set the clock rate for serial port.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialClockRate` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

3.  `DetectCable`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable serial port cable detection.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialDetectCable` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

4.  `ExtendedTxFifoSize`\
    **Type**: `plist integer`\
    **Failsafe**: `64`\
    **Description**: Set the extended transmit FIFO size for serial port.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialExtendedTxFifoSize` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

5.  `FifoControl`\
    **Type**: `plist integer`\
    **Failsafe**: `0x07`\
    **Description**: Configure serial port FIFO Control settings.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialFifoControl` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

6.  `LineControl`\
    **Type**: `plist integer`\
    **Failsafe**: `0x07`\
    **Description**: Configure serial port Line Control settings.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialLineControl` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

7.  `PciDeviceInfo`\
    **Type**: `plist data`\
    **Failsafe**: `0xFF`\
    **Description**: Set PCI serial device information.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialPciDeviceInfo` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

    *Note*: The maximum allowed size of this option is 41 bytes. Refer to [acidanthera/bugtracker#1954](https://github.com/acidanthera/bugtracker/issues/1954#issuecomment-1084220743) for more details.

    *Note 2*: This option can be set by running the [`FindSerialPort`](https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/FindSerialPort) tool.

8.  `RegisterAccessWidth`\
    **Type**: `plist integer`\
    **Failsafe**: `8`\
    **Description**: Set serial port register access width.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialRegisterAccessWidth` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

9.  `RegisterBase`\
    **Type**: `plist integer`\
    **Failsafe**: `0x03F8`\
    **Description**: Set the base address of serial port registers.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialRegisterBase` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

10. `RegisterStride`\
    **Type**: `plist integer`\
    **Failsafe**: `1`\
    **Description**: Set the serial port register stride in bytes.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialRegisterStride` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

11. `UseHardwareFlowControl`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable serial port hardware flow control.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialUseHardwareFlowControl` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).

12. `UseMmio`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Indicate whether the serial port registers are in MMIO space.

    This option will override the value of `gEfiMdeModulePkgTokenSpaceGuid.PcdSerialUseMmio` defined in [MdeModulePkg.dec](https://github.com/acidanthera/audk/blob/master/MdeModulePkg/MdeModulePkg.dec).
