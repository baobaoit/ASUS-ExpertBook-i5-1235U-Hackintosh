# USB mapping — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-15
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

## Unknowns

- [ ] SuperSpeed capability (and SS path/controller) of both USB-C
  ports — needs a USB 3.x USB-C device (drive, or SanDisk via
  USB 3.x-rated USB-A→USB-C adapter); iPhone tests prove HS paths only
- [ ] Final port map in macOS (USBToolBox) once OpenCore boots

## log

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
