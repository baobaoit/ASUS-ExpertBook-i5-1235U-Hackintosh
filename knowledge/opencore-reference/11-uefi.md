<!-- Source: OpenCorePkg 1.0.9 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# UEFI

## Introduction

[UEFI](https://uefi.org/specifications) (Unified Extensible Firmware Interface) is a specification that defines a software interface between an operating system and platform firmware. This section allows loading additional UEFI modules as well as applying tweaks to the onboard firmware. To inspect firmware contents, apply modifications and perform upgrades [UEFITool](https://github.com/LongSoft/UEFITool/releases) and supplementary utilities can be used.

## Drivers

Depending on the firmware, a different set of drivers may be required. Loading an incompatible driver may lead the system to unbootable state or even cause permanent firmware damage. Some of the known drivers are listed below:

|  |  |
|:---|:---|
| [`AudioDxe`](https://github.com/acidanthera/OpenCorePkg)**\*** | [HDA audio support driver](#uefiaudio) in UEFI firmware for most Intel and some other analog audio controllers. Staging driver, refer to [acidanthera/bugtracker#740](https://github.com/acidanthera/bugtracker/issues/740) for known issues in AudioDxe. |
| [`btrfs_x64`](https://github.com/acidanthera/OcBinaryData) | Open source BTRFS file system driver, required for booting with [OpenLinuxBoot](#uefilinux) from a file system which is now quite commonly used with Linux. |
| [`BiosVideo`](https://github.com/acidanthera/OpenCorePkg)**\*** | CSM video driver implementing graphics output protocol based on VESA and legacy BIOS interfaces. Used for UEFI firmware with fragile GOP support (e.g. low resolution). Requires `ReconnectGraphicsOnConnect`. Included in OpenDuet out of the box. |
| [`CrScreenshotDxe`](https://github.com/acidanthera/OpenCorePkg)**\*** | Screenshot making driver saving images to the root of OpenCore partition (ESP) or any available writeable filesystem upon pressing `F10`. Accepts optional driver argument `--enable-mouse-click` to additionally take screenshot on mouse click. (It is recommended to enable this option only if a keypress would prevent a specific screenshot, and disable it again after use.) This is a modified version of [`CrScreenshotDxe`](https://github.com/LongSoft/CrScreenshotDxe) driver by [Nikolaj Schlej](https://github.com/NikolajSchlej). |
| [`EnableGop{Direct}`](https://github.com/acidanthera/OpenCorePkg)**\*** | Early beta release firmware-embeddable driver providing pre-OpenCore non-native GPU support on MacPro5,1. Installation instructions can be found in the [`Utilities/EnableGop`](https://github.com/acidanthera/OpenCorePkg/blob/master/Staging/EnableGop/README.md) directory of the OpenCore release zip file - proceed with caution. |
| [`ExFatDxe`](https://github.com/acidanthera/OcBinaryData) | Proprietary ExFAT file system driver for Bootcamp support commonly found in Apple firmware. For Sandy Bridge and earlier CPUs, the `ExFatDxeLegacy` driver should be used due to the lack of `RDRAND` instruction support. |
| [`ext4_x64`](https://github.com/acidanthera/OcBinaryData) | Open source EXT4 file system driver, required for booting with [OpenLinuxBoot](#uefilinux) from the file system most commonly used with Linux. |
| [`FirmwareSettings`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#firmwaresettings) implementing `OC_BOOT_ENTRY_PROTOCOL` to add an entry to the boot picker menu which reboots into UEFI firmware settings, when this is supported by the firmware. |
| [`HfsPlus`](https://github.com/acidanthera/OcBinaryData) | Recommended. Proprietary HFS file system driver with bless support commonly found in Apple firmware. For Sandy Bridge and earlier CPUs, the `HfsPlusLegacy` driver should be used due to the lack of `RDRAND` instruction support. |
| [`HiiDatabase`](https://github.com/acidanthera/audk)**\*** | HII services support driver from `MdeModulePkg`. This driver is included in most types of firmware starting with the Ivy Bridge generation. Some applications with GUI, such as UEFI Shell, may need this driver to work properly. |
| [`EnhancedFatDxe`](https://github.com/acidanthera/audk) | FAT filesystem driver from `FatPkg`. This driver is embedded in all UEFI firmware and cannot be used from OpenCore. Several types of firmware have defective FAT support implementation that may lead to corrupted filesystems on write attempts. Embedding this driver within the firmware may be required in case writing to the EFI partition is needed during the boot process. |
| [`NvmExpressDxe`](https://github.com/acidanthera/audk)**\*** | NVMe support driver from `MdeModulePkg`. This driver is included in most firmware starting with the Broadwell generation. For Haswell and earlier, embedding it within the firmware may be more favourable in case a NVMe SSD drive is installed. |
| [`OpenCanopy`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#ueficanopy) implementing graphical interface. |
| [`OpenRuntime`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#uefiruntime) implementing `OC_FIRMWARE_RUNTIME` protocol. |
| [`OpenLegacyBoot`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#legacyboot) implementing `OC_BOOT_ENTRY_PROTOCOL` to allow detection and booting of legacy operating systems from OpenCore on Macs, OpenDuet and systems with a CSM. |
| [`OpenLinuxBoot`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#uefilinux) implementing `OC_BOOT_ENTRY_PROTOCOL` to allow direct detection and booting of Linux distributions from OpenCore, without chainloading via GRUB. |
| [`OpenNetworkBoot`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#uefinetboot) implementing `OC_BOOT_ENTRY_PROTOCOL` to show available PXE and HTTP(S) boot options on the OpenCore boot menu. |
| [`OpenNtfsDxe`](https://github.com/acidanthera/OpenCorePkg)**\*** | New Technologies File System (NTFS) read-only driver. NTFS is the primary file system for Microsoft Windows versions that are based on Windows NT. |
| [`OpenUsbKbDxe`](https://github.com/acidanthera/OpenCorePkg)**\*** | USB keyboard driver adding support for `AppleKeyMapAggregator` protocols on top of a custom USB keyboard driver implementation. This is an alternative to builtin `KeySupport`, which may work better or worse depending on the firmware. |
| [`OpenPartitionDxe`](https://github.com/acidanthera/OpenCorePkg)**\*** | Partition management driver with Apple Partitioning Scheme support. This driver can be used to support loading older DMG recoveries such as OS X 10.9 using Apple Partitioning Scheme, or for loading other macOS Installers where these were created using the Apple Partitioning Scheme (creating macOS Installers using GPT avoids the need for this). OpenDuet already includes this driver. |
| [`OpenVariableRuntimeDxe`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#emunvram) offering emulated NVRAM support. OpenDuet already includes this driver. |
| [`Ps2KeyboardDxe`](https://github.com/acidanthera/audk)**\*** | PS/2 keyboard driver from `MdeModulePkg`. `OpenDuetPkg` and some types of firmware may not include this driver, but it is necessary for PS/2 keyboard to work. Note, unlike `OpenUsbKbDxe` this driver has no `AppleKeyMapAggregator` support and thus requires `KeySupport` to be enabled. |
| [`Ps2MouseDxe`](https://github.com/acidanthera/audk)**\*** | PS/2 mouse driver from `MdeModulePkg`. Some very old laptop firmware may not include this driver but it is necessary for the touchpad to work in UEFI graphical interfaces such as `OpenCanopy`. |
| [`OpenHfsPlus`](https://github.com/acidanthera/OpenCorePkg)**\*** | HFS file system driver with bless support. This driver is an alternative to a closed source `HfsPlus` driver commonly found in Apple firmware. While it is feature complete, it is approximately 3 times slower and is yet to undergo a security audit. |
| [`ResetNvramEntry`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#uefiresetnvram) implementing `OC_BOOT_ENTRY_PROTOCOL` to add a configurable `Reset NVRAM` entry to the boot picker menu. |
| [`ToggleSipEntry`](https://github.com/acidanthera/OpenCorePkg)**\*** | [OpenCore plugin](#uefitogglesip) implementing `OC_BOOT_ENTRY_PROTOCOL` to add a configurable `Toggle SIP` entry to the boot picker menu. |
| [`UsbMouseDxe`](https://github.com/acidanthera/audk)**\*** | USB mouse driver from `MdeModulePkg`. Some virtual machine firmware such as OVMF may not include this driver but it is necessary for the mouse to work in UEFI graphical interfaces such as `OpenCanopy`. |
| [`XhciDxe`](https://github.com/acidanthera/audk)**\*** | XHCI USB controller support driver from `MdeModulePkg`. This driver is included in most types of firmware starting with the Sandy Bridge generation. For earlier firmware or legacy systems, it may be used to support external USB 3.0 PCI cards. |

Driver marked with **\*** are bundled with OpenCore. To compile the drivers from UDK (EDK II) the same command used for OpenCore compilation can be taken, but choose a corresponding package:

```
git clone https://github.com/acidanthera/audk UDK
cd UDK
source edksetup.sh
make -C BaseTools
build -a X64 -b RELEASE -t XCODE5 -p FatPkg/FatPkg.dsc
build -a X64 -b RELEASE -t XCODE5 -p MdeModulePkg/MdeModulePkg.dsc
```

## Tools and Applications

Standalone tools may help to debug firmware and hardware. Some of the known tools are listed below. While some tools can be launched from within OpenCore (Refer to the [Tools](#misctools) subsection for more details), most should be run separately either directly or from `Shell`.

To boot into OpenShell or any other tool directly save `OpenShell.efi` under the name of `EFI\BOOT\BOOTX64.EFI` on a FAT32 partition. It is typically unimportant whether the partition scheme is `GPT` or `MBR`.

While the previous approach works both on Macs and other computers, an alternative Mac-only approach to bless the tool on an HFS+ or APFS volume:

```
sudo bless --verbose --file /Volumes/VOLNAME/DIR/OpenShell.efi \
  --folder /Volumes/VOLNAME/DIR/ --setBoot
```

*Note 1*: `/System/Library/CoreServices/BridgeVersion.bin` should be copied to `/Volumes/VOLNAME/DIR`.\
*Note 2*: To be able to use the `bless` command, [disabling System Integrity Protection](https://developer.apple.com/library/archive/documentation/Security/Conceptual/System_Integrity_Protection_Guide/ConfiguringSystemIntegrityProtection/ConfiguringSystemIntegrityProtection.html) is necessary.\
*Note 3*: To be able to boot [Secure Boot](https://support.apple.com/HT208330) might be disabled if present.

Some of the known tools are listed below (builtin tools are marked with **\***):

|  |  |
|:---|:---|
| [`BootKicker`](https://github.com/acidanthera/OpenCorePkg)**\*** | Display Apple BootPicker menu (for Macs with compatible firmware). |
| [`ChipTune`](https://github.com/acidanthera/OpenCorePkg)**\*** | Test BeepGen protocol and generate audio signals of different style and length. |
| [`CleanNvram`](https://github.com/acidanthera/OpenCorePkg)**\*** | Reset NVRAM alternative bundled as a standalone tool. |
| [`CsrUtil`](https://github.com/acidanthera/OpenCorePkg)**\*** | Simple implementation of SIP-related features of Apple `csrutil`. |
| [`FontTester`](https://github.com/acidanthera/OpenCorePkg)**\*** | Render the console font pages which the `Builtin` renderer provides. |
| [`GopStop`](https://github.com/acidanthera/OpenCorePkg)**\*** | Test GraphicsOutput protocol with a [simple scenario](https://github.com/acidanthera/OpenCorePkg/tree/master/Application/GopStop). |
| [`KeyTester`](https://github.com/acidanthera/OpenCorePkg)**\*** | Test keyboard input in `SimpleText` mode. |
| [`MemTest86`](https://www.memtest86.com) | Memory testing utility. |
| [`OpenControl`](https://github.com/acidanthera/OpenCorePkg)**\*** | Unlock and lock back NVRAM protection for other tools to be able to get full NVRAM access when launching from OpenCore. |
| [`OpenShell`](https://github.com/acidanthera/OpenCorePkg)**\*** | OpenCore-configured [`UEFI Shell`](http://github.com/tianocore/edk2) for compatibility with a broad range of firmware. |
| [`PavpProvision`](https://github.com/acidanthera/OpenCorePkg) | Perform EPID provisioning (requires certificate data configuration). |
| [`ResetSystem`](https://github.com/acidanthera/OpenCorePkg)**\*** | Utility to perform system reset. Takes reset type as an argument: `coldreset`, `firmware`, `shutdown`, `warmreset`. Defaults to `coldreset`. |
| [`RtcRw`](https://github.com/acidanthera/OpenCorePkg)**\*** | Utility to read and write RTC (CMOS) memory. |
| [`ControlMsrE2`](https://github.com/acidanthera/OpenCorePkg)**\*** | Check `CFG Lock` (MSR `0xE2` write protection) consistency across all cores and change such hidden options on selected platforms. |
| [`TpmInfo`](https://github.com/acidanthera/OpenCorePkg)**\*** | Check Intel PTT (Platform Trust Technology) capability on the platform, which allows using fTPM 2.0 if enabled. The tool does not check whether fTPM 2.0 is actually enabled. |

## OpenCanopy

OpenCanopy is a graphical OpenCore user interface that runs in `External` `PickerMode` and relies on [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) `OcBootManagementLib` similar to the builtin text interface.

OpenCanopy requires graphical resources located in `Resources` directory to run. Sample resources (fonts and images) can be found in [OcBinaryData repository](https://github.com/acidanthera/OcBinaryData). Customised icons can be found over the internet (e.g. [here](https://github.com/blackosx/OpenCanopyIcons) or [there](https://applelife.ru/threads/kastomizacija-opencanopy.2945020/)).

OpenCanopy provides full support for `PickerAttributes` and offers a configurable builtin icon set. The chosen icon set may depend on the `background-color` and `DefaultBackgroundColor` variable values. Refer to `PickerVariant` for more details.

Predefined icons are saved in the `PickerVariant`-derived subdirectory of the `\EFI\OC\Resources\Image` directory. A full list of supported icons (in `.icns` format) is provided below. When optional icons are missing, the closest available icon will be used. External entries will use `Ext`-prefixed icon if available (e.g. `OldExtHardDrive.icns`).

*Note*: In the following all dimensions are normative for the 1x scaling level and shall be scaled accordingly for other levels.

- `Cursor` — Mouse cursor (mandatory, up to 144x144).

- `Selected` — Selected item (mandatory, 144x144).

- `Selector` — Selecting item (mandatory, up to 144x40).

- `SetDefault` — Selecting default (mandatory, up to 144x40; must be same width as `Selector`).

- `Left` — Scrolling left (mandatory, 40x40).

- `Right` — Scrolling right (mandatory, 40x40).

- `HardDrive` — Generic OS (mandatory, 128x128).

- `Background` — Centred background image.

- `Apple` — Apple OS (128x128).

- `AppleRecv` — Apple Recovery OS (128x128).

- `AppleTM` — Apple Time Machine (128x128).

- `Windows` — Windows (128x128).

- `OpticalDrive` — Optical disc drive (128x128).

- `SdCard` — SD card (128x128).

- `Other` — Custom entry (see `Entries`, 128x128).

- `ResetNVRAM` — Reset NVRAM system action or tool (128x128).

- `Shell` — Entry with UEFI Shell name for e.g. `OpenShell` (128x128).

- `Tool` — Any other tool (128x128).

Predefined labels are saved in the `\EFI\OC\Resources\Label` directory. Each label has `.lbl` or `.l2x` suffix to represent the scaling level. Full list of labels is provided below. All labels are mandatory.

- `EFIBoot` — Generic OS.

- `Apple` — Apple OS.

- `AppleRecv` — Apple Recovery OS.

- `AppleTM` — Apple Time Machine.

- `Windows` — Windows.

- `Other` — Custom entry (see `Entries`).

- `ResetNVRAM` — Reset NVRAM system action or tool.

- `SIPDisabled` — Toggle SIP tool with SIP disabled.

- `SIPEnabled` — Toggle SIP tool with SIP enabled.

- `Shell` — Entry with UEFI Shell name (e.g. `OpenShell`).

- `FirmwareSettings` — Firmware settings menu entry.

- `Tool` — Any other tool.

*Note*: All labels must have a height of exactly 12 px. There is no limit for their width.

Label and icon generation can be performed with bundled utilities: `disklabel` and `icnspack`. Font is Helvetica 12 pt times scale factor.

Font format corresponds to [AngelCode binary BMF](https://www.angelcode.com/products/bmfont). While there are many utilities to generate font files, currently it is recommended to use [dpFontBaker](https://github.com/danpla/dpfontbaker) to generate bitmap font ([using CoreText produces best results](https://github.com/danpla/dpfontbaker/pull/1)) and [fonverter](https://github.com/usr-sse2/fonverter) to export it to binary format.

## OpenRuntime

`OpenRuntime` is an OpenCore plugin implementing `OC_FIRMWARE_RUNTIME` protocol. This protocol implements multiple features required for OpenCore that are otherwise not possible to implement in OpenCore itself as they are needed to work in runtime, i.e. during operating system functioning. Feature highlights:

- NVRAM namespaces, allowing to isolate operating systems from accessing select variables (e.g. `RequestBootVarRouting` or `ProtectSecureBoot`).

- Read-only and write-only NVRAM variables, enhancing the security of OpenCore, Lilu, and Lilu plugins, such as VirtualSMC, which implements `AuthRestart` support.

- NVRAM isolation, allowing to protect all variables from being written from an untrusted operating system (e.g. `DisableVariableWrite`).

- UEFI Runtime Services memory protection management to workaround read-only mapping (e.g. `EnableWriteUnprotector`).

## OpenLegacyBoot

OpenLegacyBoot is an OpenCore plugin implementing `OC_BOOT_ENTRY_PROTOCOL`. It aims to detect and boot legacy installed operating systems on supported systems, such as OpenDuet and Mac models capable of legacy booting.

Usage:

- Add `OpenLegacyBoot.efi` and also optionally (see below) `OpenNtfsDxe.efi` to the `config.plist` `Drivers` section.

- Install Windows or another legacy operating system as normal if this has not been done earlier – OpenLegacyBoot is not involved in this stage and may be unable to boot from installation media such as a USB device.

- Reboot into OpenCore: the installed legacy operating system should appear and boot directly from OpenCore when selected.

OpenLegacyBoot does not require any additional filesystem drivers such as `OpenNtfsDxe.efi` to be loaded for base functionality, but loading them will enable the use of `.contentDetails` and `.VolumeIcon.icns` files for boot entry customisation.

### Configuration

No additional configuration should work well in most circumstances, but if required the following options for the driver may be specified in `UEFI/Drivers/Arguments`:

- `--hide-devices` - String value, no default.

  When this option is present and has one or more values separated by semicolons\
  (e.g. --hide-devices=PciRoot(0x0)/Pci(0x1F,0x2)/Sata(0x0,0xFFFF,0x0)/HD(2,GPT,...)), it disables scanning the specified disks for legacy operating system boot sectors.

## OpenLinuxBoot

OpenLinuxBoot is an OpenCore plugin implementing `OC_BOOT_ENTRY_PROTOCOL`. It aims to automatically detect and boot most Linux distros without additional configuration.

Usage is as follows:

- Add `OpenLinuxBoot.efi` and also typically (see below) `ext4_x64.efi` to the `config.plist` `Drivers` section.

- Make sure `RequestBootVarRouting` and `LauncherOption` are enabled in `config.plist`; it is also recommended to enable `HideAuxiliary` in order to hide older Linux kernels except when required (they are added as auxiliary entries and so may then be shown by pressing the `Spacebar` key in the OpenCore boot menu).

- Install Linux as normal if this has not been done earlier – OpenLinuxBoot is not involved in this stage.

- Reboot into OpenCore: the installed Linux distribution should just appear and boot directly from OpenCore when selected, which it does without chainloading via GRUB.

If OpenCore has already been manually set up to boot Linux, e.g. via `BlessOverride` or via `Entries` then then these settings may be removed so that the Linux distribution is not displayed twice in the boot menu.

It is recommended to install Linux with its default bootloader, even though this will not be actively used when booting via OpenLinuxBoot. This is because OpenLinuxBoot has to detect the correct kernel options to use, and does so by looking in files left by the default bootloader. If no bootloader was installed (or these options cannot be found) booting is still possible, but the correct boot options must be manually specified before OpenLinuxBoot will attempt to start the distro.

OpenLinuxBoot typically requires filesystem drivers that are not available in firmware, such as EXT4 and BTRFS drivers. These drivers can be obtained from external sources. Drivers tested in basic scenarios can be downloaded from [OcBinaryData](https://github.com/acidanthera/OcBinaryData). Be aware that these drivers are not tested for reliability in all scenarios, nor did they undergo tamper-resistance testing, therefore they may carry potential security or data-loss risks.

Most Linux distros require the [`ext4_x64`](https://github.com/acidanthera/OcBinaryData) driver, a few may require the [`btrfs_x64`](https://github.com/acidanthera/OcBinaryData) driver, and a few may require no additional file system driver: it depends on the filesystem of the boot partition of the installed distro, and on what filesystems are already supported by the system’s firmware. LVM is not currently supported - this is because it is not believed that there is currently a stand-alone UEFI LVM filesystem driver.

Be aware of the `SyncRuntimePermissions` quirk, which may need to be set to avoid early boot failure (typically halting with a black screen) of the Linux kernel, due to a firmware bug of some firmware released after 2017. When present and not mitigated by this quirk, this affects booting via OpenCore with or without OpenLinuxBoot.

After installing OpenLinuxBoot, it is recommended to compare the options shown in the OpenCore debug log when booting (or attempting to boot) a given distro against the options seen using the shell command `cat /proc/cmdline` when the same distro has been booted via its native bootloader. In general (for safety and security of the running distro) these options should match, and if they do not it is recommended to use the driver arguments below (in particular `LINUX_BOOT_ADD_RO`, `LINUX_BOOT_ADD_RW`, `autoopts:{PARTUUID}` and `autoopts`) to modify the options as required. Note however that the following differences are normal and do not need to be fixed:

- If the default bootloader is GRUB then the options generated by OpenLinuxBoot will not contain a `BOOT_IMAGE=...` value where the GRUB options do, and will contain an `initrd=...` value where the GRUB options do not.

- OpenLinuxBoot uses `PARTUUID` rather than filesystem `UUID` to identify the location of `initrd`, this is by design as UEFI filesystem drivers do not make Linux filesystem `UUID` values available.

- Less important graphics handover options (such as discussed in the Ubuntu example given in `autoopts` below) will not match exactly, this is not important as long as distro boots successfully.

If using OpenLinuxBoot with Secure Boot, users may wish to install a user built, user signed Shim bootloader giving SBAT and MOK integration, as explained in [OpenCore ShimUtils](https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/ShimUtils).

### Configuration

The default parameter values should work well with no changes under most circumstances, but if required the following options for the driver may be specified in `UEFI/Drivers/Arguments`:

- `flags` - Default: all flags are set except the following:

  - `LINUX_BOOT_ADD_RW`,

  - `LINUX_BOOT_LOG_VERBOSE`,

  - `LINUX_BOOT_LOG_GRUB_VARS` and

  - `LINUX_BOOT_ADD_DEBUG_INFO`.

  Available flags are:

  - `0x00000001` (bit `0`) — `LINUX_BOOT_SCAN_ESP`, Allows scanning for entries on EFI System Partition.

  - `0x00000002` (bit `1`) — `LINUX_BOOT_SCAN_XBOOTLDR`, Allows scanning for entries on Extended Boot Loader Partition.

  - `0x00000004` (bit `2`) — `LINUX_BOOT_SCAN_LINUX_ROOT`, Allows scanning for entries on Linux Root filesystems.

  - `0x00000008` (bit `3`) — `LINUX_BOOT_SCAN_LINUX_DATA`, Allows scanning for entries on Linux Data filesystems.

  - `0x00000080` (bit `7`) — `LINUX_BOOT_SCAN_OTHER`, Allows scanning for entries on file systems not matched by any of the above.

    The following notes apply to all of the above options:

    *Note 1*: Apple filesystems APFS and HFS are never scanned.

    *Note 2*: Regardless of the above flags, a file system must first be allowed by `Misc/Security/ScanPolicy` before it can be seen by OpenLinuxBoot or any other `OC_BOOT_ENTRY_PROTOCOL` driver.

    *Note 3*: It is recommended to enable scanning `LINUX_ROOT` and `LINUX_DATA` in both OpenLinuxBoot flags and `Misc/Security/ScanPolicy` in order to be sure to detect all valid Linux installs, since Linux boot filesystems are very often marked as `LINUX_DATA`.

  - `0x00000100` (bit `8`) — `LINUX_BOOT_ALLOW_AUTODETECT`, If set allows autodetecting and linking `vmlinuz*` and `init*` ramdisk files when `loader/entries` files are not found.

  - `0x00000200` (bit `9`) — `LINUX_BOOT_USE_LATEST`, When a Linux entry generated by OpenLinuxBoot is selected as the default boot entry in OpenCore, automatically switch to the latest kernel when a new version is installed.

    When this option is set, an internal menu entry id is shared between kernel versions from the same install of Linux. Linux boot options are always sorted highest kernel version first, so this means that the latest kernel version of the same install always shows as the default, with this option set.

    *Note*: This option is recommended on all systems.

  - `0x00000400` (bit `10`) — `LINUX_BOOT_ADD_RO`, This option applies to autodetected Linux only (i.e. not to BLSpec or Fedora-style distributions which have `/loader/entries/*.conf` files). Some distributions run a filesystem check on loading which requires the root filesystem to initially be mounted read-only via the `ro` kernel option, which requires this option to be added to the autodetected options. Set this bit to add this option on autodetected distros; should be harmless but very slightly slow down boot time (due to required remount as read-write) on distros which do not require it. When there are multiple distros and it is required to specify this option for specific distros only, use `autoopts:{PARTUUID}+=ro` to manually add the option where required, instead of using this flag.

  - `0x00000800` (bit `11`) — `LINUX_BOOT_ADD_RW`, Like `LINUX_BOOT_ADD_RO`, this option applies to autodetected Linux only. It is not required for most distros (which usually require either `ro` or nothing to be added to detected boot options), but is required on some Arch-derived distros, e.g. EndeavourOS. When there are multiple distros and it is required to specify this option for specific distros only, use `autoopts:{PARTUUID}+=rw` to manually add the option where required, instead of using this flag. If this option and `LINUX_BOOT_ADD_RO` are both specified, only this option is applied and `LINUX_BOOT_ADD_RO` is ignored.

  - `0x00002000` (bit `13`) — `LINUX_BOOT_ALLOW_CONF_AUTO_ROOT`, In some instances of `BootLoaderSpecByDefault` in combination with `ostree`, the `/loader/entries/*.conf` files do not specify a required `root=...` kernel option – it is added by GRUB. If this bit is set and this situation is detected, then automatically add this option. (Required for example by Endless OS.)

  - `0x00004000` (bit `14`) — `LINUX_BOOT_LOG_VERBOSE`, Add additional debug log info about files encountered and autodetect options added while scanning for Linux boot entries.

  - `0x00008000` (bit `15`) — `LINUX_BOOT_ADD_DEBUG_INFO`, Adds a human readable file system type, followed by the first eight characters of the partition’s unique partition uuid, to each generated entry name. Can help with debugging the origin of entries generated by the driver when there are multiple Linux installs on one system.

  - `0x00010000` (bit `16`) — `LINUX_BOOT_LOG_GRUB_VARS`, When a `BootLoaderSpecByDefault` setup is detected, log available GRUB variables found in `grub2/grubenv` and `grub2/grub.cfg`.

  - `0x00020000` (bit `17`) — `LINUX_BOOT_FIX_TUNED`, In some circumstances, such as after upgrades which add TuneD to existing systems, the TuneD system tuning plugin may add its GRUB variables to `loader/entries/*.conf` files but not initialise them in `grub2/grub.cfg`. In order to avoid incorrect boots, OpenLinuxBoot treats used, non-initialised GRUB variables as an error. When this flag is set, empty values are added for the TuneD variables `tuned_params` and `tuned_initrd` if they are not present. This is required for OpenLinuxBoot on TuneD systems with this problem, and harmless otherwise.

  Flag values can be specified in hexadecimal beginning with `0x` or in decimal, e.g. `flags=0x80` or `flags=128`. It is also possible to specify flags to add or remove, using syntax such as `flags+=0xC000` to add all debugging options or `flags-=0x400` to remove the `LINUX_BOOT_ADD_RO` option.

- `autoopts:{PARTUUID}[+]="{options}"` - Default: not set.

  Allows manually specifying kernel options to use in autodetect mode for a given partition only. Replace the text `{PARTUUID}` with the specific partition UUID on which the kernels are stored (in normal layout, the partition which contains `/boot`), e.g. `autoopts:11223344-5566-7788-99aa-bbccddeeff00+="vt.handoff=7"`. If specified with `+=` then these options are used in addition to any autodetected options, if specified with `=` they are used instead. Used for autodetected Linux only – values specified here are never used for entries created from `/loader/entries/*.conf` files.

  *Note*: The `PARTUUID` value to be specified here is typically the same as the `PARTUUID` seen in `root=PARTUUID=...` in the Linux kernel boot options (view using `cat /proc/cmdline`). Alternatively, and for more advanced scenarios, it is possible to examine how the distro’s partitions are mounted using the Linux `mount` command, and then find out the partuuid of relevant mounted partitions by examining the output of `ls -l /dev/disk/by-partuuid`.

- `autoopts[+]="{options}"` - Default: None specified.

  Allows manually specifying kernel options to use in autodetect mode. The alternative format `autoopts:{PARTUUID}` is more suitable where there are multiple distros, but `autoopts` with no PARTUUID required may be more convenient for just one distro. If specified with `+=` then these are used in addition to autodetected options, if specified with `=` they are used instead. Used for autodetected Linux only – values specified here are never used for entries created from `/loader/entries/*.conf` files.

  As example usage, it is possible to use `+=` format to add a `vt.handoff` options, such as `autoopts+="vt.handoff=7"` or `autoopts+="vt.handoff=3"` (check `cat /proc/cmdline` when booted via the distro’s default bootloader) on Ubuntu and related distros, in order to add the `vt.handoff` option to the auto-detected GRUB defaults, and avoid a flash of text showing before the distro splash screen.

### Additional information

OpenLinuxBoot can detect the `loader/entries/*.conf` files created according to the [Boot Loader Specification](https://systemd.io/BOOT_LOADER_SPECIFICATION/) or the closely related [Fedora BootLoaderSpecByDefault](https://fedoraproject.org/wiki/Changes/BootLoaderSpecByDefault). The former is specific to systemd-boot and is used by Arch Linux, the latter applies to most Fedora-related distros including Fedora itself, RHEL and variants.

Where the above files are not present, OpenLinuxBoot can autodetect and boot `{boot}/vmlinuz*` kernel files directly. It links these automatically – based on the kernel version in the filename – to their associated `{boot}/init*` ramdisk files. This applies to most Debian-related distros, including Debian itself, Ubuntu and variants.

When autodetecting in `/boot` as part of the root filesystem, OpenLinuxBoot looks in `/etc/default/grub` for kernel boot options and `/etc/os-release` for the distro name. When autodetecting in a standalone boot partition (i.e. when `/boot` has its own mount point), OpenLinuxBoot cannot autodetect kernel arguments and all kernel arguments except `initrd=...` must be fully specified by hand using `autoopts=...` or `autoopts:{partuuid}=...` (`+=` variants of these options will not work, as these only add additional arguments).

Fedora `BootLoaderSpecByDefault` (but not pure Boot Loader Specification) can expand GRUB variables in the `*.conf` files – and this is used in practice in certain distros such as CentOS. In order to handle this correctly, when this situation is detected OpenLinuxBoot extracts all variables from `{boot}/grub2/grubenv` and also any unconditionally set variables from `{boot}/grub2/grub.cfg`, and then expands these where required in `*.conf` file entries.

The only currently supported method of starting Linux kernels from OpenLinuxBoot relies on their being compiled with EFISTUB. This applies to almost all modern distros, particularly those which use systemd. Note that most modern distros use systemd as their system manager, even though most do not use systemd-boot as their bootloader.

systemd-boot users (probably almost exclusively Arch Linux users) should be aware that OpenLinuxBoot does not support the systemd-boot–specific [Boot Loader Interface](https://systemd.io/BOOT_LOADER_INTERFACE/); therefore `efibootmgr` rather than `bootctl` must be used for any low-level Linux command line interaction with the boot menu.

## OpenNetworkBoot

OpenNetworkBoot is an OpenCore plugin implementing `OC_BOOT_ENTRY_PROTOCOL`. It enables PXE and HTTP(S) Boot options in the OpenCore menu if these are supported by the underlying firmware, or if the required network boot drivers have been loaded using OpenCore.

It has additional support for loading `.dmg` files and their associated `.chunklist` file over HTTP(S) Boot, allowing macOS recovery to be started over HTTP(S) Boot: if either extension is seen in the HTTP(S) Boot URI then the other file of the pair is automatically loaded as well, and both are passed to OpenCore to verify and boot from the DMG file.

PXE Boot is already supported on most firmware, so in most cases PXE Boot entries should appear as soon as the driver is loaded. Using the additional network boot drivers provided with OpenCore, when needed, HTTP(S) Boot should be available on most firmware even if not natively supported.

Detailed information about the available network boot drivers and how to configure PXE and HTTP(S) Boot is provided on [this page](https://github.com/acidanthera/OpenCorePkg/blob/master/Platform/OpenNetworkBoot/README.md).

The below configuration options may be specified in the `Arguments` section for this driver.

*Note*: There is no problem if configuration options within `<Arguments>...</Arguments>` are given on multiple lines, and option values enclosed within quotes can also span multiple lines. This applies to all drivers which use OpenCore argument parsing, and can be particularly convenient when multiple long options such as `uri`, `static4` and particularly `enroll-cert` may be needed.

- `aux` - Boolean flag, enabled if present.

  If specified the driver will generate auxiliary boot entries.

- `delete-all-certs[:{OWNER_GUID}]` - Default: not set.

  If specified, delete all certificates present for `OWNER_GUID`. `OWNER_GUID` is optional, and will default to all zeros if not specified.

- `delete-cert[:{OWNER_GUID}]="{cert-text}"` - Default: not set.

  If specified, delete the given certificate(s) for HTTPS Boot. The certificate(s) can be specified as a multi-line PEM value between double quotes. A single PEM file can contain one or more certicates. Multiple instances of this option can be used to delete multiple different PEM files, if required. `OWNER_GUID` is optional, and will default to all zeros if not specified.

- `enroll-cert[:{OWNER_GUID}]="{cert-text}"` - Default: not set.

  If specified, enroll the given certificate(s) for HTTPS Boot. The certificate(s) can be specified as a multi-line PEM value between double quotes. A single PEM file can contain one or more certicates. Multiple instances of this option can be used to enroll multiple different PEM files, if required. `OWNER_GUID` is optional, and will default to all zeros if not specified.

- `http` - Boolean flag, enabled if present.

  If specified enable HTTP(S) Boot. Disable PXE Boot unless the `pxe` flag is also present. If neither flag is present, both are enabled by default.

- `https` - Boolean flag, enabled if present.

  If enabled, allow only `https://` URIs for HTTP(S) Boot. Additionally has the same behaviour as the `http` flag.

- `ipv4` - Boolean flag, enabled if present.

  If specified enable IPv4 for PXE and HTTP(S) Boot. Disable IPV6 unless the `ipv6` flag is also present. If neither flag is present, both are enabled by default.

- `ipv6` - Boolean flag, enabled if present.

  If specified enable IPv6 for PXE and HTTP(S) Boot. Disable IPV4 unless the `ipv4` flag is also present. If neither flag is present, both are enabled by default.

- `pxe` - Boolean flag, enabled if present.

  If specified enable PXE Boot, and disable HTTP(S) Boot unless the `http` or `https` flags are present. If none of these flags are present, both PXE and HTTP(S) Boot are enabled by default.

- `static4:{MAC_ADDR}[\VLAN_ID][="{IP},{MASK},{GATEWAY}[,{DNS}]"]` - String value.

  Specify static IPv4 address for the network interface with the MAC address given by `MAC_ADDR`. `MAC_ADDR` must be specified as 12 consecutive hex digits, with no spaces, colons or hyphens separating digit pairs. In some advanced use-cases such as iSCSI, the MAC address length may be some other even number length of hex digits. The required MAC address can be found in the names of the boot options produced by this driver. Note that hyphens separating digit pairs must be removed, as compared to the format displayed in boot option names. It is also possible to specify a VLAN ID to use on the interface, by adding a backslash followed by a 4 digit hex representation of the VLAN ID following the MAC address. The VLAN ID will also be shown in the boot entry name, but note that it must be converted from decimal in the boot entry name to a 4 digit hex number in this option.

  Required elements in value are IP address in `IP`, network mask in `MASK` and gateway in `GATEWAY`. Optional is an additional space separated list of one or more DNS servers in `DNS`. `DNS` will be needed if the boot file URI includes a domain name rather than an IP address.

  `MAC_ADDR` is not optional.

  If value is omitted, then any static IP for this MAC address (and VLAN ID when present) will be deleted.

  - Example 1: `static4:112233445566="192.168.1.20,255.255.255.0,192.168.1.1,8.8.8.8 4.4.4.4"`.

  - Example 2: `static4:112233445566\0001="10.0.0.2,255.255.255.0,10.0.0.1"`.

  *Note 1*: This option is written to NVRAM and will remain present even if the option is removed from the driver `Arguments`, unless an alternative value is written or the value deleted, using this option.

  *Note 2*: This setting will normally cause a static IP to be assigned during pre-boot, even in vendor-provided network stacks. However, due to a quirk of the design of PXE and HTTP boot, any such static assignment will then be ignored and DHCP used instead, during network boot. The OpenCore network stack (specifically `HttpBootDxe.efi`) is unusual in that it will allow HTTP boot from a static IP address, as long as an HTTP boot URI has also been specified, using the `uri` option for this driver (or e.g. in the OVMF admin screens if using OVMF, or similar options where present in other firmeare). If HTTP boot from static IP is required, then any pre-existing vendor-specific version of `HttpBootDxe.efi` will need to be unloaded (see `UEFI` `Unload` option) and the OpenCore version used instead.

  *Note 3*: If `Ip4Dxe` is loaded before OpenCore then any setting here will only take effect after one reboot (during which network boot is not attempted). If `Ip4Dxe` is loaded after `OpenNetworkBoot` the setting will take effect immediately.

  *Note 4*: In the majority of cases this option is not required, and the default DHCP behaviour should be preferred, since IP address conflicts are automatically avoided, and any IP address assigned by DHCP during network boot will normally automatically match the IP address assigned in-OS, as the same MAC address is used in both cases.

- `uri` - String value, no default.

  If present, specify the URI to use for HTTP(S) Boot. If not present then DHCP boot options must be enabled on the network in order for HTTP(S) Boot to know what to boot.

### OpenNetworkBoot Certificate Management

Certificates are enrolled to NVRAM storage, therefore once a certificate has been enrolled, it will remain enrolled even if the `enroll-cert` config option is removed. `delete-cert` or `delete-all-certs` should be used to remove enrolled certificates.

Checking for certificate presence by the `enroll-cert` and `delete-cert` options uses the simple algorithm of matching by exact file contents, not by file meaning. The intended usage is to leave an `enroll-cert` option present in the config file until it is time to delete it, e.g. after another more up-to-date `enroll-cert` option has been added and tested. At this point the user can change `enroll-cert` to `delete-cert` for the old certificate.

Certificate options are processed one at a time, in order, and each will potentially make changes to the certificate NVRAM storage. However each option will not change the NVRAM store if it is already correct for the option at that point in time (e.g. will not enroll a certificate if it is already enrolled). Avoid combinations such as `delete-all-certs` followed by `enroll-cert`, as this will modify the NVRAM certificate storage twice on every boot. However a combination such as `delete-cert="{certA-text}"` followed by `enroll-cert="{certB-text}"` (with `certA-text` and `certB-text` different) is safe, because certA will only be deleted if it is present and certB will only be added if it is not present, therefore no NVRAM changes will be made on the second and subsequent boots with these options.

In some cases (such as OVMF with https:// boot support) the `OpenNetworkBoot` certificate configuration options manage the same certificates as those seen in the firmware UI. In other cases of vendor customised HTTPS Boot firmware, the certificates managed by this driver will be separate from those managed by firmware.

When using the debug version of this driver, the OpenCore debug log includes `NETB:` entries that show which certificates are enrolled and removed by these options, and which certificates are present after all certificate configuration options have been processed.

## Other Boot Entry Protocol drivers

In addition to the [OpenLinuxBoot](#uefilinux) and [OpenNetworkBoot](#uefinetboot) plugins, the following `OC_BOOT_ENTRY_PROTOCOL` plugins are made available to add optional, configurable boot entries to the OpenCore boot picker.

### ResetNvramEntry

Adds a menu entry which resets NVRAM and immediately restarts. Additionally adds support for hotkey `CMD+OPT+P+R` to perform the same action. Note that on some combinations of firmware and drivers, the `TakeoffDelay` option must be configured in order for this and other builtin hotkeys to be reliably detected.

*Note 1*: It is known that some Lenovo laptops have a firmware bug, which makes them unbootable after performing NVRAM reset. Refer to [acidanthera/bugtracker#995](https://github.com/acidanthera/bugtracker/issues/995) for details.

*Note 2*: If `LauncherOption` is set to `Full` or `Short` then the OpenCore boot entry is protected. Resetting NVRAM will normally erase any other boot options not specified via `BlessOverride`, for example Linux installations to custom locations and not using the `OpenLinuxBoot` driver, or user-specified UEFI boot menu entries. To obtain reset NVRAM functionality which does not remove other boot options, it is possible to use the `--preserve-boot` option (though see the warning specified).

The following configuration options may be specified in the `Arguments` section for this driver:

- `--preserve-boot` - Boolean flag, enabled if present.

  If enabled, BIOS boot entries are not cleared during NVRAM reset. This option should be used with caution, as some boot problems can be fixed by clearing these entries.

- `--apple` - Boolean flag, enabled if present.

  On Apple firmware only, this performs a system NVRAM reset. This can result in additional, desirable operations such as NVRAM garbage collection. This is achieved by setting the `ResetNVRam` NVRAM variable. Where available, this has the same effect as pressing `CMD+OPT+P+R` during native boot, although note that if accessed from the menu entry only one boot chime will be heard.

  *Note 1*: Due to using system NVRAM reset, this option is not compatible with the `--preserve-boot` option and will override it, therefore all BIOS boot entries will be removed.

  *Note 2*: Due to using system NVRAM reset, the OpenCore boot option cannot be preserved and OpenCore will have to either be reselected in the native boot picker or re-blessed.

  *Note 3*: On non-Apple hardware, this option will still set this variable but the variable will not be recognised by the firmware and no NVRAM reset will happen.

### ToggleSipEntry

Provides a boot entry for enabling and disabling System Integrity Protection (SIP) in OpenCore picker.

While macOS is running, SIP involves multiple configured software protection systems, however all the information about which of these protections to enable is stored in the single Apple NVRAM variable `csr-active-config`. As long as this variable is set before macOS startup, SIP will be fully configured, so setting the variable using this boot option (or in any other way, before macOS starts) has exactly the same end result as configuring SIP using the `csrutil` command in macOS Recovery.

`csr-active-config` will be toggled between `0` for enabled, and a user-specified or default value for disabled.

Options for the driver should be specified as plain text values separated by whitespace in the `Arguments` section of `Driver` entry. Available options are:

- `--show-csr` - Boolean flag, enabled if present.

  If enabled, show the current hexadecimal value of `csr-active-config` in the boot entry name. This option will not work in OpenCanopy when used in combination with `OC_ATTR_USE_GENERIC_LABEL_IMAGE` in `PickerAttributes`.

- Numerical value - Default value `0x27F`.

  Specify the `csr-active-config` value to use to disabled SIP. This can be specified as hexadecimal, beginning with `0x`, or as decimal. For more info see Note 2 below.

*Note 1*: It is recommended not to run macOS with SIP disabled. Use of this boot option may make it easier to quickly disable SIP protection when genuinely needed - it should be re-enabled again afterwards.

*Note 2*: The default value for disabling SIP with this boot entry is `0x27F`. For comparison, `csrutil disable` with no other arguments on macOS Big Sur and Monterey sets `0x7F`, and on Catalina it sets `0x77`. The OpenCore default value of `0x27F` is a variant of the Big Sur and Monterey value, chosen as follows:

- `CSR_ALLOW_UNAPPROVED_KEXTS` (`0x200`) is included in the default value, since it is generally useful, in the case where you need to have SIP disabled anyway, to be able to install unsigned kexts without manual approval in System Preferences.

- `CSR_ALLOW_UNAUTHENTICATED_ROOT` (`0x800`) is not included in the default value, as it is very easy when using it to inadvertently break OS seal and prevent incremental OTA updates.

- If unsupported bits from a later OS are specified in `csr-active-config` (e.g. specifying `0x7F` on Catalina) then `csrutil status` will report that SIP has a non-standard value, however protection will be functionally the same.

### FirmwareSettings

Adds a menu entry which will reboot into UEFI firmware settings, when supported. No menu entry added and logs a warning when not supported.

## AudioDxe

High Definition Audio (HDA) support driver in UEFI firmware for most Intel and some other analog audio controllers.

*Note*: AudioDxe is a staging driver, refer to [acidanthera/bugtracker#740](https://github.com/acidanthera/bugtracker/issues/740) for known issues.

### Configuration

Most UEFI audio configuration is handled via the [`UEFI Audio Properties`](#uefiaudioprops) section, but in addition some of the following configuration options may be required in order to allow AudioDxe to correctly drive certain devices. All options are specified as text strings, separated by space if more than one option is required, in the `Arguments` property for the driver within the `UEFI/Drivers` section:

- `--codec-setup-delay` - Integer value, default `0`.

  Amount of time in milliseconds to wait for all widgets to come fully on, applied per codec during driver connection phase. In most systems this should not be needed and a faster boot will be achieved by using `Audio` section `SetupDelay` if any audio setup delay is required. Where required, values of up to one second may be needed.

- `--force-codec` - Integer value, no default.

  Force use of an audio codec, this value should be equal to `Audio` section `AudioCodec`. Can result in faster boot especially when used in conjunction with `--force-device`.

- `--force-device` - String value, no default.

  When this option is present and has a value (e.g. `--force-device=PciRoot(0x0)/Pci(0x1f,0x3)`), it forces AudioDxe to connect to the specified PCI device, even if the device does not report itself as an HDA audio controller.

  During driver connection, AudioDxe automatically provides audio services on all supported codecs of all available HDA controllers. However, if the relevant controller is misreporting its identity (typically, it will be reporting itself as a legacy audio device instead of an HDA controller) then this argument may be required.

  Applies if the audio device can be made to work in macOS, but shows no sign of being detected by AudioDxe (e.g. when including `DEBUG_INFO` in `DisplayLevel` and using a DEBUG build of AudioDxe, no controller and codec layout information is displayed during the `Connecting drivers...` phase of OpenCore log).

- `--gpio-setup` - Default value is `0` (GPIO setup disabled) if argument is not provided, or `7` (all GPIO setup stages stages enabled) if the argument is provided with no value.

  Available values, which may be combined by adding, are:

  - `0x00000001` (bit `0`) — `GPIO_SETUP_STAGE_DATA`, set GPIO pin data high on specified pins. Required e.g. on `MacBookPro10,2` and `MacPro5,1`.

  - `0x00000002` (bit `1`) — `GPIO_SETUP_STAGE_DIRECTION`, set GPIO data direction to output on specified pins. Required e.g. on `MacPro5,1`.

  - `0x00000004` (bit `2`) — `GPIO_SETUP_STAGE_ENABLE`, enable specified GPIO pins. Required e.g. on `MacPro5,1`.

  If audio appears to be ‘playing’ on the correct codec, e.g. based on the debug log, but no sound is heard on any channel, it is suggested to use `--gpio-setup` (with no value) in the AudioDxe driver arguments. If specified with no value, all stages will be enabled (equivalent of specifying `7`). If this produces sound, it is then possible to try fewer bits, e.g. `--gpio-setup=1`, `--gpio-setup=3`, to find out which stages are actually required.

  *Note*: Value `7` (all flags enabled) of this option – as required for the `MacPro5,1` – is compatible with most systems, but is known to cause problems with sound (previous sounds are not allowed to finish before new sounds start) on a small number of other systems, hence this option is not enabled by default.

- `--gpio-pins` - Default: `0`, auto-detect.

  Specifies which GPIO pins should be operated on by `--gpio-setup`. This is a bit mask, with possible values from `0x0` to `0xFF`. The usable maximum depends on the number if available pins on the audio out function group of the codec in use, e.g. it is `0x3` (lowest two bits) if two GPIO pins are present, `0x7` if three pins are present, etc.

  When `--gpio-setup` is enabled (i.e. non-zero), then `0` is a special value for `--gpio-pins`, meaning that the pin mask will be auto-generated based on the reported number of GPIO pins on the specified codec (see `AudioCodec`), e.g. if the codec’s audio out function group reports 4 GPIO pins, a mask of `0xF` will be used. The value in use can be seen in the debug log in a line such as:

  `HDA: GPIO setup on pins 0x0F - Success`

  Values for driver parameters can be specified in hexadecimal beginning with `0x` or in decimal, e.g. `--gpio-pins=0x12` or `--gpio-pins=18`.

- `--restore-nosnoop` - Boolean flag, enabled if present.

  AudioDxe clears the Intel HDA No Snoop Enable (NSNPEN) bit. On some systems, this change must be reversed on exit in order to avoid breaking sound in Windows or Linux. If so, this flag should be added to AudioDxe driver arguments. Not enabled by default, since restoring the flag can prevent sound from working in macOS on some other systems.

- `--use-conn-none` - Boolean flag, enabled if present.

  On some sound cards enabling this option will enable additional usable audio channels (e.g. the bass or treble speaker of a pair, where only one is found without it).

  *Note*: Enabling this option may increase the available channels, in which case any custom setting of `AudioOutMask` may need to be changed to match the new channel list.

## OpenVariableRuntimeDxe

Provides in-memory emulated NVRAM implementation. This can be useful on systems with fragile (e.g. MacPro5,1, see discussion linked from this [forum post](https://forums.macrumors.com/posts/30945127)) or incompatible NVRAM implementations. This driver is included by default in OpenDuet.

In addition to installing emulated NVRAM, this driver additionally installs an OpenCore compatible protocol enabling the following:

- NVRAM values are loaded from `NVRAM/nvram.plist` (or from `NVRAM/nvram.fallback` if it is present and `NVRAM/nvram.plist` is missing) on boot

- The Reset NVRAM option installed by the `ResetNvramEntry` driver removes the above files instead of affecting underlying NVRAM

- `CTRL+Enter` in the OpenCore bootpicker updates or creates `NVRAM/nvram.plist`

Recommended configuration settings for this driver:

- `OpenVariableRuntimeDxe.efi` loaded using `LoadEarly=true`. OpenDuet users should not load this driver, as a firmware driver serving the same purpose is included in OpenDuet.

- `OpenRuntime.efi` specified after `OpenVariableRuntimeDxe.efi` (when applicable), also loaded using `LoadEarly=true` for correct operation of `RequestBootVarRouting`.

  - `RequestBootVarRouting` is never strictly needed while using emulated NVRAM, but it can be convenient to leave it set on a system which needs to switch between real and emulated NVRAM.

  - `RequestBootVarRouting` is never required on an OpenDuet system, since there are no BIOS-managed boot entries to protect, therefore on OpenDuet recommended settings are `LoadEarly=false` for `OpenRuntime.efi` and `RequestBootVarRouting=false`.

- `LegacySchema` populated.

  - For simpler testing (allows arbitrary test variables), and future-proofing against changes in the variables required by macOS updates, use `<string>*</string>` settings, as described in notes below.

  - For increased security, populate sections with known required keys only, as shown in OpenCore’s sample `.plist` files.

- `ExposeSensitiveData` with at least bit `0x1` set to make `boot-path` variable containing the OpenCore EFI partition UUID available to the `Launchd.command` script.

Variable loading happens prior to the NVRAM `Delete` (and `Add`) phases. Unless `LegacyOverwrite` is enabled, it will not overwrite any existing variable. Variables allowed for loading and for saving with `CTRL+Enter` must be specified in `LegacySchema`.

In order to allow changes to NVRAM within macOS to be captured and saved, an additional script must be installed. An example of such script can be found in [`Utilities/LogoutHook/Launchd.command`](https://github.com/acidanthera/OpenCorePkg/tree/master/Utilities/LogoutHook/Launchd.command).

*Note 1*: This driver requires working FAT write support in firmware, and sufficient free space on the OpenCore EFI partition for up to three saved NVRAM files.

*Note 2*: The `nvram.plist` (and `nvram.fallback` if present) files must have a root `plist dictionary` type and contain two fields:

- `Version` — `plist integer`, file version, must be set to 1.

- `Add` — `plist dictionary`, equivalent to `Add` from `config.plist`.

*Note 3*: When setting up legacy NVRAM, it can be convenient to set `<string>*</string>` as the value for the following three GUID keys in `LegacySchema`:

- 36C28AB5-6566-4C50-9EBD-CBB920F83843

- 7C436110-AB2A-4BBB-A880-FE41995C9F82

- 8BE4DF61-93CA-11D2-AA0D-00E098032B8C

This enables all variables saved by `Launchd.command` to be saved to `nvram.plist`, therefore it allows all arbitrary user test variables (e.g. as set by `sudo nvram foo=bar`) to be saved. Using this permissive policy is also future-proof against any changes in the variables which need to be passed from macOS update setup to the `macOS Installer` stage, in order for it to succeed. Nevertheless, once emulated NVRAM is set up, only allowing known strictly required variables (as shown in OpenCore’s sample `.plist` files) is considerably more secure. See also the following warning about the overall security of loading NVRAM variables from a non-vaulted file.

**Warning**: The ability to load NVRAM from a file on disk can be dangerous, as it passes unprotected data to firmware variable services. Only use when no hardware NVRAM implementation is provided by the firmware or when the NVRAM implementation available in firmware is incompatible or dangerously fragile (e.g. in a state where excessive use may cause bricked hardware).

### Managing macOS updates when using emulated NVRAM

OpenCore combined with `OpenVariableRuntimeDxe` will only use a given saved `nvram.plist` file once, if it is used to launch a `macOS Installer` boot entry. After that the used settings are moved to `nvram.used` and fallback settings, if any, from `nvram.fallback` are used instead. `Launchd.command` itself always copies the previous NVRAM settings to fallback, each time it saves new settings.

This strategy is used to work round the limitation that the `Launchd.command` script is not running, and therefore cannot save NVRAM changes (particularly default boot entry changes), during the second and subsequent restarts of the macOS installer.

In brief, this fallback strategy allows full or incremental OTA updates of recent macOS, which are started from within an existing macOS (with the `Launchd.command` script installed), to proceed without manual intervention.

However, for full installs, there can be more than one full restart back to the `macOS Installer` entry. In this case the fallback strategy will lose track of the correct startup item (i.e. `macOS Installer`) from the second reboot onwards. Equally, if installing to a drive other than the current default boot partition, this will not be automatically selected after the installer completes, as it would be when using non-emulated NVRAM. (This behaviour remains preferable to not having the fallback strategy, in which case a `macOS Installer` entry would be continually recreated in the picker menu, even once it no longer exists).

In both the above two cases it is recommended to use the following settings, to make it easy to manually control which boot entry is selected during the installer process:

- Set `ShowPicker=true`.

- Set `Timeout=0`.

- Set `DisableWatchdog=true`.

- If possible, start from a situation where there are no other pending `macOS Installer` entries in the boot menu (to avoid potential confusion as to which is relevant).

The first reboot should correctly select `macOS Installer`. For second and subsequent reboots, if a `macOS Installer` entry is still present it should be manually selected (using just Enter, not `CTRL+Enter`). Once a `macOS Installer` entry is no longer present, the entry for the new OS will still be automatically selected if it was the previous boot default. If not, it should be manually selected (at this point, `CTRL+Enter` is a good idea as any final remaining installation restarts will be to this entry).

*Note 1*: When using emulated NVRAM but not installing from within an existing installed macOS (i.e. when installing from within macOS Recovery, or from an installation USB), please refer to this [forum post](https://applelife.ru/posts/916248) (in Russian) for additional options.

*Note 2*: After upgrading from an earlier macOS version to macOS Sonoma, the `Launchd.command` script should be reinstalled, as a different strategy is required in order for NVRAM to be saved successfully.

*Note 3*: In macOS Sonoma the following additional constraints apply to the ESP partition on which OpenCore is installed, in order for the `Launchd.command` script to work successfully:

- It must not be set to automount.

- It must be unmounted again before shutdown or restart if it was manually mounted.

## Properties

1.  `APFS`\
    **Type**: `plist dict`\
    **Description**: Provide APFS support as configured in the [APFS Properties](#uefiapfsprops) section below.

2.  `AppleInput`\
    **Type**: `plist dict`\
    **Description**: Configure the re-implementation of the Apple Event protocol described in the [AppleInput Properties](#uefiappleinputprops) section below.

3.  `Audio`\
    **Type**: `plist dict`\
    **Description**: Configure audio backend support described in the [`Audio Properties`](#uefiaudioprops) section below.

    Unless documented otherwise (e.g. `ResetTrafficClass`) settings in this section are for UEFI audio support only (e.g. OpenCore generated boot chime and audio assist) and are unrelated to any configuration needed for OS audio support (e.g. `AppleALC`).

    UEFI audio support provides a way for upstream protocols to interact with the selected audio hardware and resources. All audio resources should reside in `\EFI\OC\Resources\Audio` directory. Currently the supported audio file formats are MP3 and WAVE PCM. While it is driver-dependent which audio stream format is supported, most common audio cards support 16-bit signed stereo audio at 44100 or 48000 Hz.

    Audio file path is determined by audio type, audio localisation, and audio path. Each filename looks as follows: `[audio type]_[audio localisation]_[audio path].[audio ext]`. For unlocalised files filename does not include the language code and looks as follows: `[audio type]_[audio path].[audio ext]`. Audio extension can either be `mp3` or `wav`.

    - Audio type can be `OCEFIAudio` for OpenCore audio files or `AXEFIAudio` for macOS bootloader audio files.

    - Audio localisation is a two letter language code (e.g. `en`) with an exception for Chinese, Spanish, and Portuguese. Refer to [`APPLE_VOICE_OVER_LANGUAGE_CODE` definition](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/Protocol/AppleVoiceOver.h) for the list of all supported localisations.

    - Audio path is the base filename corresponding to a file identifier. For macOS bootloader audio paths refer to [`APPLE_VOICE_OVER_AUDIO_FILE` definition](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Apple/Protocol/AppleVoiceOver.h). For OpenCore audio paths refer to [`OC_VOICE_OVER_AUDIO_FILE` definition](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Acidanthera/Protocol/OcAudio.h). The only exception is OpenCore boot chime file, which is `OCEFIAudio_VoiceOver_Boot.mp3`.

    Audio localisation is determined separately for macOS bootloader and OpenCore. For macOS bootloader it is set in `preferences.efires` archive in `systemLanguage.utf8` file and is controlled by the operating system. For OpenCore the value of `prev-lang:kbd` variable is used. When native audio localisation of a particular file is missing, English language (`en`) localisation is used. Sample audio files can be found in [OcBinaryData repository](https://github.com/acidanthera/OcBinaryData).

4.  `ConnectDrivers`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Perform UEFI controller connection after driver loading.

    This option is useful for loading drivers following UEFI driver model as they may not start by themselves. Examples of such drivers are filesystem or audio drivers. While effective, this option may not be necessary for drivers performing automatic connection, and may slightly slowdown the boot.

    *Note*: Some types of firmware, particularly those made by Apple, only connect the boot drive to speed up the boot process. Enable this option to be able to see all the boot options when running multiple drives.

5.  `Drivers`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Load selected drivers from `OC/Drivers` directory.

    To be filled with `plist dict` values, describing each driver. Refer to the [Drivers Properties](#uefidriversprops) section below.

6.  `Input`\
    **Type**: `plist dict`\
    **Description**: Apply individual settings designed for input (keyboard and mouse) in the [Input Properties](#uefiinputprops) section below.

7.  `Output`\
    **Type**: `plist dict`\
    **Description**: Apply individual settings designed for output (text and graphics) in the [Output Properties](#uefioutputprops) section below.

8.  `ProtocolOverrides`\
    **Type**: `plist dict`\
    **Description**: Force builtin versions of certain protocols described in the [ProtocolOverrides Properties](#uefiprotoprops) section below.

    *Note*: all protocol instances are installed prior to driver loading.

9.  `Quirks`\
    **Type**: `plist dict`\
    **Description**: Apply individual firmware quirks described in the [Quirks Properties](#uefiquirkprops) section below.

10. `ReservedMemory`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: To be filled with `plist dict` values, describing memory areas exclusive to specific firmware and hardware functioning, which should not be used by the operating system. Examples of such memory regions could be the second 256 MB corrupted by the Intel HD 3000 or an area with faulty RAM. Refer to the [ReservedMemory Properties](#uefirsvdprops) section below for details.

11. `Unload`\
    **Type**: `plist array`\
    **Failsafe**: Empty\
    **Description**: Unload specified firmware drivers.

    To be filled with `plist string` entries containing the names of firmware drivers to unload before loading the `Drivers` section. This setting is typically only required if a user-provided driver is a variant of an existing system firmware driver, and if the new driver would detect itself as partially loaded, or otherwise fail to operate correctly, if the old driver is not unloaded first.

    **Warning**: Unloading system firmware drivers is usually not required and not recommended. Poorly written drivers may crash when unloaded, or cause subsequent crashes (e.g by allowing themselves to be unloaded even though they have active dependencies). However standard UEFI network stack drivers should unload cleanly.

    *Note 1*: Drivers specified in this option will be unloaded in the reverse of the order in which they were loaded, regardless of the order in which they are specified here.

    *Note 2*: See `SysReport/Drivers/DriverImageNames.txt` for the list of drivers which this option can attempt to unload. The relevant name is the driver component name. Drivers are only listed if they implement `DriverBindingProtocol` and `LoadedImageProtocol`, and have an available component name.

    *Note 3*: The NVRAM `Lang` and `PlatformLang` variables are ignored when determining the driver component names recognised by this option, and listed in the `SysReport` file. This is in order to make unloading images stable across changes in these variables. The UEFI Shell `dh` command takes account of these variables, so in some circumstances may display different driver component names from those listed for this option, unless these variables are cleared.

## APFS Properties

1.  `EnableJumpstart`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Load embedded APFS drivers from APFS containers.

    An APFS EFI driver is bundled in all bootable APFS containers. This option performs the loading of signed APFS drivers (consistent with the `ScanPolicy`). Refer to the “EFI Jumpstart” section of the [Apple File System Reference](https://developer.apple.com/support/apple-file-system/Apple-File-System-Reference.pdf) for details.

2.  `GlobalConnect`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Perform full device connection during APFS loading.

    Every handle is connected recursively instead of the partition handle connection typically used for APFS driver loading. This may result in additional time being taken but can sometimes be the only way to access APFS partitions on certain firmware, such as those on older HP laptops.

3.  `HideVerbose`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Hide verbose output from APFS driver.

    APFS verbose output can be useful for debugging.

4.  `JumpstartHotPlug`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Load APFS drivers for newly connected devices.

    Permits APFS USB hot plug which enables loading APFS drivers, both at OpenCore startup and during OpenCore picker display. Disable if not required.

5.  `MinDate`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Minimal allowed APFS driver date.

    The APFS driver date connects the APFS driver with the calendar release date. Apple ultimately drops support for older macOS releases and APFS drivers from such releases may contain vulnerabilities that can be used to compromise a computer if such drivers are used after support ends. This option permits restricting APFS drivers to current macOS versions.

    - `0` — require the default supported release date of APFS in OpenCore. The default release date will increase with time and thus this setting is recommended. Currently set to 2021/01/01.

    - `-1` — permit any release date to load (strongly discouraged).

    - Other — use custom minimal APFS release date, e.g. `20200401` for 2020/04/01. APFS release dates can be found in OpenCore boot log and [`OcApfsLib`](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Acidanthera/Library/OcApfsLib.h).

6.  `MinVersion`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Minimal allowed APFS driver version.

    The APFS driver version connects the APFS driver with the macOS release. Apple ultimately drops support for older macOS releases and APFS drivers from such releases may contain vulnerabilities that can be used to compromise a computer if such drivers are used after support ends. This option permits restricting APFS drivers to current macOS versions.

    - `0` — require the default supported version of APFS in OpenCore. The default version will increase with time and thus this setting is recommended. Currently set to allow macOS Big Sur and newer (`1600000000000000`).

    - `-1` — permit any version to load (strongly discouraged).

    - Other — use custom minimal APFS version, e.g. `1412101001000000` from macOS Catalina 10.15.4. APFS versions can be found in OpenCore boot log and [`OcApfsLib`](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Acidanthera/Library/OcApfsLib.h).

## AppleInput Properties

1.  `AppleEvent`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Determine whether the OpenCore builtin or the OEM Apple Event protocol is used.

    This option determines whether the OEM Apple Event protocol is used (where available), or whether OpenCore’s reversed engineered and updated re-implementation is used. In general OpenCore’s re-implementation should be preferred, since it contains updates such as noticeably improved fine mouse cursor movement and configurable key repeat delays.

    - `Auto` — Use the OEM Apple Event implementation if available, connected and recent enough to be used, otherwise use the OpenCore re-implementation. On non-Apple hardware, this will use the OpenCore builtin implementation. On some Macs such as Classic Mac Pros, this will prefer the Apple implementation but on both older and newer Mac models than these, this option will typically use the OpenCore re-implementation instead. On older Macs, this is because the implementation available is too old to be used while on newer Macs, it is because of optimisations added by Apple which do not connect the Apple Event protocol except when needed – e.g. except when the Apple boot picker is explicitly started. Due to its somewhat unpredictable results, this option is not typically recommended.

    - `Builtin` — Always use OpenCore’s updated re-implementation of the Apple Event protocol. Use of this setting is recommended even on Apple hardware, due to improvements (better fine mouse control, configurable key delays) made in the OpenCore re-implementation of the protocol.

    - `OEM` — Assume Apple’s protocol will be available at driver connection. On all Apple hardware where a recent enough Apple OEM version of the protocol is available – whether or not connected automatically by Apple’s firmware – this option will reliably access the Apple implementation. On all other systems, this option will result in no keyboard or mouse support. For the reasons stated, `Builtin` is recommended in preference to this option in most cases.

2.  `CustomDelays`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable custom key repeat delays when using the OpenCore re-implementation of the Apple Event protocol. Has no effect when using the OEM Apple implementation (see `AppleEvent` setting).

    - `true` — The values of `KeyInitialDelay` and `KeySubsequentDelay` are used.

    - `false` — Apple default values of 500ms (`50`) and 50ms (`5`) are used.

3.  `GraphicsInputMirroring`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Apple’s own implementation of AppleEvent prevents keyboard input during graphics applications from appearing on the basic console input stream.

    With the default setting of `false`, OpenCore’s builtin implementation of AppleEvent replicates this behaviour.

    On non-Apple hardware this can stop keyboard input working in graphics-based applications such as Windows BitLocker which use non-Apple key input methods.

    The recommended setting on all hardware is `true`.

    *Note*: AppleEvent’s default behaviour is intended to prevent unwanted queued keystrokes from appearing after exiting graphics-based UEFI applications; this issue is already handled separately within OpenCore.

    - `true` — Allow keyboard input to reach graphics mode apps which are not using Apple input protocols.

    - `false` — Prevent key input mirroring to non-Apple protocols when in graphics mode.

4.  `KeyInitialDelay`\
    **Type**: `plist integer`\
    **Failsafe**: `50` (500ms before first key repeat)\
    **Description**: Configures the initial delay before keyboard key repeats in the OpenCore re-implementation of the Apple Event protocol, in units of 10ms.

    The Apple OEM default value is `50` (500ms).

    *Note 1*: On systems not using `KeySupport`, this setting may be freely used to configure key repeat behaviour.

    *Note 2*: On systems using `KeySupport`, but which do not show the ‘two long delays’ behavior (see Note 3) and/or which always show a solid ‘set default’ indicator (see `KeyForgetThreshold`) then this setting may also be freely used to configure key repeat initial delay behaviour, except that it should never be set to less than `KeyForgetThreshold` to avoid uncontrolled key repeats.

    *Note 3*: On some systems using `KeySupport`, you may find that you see one additional slow key repeat before normal speed key repeat starts, when holding a key down. If so, you may wish to configure `KeyInitialDelay` and `KeySubsequentDelay` according to the instructions at Note 3 of `KeySubsequentDelay`.

5.  `KeySubsequentDelay`\
    **Type**: `plist integer`\
    **Failsafe**: `5` (50ms between subsequent key repeats)\
    **Description**: Configures the gap between keyboard key repeats in the OpenCore re-implementation of the Apple Event protocol, in units of 10ms.

    The Apple OEM default value is `5` (50ms). `0` is an invalid value for this option (will issue a debug log warning and use `1` instead).

    *Note 1*: On systems not using `KeySupport`, this setting may be freely used to configure key repeat behaviour.

    *Note 2*: On systems using `KeySupport`, but which do not show the ‘two long delays’ behaviour (see Note 3) and/or which always show a solid ‘set default’ indicator (see `KeyForgetThreshold`) (which should apply to many/most systems using `AMI` `KeySupport` mode) then this setting may be freely used to configure key repeat subsequent delay behaviour, except that it should never be set to less than `KeyForgetThreshold` to avoid uncontrolled key repeats.

    *Note 3*: On some systems using `KeySupport`, particularly `KeySupport` in non-`AMI` mode, you may find that after configuring `KeyForgetThreshold` you get one additional slow key repeat before normal speed key repeat starts, when holding a key down. On systems where this is the case, it is an unavoidable artefect of using `KeySupport` to emulate raw keyboard data, which is not made available by UEFI. While this ‘two long delays’ issue has minimal effect on overall usability, nevertheless you may wish to resolve it, and it is possible to do so as follows:

    - Set `CustomDelays` to `true`

    - Set `KeyInitialDelay` to `0`

    - Set `KeySubsequentDelay` to at least the value of your `KeyForgetThreshold` setting

    The above procedure works as follows:

    - Setting `KeyInitialDelay` to `0` cancels the Apple Event initial repeat delay (when using the OpenCore builtin Apple Event implementation with `CustomDelays` enabled), therefore the only long delay you will see is the the non-configurable and non-avoidable initial long delay introduced by the BIOS key support on these machines.

    - Key-smoothing parameter `KeyForgetThreshold` effectively acts as the shortest time for which a key can appear to be held, therefore a key repeat delay of less than this will guarantee at least one extra repeat for every key press, however quickly the key is physically tapped.

    - In the unlikely event that you still get frequent, or occasional, double key responses after setting `KeySubsequentDelay` equal to your system’s value of `KeyForgetThreshold`, then increase `KeySubsequentDelay` by one or two more until this effect goes away.

6.  `PointerDwellClickTimeout`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Configure pointer dwell-clicking single left click timeout in milliseconds in the OpenCore re-implementation of the Apple Event protocol. Has no effect when using the OEM Apple implementation (see `AppleEvent` setting).

    When the timeout expires, a single left click is issued at the current position. `0` indicates the timeout is disabled.

7.  `PointerDwellDoubleClickTimeout`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Configure pointer dwell-clicking single left double click timeout in milliseconds in the OpenCore re-implementation of the Apple Event protocol. Has no effect when using the OEM Apple implementation (see `AppleEvent` setting).

    When the timeout expires, a single left double click is issued at the current position. `0` indicates the timeout is disabled.

8.  `PointerDwellRadius`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Configure pointer dwell-clicking tolerance radius in pixels in the OpenCore re-implementation of the Apple Event protocol. Has no effect when using the OEM Apple implementation (see `AppleEvent` setting).

    The radius is scaled by `UIScale`. When the pointer leaves this radius, the timeouts for `PointerDwellClickTimeout` and `PointerDwellDoubleClickTimeout` are reset and the new position is the centre for the new dwell-clicking tolerance radius.

9.  `PointerPollMask`\
    **Type**: `plist integer, 32 bit`\
    **Failsafe**: `-1`\
    **Description**: Configure indices of polled pointers.

    Selects pointer devices to poll for AppleEvent motion events. `-1` implies all devices. A bit sum is used to determine particular devices. E.g. to enable devices 0, 2, 3 the value will be `1+4+8` (corresponding powers of two). A total of 32 configurable devices is supported.

    Certain pointer devices can be present in the firmware even when no corresponding physical devices are available. These devices usually are placeholders, aggregate devices, or proxies. Gathering information from these devices may result in inaccurate motion activity in the user interfaces and even cause performance issues. Disabling such pointer devices is recommended for laptop setups having issues of this kind.

    The amount of pointer devices available in the system can be found in the log. Refer to `Found N pointer devices` message for more details.

    *Note*: Has no effect when using the OEM Apple implementation (see `AppleEvent` setting).

10. `PointerPollMax`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Configure maximum pointer polling period in ms.

    This is the maximum period the OpenCore builtin AppleEvent driver polls pointer devices (e.g. mice, trackpads) for motion events. The period is increased up to this value as long as the devices do not respond in time. The current implementation defaults to 80 ms. Setting `0` leaves this default unchanged.

    Certain trackpad drivers often found in Dell laptops can be very slow to respond when no physical movement happens. This can affect OpenCanopy and FileVault 2 user interface responsiveness and loading times. Increasing the polling periods can reduce the impact.

    *Note*: The OEM Apple implementation uses a polling rate of 2 ms.

11. `PointerPollMin`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Configure minimal pointer polling period in ms.

    This is the minimal period the OpenCore builtin AppleEvent driver polls pointer devices (e.g. mice, trackpads) for motion events. The current implementation defaults to 10 ms. Setting `0` leaves this default unchanged.

    *Note*: The OEM Apple implementation uses a polling rate of 2 ms.

12. `PointerSpeedDiv`\
    **Type**: `plist integer`\
    **Failsafe**: `1`\
    **Description**: Configure pointer speed divisor in the OpenCore re-implementation of the Apple Event protocol. Has no effect when using the OEM Apple implementation (see `AppleEvent` setting).

    Configures the divisor for pointer movements. The Apple OEM default value is `1`. `0` is an invalid value for this option.

    *Note*: The recommended value for this option is `1`. This value may optionally be modified in combination with `PointerSpeedMul`, according to user preference, to achieve customised mouse movement scaling.

13. `PointerSpeedMul`\
    **Type**: `plist integer`\
    **Failsafe**: `1`\
    **Description**: Configure pointer speed multiplier in the OpenCore re-implementation of the Apple Event protocol. Has no effect when using the OEM Apple implementation (see `AppleEvent` setting).

    Configures the multiplier for pointer movements. The Apple OEM default value is `1`.

    *Note*: The recommended value for this option is `1`. This value may optionally be modified in combination with `PointerSpeedDiv`, according to user preference, to achieve customised mouse movement scaling.

14. `SimpleTextInputEx`\
    **Type**: `plist string`\
    **Failsafe**: `Disabled`\
    **Description**: Determine whether the OpenCore builtin or the OEM SimpleTextInputEx protocol is used.

    Useful on Macs for making related features work, such as the `edit` command in the Shell.

    *Note*: Some Macs may experience input delay if `DirectGopRendering` is disabled.

    - `Disabled` — Do nothing.

    - `Install` — Try to install OpenCore’s builtin implementation, if no vendor one.

    - `Override` — Uninstall all `SimpleTextInputEx` instances and try to install OpenCore’s builtin implementation.

## Audio Properties

1.  `AudioCodec`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Codec address on the specified audio controller for audio support.

    This typically contains the first audio codec address on the builtin analog audio controller (`HDEF`). Audio codec addresses, e.g. `2`, can be found in the debug log (marked in bold-italic):

    `OCAU: 1/3 PciRoot(0x0)/Pci(0x1,0x0)/Pci(0x0,0x1)/VenMsg(<redacted>,`***`00000000`***`) (4 outputs)`\
    `OCAU: 2/3 PciRoot(0x0)/Pci(0x3,0x0)/VenMsg(<redacted>,`***`00000000`***`) (1 outputs)`\
    `OCAU: 3/3 PciRoot(0x0)/Pci(0x1B,0x0)/VenMsg(<redacted>,`***`02000000`***`) (7 outputs)`

    As an alternative, this value can be obtained from `IOHDACodecDevice` class in I/O Registry containing it in `IOHDACodecAddress` field.

2.  `AudioDevice`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Device path of the specified audio controller for audio support.

    This typically contains builtin analog audio controller (`HDEF`) device path, e.g. `PciRoot(0x0)/Pci(0x1b,0x0)`. The list of recognised audio controllers can be found in the debug log (marked in bold-italic):

    `OCAU: 1/3 `***`PciRoot(0x0)/Pci(0x1,0x0)/Pci(0x0,0x1)`***`/VenMsg(<redacted>,00000000) (4 outputs)`\
    `OCAU: 2/3 `***`PciRoot(0x0)/Pci(0x3,0x0)`***`/VenMsg(<redacted>,00000000) (1 outputs)`\
    `OCAU: 3/3 `***`PciRoot(0x0)/Pci(0x1B,0x0)`***`/VenMsg(<redacted>,02000000) (7 outputs)`

    If using `AudioDxe`, the available controller device paths are also output on lines formatted like this:

    `HDA: Connecting controller - `***`PciRoot(0x0)/Pci(0x1B,0x0)`***

    Finally, `gfxutil -f HDEF` command can be used in macOS to obtain the device path.

    Specifying an empty device path results in the first available codec and audio controller being used. The value of `AudioCodec` is ignored in this case. This can be a convenient initial option to try to get UEFI audio working. Manual settings as above will be required when this default value does not work.

3.  `AudioOutMask`\
    **Type**: `plist integer`\
    **Failsafe**: `-1`\
    **Description**: Bit field indicating which output channels to use for UEFI sound.

    Audio mask is 1 \<\< audio output (equivalently 2 `^` audio output). E.g. for audio output `0` the bitmask is `1`, for output `3` it is `8`, and for outputs `0` and `3` it is `9`.

    The number of available output nodes (`N`) for each HDA codec is shown in the debug log (marked in bold-italic), audio outputs `0` to `N - 1` may be selected:

    `OCAU: 1/3 PciRoot(0x0)/Pci(0x1,0x0)/Pci(0x0,0x1)/VenMsg(<redacted>,00000000) (`***`4 outputs`***`)`\
    `OCAU: 2/3 PciRoot(0x0)/Pci(0x3,0x0)/VenMsg(<redacted>,00000000) (`***`1 outputs`***`)`\
    `OCAU: 3/3 PciRoot(0x0)/Pci(0x1B,0x0)/VenMsg(<redacted>,02000000) (`***`7 outputs`***`)`

    When `AudioDxe` is used then additional information about each output channel is logged during driver binding, including the bitmask for each output. The bitmask values for the desired outputs should be added together to obtain the `AudioOutMask` value:

    `HDA: | Port widget @ 0x9 is an output (pin defaults 0x2B4020) (`***`bitmask 1`***`)`\
    `HDA: | Port widget @ 0xA is an output (pin defaults 0x90100112) (`***`bitmask 2`***`)`\
    `HDA: | Port widget @ 0xB is an output (pin defaults 0x90100110) (`***`bitmask 4`***`)`\
    `HDA: | Port widget @ 0x10 is an output (pin defaults 0x4BE030) (`***`bitmask 8`***`)`

    Further information on the available output channels may be found from a Linux codec dump using the command:

    `cat /proc/asound/card{n}/codec#{m}`

    Using `AudioOutMask`, it is possible to play sound to more than one channel (e.g. main speaker plus bass speaker; headphones plus speakers) as long as all the chosen outputs support the sound file format in use; if any do not then no sound will play and a warning will be logged.

    When all available output channels on the codec support the available sound file format then a value of `-1` will play sound to all channels simultaneously. If this does not work it will usually be quickest to try each available output channel one by one, by setting `AudioOutMask` to `1`, `2`, `4`, etc., up to 2 `^` `N - 1`, in order to work out which channel(s) produce sound.

4.  `AudioSupport`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Activate audio support by connecting to a backend driver.

    Enabling this setting routes audio playback from builtin protocols to specified (`AudioOutMask`) dedicated audio ports of the specified codec (`AudioCodec`), located on the specified audio controller (`AudioDevice`).

5.  `DisconnectHda`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Disconnect HDA controller before loading drivers.

    May be required on some systems (e.g. Apple hardware, VMware Fusion guest) to allow a UEFI sound driver (such as `AudioDxe`) to take control of the audio hardware.

    *Note*: In addition to this option, most Apple hardware also requires the `--gpio-setup` driver argument which is dealt with in the [AudioDxe](#uefiaudio) section.

6.  `MaximumGain`\
    **Type**: `plist integer`\
    **Failsafe**: `-15`\
    **Description**: Maximum gain to use for UEFI audio, specified in decibels (dB) with respect to amplifier reference level of 0 dB (see note 1).

    All UEFI audio will use this gain setting when the system amplifier gain read from the `SystemAudioVolumeDB` NVRAM variable is higher than this. This is to avoid over-loud UEFI audio when the system volume is set very high, or the `SystemAudioVolumeDB` NVRAM value has been misconfigured.

    *Note 1*: Decibels (dB) specify gain (positive values; increase in volume) or attenuation (negative values; decrease in volume) compared to some reference level. When you hear the sound level of a jet plane expressed as 120 decibels, say, the reference level is the sound level just audible to an average human. However generally in acoustic science and computer audio any reference level can be specified. Intel HDA and macOS natively use decibels to specify volume level. On most Intel HDA hardware the reference level of 0 dB is the *loudest* volume of the hardware, and all lower volumes are therefore negative numbers. The quietest volume on typical sound hardware is around -55 dB to -60 dB.

    *Note 2*: Matching how macOS handles decibel values, this value is converted to a signed byte; therefore values outside $`-128`$ dB to $`+127`$ dB (which are well beyond physically plausible volume levels) are not allowed.

    *Note 3*: Digital audio output – which does not have a volume slider in-OS – ignores this and all other gain settings, only mute settings are relevant.

7.  `MinimumAssistGain`\
    **Type**: `plist integer`\
    **Failsafe**: `-30`\
    **Description**: Minimum gain in decibels (dB) to use for picker audio assist.

    The screen reader will use this amplifier gain if the system amplifier gain read from the `SystemAudioVolumeDB` NVRAM variable is lower than this.

    *Note 1*: In addition to this setting, because audio assist must be audible to serve its function, audio assist is not muted even if the OS sound is muted or the `StartupMute` NVRAM variable is set.

    *Note 2*: See `MaximumGain` for an explanation of decibel volume levels.

8.  `MinimumAudibleGain`\
    **Type**: `plist integer`\
    **Failsafe**: `-128`\
    **Description**: Minimum gain in decibels (dB) at which to attempt to play any sound.

    The boot chime will not play if the system amplifier gain level in the `SystemAudioVolumeDB` NVRAM variable is lower than this.

    *Note 1*: This setting is designed to save unnecessary pauses due to audio setup at inaudible volume levels, when no sound will be heard anyway. Whether there are inaudible volume levels depends on the hardware. On some hardware (including Apple) the audio values are well enough matched to the hardware that the lowest volume levels available are very quiet but audible, whereas on some other hardware combinations, the lowest part of the volume range may not be audible at all.

    *Note 2*: See `MaximumGain` for an explanation of decibel volume levels.

9.  `PlayChime`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Play chime sound at startup.

    Enabling this setting plays the boot chime using the builtin audio support. The volume level is determined by the `SystemAudioVolumeDB` NVRAM variable. Supported values are:

    - `Auto` — Enables chime when `StartupMute` NVRAM variable is not present or set to `00`.

    - `Enabled` — Enables chime unconditionally.

    - `Disabled` — Disables chime unconditionally.

    *Note 1*: `Enabled` can be used separately from the `StartupMute` NVRAM variable to avoid conflicts when the firmware is able to play the boot chime.

    *Note 2*: Regardless of this setting, the boot chime will not play if system audio is muted, i.e. if the `SystemAudioVolume` NVRAM variable has bit `0x80` set.

10. `ResetTrafficClass`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Set HDA Traffic Class Select Register to `TC0`.

    AppleHDA kext will function correctly only if `TCSEL` register is configured to use `TC0` traffic class. Refer to Intel I/O Controller Hub 9 (ICH9) Family Datasheet (or any other ICH datasheet) for more details about this register.

    *Note*: This option is independent from `AudioSupport`. If AppleALC is used it is preferred to use AppleALC `alctcsel` property instead.

11. `SetupDelay`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Audio codec reconfiguration delay in milliseconds.

    Some codecs require a vendor-specific delay after the reconfiguration (e.g. volume setting). This option makes it configurable. A typical delay can be up to 0.5 seconds.

## Drivers Properties

1.  `Arguments`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Some OpenCore plugins accept optional additional arguments which may be specified as a string here.

2.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

3.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: If `false` this driver entry will be ignored.

4.  `HideVerbose`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: If `true` text output for this driver will be disabled.

5.  `LoadEarly`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Load the driver early in the OpenCore boot process, before NVRAM setup.

    *Note*: Do not enable this option unless specifically recommended to do so for a given driver and purpose.

6.  `Path`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Path of file to be loaded as a UEFI driver from `OC/Drivers` directory.

## Input Properties

1.  `KeyFiltering`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable keyboard input sanity checking.

    Apparently some boards such as the GA Z77P-D3 may return uninitialised data in `EFI_INPUT_KEY` with all input protocols. This option discards keys that are neither ASCII, nor are defined in the UEFI specification (see tables 107 and 108 in version 2.8).

2.  `KeyForgetThreshold`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Treat duplicate key presses as held keys if they arrive during this timeout, in 10 ms units. Only applies to systems using `KeySupport`.

    `AppleKeyMapAggregator` protocol is supposed to contain a fixed length buffer of currently pressed keys. However, the majority of the drivers which require `KeySupport` report key presses as interrupts, with automatically generated key repeat behaviour with some defined initial and subsequent delay. As a result, to emulate the raw key behaviour required by several Apple boot systems, we use a timeout to merge multiple repeated keys which are submitted within a small timeout window.

    This option allows setting this timeout based on the platform. The recommended value for the majority of platforms is from `5` (`50` milliseconds) to `7` (`70` milliseconds), although values up to `9` (`90` milliseconds) have been observed to be required on some PS/2 systems. For reference, holding a key on VMware will repeat roughly every `20` milliseconds and the equivalent value for APTIO V is `30-40` milliseconds. `KeyForgetThreshold` should be configured to be longer than this. Thus, it is possible to configure a lower `KeyForgetThreshold` value on platforms with a faster native driver key repeat rate, for more responsive input, and it is required to set a higher value on slower platforms.

    Pressing keys one after the other results in delays of at least `60` and `100` milliseconds for the same platforms. Ideally, `KeyForgetThreshold` should remain lower than this value, to avoid merging real key presses.

    Tuning the value of `KeyForgetThreshold` is necessary for accurate and responsive keyboard input on systems on which `KeySupport` is enabled, and it is recommended to follow the instructions below to tune it correctly for your system.

    *Note 1*: To tune `KeyForgetThreshold`, you may use the ‘set default’ indicator within either OpenCanopy or the builtin picker. If `KeyForgetThreshold` is too low then the ‘set default’ indicator will continue to flicker while `CTRL` or `=/+` is held down. You should configure the lowest value which avoids this flicker. On some systems (e.g. Aptio IV and potentially other systems using `AMI` `KeySupport` mode) you will be able to find a minimum `KeyForgetThreshold` value at which the ‘set default’ indicator goes on and stays on with no flicker at all - if so, use this value. On most other systems using `KeySupport`, you will find that the ‘set default’ indicator will flicker once, when first pressing and holding the `CTRL` or `=/+` key, and then after a further very brief interval will go on and stay on. On such systems, you should chose the lowest value of `KeyForgetThreshold` at which you see only one initial flicker and then no subsequent flickering. (Where this happens, it is an unavoidable artefect on those systems of using `KeySupport` to emulate raw keyboard data, which is not made available by UEFI.)

    *Note 2*: `KeyForgetThreshold` should never need to be more than about `9` or `10` at most. If it is set to a value much higher than this, it will result in noticeably unresponsive keyboard input. Therefore, for overall key responsiveness, it is strongly recommended to configure a relatively lower value, at which the ‘set default’ indicator flickers once and then does not flicker, rather than using a much higher value (i.e. significantly greater than `10`), which you may be able to find but should not use, where the ‘set default’ indicator does not flicker at all.

3.  `KeySupport`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable internal keyboard input translation to `AppleKeyMapAggregator` protocol.

    This option activates the internal keyboard interceptor driver, based on `AppleGenericInput`, also known as `AptioInputFix`, to fill the `AppleKeyMapAggregator` database for input functioning. In cases where a separate driver such as `OpenUsbKbDxe` is used, this option should never be enabled. Additionally, this option is not required and should not be enabled with Apple firmware.

4.  `KeySupportMode`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Set internal keyboard input translation to `AppleKeyMapAggregator` protocol mode.

    - `Auto` — Performs automatic choice as available with the following preference: `AMI`, `V2`, `V1`.

    - `V1` — Uses UEFI standard legacy input protocol `EFI_SIMPLE_TEXT_INPUT_PROTOCOL`.

    - `V2` — Uses UEFI standard modern input protocol `EFI_SIMPLE_TEXT_INPUT_EX_PROTOCOL`.

    - `AMI` — Uses APTIO input protocol `AMI_EFIKEYCODE_PROTOCOL`.

    *Note*: Currently `V1`, `V2`, and `AMI` unlike `Auto` only do filtering of the particular specified protocol. This may change in the future versions.

5.  `KeySwap`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Swap `Command` and `Option` keys during submission.

    This option may be useful for keyboard layouts with `Option` key situated to the right of `Command` key.

6.  `PointerSupport`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable internal pointer driver.

    This option implements standard UEFI pointer protocol (`EFI_SIMPLE_POINTER_PROTOCOL`) through certain OEM protocols. The option may be useful on Z87 ASUS boards, where `EFI_SIMPLE_POINTER_PROTOCOL` is defective.

7.  `PointerSupportMode`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Set OEM protocol used for internal pointer driver.

    Currently the only supported variant is `ASUS`, using specialised protocol available on certain Z87 and Z97 ASUS boards. More details can be found in [`LongSoft/UefiTool#116`](https://github.com/LongSoft/UEFITool/pull/116). The value of this property cannot be empty if `PointerSupport` is enabled.

8.  `TimerResolution`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Set architecture timer resolution.

    This option allows updating the firmware architecture timer period with the specified value in `100` nanosecond units. Setting a lower value typically improves performance and responsiveness of the interface and input handling.

    The recommended value is `50000` (`5` milliseconds) or slightly higher. Select ASUS Z87 boards use `60000` for the interface. Apple boards use `100000`. In case of issues, this option can be left as `0` to not change the timer resolution.

## Output Properties

1.  `ClearScreenOnModeSwitch`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Some types of firmware only clear part of the screen when switching from graphics to text mode, leaving a fragment of previously drawn images visible. This option fills the entire graphics screen with black colour before switching to text mode.

    *Note*: This option only applies to `System` renderer.

2.  `ConsoleFont`\
    **Type**: `plist string`\
    **Failsafe**: Empty (use OpenCore builtin console font)\
    **Description**: Specify the console font to use for OpenCore `Builtin` text renderer.

    The font file must be located in `EFI/OC/Resources/Font/{font-name}.hex` and must be 8x16 resolution. Various console fonts can be found online in either `.bdf` or `.hex` format. `.bdf` can be converted to `.hex` format using `gbdfed` (available for Linux or macOS).

    There is often no need to change console font, the main use-case being to provide an extended character set for those relatively rare EFI applications which have multi-lingual support (e.g. `memtest86`).

    The [OcBinaryData repository](https://github.com/acidanthera/OcBinaryData) includes:

    - [Terminus](https://terminus-font.sourceforge.net/) — A font with extensive character support suitable for applications such as the above.

    - TerminusCore — A lightly modified version of the Terminus font, making some glyphs (`@KMRSTVWimrsw`) more similar to the free ISO Latin font used in XNU and OpenCore.

    `Terminus` and `TerminusCore` are provided under the SIL Open Font License, Version 1.1. Some additional GPL licensed fonts from the EPTO Fonts library, converted to the required `.hex` format, can be found [here](https://github.com/mikebeaton/epto-fonts).

    *Note 1*: On many newer systems the `System` text renderer already provides a full set of international characters, in which case this can be used without requiring the `Builtin` renderer and a custom font.

    *Note 2*: This option only affects the `Builtin` text renderer and only takes effect from the point at which the `Builtin` renderer is configured. When console output is visible before this point, it is using the system console font.

3.  `ConsoleMode`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Maintain current console mode)\
    **Description**: Sets console output mode as specified with the `WxH` (e.g. `80x24`) formatted string.

    Set to `Max` to attempt using the largest available console mode.

    *Note*: This field is best left empty on most types of firmware.

4.  `DirectGopRendering`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Use builtin graphics output protocol renderer for console.

    On certain firmware, such as on the `MacPro5,1`, this may provide better performance or fix rendering issues. However, this option is not recommended unless there is an obvious benefit as it may result in issues such as slower scrolling.

    This renderer fully supports `AppleEg2Info` protocol and will provide screen rotation for all EFI applications. In order to provide seamless rotation compatibility with `EfiBoot`, builtin `AppleFramebufferInfo` should also be used, i.e. it may need to be overridden on Mac EFI.

5.  `ForceResolution`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Forces `Resolution` to be set in cases where the desired resolution is not available by default, such as on legacy Intel GMA and first generation Intel HD Graphics (Ironlake/Arrandale). Setting `Resolution` to `Max` will try to pull the largest available resolution from the connected display’s EDID.

    *Note*: This option depends on the [`OC_FORCE_RESOLUTION_PROTOCOL`](https://github.com/acidanthera/OpenCorePkg/blob/master/Include/Acidanthera/Protocol/OcForceResolution.h) protocol being present. This protocol is currently only supported by `OpenDuetPkg`. The `OpenDuetPkg` implementation currently only supports Intel iGPUs and certain ATI GPUs.

6.  `GopBurstMode`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable write-combining (WC) caching for GOP memory, if system firmware has not already enabled it.

    Some older firmware (e.g. EFI-era Macs) fails to set write-combining caching (aka burst mode) for GOP memory, even though the CPU supports it. Setting this can give a considerable speed-up for GOP operations, especially on systems which require `DirectGopRendering`.

    *Note 1*: This quirk takes effect whether or not `DirectGopRendering` is set, and in some cases may give a noticeable speed-up to GOP operations even when `DirectGopRendering` is `false`.

    *Note 2*: On most systems from circa 2013 onwards, write-combining caching is already applied by the firmware to GOP memory, in which case `GopBurstMode` is unnecessary. On such systems enabling the quirk should normally be harmless, producing an `OCC:` debug log entry indicating that burst mode is already started.

    *Note 3*: Some caution should be taken when enabling this quirk, as it has been observed to cause hangs on a few systems. Since additional guards have been added to try to prevent this, please log a bugtracker issue if such a system is found.

7.  `GopPassThrough`\
    **Type**: `plist string`\
    **Failsafe**: `Disabled`\
    **Description**: Provide GOP protocol instances on top of UGA protocol instances.

    This option provides the GOP protocol via a UGA-based proxy for firmware that do not implement the protocol. The supported values for the option are as follows:

    - `Enabled` — provide GOP for all UGA protocols.

    - `Apple` — provide GOP for `AppleFramebufferInfo`-enabled protocols.

    - `Disabled` — do not provide GOP.

    *Note*: This option requires `ProvideConsoleGop` to be enabled.

8.  `IgnoreTextInGraphics`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Some types of firmware output text onscreen in both graphics and text mode. This is typically unexpected as random text may appear over graphical images and cause UI corruption. Setting this option to `true` will discard all text output if console control is not in `Text` mode.

    *Note*: This option only applies to the `System` renderer.

9.  `InitialMode`\
    **Type**: `plist string`\
    **Failsafe**: `Auto`\
    **Description**: Selects the internal `ConsoleControl` mode in which `TextRenderer` will operate.

    Available values are `Auto`, `Text` and `Graphics`. `Text` and `Graphics` specify the named mode. `Auto` uses the current mode of the system `ConsoleControl` protocol when one exists, defaulting to `Text` mode otherwise.

    UEFI firmware typically supports `ConsoleControl` with two rendering modes: `Graphics` and `Text`. Some types of firmware do not provide a native `ConsoleControl` and rendering modes. OpenCore and macOS expect text to only be shown in `Text` mode but graphics to be drawn in any mode, and this is how the OpenCore `Builtin` renderer behaves. Since this is not required by the UEFI specification, behaviour of the system `ConsoleControl` protocol, when it exists, may vary.

10. `ProvideConsoleGop`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Ensure GOP (Graphics Output Protocol) on console handle.

    macOS bootloader requires GOP or UGA (for 10.4 EfiBoot) to be present on console handle, yet the exact location of the graphics protocol is not covered by the UEFI specification. This option will ensure GOP and UGA, if present, are available on the console handle.

    *Note*: This option will also replace incompatible implementations of GOP on the console handle, as may be the case on the `MacPro5,1` when using modern GPUs.

11. `ReconnectGraphicsOnConnect`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Reconnect all graphics drivers during driver connection.

    On certain firmware, it may be desirable to use an alternative graphics driver, for example BiosVideo.efi, providing better screen resolution options on legacy machines, or a driver supporting `ForceResolution`. This option attempts to disconnect all currently connected graphics drivers before connecting newly loaded drivers.

    *Note*: This option requires `ConnectDrivers` to be enabled.

12. `ReconnectOnResChange`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Reconnect console controllers after changing screen resolution.

    On certain firmware, the controllers that produce the console protocols (simple text out) must be reconnected when the screen resolution is changed via GOP. Otherwise, they will not produce text based on the new resolution.

    *Note*: On several boards this logic may result in black screen when launching OpenCore from Shell and thus it is optional. In versions prior to 0.5.2 this option was mandatory and not configurable. Please do not use this unless required.

13. `ReplaceTabWithSpace`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Some types of firmware do not print tab characters or everything that follows them, causing difficulties in using the UEFI Shell’s builtin text editor to edit property lists and other documents. This option makes the console output spaces instead of tabs.

    *Note*: This option only applies to `System` renderer.

14. `Resolution`\
    **Type**: `plist string`\
    **Failsafe**: Empty (Maintain current screen resolution)\
    **Description**: Sets console output screen resolution.

    - Set to `WxH@Bpp` (e.g. `1920x1080@32`) or `WxH` (e.g. `1920x1080`) formatted string to request custom resolution from GOP if available.

    - Set to `Max` to attempt using the largest available screen resolution. When set to `Max` all available resolutions will be listed in lines starting `OCC: Mode` in the debug log.

    On HiDPI screens `APPLE_VENDOR_VARIABLE_GUID` `UIScale` NVRAM variable may need to be set to `02` to enable HiDPI scaling in `Builtin` text renderer, FileVault 2 UEFI password interface, and boot screen logo. Refer to the [Recommended Variables](#nvramvarsrec) section for details.

    *Note*: This will fail when console handle has no GOP protocol. When the firmware does not provide it, it can be added with `ProvideConsoleGop` set to `true`.

15. `SanitiseClearScreen`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Some types of firmware reset screen resolutions to a failsafe value (such as `1024x768`) on the attempts to clear screen contents when large display (e.g. 2K or 4K) is used. This option attempts to apply a workaround.

    *Note*: This option only applies to the `System` renderer. On all known affected systems, `ConsoleMode` must be set to an empty string for this option to work.

16. `TextRenderer`\
    **Type**: `plist string`\
    **Failsafe**: `BuiltinGraphics`\
    **Description**: Chooses renderer for text going through standard console output.

    Currently two renderers are supported: `Builtin` and `System`. The `System` renderer uses firmware services for text rendering, however with additional options provided to sanitize the output. The `Builtin` renderer bypasses firmware services and performs text rendering on its own. Each renderer supports a different set of options. It is recommended to use the `Builtin` renderer, as it supports HiDPI mode and uses full screen resolution.

    Each renderer provides its own `ConsoleControl` protocol (in the case of `SystemGeneric` only, this passes some operations through to the system `ConsoleControl` protocol, if one exists).

    Valid values of this option are combinations of the renderer to use and the `ConsoleControl` mode to set on the underlying system `ConsoleControl` protocol before starting. To control the initial mode of the provided `ConsoleControl` protocol once started, use the `InitialMode` option.

    - `BuiltinGraphics` — Switch to `Graphics` mode then use `Builtin` renderer with custom `ConsoleControl`.

    - `BuiltinText` — Switch to `Text` mode then use `Builtin` renderer with custom `ConsoleControl`.

    - `SystemGraphics` — Switch to `Graphics` mode then use `System` renderer with custom `ConsoleControl`.

    - `SystemText` — Switch to `Text` mode then use `System` renderer with custom `ConsoleControl`.

    - `SystemGeneric` — Use `System` renderer with custom a `ConsoleControl` protocol which passes its mode set and get operations through to system `ConsoleControl` when it exists.

    The use of `BuiltinGraphics` is straightforward. For most platforms, it is necessary to enable `ProvideConsoleGop` and set `Resolution` to `Max`. The `BuiltinText` variant is an alternative to `BuiltinGraphics` for some very old and defective laptop firmware, which can only draw in `Text` mode.

    The use of `System` protocols is more complicated. Typically, the preferred setting is `SystemGraphics` or `SystemText`. Enabling `ProvideConsoleGop`, setting `Resolution` to `Max`, enabling `ReplaceTabWithSpace` is useful on almost all platforms. `SanitiseClearScreen`, `IgnoreTextInGraphics`, and `ClearScreenOnModeSwitch` are more specific, and their use depends on the firmware.

    *Note*: Some Macs, such as the `MacPro5,1`, may have incompatible console output when using modern GPUs, and thus only `BuiltinGraphics` may work for them in such cases. NVIDIA GPUs may require additional [firmware upgrades](https://github.com/acidanthera/bugtracker/issues/1280).

17. `UIScale`\
    **Type**: `plist integer`, 8 bit\
    **Failsafe**: `-1`\
    **Description**: User interface scaling factor.

    Corresponds to `4D1EDE05-38C7-4A6A-9CC6-4BCCA8B38C14:UIScale` variable.

    - `1` — 1x scaling, corresponds to normal displays.

    - `2` — 2x scaling, corresponds to HiDPI displays.

    - `-1` — leaves the current variable unchanged.

    - `0` — automatically chooses scaling based on the current resolution.

    *Note 1*: Automatic scale factor detection works on the basis of total pixel area and may fail on small HiDPI displays, in which case the value may be manually managed using the NVRAM section.

    *Note 2*: When switching from manually specified NVRAM variable to this preference an NVRAM reset may be needed.

18. `UgaPassThrough`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Provide UGA protocol instances on top of GOP protocol instances.

    Some types of firmware do not implement the legacy UGA protocol but this may be required for screen output by older EFI applications such as EfiBoot from 10.4.

## ProtocolOverrides Properties

1.  `AppleAudio`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces Apple audio protocols with builtin versions.

    Apple audio protocols allow OpenCore and the macOS bootloader to play sounds and signals for screen reading or audible error reporting. Supported protocols are beep generation and VoiceOver. The VoiceOver protocol is only provided natively by Gibraltar machines (T2), however versions of macOS which support VoiceOver will see and use the implementation provided by OpenCore, on screens such as FileVault 2 unlock. VoiceOver is not supported before macOS High Sierra (10.13). Older macOS versions use the AppleHDA protocol (which is not currently implemented) instead.

    Only one set of audio protocols can be available at a time, so this setting should be enabled in order to enable audio playback in the OpenCore user interface on Mac systems implementing some of these protocols.

    *Note*: The backend audio driver needs to be configured in `UEFI Audio` section for these protocols to be able to stream audio.

2.  `AppleBootPolicy`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple Boot Policy protocol with a builtin version. This may be used to ensure APFS compatibility on VMs and legacy Macs.

    *Note*: This option is advisable on certain Macs, such as the `MacPro5,1`, that are APFS compatible but on which the Apple Boot Policy protocol has recovery detection issues.

3.  `AppleDebugLog`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple Debug Log protocol with a builtin version.

4.  `AppleEg2Info`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple EFI Graphics 2 protocol with a builtin version.

    *Note 1*: This protocol allows newer `EfiBoot` versions (at least 10.15) to expose screen rotation to macOS. Refer to `ForceDisplayRotationInEFI` variable description on how to set screen rotation angle.

    *Note 2*: On systems without native support for `ForceDisplayRotationInEFI`, `DirectGopRendering=true` is also required for this setting to have an effect.

5.  `AppleFramebufferInfo`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple Framebuffer Info protocol with a builtin version. This may be used to override framebuffer information on VMs and legacy Macs to improve compatibility with legacy EfiBoot such as the one in Mac OS X 10.4.

    *Note*: The current implementation of this property results in it only being active when GOP is available (it is always equivalent to `false` otherwise).

6.  `AppleImageConversion`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple Image Conversion protocol with a builtin version.

7.  `AppleImg4Verification`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple IMG4 Verification protocol with a builtin version. This protocol is used to verify `im4m` manifest files used by Apple Secure Boot.

8.  `AppleKeyMap`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces Apple Key Map protocols with builtin versions.

9.  `AppleRtcRam`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple RTC RAM protocol with a builtin version.

    *Note*: Builtin version of Apple RTC RAM protocol may filter out I/O attempts to certain RTC memory addresses. The list of addresses can be specified in `4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:rtc-blacklist` variable as a data array.

10. `AppleSecureBoot`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple Secure Boot protocol with a builtin version.

11. `AppleSmcIo`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple SMC I/O protocol with a builtin version.

    This protocol replaces the legacy `VirtualSmc` UEFI driver, and is compatible with any SMC kernel extension. However, in case the `FakeSMC` kernel extension is used, manual NVRAM key variable addition may be needed.

12. `AppleUserInterfaceTheme`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Apple User Interface Theme protocol with a builtin version.

13. `DataHub`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Data Hub protocol with a builtin version.

    *Note*: This will discard all previous entries if the protocol was already installed, so all properties required for the safe operation of the system must be specified in the configuration file.

14. `DeviceProperties`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the Device Property protocol with a builtin version. This may be used to ensure full compatibility on VMs and legacy Macs.

    *Note*: This will discard all previous entries if the protocol was already installed, so all properties required for safe operation of the system must be specified in the configuration file.

15. `FirmwareVolume`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Wraps Firmware Volume protocols, or installs a new version, to support custom cursor images for FileVault 2. Set to `true` to ensure FileVault 2 compatibility on anything other than on VMs and legacy Macs.

    *Note*: Several virtual machines, including VMware, may have corrupted cursor images in HiDPI mode and thus, may also require enabling this setting.

16. `HashServices`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces Hash Services protocols with builtin versions. Set to `true` to ensure FileVault 2 compatibility on platforms with defective SHA-1 hash implementations. This can be determined by an invalid cursor size when `UIScale` is set to `02`. Platforms earlier than APTIO V (Haswell and older) are typically affected.

17. `OSInfo`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces the OS Info protocol with a builtin version. This protocol is typically used by the firmware and other applications to receive notifications from the macOS bootloader.

18. `PciIo`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces functions in CpuIo and PciRootBridgeIo with 64-bit MMIO compatible ones to fix `Invalid Parameter` when using 4G Decoding. This affects UEFI drivers such as `AudioDxe` which access 64-bit MMIO devices. Platforms earlier than APTIO V (Haswell and older) are typically affected.

19. `UnicodeCollation`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Replaces unicode collation services with builtin versions. Set to `true` to ensure UEFI Shell compatibility on platforms with defective unicode collation implementations. Legacy Insyde and APTIO platforms on Ivy Bridge, and earlier, are typically affected.

## Quirks Properties

1.  `ActivateHpetSupport`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Activates HPET support.

    Older boards like ICH6 may not always have HPET setting in the firmware preferences, this option tries to force enable it.

2.  `DisableSecurityPolicy`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Disable platform security policy.

    *Note*: This setting disables various security features of the firmware, defeating the purpose of any kind of Secure Boot. Do NOT enable if using UEFI Secure Boot.

3.  `EnableVectorAcceleration`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable AVX vector acceleration of SHA-512 and SHA-384 hashing algorithms.

    *Note*: This option may cause issues on certain laptop firmwares, including Lenovo.

4.  `EnableVmx`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enable Intel virtual machine extensions.

    *Note*: Required to allow virtualization in Windows on some Mac hardware. VMX is enabled or disabled and locked by BIOS before OpenCore starts on most firmware. Use BIOS to enable virtualization where possible.

5.  `ExitBootServicesDelay`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Adds delay in microseconds after `EXIT_BOOT_SERVICES` event.

    This is a very rough workaround to circumvent the `Still waiting for root device` message on some APTIO IV firmware (ASUS Z87-Pro) particularly when using FileVault 2. It appears that for some reason, they execute code in parallel to `EXIT_BOOT_SERVICES`, which results in the SATA controller being inaccessible from macOS. A better approach is required and Acidanthera is open to suggestions. Expect 3 to 5 seconds to be adequate when this quirk is needed.

6.  `ForceOcWriteFlash`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Enables writing to flash memory for all OpenCore-managed NVRAM system variables.

    *Note*: This value should be disabled on most types of firmware but is left configurable to account for firmware that may have issues with volatile variable storage overflows or similar. Boot issues across multiple OSes can be observed on e.g. Lenovo Thinkpad T430 and T530 without this quirk. Apple variables related to Secure Boot and hibernation are exempt from this for security reasons. Furthermore, some OpenCore variables are exempt for different reasons, such as the boot log due to an available user option, and the TSC frequency due to timing issues. When toggling this option, a NVRAM reset may be required to ensure full functionality.

7.  `ForgeUefiSupport`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Implement partial UEFI 2.x support on EFI 1.x firmware.

    This setting allows running some software written for UEFI 2.x firmware, such as NVIDIA GOP Option ROMs, on hardware with older EFI 1.x firmware (e.g. `MacPro5,1`).

8.  `IgnoreInvalidFlexRatio`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Some types of firmware (such as APTIO IV) may contain invalid values in the `MSR_FLEX_RATIO` (`0x194`) MSR register. These values may cause macOS boot failures on Intel platforms.

    *Note*: While the option is not expected to harm unaffected firmware, its use is recommended only when specifically required.

9.  `ReleaseUsbOwnership`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Attempt to detach USB controller ownership from the firmware driver. While most types of firmware manage to do this properly, or at least have an option for this, some do not. As a result, the operating system may freeze upon boot. Not recommended unless specifically required.

10. `ReloadOptionRoms`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Query PCI devices and reload their Option ROMs if available.

    For example, this option allows reloading NVIDIA GOP Option ROM on older Macs after the firmware version is upgraded via `ForgeUefiSupport`.

11. `RequestBootVarRouting`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Request redirect of all `Boot` prefixed variables from `EFI_GLOBAL_VARIABLE_GUID` to\
    `OC_VENDOR_VARIABLE_GUID`.

    This quirk requires `OC_FIRMWARE_RUNTIME` protocol implemented in `OpenRuntime.efi`. The quirk lets default boot entry preservation at times when the firmware deletes incompatible boot entries. In summary, this quirk is required to reliably use the [Startup Disk](https://support.apple.com/HT202796) preference pane in firmware that is not compatible with macOS boot entries by design.

    By redirecting `Boot` prefixed variables to a separate GUID namespace with the help of `RequestBootVarRouting` quirk we achieve multiple goals:

    - Operating systems are jailed and only controlled by OpenCore boot environment to enhance security.

    - Operating systems do not mess with OpenCore boot priority, and guarantee fluent updates and hibernation wakes for cases that require reboots with OpenCore in the middle.

    - Potentially incompatible boot entries, such as macOS entries, are not deleted or corrupted in any way.

12. `ResizeGpuBars`\
    **Type**: `plist integer`\
    **Failsafe**: `-1`\
    **Description**: Configure GPU PCI BAR sizes.

    This quirk sets GPU PCI BAR sizes as specified or chooses the largest available below the `ResizeGpuBars` value. The specified value follows PCI Resizable BAR spec. Use `0` for 1 MB, `1` for 2 MB, `2` for 4 MB, and so on up to `19` for 512 GB.

    Resizable BAR technology allows to ease PCI device programming by mapping a configurable memory region, BAR, into CPU address space (e.g. VRAM to RAM) as opposed to a fixed memory region. This technology is necessary, because one cannot map the largest memory region by default, for the reasons of backwards compatibility with older hardware not supporting 64-bit BARs. Consequentially devices of the last decade use BARs up to 256 MB by default (4 remaining bits are used by other data) but generally allow resizing them to both smaller and larger powers of two (e.g. from 1 MB up to VRAM size).

    Operating systems targeting x86 platforms generally do not control PCI address space, letting UEFI firmware decide on the BAR addresses and sizes. This illicit practice resulted in Resizable BAR technology being unused up until 2020 despite being standardised in 2008 and becoming widely available in the hardware soon after.

    Modern UEFI firmware allow the use of Resizable BAR technology but generally restrict the configurable options to failsafe default (`OFF`) and maximum available (`ON`). This quirk allows to fine-tune this value for testing and development purposes.

    Consider a GPU with 2 BARs:

    - `BAR0` supports sizes from 256 MB to 8 GB. Its value is 4 GB.

    - `BAR1` supports sizes from 2 MB to 256 MB. Its value is 256 MB.

    *Example 1*: Setting `ResizeGpuBars` to 1 GB will change `BAR0` to 1 GB and leave `BAR1` unchanged.\
    *Example 2*: Setting `ResizeGpuBars` to 1 MB will change `BAR0` to 256 MB and `BAR0` to 2 MB.\
    *Example 3*: Setting `ResizeGpuBars` to 16 GB will change `BAR0` to 8 GB and leave `BAR1` unchanged.

    *Note 1*: This quirk shall not be used to workaround macOS limitation to address BARs over 1 GB. `ResizeAppleGpuBars` should be used instead.

    *Note 2*: While this quirk can increase GPU PCI BAR sizes, this will not work on most firmware as is, because the quirk does not relocate BARs in memory, and they will likely overlap. In most cases it is best to either update the firmware to the latest version or customise it with a specialised driver like [ReBarUEFI](https://github.com/xCuri0/ReBarUEFI).

13. `ResizeUsePciRbIo`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Use PciRootBridgeIo for `ResizeGpuBars` and `ResizeAppleGpuBars`

    The quirk makes `ResizeGpuBars` and `ResizeAppleGpuBars` use `PciRootBridgeIo` instead of PciIo. This is needed on systems with a buggy `PciIo` implementation where trying to configure Resizable BAR results in `Capability I/O Error`. Typically this is required on older systems which have been modified with [ReBarUEFI](https://github.com/xCuri0/ReBarUEFI).

14. `ShimRetainProtocol`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Request Linux Shim to keep protocol installed for subsequent image loads.

    This option is only required if chaining OpenCore from Shim. It must be set in order to allow OpenCore to launch items which are verified by certificates present in Shim, but not in the system Secure Boot database.

15. `TscSyncTimeout`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Attempts to perform TSC synchronisation with a specified timeout.

    The primary purpose of this quirk is to enable early bootstrap TSC synchronisation on some server and laptop models when running a debug XNU kernel. For the debug kernel the TSC needs to be kept in sync across the cores before any kext could kick in rendering all other solutions problematic. The timeout is specified in microseconds and depends on the amount of cores present on the platform, the recommended starting value is `500000`.

    This is an experimental quirk, which should only be used for the aforementioned problem. In all other cases, the quirk may render the operating system unstable and is not recommended. The recommended solution in the other cases is to install a kernel extension such as [VoodooTSCSync](https://github.com/RehabMan/VoodooTSCSync), [TSCAdjustReset](https://github.com/interferenc/TSCAdjustReset), or [CpuTscSync](https://github.com/lvs1974/CpuTscSync) (a more specialised variant of VoodooTSCSync for newer laptops).

    *Note*: This quirk cannot replace the kernel extension because it cannot operate in ACPI S3 (sleep wake) mode and because the UEFI firmware only provides very limited multicore support which prevents precise updates of the MSR registers.

16. `UnblockFsConnect`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: Some types of firmware block partition handles by opening them in `By Driver` mode, resulting in an inability to install File System protocols.

    *Note*: This quirk is useful in cases where unsuccessful drive detection results in an absence of boot entries.

## ReservedMemory Properties

1.  `Address`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Start address of the reserved memory region, which should be allocated as reserved effectively marking the memory of this type inaccessible to the operating system.

    The addresses written here must be part of the memory map, have a `EfiConventionalMemory` type, and be page-aligned (4 KBs).

    *Note*: Some types of firmware may not allocate memory areas used by S3 (sleep) and S4 (hibernation) code unless CSM is enabled causing wake failures. After comparing the memory maps with CSM disabled and enabled, these areas can be found in the lower memory and can be fixed up by doing the reservation. Refer to the `Sample.plist` file for details.

2.  `Comment`\
    **Type**: `plist string`\
    **Failsafe**: Empty\
    **Description**: Arbitrary ASCII string used to provide human readable reference for the entry. Whether this value is used is implementation defined.

3.  `Enabled`\
    **Type**: `plist boolean`\
    **Failsafe**: `false`\
    **Description**: This region will not be reserved unless set to `true`.

4.  `Size`\
    **Type**: `plist integer`\
    **Failsafe**: `0`\
    **Description**: Size of the reserved memory region, must be page-aligned (4 KBs).

5.  `Type`\
    **Type**: `plist string`\
    **Failsafe**: `Reserved`\
    **Description**: Memory region type matching the UEFI specification memory descriptor types. Mapping:

    - `Reserved` — `EfiReservedMemoryType`

    - `LoaderCode` — `EfiLoaderCode`

    - `LoaderData` — `EfiLoaderData`

    - `BootServiceCode` — `EfiBootServicesCode`

    - `BootServiceData` — `EfiBootServicesData`

    - `RuntimeCode` — `EfiRuntimeServicesCode`

    - `RuntimeData` — `EfiRuntimeServicesData`

    - `Available` — `EfiConventionalMemory`

    - `Persistent` — `EfiPersistentMemory`

    - `UnusableMemory` — `EfiUnusableMemory`

    - `ACPIReclaimMemory` — `EfiACPIReclaimMemory`

    - `ACPIMemoryNVS` — `EfiACPIMemoryNVS`

    - `MemoryMappedIO` — `EfiMemoryMappedIO`

    - `MemoryMappedIOPortSpace` — `EfiMemoryMappedIOPortSpace`

    - `PalCode` — `EfiPalCode`
