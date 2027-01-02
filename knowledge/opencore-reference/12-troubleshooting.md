<!-- Source: OpenCorePkg 1.0.9 Docs/Configuration.tex (same source as Configuration.pdf), converted with pandoc 3.9 -f latex -t gfm. Do not edit by hand; regenerate instead. -->

# Troubleshooting

## Legacy Apple OS

Older operating systems may be more complicated to install, but are sometimes necessary for various reasons. While a compatible board identifier and CPUID are the obvious requirements for proper functioning of an older operating system, there are many other less obvious things to consider. This section covers a common set of issues relevant to installing older macOS operating systems.

While newer operating systems can be downloaded over the internet, older operating systems did not have installation media for every minor release. For compatible distributions of such, download a device-specific image and modify it if necessary. Visit this archived Apple Support [article](https://web.archive.org/web/20170705003629/https://support.apple.com/en-us/HT204319) for a list of the bundled device-specific builds for legacy operating systems. However, as this may not always be accurate, the latest versions are listed below.

### OS X 10.8 and 10.9

- Disk images on these systems use the Apple Partitioning Scheme and require the `OpenPartitionDxe` driver to run DMG recovery and installation (included in OpenDuet). It is possible to set `DmgLoading` to `Disabled` to run the recovery without DMG loading avoiding the need for `OpenPartitionDxe`.

- Cached kernel images often do not contain family drivers for networking (`IONetworkingFamily`) or audio (`IOAudioFamily`) requiring the use of `Force` loading in order to inject networking or audio drivers.

### Mac OS X 10.7

- All previous issues apply.

- `SSSE3` support (not to be confused with `SSE3` support) is a hard requirement for Mac OS X 10.7 kernel.

- Many kexts, including `Lilu` when 32-bit kernel is used and a lot of `Lilu` plugins, are unsupported on Mac OS X 10.7 and older as they require newer kernel APIs, which are not part of the Mac OS X 10.7 SDK.

- Prior to OS X 10.8 KASLR sliding is not supported, which will result in memory allocation failures on firmware that utilise lower memory for their own purposes. Refer to [acidanthera/bugtracker#1125](https://github.com/acidanthera/bugtracker/issues/1125) for tracking.

### Mac OS X 10.6

- All previous issues apply.

- `SSSE3` support is a requirement for Mac OS X 10.6 kernel with 64-bit userspace enabled. This limitation can mostly be lifted by enabling the `LegacyCommpage` quirk.

- Last released installer images for Mac OS X 10.6 are Mac OS X 10.6.7 builds `10J3250` (for `MacBookPro8,x`) and `10J4139` (for `iMac12,x`), without Xcode). These images are limited to their target model identifiers and have no `-no_compat_check` boot argument support. Modified images (with `ACDT` suffix) without model restrictions can be found [here](https://archive.org/details/10.6.7-10j3250-disk-images) ([MEGA Mirror](https://mega.nz/folder/z5YUhYTb#gA_IRY5KMuYpnNCg7kR3ug)), assuming Mac OS X 10.6 is legally owned. Refer to the `DIGEST.txt` file for details. Note that these are the earliest tested versions of Mac OS X 10.6 with OpenCore.

Model checking may also be erased by editing `OSInstall.mpkg` with e.g. `Flat Package Editor` by making `Distribution` script to always return `true` in `hwbeModelCheck` function. Since updating the only file in the image and not corrupting other files can be difficult and may cause slow booting due to kernel cache date changes, it is recommended to script image rebuilding as shown below:

```
#!/bin/bash
# Original.dmg is original image, OSInstall.mpkg is patched package
mkdir RO
hdiutil mount Original.dmg -noverify -noautoopen -noautoopenrw -noautofsck -mountpoint RO
cp RO/.DS_Store DS_STORE
hdiutil detach RO -force
rm -rf RO
hdiutil convert Original.dmg -format UDRW -o ReadWrite.dmg
mkdir RW
xattr -c OSInstall.mpkg
hdiutil mount ReadWrite.dmg -noverify -noautoopen -noautoopenrw -noautofsck -mountpoint RW
cp OSInstall.mpkg RW/System/Installation/Packages/OSInstall.mpkg
killall Finder fseventsd
rm -rf RW/.fseventsd
cp DS_STORE RW/.DS_Store
hdiutil detach RW -force
rm -rf DS_STORE RW
hdiutil convert ReadWrite.dmg -format UDZO -o ReadOnly.dmg
```

### Mac OS X 10.5

- All previous issues apply.

- This macOS version does not support `x86_64` kernel and requires `i386` kernel extensions and patches.

- This macOS version uses the first (V1) version of `prelinkedkernel`, which has kext symbol tables corrupted by the kext tools. This nuance renders `prelinkedkernel` kext injection impossible in OpenCore. `Mkext` kext injection will still work without noticeable performance drain and will be chosen automatically when `KernelCache` is set to `Auto`.

- Last released installer image for Mac OS X 10.5 is Mac OS X 10.5.7 build `9J3050` (for `MacBookPro5,3`). The original `9J3050` image can be found [here](https://archive.org/details/10.5.7-9-j-3050) ([MEGA Mirror](https://mega.nz/folder/inRBTarD#zanf7fUbviwz3WHBU5xpCg)), assuming Mac OS X 10.5 is legally owned. Refer to the `DIGEST.txt` file for details. This image is limited to `MacBookPro5,2`, `MacBookPro5,3`, `MacBookPro5,4`, `MacBookPro5,5` model identifiers. To fix compatibility with other models one can hex-edit the raw installer image replacing the logic of `/usr/libexec/cpu_check` script. For example, it can be changed to always return `0` by altering the ternary operator of the `exit` function call:

  ```
  exit ( $CPUs{$hostCPU} ? 0 : 1 );
  ```

  Note that this image is the earliest tested version of Mac OS X 10.5 with OpenCore.

### Mac OS X 10.4

- All previous issues apply.

- This macOS version has a hard requirement to access all the optional packages on the second DVD disk installation media, requiring either two disks or USB media installation.

- Last released installer images for Mac OS X 10.4 are Mac OS X 10.4.10 builds `8R4061a` (for `MacBookPro3,1`) and `8R4088` (for `iMac7,1`)). These images are limited to their target model identifiers as on newer macOS versions. Modified `8R4088` images (with `ACDT` suffix) without model restrictions can be found [here](https://archive.org/details/10.4.10-8-r-4088-acdt) ([MEGA Mirror](https://mega.nz/folder/D3ASzLzA#7sjYXE2X09f6aGjol_C7dg)), assuming Mac OS X 10.4 is legally owned. Refer to the `DIGEST.txt` file for details. Note that these are the earliest tested versions of Mac OS X 10.4 with OpenCore.

- Due to lack of `createinstallmedia` utility and because the DMG installer is a volume image, not of a disk image (with a partition table), it is necessary to either restore the DMG file to a partition on a GPT-formatted media or convert it to a disk image. The following commands could be used to do it:

  ```
  hdiutil create -o converted.dmg -size 14g -layout GPTSPUD -fs HFS+J
  hdiutil attach -nomount converted.dmg
  hdiutil attach -nomount /path/to/original/installer.dmg
  dd if=/dev/disk{Y} of=/dev/disk{X}s2 bs=16m
  # Optionally convert to preferrable disk image:
  qemu-img convert -p -O qcow2 /dev/disk{X} installer.qcow2
  hdiutil detach disk{X} && hdiutil detach disk{Y}
  ```

  It will be necessary to replace `{X}` and `{Y}` with disk numbers for attached target image (converted.dmg) and original DMG installer (installer.dmg). Converting the resulting dmg can be done any other preferrable format with the help of `qemu-img` utility.

## UEFI Secure Boot

OpenCore is designed to provide a secure boot chain between firmware and operating system. On most x86 platforms trusted loading is implemented via [UEFI Secure Boot](https://en.wikipedia.org/wiki/UEFI_Secure_Boot) model. Not only OpenCore fully supports this model, but it also extends its capabilities to ensure sealed configuration via [vaulting](#securevaulting) and provide trusted loading to the operating systems using custom verification, such as [Apple Secure Boot](#secureapplesb). Proper secure boot chain requires several steps and careful configuration of certain settings as explained below:

1.  Enable Apple Secure Boot by setting `SecureBootModel` to run macOS. Note, that not every macOS is compatible with Apple Secure Boot and there are several other restrictions as explained in [Apple Secure Boot](#secureapplesb) section.

2.  Disable DMG loading by setting `DmgLoading` to `Disabled` if users have concerns of loading old vulnerable DMG recoveries. This is **not** required, but recommended. For the actual tradeoffs see the details in [DMG loading](#securedmgloading) section.

3.  Make sure that APFS JumpStart functionality restricts the loading of old vulnerable drivers by setting `MinDate` and `MinVersion` to `0`. More details are provided in [APFS JumpStart](#uefiapfsprops) section. An alternative is to install `apfs.efi` driver manually.

4.  Make sure that `Force` driver loading is not needed and all the operating systems are still bootable.

5.  Make sure that `ScanPolicy` restricts loading from undesired devices. It is a good idea to prohibit all removable drivers or unknown filesystems.

6.  Sign all the installed drivers and tools with the private key. Do not sign tools that provide administrative access to the computer, such as UEFI Shell.

7.  Vault the configuration as explained [Vaulting](#securevaulting) section.

8.  Sign all OpenCore binaries (`BOOTX64.efi`, `BOOTIa32.efi`, `OpenCore.efi`, custom launchers) used on this system with the same private key.

9.  Sign all third-party operating system (not made by Microsoft or Apple) bootloaders if needed. For Linux there is an option to install a user built, user signed Shim bootloader giving SBAT and MOK integration, as explained in the `/Utilities/ShimUtils` directory of OpenCore source or releases.

10. Enable UEFI Secure Boot in firmware preferences and install the certificate with a private key. Details on how to generate a certificate can be found in various articles, such as [this one](https://habr.com/en/post/273497), and are out of the scope of this document. If Windows is needed one will also need to add the [Windows UEFI CA 2023](https://go.microsoft.com/fwlink/?linkid=2239776). To launch option ROMs, the [Microsoft Option ROM UEFI CA 2023](https://go.microsoft.com/fwlink/?linkid=2284009) will also be needed. To use signed Linux drivers if not using a user build of Shim, [Microsoft UEFI CA 2023](https://go.microsoft.com/fwlink/?linkid=2239872) will be needed as well.

    *Note*: The `Microsoft CA 2011` certificates expired in 2026 and **SHOULD NOT** be used anymore.

11. Password-protect changing firmware settings to ensure that UEFI Secure Boot cannot be disabled without the user’s knowledge.

## Windows support

**Can I install Windows?**

While no official Windows support is provided, 64-bit UEFI Windows installations (Windows 8 and above) prepared with Boot Camp are supposed to work. Third-party UEFI installations as well as systems partially supporting UEFI boot, such as Windows 7, might work with some extra precautions. Things to consider:

- MBR (Master Boot Record) installations are legacy and are only supported with the OpenLegacyBoot driver on legacy systems.

- All the modifications applied (to ACPI, NVRAM, SMBIOS, etc.) are supposed to be operating system agnostic, i.e. apply equally regardless of the OS booted. This enables Boot Camp software experience on Windows.

- macOS requires the first partition to be EFI System Partition, and does not support the default Windows layout. While OpenCore does have a [workaround](https://github.com/acidanthera/bugtracker/issues/327) for this, it is highly recommend not to rely on it and install properly.

- Windows may need to be reactivated. To avoid it consider setting SystemUUID to the original firmware UUID. Be aware that it may be invalid on old firmware, i.e., not random. If there still are issues, consider using HWID or KMS38 license or making the use `Custom` `UpdateSMBIOSMode`. Other nuances of Windows activation are out of the scope of this document and can be found online.

**What additional software do I need?**

To enable operating system switching and install relevant drivers in the majority of cases Windows support software from [Boot Camp](https://support.apple.com/boot-camp) is required. For simplicity of the download process or when configuring an already installed Windows version a third-party utility, [Brigadier](https://github.com/timsutton/brigadier), can be used successfully. Note, that [7-Zip](https://www.7-zip.org) may be downloaded and installed prior to using Brigadier.

Remember to always use the latest version of Windows support software from Boot Camp, as versions prior to 6.1 do not support APFS, and thus will not function correctly. To download newest software pass most recent Mac model to Brigadier, for example `./brigadier.exe -m iMac19,1`. To install Boot Camp on an unsupported Mac model afterwards run PowerShell as Administrator and enter `msiexec /i BootCamp.msi`. If there is a previous version of Boot Camp installed it should be removed first by running `msiexec /x BootCamp.msi` command. `BootCamp.msi` file is located in `BootCamp/Drivers/Apple` directory and can be reached through Windows Explorer.

While Windows support software from Boot Camp solves most of compatibility problems, the rest may still have to be addressed manually:

- To invert mouse wheel scroll direction `FlipFlopWheel` must be set to `1` as explained on [SuperUser](https://superuser.com/a/364353).

- `RealTimeIsUniversal` must be set to `1` to avoid time desync between Windows and macOS as explained on [SuperUser](https://superuser.com/q/494432) (this is typically not required).

- To access Apple filesystems such as HFS+ and APFS, separate software may need to be installed. Some of the known utilities are: [Apple HFS+ driver](https://forums.macrumors.com/threads/apple-hfs-windows-driver-download.1368010/) ([workaround for Windows 10](https://forums.macrumors.com/threads/apple-hfs-windows-driver-download.1368010/post-24180079)), [HFSExplorer](http://www.catacombae.org/hfsexplorer), MacDrive, Paragon APFS, Paragon HFS+, TransMac, etc. Remember to never ever attempt to modify Apple file systems from Windows as this often leads to irrecoverable data loss.

**Why do I see `Basic data partition` in the Boot Camp Startup Disk control panel?**

The Boot Camp control panel uses the GPT partition table to obtain each boot option name. After installing Windows separately, the partition has to be relabelled manually. This can be done with many utilities including the open-source [gdisk](https://sourceforge.net/projects/gptfdisk) utility. Reference example:

```
PS C:\gdisk> .\gdisk64.exe \\.\physicaldrive0
GPT fdisk (gdisk) version 1.0.4

Command (? for help): p
Disk \\.\physicaldrive0: 419430400 sectors, 200.0 GiB
Sector size (logical): 512 bytes
Disk identifier (GUID): DEC57EB1-B3B5-49B2-95F5-3B8C4D3E4E12
Partition table holds up to 128 entries
Main partition table begins at sector 2 and ends at sector 33
First usable sector is 34, last usable sector is 419430366
Partitions will be aligned on 2048-sector boundaries
Total free space is 4029 sectors (2.0 MiB)

Number  Start (sector)    End (sector)  Size       Code  Name
   1            2048         1023999   499.0 MiB   2700  Basic data partition
   2         1024000         1226751   99.0 MiB    EF00  EFI system partition
   3         1226752         1259519   16.0 MiB    0C01  Microsoft reserved ...
   4         1259520       419428351   199.4 GiB   0700  Basic data partition

Command (? for help): c
Partition number (1-4): 4
Enter name: BOOTCAMP

Command (? for help): w

Final checks complete. About to write GPT data. THIS WILL OVERWRITE EXISTING PARTITIONS!!

Do you want to proceed? (Y/N): Y
OK; writing new GUID partition table (GPT) to \\.\physicaldrive0.
Disk synchronization succeeded! The computer should now use the new partition table.
The operation has completed successfully.
```

**How do I choose Windows BOOTCAMP with custom NTFS drivers?**

Third-party drivers providing NTFS support, such as [NTFS-3G](https://www.tuxera.com/community/open-source-ntfs-3g), Paragon NTFS, Tuxera NTFS or [Seagate Paragon Driver](https://www.seagate.com/support/software/paragon) disrupt certain macOS functionality, including the [Startup Disk](https://support.apple.com/HT202796) preference pane normally used for operating system selection. While the recommended option remains not to use such drivers as they commonly corrupt the filesystem, and prefer the driver bundled with macOS with optional write support ( [command](http://osxdaily.com/2013/10/02/enable-ntfs-write-support-mac-os-x) or [GUI](https://mounty.app)), there still exist vendor-specific workarounds for their products: [Tuxera](https://www.tuxera.com/products/tuxera-ntfs-for-mac/faq), [Paragon](https://kb.paragon-software.com/article/6604), etc.

## Debugging

Similar to other projects working with hardware OpenCore supports auditing and debugging. The use of `NOOPT` or `DEBUG` build modes instead of `RELEASE` can produce a lot more debug output. With `NOOPT` source level debugging with GDB or IDA Pro is also available. For GDB check [OpenCore Debug](https://github.com/acidanthera/OpenCorePkg/tree/master/Debug) page. For IDA Pro, version 7.3 or newer is needed, and [Debugging the XNU Kernel with IDA Pro](https://www.hex-rays.com/products/ida/support/tutorials/index.shtml) may also help.

To obtain the log during boot serial port debugging can be used. Serial port debugging is enabled in `Target`, e.g. `0xB` for onscreen with serial. To initialise serial within OpenCore use `Init` configuration option under `Misc->Serial` with other values properly set. For macOS the best choice is CP2102-based UART devices. Connect motherboard `TX` to USB UART `RX`, and motherboard `GND` to USB UART `GND`. Use `screen` utility to get the output, or download GUI software, such as [CoolTerm](https://freeware.the-meiers.org).

*Note*: On several motherboards (and possibly USB UART dongles) PIN naming may be incorrect. It is very common to have `GND` swapped with `RX`, thus, motherboard “`TX`” must be connected to USB UART `GND`, and motherboard “`GND`” to USB UART `RX`.

Remember to enable `COM` port in firmware settings, and never use USB cables longer than 1 meter to avoid output corruption. To additionally enable XNU kernel serial output `debug=0x8` boot argument is needed.

## Tips and Tricks

1.  **How do I debug boot failures?**

    Obtaining the actual error message is usually adequate. For this, ensure that:

    - A `DEBUG` or `NOOPT` version of OpenCore is used.

    - Logging is enabled (`1`) and shown onscreen (`2`): `Misc` $`\rightarrow`$ `Debug` $`\rightarrow`$ `Target` $`=`$ `3`.

    - Logged messages from at least `DEBUG_ERROR` (`0x80000000`), `DEBUG_WARN` (`0x00000002`), and `DEBUG_INFO` (`0x00000040`) levels are visible onscreen: `Misc` $`\rightarrow`$ `Debug` $`\rightarrow`$ `DisplayLevel` $`=`$ `0x80000042`.

    - Critical error messages, such as `DEBUG_ERROR`, stop booting: `Misc` $`\rightarrow`$ `Security` $`\rightarrow`$ `HaltLevel` $`=`$ `0x80000000`.

    - Watch Dog is disabled to prevent automatic reboot: `Misc` $`\rightarrow`$ `Debug` $`\rightarrow`$ `DisableWatchDog` $`=`$ `true`.

    - Boot Picker (entry selector) is enabled: `Misc` $`\rightarrow`$ `Boot` $`\rightarrow`$ `ShowPicker` $`=`$ `true`.

    If there is no obvious error, check the available workarounds in the `Quirks` sections one by one. For early boot troubleshooting, for instance, when OpenCore menu does not appear, using `UEFI Shell` (bundled with OpenCore) may help to see early debug messages.

2.  **How do I debug macOS boot failures?**

    - Refer to `boot-args` values such as `debug=0x100`, `keepsyms=1`, `-v`, and similar.

    - Do not forget about `AppleDebug` and `ApplePanic` properties.

    - For macOS to correctly recognise and set up serial ports, the `CustomPciSerialDevice` quirk may be enabled when a PCI serial port card is installed.

    - Take care of `Booter`, `Kernel`, and `UEFI` quirks.

    - Consider using serial port to inspect early kernel boot failures. For this `debug=0x108`, `serial=5`, and `msgbuf=1048576` boot arguments are needed. Refer to the patches in Sample.plist when dying before serial init.

    - Always read the logs carefully.

3.  **How do I customise boot entries?**

    OpenCore follows standard Apple Bless model and extracts the entry name from `.contentDetails` and `.disk_label.contentDetails` files in the booter directory if present. These files contain an ASCII string with an entry title, which may then be customised by the user.

4.  **How do I choose the default boot entry?**

    OpenCore uses the primary UEFI boot option to select the default entry. This choice can be altered from UEFI Setup, with the macOS [Startup Disk](https://support.apple.com/HT202796) preference, or the Windows [Boot Camp](https://support.apple.com/guide/bootcamp-control-panel/start-up-your-mac-in-windows-or-macos-bcmp29b8ac66/mac) Control Panel. Since choosing OpenCore’s `BOOTx64.EFI` as a primary boot option limits this functionality in addition to several types of firmware deleting incompatible boot options, potentially including those created by macOS, users are strongly encouraged to use the `RequestBootVarRouting` quirk, which will preserve the selection made in the operating system within the OpenCore variable space. Note, that `RequestBootVarRouting` requires a separate driver for functioning.

5.  <span id="reinstallmacos" label="reinstallmacos"></span> **What is the simplest way to install macOS?**

    Copy online recovery image (`*.dmg` and `*.chunklist` files) to `com.apple.recovery.boot` directory on a FAT32 partition with OpenCore. Load the OpenCore picker and choose the entry, it will have a `(dmg)` suffix. Custom name may be created by providing `.contentDetails` file.

    To download recovery online [macrecovery.py](https://github.com/acidanthera/OpenCorePkg/blob/master/Utilities/macrecovery/macrecovery.py) can be used.

    For offline installation refer to [How to create a bootable installer for macOS](https://support.apple.com/HT201372) article. Apart from App Store and `softwareupdate` utility there also are [third-party utilities](https://github.com/corpnewt/gibMacOS) to download an offline image.

6.  **Why do online recovery images (`*.dmg`) fail to load?**

    This may be caused by missing HFS+ driver, as all presently known recovery volumes have HFS+ filesystem.

7.  **Can I use this on Apple hardware or virtual machines?**

    Yes. Virtual machines and most relatively modern Mac models, as far back as the `MacPro3,1`, are fully supported. While specific detail relevant to Mac hardware is often limited, some ongoing instructions can be found on [MacRumors.com](https://forums.macrumors.com/threads/2207814).

8.  **Why must Find&Replace patches be equal in size?**

    For machine code (x86 code) it is not possible to do differently sized replacements due to [relative addressing](https://en.wikipedia.org/w/index.php?title=Relative_addressing). For ACPI code this is risky, and is technically equivalent to ACPI table replacement, thus not implemented. More detailed explanation can be found on [AppleLife.ru](https://applelife.ru/posts/819790) or in the ACPI section of this document.

9.  **How can I decide which `Booter` quirks to use?**

    These quirks originate from `AptioMemoryFix` driver but provide a wider set of changes specific to modern systems. Note, that `OpenRuntime` driver is required for most configurations. To get a configuration similar to `AptioMemoryFix` the following set of quirks should be enabled:

    - `ProvideConsoleGop` (UEFI quirk)

    - `AvoidRuntimeDefrag`

    - `DiscardHibernateMap`

    - `EnableSafeModeSlide`

    - `EnableWriteUnprotector`

    - `ForceExitBootServices`

    - `ProtectMemoryRegions`

    - `ProvideCustomSlide`

    - `RebuildAppleMemoryMap`

    - `SetupVirtualMap`

    However, as of today, such set is strongly discouraged as some of these quirks are not necessary to be enabled or need additional quirks. For example, `DevirtualiseMmio` and `ProtectUefiServices` are often required, while `DiscardHibernateMap` and `ForceExitBootServices` are rarely necessary.

    Unfortunately for some quirks such as `RebuildAppleMemoryMap`, `EnableWriteUnprotector`, `ProtectMemoryRegions`, `SetupVirtualMap`, and `SyncRuntimePermissions` there is no definite approach even on similar systems, so trying all their combinations may be required for optimal setup. Refer to individual quirk descriptions in this document for details.
