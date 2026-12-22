# Hardware inventory — ASUS ExpertBook B1402CBA

Updated: 2026-12-20 · Status: Verified from Windows (2026-12-14/15); macOS tests pending

## Now
- Model: ASUS EXPERTBOOK B1402CBA, x64 [V 2026-12-14 CIM]. Serial deliberately not recorded.
- CPU: i5-1235U Alder Lake-U, 2P+8E, 10C/12T (hybrid) [V 2026-12-14]
- RAM: 16 GB DDR4-3200 Samsung `M471A2G44BM0-CWE`, 1 of 2 slots, 64 GB max [V 2026-12-15 SMBIOS]
- iGPU: Intel UHD `8086:4628` (NOT 46A8 Iris Xe) [V 2026-12-14 PnP]
- Panel: Innolux N140HGA-EA1 (`CMN1468`), 1920×1080@60, **eDP** not MIPI [V EDID; eDP R panel spec]
- NVMe: Micron 2400 `MTFDKBA512QFM` 512 GB, `1344:5413`, GPT [V]
- Ethernet: I219-V `8086:1A1F` [V] · Wi-Fi: AX201 `8086:51F0` [V] · BT: AX201 USB `8087:0026`, HS10 [V]
- Audio: ALC256 `10EC:0256` [V]; layout-id 41 [R user]; internal mic dead (Intel SST) [R user]
- Touchpad: **I2C-HID** `ACPI\ASUF1300` (`PNP0C50`) on Serial IO I2C `8086:51C5` [V 2026-12-14]; keyboard is PS/2 `MSFT0001`
- USB: XHCI `8086:51ED` (USB 3.10) + TXHC `8086:461E`; **no Thunderbolt** [V]. Ports → [usb-mapping](usb-mapping.md)
- Sleep: firmware offers **S0ix only** (no S3) [V 2026-12-15 `powercfg /a`]
- BIOS: AMI `B1402CBA.317` (2026-04-27), latest on ASUS [V 2026-12-14] → [bios](bios.md)
- Same-model reference (R only): [kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh](https://github.com/kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh)

## Details
Verified with PowerShell CIM/PnP (`Win32_*`, `Get-PnpDevice -PresentOnly`, `Get-NetAdapter`), Windows 11 build 26300.

| Component | IDs / notes |
|---|---|
| GPU | `PCI\VEN_8086&DEV_4628&SUBSYS_27DD1043&REV_0C` |
| Panel | EDID vendor `0x0DAE` product `0x1468`, EDID 1.4, 8-bit, 309×173 mm, 2nd timing 1920×1080@48, range 40–60 Hz, mfg 2022-W22; ACPI `_SB.PC00.GFX0.DD1F`; eDP 2-lane eDP1.2 30-pin (R Panelook) |
| Storage | NVMeFix in EFI ([kexts](kexts.md)) |
| Ethernet | Was disconnected at inventory; cable needed for install |
| Wi-Fi | No Apple driver; ForbiddenItlwm used ([kexts](kexts.md)) |
| Audio bus | Intel SST `51C8`, `AE50/AE20/AE30` |
| Touchpad | Collection `HID\ASUF1300&COL02` (AsusPTPDrv); no PS/2 mouse/Synaptics/ELAN → VoodooI2C |
| Internal USB | Webcam Azurewave `13D3:5463` (HS07), FocalTech fingerprint `2808:A959` (HS02, unsupported in macOS), BT (HS10); no card reader |
| Physical ports | Left: 1× USB-A (USB 2.0). Right: USB-C ⚡ (charging mark, not TB), USB-C SS, USB-A SS, HDMI, RJ45 |
| Battery | `X421-35`, design 42,068 mWh, full 33,026 mWh (~78.5%) [V 2026-12-15 batteryreport]. macOS shows the same pack in mAh: design 3550, full 2806 (~79.0%; at 11.85 V = about 33,250 mWh) [V 2026-12-22 ioreg]; 11.85 V is derived (42,068/3550). SMCBatteryManager converts mWh to mAh and, with `_BIF` only, makes up the cycle count from wear: ignore it [V 2026-12-22 DSDT + VirtualSMC source] |

## Decisions
- Second NVMe/M.2 slot: not checked — excluded by user (2026-12-15).

## Open
- [ ] Free RAM slot confirmed only by firmware, not physically.
- [ ] HDMI-out, internal mic, sleep/wake, brightness: test in macOS.

## Log
- 2026-12-20 — Restructured to token-lean layout; USB plug-test detail moved to usb-mapping.md.
- 2026-12-18 — Added same-model reference repo (Reported).
- 2026-12-15 — USB plug tests of all 4 external ports (see usb-mapping.md).
- 2026-12-15 — Sleep (S0ix only), RAM slots, battery capacities checked from Windows.
- 2026-12-14 — Created from Windows inventory; trackpad I2C-HID, panel EDID, no Thunderbolt verified.
