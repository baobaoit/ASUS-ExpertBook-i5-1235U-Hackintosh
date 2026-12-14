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
| Display | Internal panel: **Innolux (CMN) N140HGA-EA1**, 14.0" 1920×1080 @ 60Hz (309×173 mm; second EDID timing 1920×1080 @ 48Hz) | `DISPLAY\CMN1468\…UID8388688`, EDID vendor `0x0DAE` product `0x1468`, EDID 1.4 + 1 CEA extension (checksum valid), digital input / 8-bit per EDID byte 20, gamma 2.2, mfg 2022-W22, no serial (serial32 = 0); ACPI path `_SB.PC00.GFX0.DD1F`, parent = iGPU `4628`, FriendlyName "Integrated Monitor". Interface **eDP** (2-lane eDP 1.2, 30-pin — panel spec, Reported) — not MIPI; framebuffer decision in compatibility.md | Verified model/EDID/timings 2026-12-14; eDP connector Reported (panel spec + same-model repo listing this panel as eDP) |
| Storage | Micron 2400 `MTFDKBA512QFM`, 512GB NVMe, GPT | `PCI\VEN_1344&DEV_5413` controller; NVMeFix likely needed | Verified |
| Ethernet | Intel Ethernet Connection (16) **I219-V** | `VEN_8086&DEV_1A1F`; was Disconnected at inventory — cable needed for install | Verified |
| Wi-Fi | Intel Wi-Fi 6 **AX201** 160MHz | `VEN_8086&DEV_51F0`; no native macOS driver (itlwm/AirportItlwm only) | Verified |
| Bluetooth | Intel AX201 Bluetooth (USB, part of card) | `USB\VID_8087&PID_0026`, internal Port_#0010; needs IntelBluetoothFirmware + patcher/fixup kexts | Verified (as AX201 companion) |
| Audio codec | Realtek **ALC256** | `FUNC_01&VEN_10EC&DEV_0256&SUBSYS_104315C3` → AppleALC layout TBD | Verified |
| Audio bus | Intel Smart Sound Technology (`DEV_51C8`, `DEV_AE50/AE20/AE30`) | Dortania: Intel SST internal mic usually unsupported | Verified |
| USB controllers | Intel USB 3.20 xHCI (`DEV_461E`) + Intel USB 3.10 xHCI (`DEV_51ED`) | No Thunderbolt/USB4 device in full PCI PnP list (2026-12-14) → **no Thunderbolt**, despite a ⚡ icon by one USB-C (charging/PD mark, not TB). Physical layout (user visual check 2026-12-14): **Left:** 1× USB-A (no SS mark). **Right:** 2× USB-C (one ⚡, one SS), 1× USB-A SS, 1× HDMI, 1× RJ45. Per ASUS series spec (Reported) SS = USB 3.2 Gen1; left USB-A without SS likely USB 2.0 (inferred, not speed-tested). Final per-port mapping in macOS later | Verified (controllers, no TB, physical layout); Reported (speeds) |
| Webcam | USB camera device present | `USB\VID_13D3&PID_5463` (Azurewave), internal Port_#0007 | Verified |
| Fingerprint reader | FocalTech Fingerprint reader (internal USB) | `USB\VID_2808&PID_A959`; present on this unit, expected unsupported on macOS | Verified 2026-12-14 |
| Trackpad | ASUS Precision Touchpad, **I2C-HID** (not PS/2, not SMBus) | `ACPI\ASUF1300` "I2C HID Device" (`VEN_ASUF&DEV_1300`, compatible `PNP0C50`, service `hidi2c` / `hidi2c.inf`), parent Intel Serial IO I2C host controller `51C5` (`PCI\VEN_8086&DEV_51C5`); touchpad collection `HID\ASUF1300&COL02` (service `AsusPTPDrv`, `oem27.inf` v16.0.0.44). No `PNP0F13` PS/2 mouse, Synaptics, or ELAN touchpad present. Implies VoodooI2C for the touchpad; the separate PS/2 *keyboard* (`ACPI\MSFT0001`) is a different device | Verified 2026-12-14 |
| Battery | ASUS battery `X421-35`, Status OK | Capacity unknown; charge % is transient, not recorded as fact | Verified (name/status) |
| BIOS | AMI `B1402CBA.317`, released 2026-04-27 | Confirmed 2026-12-14 vs ASUS support: 317 is latest listed (2026/09/16); log changes in future `bios.md` | Verified |

## Unknowns (check before/during EFI build — do not guess)

- [x] Physical USB ports **on this unit** (visual check 2026-12-14): Left 1× USB-A; Right 2× USB-C (⚡ + SS), 1× HDMI, 1× RJ45, 1× USB-A SS. No Thunderbolt (Verified — no TB controller enumerated). Speeds per ASUS spec Reported (SS = 3.2 Gen1, left A likely 2.0); final mapping in macOS later
- [x] Display panel model + EDID, eDP vs MIPI — **eDP, not MIPI**: Innolux N140HGA-EA1 (`CMN1468`, `0x0DAE`/`0x1468`), 1920×1080@60Hz native (see Components table). Decides framebuffer/boot args — see compatibility.md "Framebuffer decision"
- [x] Trackpad type: **I2C-HID** — `ACPI\ASUF1300` under Intel Serial IO I2C `51C5`, driver `hidi2c` (2026-12-14; see Components table). Not PS/2/SMBus; separate PS/2 keyboard is `ACPI\MSFT0001`
- [x] Fingerprint reader: **present** — FocalTech `VID_2808&PID_A959` internal USB (2026-12-14); expected unsupported on macOS
- [ ] Sleep mode offered by firmware (S0ix/S3) — affects sleep behaviour
- [ ] Second NVMe/M.2 slot? Free RAM slot? (for install-drive planning)
- [x] Internal USB devices enumerated 2026-12-14: webcam (Port_#0007), fingerprint (Port_#0002), Bluetooth (Port_#0010) — no card reader device present in USB tree

## log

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
