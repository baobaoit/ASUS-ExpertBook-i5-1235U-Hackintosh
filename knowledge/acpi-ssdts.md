# ACPI SSDTs — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-15
- Status: Verified (own DSDT/SSDT dump 2026-12-15; no custom SSDT built yet)

## Summary

Firmware ACPI tables dumped from Windows via SSDTTime (press `P`),
stored locally in `SSDTTime/Results/OEM/` (git-ignored). Key results:
real EC present at `\_SB.PC00.LPCB.EC0`, no PNLF device exists
anywhere, Intel's firmware `IgfxSsdt` defines the GFX0 children.

## Details

| Item | Value | How verified / source |
|---|---|---|
| DSDT | 712,040 bytes, OEM `_ASUS_` / `Notebook`, INTL 2020-07-17 | Verified 2026-12-15 — `acpidump` via SSDTTime on Windows; header in decompiled DSDT.dsl |
| All firmware tables dumped | DSDT + FACP, APIC, DMAR, HPET, LPIT, MCFG, NHLT, PHAT, SSDT, SSDT1–SSDT12 (30 files) | Verified 2026-12-15 — `SSDTTime/Results/OEM/*.aml` |
| iGPU device | `\_SB.PC00.GFX0`, `_ADR 0x00020000` (00:02.0); minimal in DSDT, children (`_DOD`, DD1F/DD2F …) defined by firmware SSDT4 `IgfxSsdt` (`INTEL`) | Verified 2026-12-15 — DSDT.dsl `Scope (\_SB.PC00) Device (GFX0)`; SSDT4.dsl `Scope (\_SB.PC00.GFX0)` |
| PNLF / backlight | **No PNLF device in any table**; no `_BCL/_BCM/_BQC`. A 16-bit EC field named `PNLF` exists in DSDT (different object). → `SSDT-PNLF` still required for brightness (see compatibility.md) | Verified 2026-12-15 — searched all decompiled `.dsl` for `Device (PNLF)`: none |
| EC | Real EC at `\_SB.PC00.LPCB.EC0` (`PNP0C09`, IO `0x62`/`0x66`, no `_STA` gate → present). Second device `\_SB.PC00.LPCB.H_EC` (`PNP0C09`) is disabled (`_STA` returns 0) | Verified 2026-12-15 — DSDT.dsl `Scope (_SB.PC00.LPCB) Device (EC0)` / `Device (H_EC)` |
| Audio device | `\_SB.PC00.HDAS`, `_ADR 0x001F0003` (00:1F.3) | Verified 2026-12-15 — DSDT.dsl `Device (HDAS)` |
| DMAR | Present (136 bytes, `INTEL EDK2`) — consistent with VT-d enabled in BIOS | Verified 2026-12-15 — dump file header |
| Decompile caveat | All-tables `iasl -da` fails: `_SB.UBTC` `AE_ALREADY_EXISTS` (SSDT9 `UsbCTabl` vs another table). DSDT decompiles cleanly alone (`iasl -d`, 243 unresolved externals expected vs firmware SSDTs) | Verified 2026-12-15 — iasl 20251212 |

## Unknowns

- [ ] Whether macOS needs a FakeEC/`SSDT-EC-USBX` despite the real
  `LPCB.EC0` — decide at EFI build; start without, add only if
  AppleACPIEC doesn't attach
- [ ] `SSDT-PNLF` variant for this unit (SSDTTime option 0 PNLF vs
  manual) — build during EFI stage, test brightness in macOS
- [ ] DMAR handling (`DisableIoMapper` quirk vs SSDTTime FixDMAR) if
  VT-d causes issues in macOS — decide at install time

## log

- 2026-12-15 — Created. SSDTTime cloned to `SSDTTime/` (git-ignored,
  commit c804115), tables dumped from Windows as Administrator
  (menu `P`), verified by decompiling DSDT + SSDTs with bundled
  `iasl.exe`. Dump is local-only; this file records the findings.
