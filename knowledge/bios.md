# BIOS — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-18
- Status: Reported (user BIOS check 2026-12-15; version Verified — see hardware.md)

## Summary

AMI `B1402CBA.317`. BIOS exposes no CFG Lock or DVMT setting on this
unit (Reported): CFG Lock state cannot be unlocked from BIOS, and DVMT
will be handled in OpenCore `config.plist` instead. Secure Boot is
enabled and VT-d enabled (both Reported).

## Details

| Item | Value | How verified / source |
|---|---|---|
| Version | AMI `B1402CBA.317` (2026-04-27; ASUS lists 317, 2026/09/16, as latest) | Verified 2026-12-14 — see hardware.md |
| Secure Boot | Enabled | Reported — user BIOS check 2026-12-15 |
| CFG Lock | No setting exposed in BIOS | Reported — user BIOS check 2026-12-15 |
| VT-d | Enabled | Reported — user BIOS check 2026-12-15 |
| DVMT Pre-Allocated | No BIOS setting relied on; DVMT handled via OpenCore `config.plist` (framebuffer stolenmem patch — see compatibility.md "Framebuffer decision") | Reported — user decision 2026-12-15 |
| Fast Boot | Enabled | Reported — user BIOS check 2026-12-15 |
| UEFI/CSM | No setting exposed in BIOS | Reported — user BIOS check 2026-12-15 |
| NVMe mode | AHCI | Reported — user BIOS check 2026-12-15 |
| XHCI handoff | No setting exposed in BIOS | Reported — user BIOS check 2026-12-15 |

## Unknowns

- [x] Implication of Secure Boot enabled for OpenCore `SecureBootModel`
      — decided 2026-12-18: unsigned OpenCore/kexts will not load under
      enforced UEFI Secure Boot, so **disable Secure Boot in BIOS** before
      booting this EFI; OpenCore config uses `SecureBootModel=Disabled`
      (per Tahoe guidance). Reported/decision, not yet tested on unit.
- [x] Implication of VT-d enabled + no CFG Lock toggle for kernel
      quirks/patches — decided 2026-12-18: keep VT-d as-is, use
      `DisableIoMapper=true` (no FixDMAR) and `AppleXcpmCfgLock=true`
      (see opencore-efi.md); validate at first boot.
- [x] Other settings recorded 2026-12-15 (Reported): Fast Boot enabled,
      no UEFI/CSM setting, NVMe mode AHCI, no XHCI handoff setting

## log

- 2026-12-15 — User BIOS check (Reported, not independently verified):
  Fast Boot enabled; no UEFI/CSM setting; NVMe mode AHCI; no XHCI
  handoff setting; CFG Lock no settings (reaffirmed).
- 2026-12-15 — Created from template. Secure Boot enabled, no CFG Lock
  setting, VT-d enabled, DVMT via `config.plist` — all Reported by user
  BIOS check (not independently verified).
- 2026-12-18 — Resolved both Unknowns against EFI build: disable BIOS
  Secure Boot for unsigned OpenCore (`SecureBootModel=Disabled`);
  VT-d → `DisableIoMapper=true`; no CFG Lock toggle →
  `AppleXcpmCfgLock=true`. DVMT fallback handled in config from first
  boot (`-igfxdvmt` + stolenmem patch). Still Reported — confirm settings
  in BIOS before first boot.
