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

Reference repo (Reported, external): [kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh](https://github.com/kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh) — same-model community Tahoe/WhateverXe hardware/EFI reference; reference only, not locally verified.

## Components

| Component | Detail | IDs / notes | Confidence |
|---|---|---|---|
| CPU | Intel Core i5-1235U, 12th Gen **Alder Lake-U**, 2P + 8E cores, 10C/12T | Hybrid arch: macOS needs `ProvideCurrentCpuInfo`/topology handling (see compatibility.md) | Verified |
| RAM | 16 GB DDR4-3200, Samsung `M471A2G44BM0-CWE`, 1×16GB (Controller0-ChannelA) | 2 slots total per SMBIOS (2026-12-15), 1 free, 64 GB max | Verified |
| GPU (iGPU only) | Intel UHD Graphics, GT1-class Alder Lake | `PCI\VEN_8086&DEV_4628&SUBSYS_27DD1043&REV_0C` — note: **4628, not 46A8 Iris Xe** | Verified |
| Display | Internal panel: **Innolux (CMN) N140HGA-EA1**, 14.0" 1920×1080 @ 60Hz (309×173 mm; second EDID timing 1920×1080 @ 48Hz) | `DISPLAY\CMN1468\…UID8388688`, EDID vendor `0x0DAE` product `0x1468`, EDID 1.4 + 1 CEA extension (checksum valid), digital input / 8-bit per EDID byte 20, gamma 2.2, mfg 2022-W22, no serial (serial32 = 0); ACPI path `_SB.PC00.GFX0.DD1F`, parent = iGPU `4628`, FriendlyName "Integrated Monitor". Interface **eDP** (2-lane eDP 1.2, 30-pin — panel spec, Reported) — not MIPI; framebuffer decision in compatibility.md | Verified model/EDID/timings 2026-12-14; eDP connector Reported (panel spec + same-model repo listing this panel as eDP) |
| Storage | Micron 2400 `MTFDKBA512QFM`, 512GB NVMe, GPT | `PCI\VEN_1344&DEV_5413` controller; NVMeFix likely needed | Verified |
| Ethernet | Intel Ethernet Connection (16) **I219-V** | `VEN_8086&DEV_1A1F`; was Disconnected at inventory — cable needed for install | Verified |
| Wi-Fi | Intel Wi-Fi 6 **AX201** 160MHz | `VEN_8086&DEV_51F0`; no native macOS driver (itlwm/AirportItlwm only) | Verified |
| Bluetooth | Intel AX201 Bluetooth (USB, part of card) | `USB\VID_8087&PID_0026`, internal Port_#0010; needs IntelBluetoothFirmware + patcher/fixup kexts | Verified (as AX201 companion) |
| Audio codec | Realtek **ALC256** | `FUNC_01&VEN_10EC&DEV_0256&SUBSYS_104315C3` → AppleALC **layout-id 41** (Reported — user, 2026-12-15; not yet verified on this unit in macOS) | Verified (codec); Reported (layout 41) |
| Audio bus | Intel Smart Sound Technology (`DEV_51C8`, `DEV_AE50/AE20/AE30`) | Internal mic reported not working due to Intel SST (user observation 2026-12-15; consistent with Dortania) | Verified (bus); Reported (mic dead) |
| USB controllers | Intel USB 3.20 xHCI (`DEV_461E`) + Intel USB 3.10 xHCI (`DEV_51ED`) | No Thunderbolt/USB4 device in full PCI PnP list (2026-12-14) → **no Thunderbolt**, despite a ⚡ icon by one USB-C (charging/PD mark, not TB). Physical layout (user visual check 2026-12-14): **Left:** 1× USB-A (no SS mark). **Right:** 2× USB-C (one ⚡, one SS), 1× USB-A SS, 1× HDMI, 1× RJ45. Per ASUS series spec (Reported) SS = USB 3.2 Gen1. Plug test 2026-12-15 (`knowledge/usb-mapping.md`): left USB-A negotiated **HS08 only = USB 2.0 High-Speed** with a USB 3.0 drive (Verified); right USB-A negotiated **SS01 = SuperSpeed Gen 1** with the same drive (Verified); right USB-C ⚡ routes to XHCI **HS06** and right USB-C SS to XHCI **HS05** (Verified with iPhone, a USB 2.0 device — USB-C SS capability unproven). Windows re-check 2026-12-15: root hubs at `PCI(1400)` XHCI (`51ED`, USB 3.10) and `PCI(0D00)` TXHC (`461E`, USB 3.20) — no external device on TXHC at check time, so per-port negotiated speed still needs a plugged SuperSpeed device per port (empty ports expose no speed in Windows). Final per-port mapping in macOS later | Verified (controllers, no TB, physical layout, left USB-A speed); Reported (other speeds) |
| Webcam | USB camera device present | `USB\VID_13D3&PID_5463` (Azurewave), internal Port_#0007 | Verified |
| Fingerprint reader | FocalTech Fingerprint reader (internal USB) | `USB\VID_2808&PID_A959`; present on this unit, expected unsupported on macOS | Verified 2026-12-14 |
| Trackpad | ASUS Precision Touchpad, **I2C-HID** (not PS/2, not SMBus) | `ACPI\ASUF1300` "I2C HID Device" (`VEN_ASUF&DEV_1300`, compatible `PNP0C50`, service `hidi2c` / `hidi2c.inf`), parent Intel Serial IO I2C host controller `51C5` (`PCI\VEN_8086&DEV_51C5`); touchpad collection `HID\ASUF1300&COL02` (service `AsusPTPDrv`, `oem27.inf` v16.0.0.44). No `PNP0F13` PS/2 mouse, Synaptics, or ELAN touchpad present. Implies VoodooI2C for the touchpad; the separate PS/2 *keyboard* (`ACPI\MSFT0001`) is a different device | Verified 2026-12-14 |
| Battery | ASUS battery `X421-35` (OEM, LIon), Status OK | Design 42,068 mWh, full-charge 33,026 mWh (~78.5% health) via `powercfg /batteryreport` 2026-12-15; cycle count not reported (`-`); charge % is transient, not recorded as fact | Verified 2026-12-15 |
| BIOS | AMI `B1402CBA.317`, released 2026-04-27 | Confirmed 2026-12-14 vs ASUS support: 317 is latest listed (2026/09/16); log changes in future `bios.md` | Verified |

## Unknowns (check before/during EFI build — do not guess)

- [x] Physical USB ports **on this unit** (visual check 2026-12-14): Left 1× USB-A; Right 2× USB-C (⚡ + SS), 1× HDMI, 1× RJ45, 1× USB-A SS. No Thunderbolt (Verified — no TB controller enumerated). Speeds: left USB-A **Verified USB 2.0 HS08**, right USB-A **Verified SuperSpeed SS01**, right USB-C ⚡ **Verified HS06 on XHCI** and right USB-C SS **Verified HS05 on XHCI** with iPhone (USB-C SS unproven) (plug tests 2026-12-15, see usb-mapping.md); final mapping in macOS later
- [x] Display panel model + EDID, eDP vs MIPI — **eDP, not MIPI**: Innolux N140HGA-EA1 (`CMN1468`, `0x0DAE`/`0x1468`), 1920×1080@60Hz native (see Components table). Decides framebuffer/boot args — see compatibility.md "Framebuffer decision"
- [x] Trackpad type: **I2C-HID** — `ACPI\ASUF1300` under Intel Serial IO I2C `51C5`, driver `hidi2c` (2026-12-14; see Components table). Not PS/2/SMBus; separate PS/2 keyboard is `ACPI\MSFT0001`
- [x] Fingerprint reader: **present** — FocalTech `VID_2808&PID_A959` internal USB (2026-12-14); expected unsupported on macOS
- [x] Sleep mode offered by firmware: **S0ix only** — `powercfg /a`
  (2026-12-15): Standby (S0 Low Power Idle) Network Connected available;
  S1/S2 unsupported, S3 disabled while S0 supported, no Hybrid Sleep.
  No S3 — sleep on macOS needs the S0ix path (see compatibility.md)
- [~] RAM slots: **2 total, 1 populated** (SMBIOS `MemoryDevices: 2`, max
  64 GB, one 16 GB module in Controller0-ChannelA — 2026-12-15); one
  slot free per firmware, not yet confirmed by opening the base cover.
  Second NVMe/M.2 slot: **excluded by user decision 2026-12-15** — do
  not check (not visible from Windows; would need opening the base cover)
- [~] USB per-port negotiated speeds — all 4 external ports
  plug-tested (Verified 2026-12-15): left USB-A HS08 (USB 2.0),
  right USB-A SS01 (SuperSpeed), USB-C ⚡ HS06, USB-C SS HS05;
  USB-C SuperSpeed capability still Unknown (iPhone is USB 2.0);
  then final mapping in macOS (see usb-mapping.md)
- [ ] HDMI-out, internal mic, sleep/wake, brightness — real tests in
  macOS only. Brightness plan (Reported approach): kext(s) + patched
  SSDT (SSDT-PNLF class — see compatibility.md); mic reported dead via
  Intel SST (see Components table)
- [x] Internal USB devices enumerated 2026-12-14: webcam (Port_#0007), fingerprint (Port_#0002), Bluetooth (Port_#0010) — no card reader device present in USB tree

## log

- 2026-12-18 — Added same-model community hardware reference repo
  `kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh` (Reported, external
  URL) under Identity; kept out of `AGENTS.md` so knowledge updates do
  not overwrite it. No hardware facts changed.
- 2026-12-15 — USB plug test (USB-C SS): iPhone enumerated HS05 on
  XHCI `PCI(1400)`. All 4 external ports done; USB-C SS capability
  Unknown. Details in `knowledge/usb-mapping.md`.
- 2026-12-15 — USB plug test (USB-C ⚡): iPhone enumerated HS06 on
  XHCI `PCI(1400)` — ⚡ USB-C is on the main controller, not TXHC;
  iPhone is USB 2.0 so SS capability unproven. Details in
  `knowledge/usb-mapping.md`.
- 2026-12-15 — USB plug test (right USB-A): same SanDisk drive in
  right USB-A enumerated `SS01` on XHCI `PCI(1400)` → SuperSpeed
  Gen 1. USB-C ports pending. Details in `knowledge/usb-mapping.md`.
- 2026-12-15 — USB plug test (left port): SanDisk Cruzer Glide 3.0
  (USB 3.0 drive) in left USB-A enumerated `HS08` on XHCI `PCI(1400)`
  only, no SS path → left USB-A is USB 2.0 High-Speed. Details in
  `knowledge/usb-mapping.md`.
- 2026-12-15 — User-reported (not independently verified): BIOS Secure
  Boot enabled, no CFG Lock setting, VT-d enabled, DVMT via OpenCore
  `config.plist` (see bios.md); ALC256 layout-id 41 in use; internal
  mic not working (Intel SST); brightness via kext(s) + patched SSDT.
  Second NVMe slot excluded by user decision. USB speeds re-checked
  from Windows (`Get-PnpDevice -Class USB` + LocationPaths): root hubs
  on XHCI `PCI(1400)` and TXHC `PCI(0D00)`, internal devices on
  HS01/HS02/HS07/HS10 of XHCI only; external per-port speeds still
  need a plugged SuperSpeed device per port — empty ports expose none.
- 2026-12-15 — Sleep/RAM checked from Windows: `powercfg /a` → S0 Low
  Power Idle only (S3 disabled, S1/S2 unsupported);
  `Win32_PhysicalMemoryArray` → 2 memory devices, 64 GB max, 1×16 GB
  populated. Second NVMe slot still Unknown (physical check only).
- 2026-12-15 — Battery capacities from `powercfg /batteryreport`
  (`~/battery-report.html`, WMI capacities blank): design 42,068 mWh,
  full-charge 33,026 mWh (~78.5% health), cycle count not reported.
- 2026-12-14 — Created from Windows inventory (commands listed at top).
  Serial number observed during inventory but intentionally not recorded.
- 2026-12-14 — USB re-checked: 2× xHCI controllers OK, no Thunderbolt/USB4
  enumerated → no Thunderbolt. Internal USB tree: webcam, FocalTech
  fingerprint reader, Intel Bluetooth — no card reader. ASUS B1402 series
  spec port counts recorded as Reported ("up to" variants); this unit's
  physical port count/side still needs a visual check.
- 2026-12-14 — Physical ports visually confirmed by user: Left 1× USB-A;
  Right 2× USB-C (⚡ icon + SS icon), 1× HDMI, 1× RJ45, 1× USB-A SS.
  Full PCI rescanned: still no Thunderbolt controller, so ⚡ ≠ Thunderbolt
  on this unit (charging/PD mark). Speeds remain Reported until mapping.
- 2026-12-14 — Trackpad verified I2C-HID via `Get-PnpDevice -PresentOnly`
  (Mouse/HIDClass + all ACPI), `Win32_PnPSignedDriver`, and
  `Get-PnpDeviceProperty` (Parent/HardwareIds/Service): `ACPI\ASUF1300`
  "I2C HID Device" (`hidi2c.inf`, compatible `PNP0C50`) under Serial IO I2C
  `51C5`; collection `HID\ASUF1300&COL02` = ASUS Precision Touchpad.
  No PS/2 mouse (`PNP0F13`) / Synaptics / ELAN device present.
- 2026-12-14 — Display panel verified from live Windows EDID: registry
  `HKLM\SYSTEM\CurrentControlSet\Enum\DISPLAY\CMN1468\…\Device Parameters\EDID`
  (256 bytes, parsed byte-wise), cross-checked with `WmiMonitorID`
  (CMN, mfg 2022-W22), `WmiMonitorBasicDisplayParams` (31×17 cm),
  `WmiMonitorConnectionParams`, and `Get-PnpDevice -Class Monitor`
  (HardwareIds `MONITOR\CMN1468`, LocationPaths `…GFX0/DD1F`, parent
  `PCI\…DEV_4628`). EDID descriptors: `N140HGA-EA1`, timings
  1920×1080@60.001Hz (138.78 MHz, 309×173 mm) and @48.003Hz, range
  40–60Hz vertical. Panel spec (Reported, Panelook/twscreen listings for
  N140HGA-EA1): eDP 2-lane eDP1.2, 30-pin — so eDP, not MIPI-DSI.
