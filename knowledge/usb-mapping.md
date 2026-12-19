# USB mapping — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-20
- Status: Windows plug tests done (4 of 4 external ports); USB-C
  SuperSpeed capability + macOS mapping still pending

## Summary

Per-port negotiated speed tested from Windows by plugging a known
device into each external port in turn and reading its LocationPath
(`HSxx` = High-Speed USB 2.0 path; `SSxx` = SuperSpeed path):
SanDisk Cruzer Glide 3.0 (`VID_0781&PID_5597`, USB 3.0 drive) for the
USB-A ports, iPhone (`VID_05AC&PID_12A8`, USB 2.0 device) for the
USB-C ports. All four external HS paths are on XHCI `PCI(1400)`
(`DEV_51ED`); TXHC `PCI(0D00)` had no external device in any test.
Internal devices (XHCI HS paths): HS02 fingerprint, HS07 webcam,
HS10 Bluetooth — Verified 2026-12-14/15. Final mapping still to be
confirmed in macOS (USBToolBox); this file is the Windows-side
precondition.

## Details

| Physical port | Controller / path | Negotiated speed | How verified |
|---|---|---|---|
| Left USB-A (no SS mark) | XHCI `PCI(1400)` `DEV_51ED`, `HS08` | USB 2.0 High-Speed (480 Mbps) — USB 3.0 drive enumerated HS-only, no SS path | Verified 2026-12-15 (`Get-PnpDevice` LocationPaths) |
| Right USB-A (SS mark) | XHCI `PCI(1400)` `DEV_51ED`, `SS01` | SuperSpeed — USB 3.0 drive enumerated SS (Gen 1, 5 Gbps; XHCI `51ED` is USB 3.10) | Verified 2026-12-15 (`Get-PnpDevice` LocationPaths) |
| Right USB-C (⚡ mark) | XHCI `PCI(1400)` `DEV_51ED`, `HS06` | At least USB 2.0 HS — iPhone (USB 2.0 device) enumerated HS06; SuperSpeed capability **unproven** (no SS device tested), not via TXHC | Verified (controller/path) 2026-12-15, iPhone `VID_05AC&PID_12A8` LocationPaths; speed SS-part Unknown |
| Right USB-C (SS mark) | XHCI `PCI(1400)` `DEV_51ED`, `HS05` | At least USB 2.0 HS — iPhone (USB 2.0 device) enumerated HS05; SuperSpeed capability **unproven** (no SS device tested) | Verified (controller/HS path) 2026-12-15, iPhone `VID_05AC&PID_12A8` LocationPaths; SS-part Unknown |

## Mapping kexts — do we need USBToolBox / UTBDefault?

- `UTBDefault.kext` — **no, never in the final EFI.** It is a codeless helper
  that attaches `USBToolBox.kext` to every PCIe USB controller so all ports
  appear *before* mapping; the upstream README says to remove it once a map
  exists. Useful only in a pre-map discovery install. (Reported:
  USBToolBox/kext README, checked 2026-12-19.)
- `USBToolBox.kext` — needed **only** when the map is the default `UTBMap.kext`
  format. A native `USBMap.kext` (`AppleUSBHostMergeProperties`) needs no
  companion kext, but it is SMBIOS-bound and untested on Tahoe. On Tahoe 26
  use `USBToolBox.kext` **1.2.0+**: the Windows tool (0.2) writes only the old
  `port`/`UsbConnector` keys, and 1.2.0 maps them to Tahoe's
  `usb-port-number`/`usb-port-type`. (Reported: USBToolBox tool README +
  OC-Little; kextcache guide updated 2026-11-18.)
- Neither kext patches the 15-port limit. `XhciPortLimit` is `false` here and
  is a stopgap at best on macOS 11.3+ (OC 1.0.7 only "improved" Tahoe
  compatibility); OpenCore's own docs say avoid it. (Reported: Dortania Big
  Sur known issues, OpenCore docs.)
- Plan for this unit: boot first with **no USB kexts** (current config). Add a
  map only if `ioreg`/Hackintool shows a missing or wrong-speed port, or an
  internal device (webcam HS07, Bluetooth HS10) fails to attach. Building the
  map from Windows still needs an SS-capable USB-C device — see Unknowns.

## Map plan (2026-12-20 — planned, not built)

Ports to keep, all on XHCI `8086:51ED`: **at most 8**, well under the
15-port limit:

| Port | Device | Connector type (planned) |
|---|---|---|
| `HS05` | Right USB-C (SS mark), USB 2.0 lane | Type-C (`9` or `10` once SS pairing known) |
| `HS06` | Right USB-C (⚡), USB 2.0 lane | Type-C |
| `HS07` | Internal webcam | Internal (`255`) |
| `HS08` | Left USB-A (USB 2.0 only) | USB 2.0 Type-A (`0`) |
| `HS10` | Internal Bluetooth (AX201) | Internal (`255`) |
| `SS01` | Right USB-A (SS mark), SuperSpeed lane | USB 3 Type-A (`3`) |
| `SSxx` ×≤2 | USB-C SuperSpeed lanes | Unknown until tested with a USB 3 USB-C device |

Dropped: `HS02` (fingerprint reader — no macOS driver) and every other
unused HS/SS port. Build with Windows USBToolBox → `UTBMap.kext` +
`USBToolBox.kext` 1.2.0+ (see section above). Still optional: add it
only if a port misbehaves in macOS, or for sleep/wake correctness.

## Unknowns

- [ ] Whether XHCI `8086:51ED` actually exceeds 15 ports (10 HS + SS seen);
      if not, a map may be optional for basic function
- [ ] SuperSpeed capability (and SS path/controller) of both USB-C
  ports — needs a USB 3.x USB-C device (drive, or SanDisk via
  USB 3.x-rated USB-A→USB-C adapter); iPhone tests prove HS paths only
- [ ] Final port map in macOS (USBToolBox) once OpenCore boots

## log

- 2026-12-20 — Added "Map plan": ≤8 ports to keep (HS05/06/07/08/10,
  SS01, plus up to 2 USB-C SS lanes still Unknown); HS02 fingerprint
  dropped. Planned only; no USB kexts in EFI yet.

- 2026-12-19 — Answered "do we need USBToolBox + UTBDefault?": `UTBDefault`
  no (discovery-only, must be removed after mapping); `USBToolBox.kext` only
  with the default `UTBMap.kext` format, and 1.2.0+ on Tahoe; no USB kexts
  needed to attempt first boot. Sources linked in the new section (Reported).
- 2026-12-15 — Created from template. Left USB-A verified USB 2.0
  High-Speed on HS08 with SanDisk Cruzer Glide 3.0 (USB 3.0 drive
  fell back to HS-only; no SS08 path).
- 2026-12-15 — Right USB-A (SS) verified SuperSpeed on SS01 (XHCI
  `PCI(1400)`) with the same drive.
- 2026-12-15 — Right USB-C (⚡): iPhone (`VID_05AC&PID_12A8`, USB 2.0
  device) enumerated HS06 on XHCI `PCI(1400)` (not TXHC `PCI(0D00)`).
  SS capability unproven by this test.
- 2026-12-15 — Right USB-C (SS): iPhone enumerated HS05 on XHCI
  `PCI(1400)`. All 4 external ports plug-tested; USB-C SS capability
  remains Unknown (needs an SS USB-C device).
