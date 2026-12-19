# Fact checklist (T002) — must survive migration (SC-006)

Baseline commit `4ba952d`. Search key = string to `git grep` in `knowledge/` after migration.

| # | Fact | Search key | Owning file |
|---|---|---|---|
| 1 | CPUID data (Comet Lake EAX + EBX[23:16]=0x80) | `55060a00000080000000000000000000` | config-plist.md |
| 2 | CPUID mask | `ffffffff0000ff000000000000000000` | config-plist.md |
| 3 | Why EBX fix: OC 1.0.8 cores_per_package=128 divide-by-zero, PR #661 | `PR #661` | config-plist.md |
| 4 | SMBIOS model | `MacBookPro16,2` | config-plist.md |
| 5 | SIP value | `03080000` | config-plist.md |
| 6 | HaltLevel must stay 0 | `HaltLevel=0` | config-plist.md |
| 7 | File logging target | `Target=65` | opencore-efi.md |
| 8 | 19 bundles / 23 Kernel>Add entries, ForbiddenItlwm last | `ForbiddenItlwm` + `23` | kexts.md |
| 9 | 9 SSDTs incl. PLUG-ALT | `SSDT-PLUG-ALT` | acpi-ssdts.md |
| 10 | XOSI needed: TPD0._CRS OSYS < 0x07DC gate | `0x07DC` | acpi-ssdts.md |
| 11 | No EmbeddedControl region → ECEnabler removed | `EmbeddedControl` | acpi-ssdts.md |
| 12 | BIOS Secure Boot / Fast Boot / VT-d disabled | `VT-d` | bios.md |
| 13 | HT enabled, 12 logical | `12 logical` | bios.md |
| 14 | Panel N140HGA-EA1 eDP | `N140HGA-EA1` | hardware.md |
| 15 | iGPU 8086:4628 | `4628` | hardware.md |
| 16 | Touchpad I2C-HID ASUF1300 on 51C5 | `ASUF1300` | hardware.md |
| 17 | USB map plan ≤ 8 ports, HS02 dropped | `HS02` | usb-mapping.md |
| 18 | DisableIoMapper kept true (Wi-Fi safety net) | `DisableIoMapper` | config-plist.md |
| 19 | RestrictEvents re-add with revpatch=sbvmm for OTA | `revpatch=sbvmm` | kexts.md |
| 20 | Tahoe 26 + WhateverXe path decided | `WhateverXe` | compatibility.md |
| 21 | AMD-only thread_invoke patch removed; CpuTscSync only on panic | `CpuTscSync` | config-plist.md |
| 22 | Never use baobaoit / USB.OC.EFI-BACKUP as reference | `baobaoit` | compatibility.md |
