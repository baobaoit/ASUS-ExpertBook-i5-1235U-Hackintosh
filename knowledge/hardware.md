# Hardware inventory — ASUS ExpertBook B1402CBA

- Last verified: 2026-12-14
- How verified: Windows PowerShell CIM/PnP queries on this machine
  (`Win32_ComputerSystem`, `Win32_Processor`, `Win32_VideoController`,
  `Win32_DiskDrive`/`Get-Disk`, `Win32_PhysicalMemory`,
  `Get-PnpDevice -PresentOnly`, `Get-NetAdapter`) — host OS at inventory
  time: Windows 11 Home Single Language (build 26300).
- Rule: update this file when hardware changes (drive swapped, Wi-Fi card
  replaced, RAM added…). Machine serial number is deliberately NOT recorded.

## Identity

| Item | Value | Confidence |
|---|---|---|
| Manufacturer / Model | ASUSTeK COMPUTER INC. / ASUS EXPERTBOOK B1402CBA_B1402CBA | Verified 2026-12-14 |
| System type | x64-based PC | Verified |

## Components

| Component | Detail | IDs / notes | Confidence |
|---|---|---|---|
| CPU | Intel Core i5-1235U, 12th Gen **Alder Lake-U**, 2P + 8E cores, 10C/12T | Hybrid arch: macOS needs `ProvideCurrentCpuInfo`/topology handling (see compatibility.md) | Verified |
| RAM | 16 GB DDR4-3200, Samsung `M471A2G44BM0-CWE`, 1×16GB (Controller0-ChannelA) | Single DIMM observed; check if a slot is free before buying | Verified |
| GPU (iGPU only) | Intel UHD Graphics, GT1-class Alder Lake | `PCI\VEN_8086&DEV_4628&SUBSYS_27DD1043&REV_0C` — note: **4628, not 46A8 Iris Xe** | Verified |
| Display | Internal panel running 1920×1080 @ 60Hz | Panel model/EDID Unknown (see below); eDP assumed, verify | Verified (res/refresh) |
| Storage | Micron 2400 `MTFDKBA512QFM`, 512GB NVMe, GPT | `PCI\VEN_1344&DEV_5413` controller; NVMeFix likely needed | Verified |
| Ethernet | Intel Ethernet Connection (16) **I219-V** | `VEN_8086&DEV_1A1F`; was Disconnected at inventory — cable needed for install | Verified |
| Wi-Fi | Intel Wi-Fi 6 **AX201** 160MHz | `VEN_8086&DEV_51F0`; no native macOS driver (itlwm/AirportItlwm only) | Verified |
| Bluetooth | Intel AX201 Bluetooth (USB, part of card) | Needs IntelBluetoothFirmware + patcher/fixup kexts | Verified (as AX201 companion) |
| Audio codec | Realtek **ALC256** | `FUNC_01&VEN_10EC&DEV_0256&SUBSYS_104315C3` → AppleALC layout TBD | Verified |
| Audio bus | Intel Smart Sound Technology (`DEV_51C8`, `DEV_AE50/AE20/AE30`) | Dortania: Intel SST internal mic usually unsupported | Verified |
| USB controllers | Intel USB 3.20 xHCI (`DEV_461E`) + Intel USB 3.10 xHCI (`DEV_51ED`) | Physical port count/layout Unknown — needed for USB mapping | Verified (controllers) |
| Webcam | USB camera device present | `USB\VID_13D3&PID_5463` (Azurewave) | Verified |
| Battery | ASUS battery `X421-35`, Status OK | Capacity unknown; charge % is transient, not recorded as fact | Verified (name/status) |
| BIOS | AMI `B1402CBA.317`, released 2026-04-27 | Verify vs latest on ASUS support before flashing; log changes in future `bios.md` | Verified |

## Unknowns (check before/during EFI build — do not guess)

- [ ] Physical USB-A/USB-C ports: count, speed, Thunderbolt or not, which side
- [ ] Display panel model + EDID, eDP vs MIPI — decides framebuffer/boot args
- [ ] Trackpad type: I2C-HID / SMBus / PS2 (affects VoodooI2C vs VoodooPS2)
- [ ] Fingerprint reader / Windows Hello camera present? (expected unsupported)
- [ ] Sleep mode offered by firmware (S0ix/S3) — affects sleep behaviour
- [ ] Second NVMe/M.2 slot? Free RAM slot? (for install-drive planning)
- [ ] Card reader / other internal USB devices (fingerprint, camera hub…) for USB map

## log

- 2026-12-14 — Created from Windows inventory (commands listed at top).
  Serial number observed during inventory but intentionally not recorded.
