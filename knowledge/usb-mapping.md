# USB mapping — ASUS ExpertBook B1402CBA

Updated: 2026-12-21 · Status: map active in macOS from USB EFI; USB-C ports untested

## Now
- All 4 external ports are on XHCI `8086:51ED` `PCI(1400)`; TXHC `PCI(0D00)` had no external device in any test [V 2026-12-15 `Get-PnpDevice` LocationPaths]
- Left USB-A → `HS08` only = USB 2.0 [V, USB 3 drive fell back to HS]
- Right USB-A (SS) → `SS01` SuperSpeed Gen 1 [V, same drive]; its USB 2 lane is `HS01` (ACPI companion of SS01) [V 2026-12-20 USBToolBox]
- XHCI `51ED` exposes **16 ports** (HS01–HS12 + SS01–SS04) > 15-port limit; only port 16 (SS04, unused) would be cut, so booting unmapped stays OK [V 2026-12-20 USBToolBox]
- Right USB-C ⚡ → `HS06`; right USB-C SS → `HS05` [V with iPhone, a USB 2.0 device]; USB-C SuperSpeed lanes unproven [?]
- Internal: HS02 fingerprint (FocalTech FT9349), HS07 webcam, HS10 Bluetooth [V 2026-12-14/15]
- USBToolBox companions (from ACPI, unproven by a SS device): HS05 ↔ **TXHC** port 2; HS06 ↔ SS02 (SS03 also claims HS06) [R USBToolBox 2026-12-20]
- **Active:** `USBToolBox.kext` 1.2.0 + `UTBMap.kext` in `EFI/OC/Kexts/` (#22–23, [kexts](kexts.md)); `SSDT-USB-Reset` entry disabled, file kept — the driver removes RHUB itself (README "Replaces SSDT-RHUB") [V 2026-12-20 config.plist + ocvalidate]
- **Verified in macOS** [V 2026-12-21 USB boot, kextstat + ioreg]: USBToolBox 1.2.0 loaded; XHCI shows only the 9 mapped ports, TXHC 1; ports carry Tahoe `usb-port-number`/`usb-port-type`. Live: left USB-A dongle on port 8, Cruzer Glide 3.0 on SS01 port 13 (SuperSpeed), webcam port 7, BT port 10, fingerprint port 2
- **Fallback:** 1) add `-utbmapoff` (driver stays, map off ≈ old SSDT-only state); 2) full: `USBToolBox` + `UTBMap` `Enabled=false`, `SSDT-USB-Reset` `Enabled=true`. Never `-utboff` alone — with the SSDT off, nothing removes RHUB.

## Details
**Port map in `UTBMap.kext` (2026-12-20; USBToolBox item numbers in brackets)**

| Port | Device | Connector |
|---|---|---|
| HS01 [3] | Right USB-A, USB 2 lane | USB 3 Type-A 3 |
| HS05 [7] | Right USB-C (SS), USB 2 lane | Type-C with switch 9 |
| HS06 [8] | Right USB-C (⚡), USB 2 lane | Type-C with switch 9 |
| HS07 [9] | Webcam | Internal 255 |
| HS08 [10] | Left USB-A | USB 2 Type-A 0 |
| HS10 [12] | Bluetooth | Internal 255 |
| SS01 [15] | Right USB-A SS lane | USB 3 Type-A 3 |
| SS02 [16] | Right USB-C (⚡) SS lane (guessed) | Type-C with switch 9 |
| TXHC port 2 [2] | Right USB-C (SS) SS lane (guessed) | Type-C with switch 9 |

Dropped: all unused ports. HS02 (fingerprint) stayed in the build (toggle failed) — harmless.

**Built 2026-12-20** [V plist read]: XHCI ports 1,2,5,6,7,8,10,13,14 (`port-count` 14) + TXHC port 2. USBToolBox **renames** them sequentially (HS01–HS07, SS01–SS02), so plist names ≠ ACPI names; the `port` number is what counts.

**Kexts:** built with Windows USBToolBox → `UTBMap.kext` + `USBToolBox.kext` 1.2.0, Tahoe support "WIP" [R 1.2.0 release notes]; it does map `port`/`UsbConnector` to Tahoe's `usb-port-number`/`usb-port-type` [V 2026-12-21 ioreg]. Sources local in git-ignored `USBToolBox/`. Native `USBMap.kext` needs no companion but is SMBIOS-bound and untested on Tahoe.

## Decisions
- `UTBDefault.kext`: never in the final EFI — discovery-only helper, upstream says remove once mapped.
- `XhciPortLimit=false`: stopgap on 11.3+, OpenCore docs say avoid.

## Open
- [ ] Boot from internal EFI (map synced 2026-12-21 → [opencore-efi](opencore-efi.md)): `kextstat | grep USBToolBox`, ports work.
- [ ] Prove USB-C SS lanes (SS02/SS03/TXHC) — USB 3 device via USB-C, both orientations, in USBToolBox Discover.
- [ ] Finish macOS check: both USB-C ports (USB 2 + SS lanes) and HS01 with a USB 2 device. Sleep/wake (spec 002 T014) fails for a firmware reason, not USB → [troubleshooting](troubleshooting.md). Rest verified 2026-12-21.

## Log
- 2026-12-21 — USB boot: map active in macOS (ioreg/kextstat); USB-A, internal devices OK; Tahoe keys confirmed. USB-C untested.
- 2026-12-20 — USBToolBox 1.2.0 + UTBMap added to EFI (sha256 match), SSDT-USB-Reset disabled as fallback; ocvalidate exit 0. Tahoe key-mapping claim downgraded to [?].
- 2026-12-20 — Built UTBMap.kext (10 ports) with USBToolBox; USBToolBox 1.2.0 zip downloaded.
- 2026-12-20 — USBToolBox scan: 16 XHCI ports, HS01 = right USB-A USB 2 lane, companions recorded.
- 2026-12-20 — Restructured to token-lean layout.
- 2026-12-20 — Added map plan (≤ 8 ports, HS02 dropped).
- 2026-12-19 — Answered UTBDefault/USBToolBox need (Reported sources).
- 2026-12-15 — Plug-tested all 4 external ports from Windows.
