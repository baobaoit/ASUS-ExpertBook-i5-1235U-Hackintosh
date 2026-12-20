# USB mapping — ASUS ExpertBook B1402CBA

Updated: 2026-12-20 · Status: Windows plug tests done (4/4); map planned, not built; no USB kexts in EFI

## Now
- All 4 external ports are on XHCI `8086:51ED` `PCI(1400)`; TXHC `PCI(0D00)` had no external device in any test [V 2026-12-15 `Get-PnpDevice` LocationPaths]
- Left USB-A → `HS08` only = USB 2.0 [V, USB 3 drive fell back to HS]
- Right USB-A (SS) → `SS01` SuperSpeed Gen 1 [V, same drive]
- Right USB-C ⚡ → `HS06`; right USB-C SS → `HS05` [V with iPhone, a USB 2.0 device]; USB-C SuperSpeed lanes unproven [?]
- Internal: HS02 fingerprint, HS07 webcam, HS10 Bluetooth [V 2026-12-14/15]
- Plan: boot first with **no USB kexts**; build a map only if a port or internal device misbehaves, or for sleep/wake.

## Details
**Map plan (planned 2026-12-20, ≤ 8 ports, under the 15-port limit)**

| Port | Device | Connector |
|---|---|---|
| HS05 | Right USB-C (SS), USB 2 lane | Type-C (9/10 once SS pairing known) |
| HS06 | Right USB-C (⚡), USB 2 lane | Type-C |
| HS07 | Webcam | Internal 255 |
| HS08 | Left USB-A | USB 2 Type-A 0 |
| HS10 | Bluetooth | Internal 255 |
| SS01 | Right USB-A SS lane | USB 3 Type-A 3 |
| SSxx ×≤2 | USB-C SS lanes | unknown until tested |

Dropped: HS02 (fingerprint, no macOS driver) and all unused ports.

**Kexts:** build with Windows USBToolBox → `UTBMap.kext` + `USBToolBox.kext` **1.2.0+** (1.2.0 maps old `port`/`UsbConnector` keys to Tahoe's `usb-port-number`/`usb-port-type`) [R USBToolBox README, 2026-12-19]. Native `USBMap.kext` needs no companion but is SMBIOS-bound and untested on Tahoe.

## Decisions
- `UTBDefault.kext`: never in the final EFI — discovery-only helper, upstream says remove once mapped.
- `XhciPortLimit=false`: stopgap on 11.3+, OpenCore docs say avoid.

## Open
- [ ] SuperSpeed capability/path of both USB-C ports — needs a USB 3 USB-C device.
- [ ] Whether XHCI `51ED` exceeds 15 ports (10 HS + SS seen) — if not, map is optional.
- [ ] Final port map in macOS once installed.

## Log
- 2026-12-20 — Restructured to token-lean layout.
- 2026-12-20 — Added map plan (≤ 8 ports, HS02 dropped).
- 2026-12-19 — Answered UTBDefault/USBToolBox need (Reported sources).
- 2026-12-15 — Plug-tested all 4 external ports from Windows.
