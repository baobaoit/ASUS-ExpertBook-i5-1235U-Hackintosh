# BIOS — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-19
- Status: Reported (user BIOS checks 2026-12-15 and 2026-12-19; version Verified — see hardware.md)

## Summary

AMI `B1402CBA.317`. BIOS exposes no CFG Lock or DVMT setting on this
unit (Reported): CFG Lock state cannot be unlocked from BIOS, and DVMT
will be handled in OpenCore `config.plist` instead. Per the user's
2026-12-19 BIOS changes, **Secure Boot, Fast Boot and VT-d are
disabled** (Reported; log `092955` confirms VT-d off). **Hyper-Threading
is enabled** — it was briefly disabled, then the user chose to keep it on
(Verified in Windows 2026-12-19: 12 logical processors).

## Details

| Item | Value | How verified / source |
|---|---|---|
| Version | AMI `B1402CBA.317` (2026-04-27; ASUS lists 317, 2026/09/16, as latest) | Verified 2026-12-14 — see hardware.md |
| Secure Boot | Disabled (was Enabled) | Reported — user BIOS change 2026-12-19 |
| CFG Lock | No setting exposed in BIOS | Reported — user BIOS check 2026-12-15 |
| VT-d | Disabled (was Enabled) | Reported — user BIOS change 2026-12-19; boot log `092955` has no DMAR (log `092231` still had DMAR) |
| DVMT Pre-Allocated | No BIOS setting relied on; DVMT handled via OpenCore `config.plist` (framebuffer stolenmem patch — see compatibility.md "Framebuffer decision") | Reported — user decision 2026-12-15 |
| Fast Boot | Disabled (was Enabled) | Reported — user BIOS change 2026-12-19 |
| Hyper-Threading | **Enabled** (re-enabled; was briefly Disabled 2026-12-19) | Verified 2026-12-19 — Windows `Win32_Processor` 10 cores / 12 logical; CPUID leaf 0xB level 1 = 12 logical. User decision: keep HT on (force-HT kernel patch kept) |
| UEFI/CSM | No setting exposed in BIOS | Reported — user BIOS check 2026-12-15 |
| NVMe mode | AHCI | Reported — user BIOS check 2026-12-15 |
| XHCI handoff | No setting exposed in BIOS | Reported — user BIOS check 2026-12-15 |

## Unknowns

- [x] Implication of Secure Boot enabled for OpenCore `SecureBootModel`
      — decided 2026-12-18: unsigned OpenCore/kexts will not load under
      enforced UEFI Secure Boot, so **disable Secure Boot in BIOS** before
      booting this EFI; OpenCore config uses `SecureBootModel=Disabled`
      (per Tahoe guidance). User disabled Secure Boot 2026-12-19 and the
      same-day boot logs show OpenCore loaded and started macOS.
- [x] Implication of VT-d enabled + no CFG Lock toggle for kernel
      quirks/patches — decided 2026-12-18: keep VT-d as-is, use
      `DisableIoMapper=true` (no FixDMAR) and `AppleXcpmCfgLock=true`
      (see opencore-efi.md); validated 2026-12-19: VT-d now disabled (no
      DMAR in log), `DisableIoMapper` patch still applies (`replace
      count - 1`), `AppleXcpmCfgLock` patch succeeds (`EIST CFG Lock 1`).
- [x] Other settings recorded 2026-12-15 (Reported): Fast Boot enabled,
      no UEFI/CSM setting, NVMe mode AHCI, no XHCI handoff setting.
      Fast Boot disabled and Hyper-Threading disabled 2026-12-19
      (Reported); log shows 10 threads and `Patching MSR 35h to
      000A000A`.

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
- 2026-12-19 — User disabled **Secure Boot, Fast Boot, VT-d and
  Hyper-Threading** in BIOS (Reported). Two OpenCore boot logs that day:
  `092231` still showed VT-d on (DMAR) and HT on (12 threads);
  `092955` (after the BIOS change) confirms VT-d off (no DMAR) and HT off
  (10 threads, MSR 35h patched to `000A000A`); Secure Boot off is implied
  by OpenCore loading. Table and Unknowns updated accordingly.
- 2026-12-19 — User decided to keep **Hyper-Threading enabled**.
  Verified in Windows the same day: 10 cores / 12 logical processors;
  CPUID leaf 1 EDX[28] (HTT) = 1, leaf 0xB level 1 = 12 logical. Supersedes
  the "HT disabled" entry above. Consequence for OpenCore: see
  opencore-efi.md (force-HT patch kept; CPUID.1 EBX[23:16]=0x40 issue).
