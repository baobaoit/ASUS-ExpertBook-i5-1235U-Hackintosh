# ACPI SSDTs — ASUS ExpertBook B1402CBA

Updated: 2026-12-31 · Status: 10 SSDTs (9 enabled) + 2 renames in config; SSDT-CHGLIMIT works from USB boot (`GETL` read)

## Now
- In `EFI/OC/ACPI/`, enabled: `SSDT-PNLF`, `SSDT-EC`, `SSDT-USBX`, `SSDT-RTCAWAC`, `SSDT-XOSI`, `SSDT-SBUS-MCHC`, `SSDT-PLUG-ALT`, `SSDT-ALS0`, `SSDT-CHGLIMIT`. `SSDT-USB-Reset` **disabled** (file kept) = fallback for USBToolBox, which removes RHUB itself [R README "Replaces SSDT-RHUB"] [V 2026-12-22 config.plist] → [usb-mapping](usb-mapping.md)
- Renames: `PNLF→XNLF`, `_OSI→XOSI` (`5F4F5349→584F5349`) [V]
- Built with SSDTTime (CHGLIMIT: own source, `tools/charge-limit/acpi/`) from own firmware dump (`SSDTTime/Results/OEM/`, git-ignored) [V 2026-12-15]
- **XOSI is required:** `TPD0._CRS` (DSDT.dsl:97762) returns no I2C resource when `OSYS < 0x07DC`; without XOSI VoodooI2CHID finds no touchpad [V 2026-12-20]
- **No ECEnabler:** no `EmbeddedControl` region in any table; EC0 battery fields are in SystemMemory `ECW1 @ 0xFE0D0380` [V 2026-12-20 grep]
- Real EC at `\_SB.PC00.LPCB.EC0`; `H_EC` disabled (`_STA`=0) [V]
- iGPU `\_SB.PC00.GFX0` (00:02.0), children (DD1F…) in firmware SSDT4 `IgfxSsdt` [V]
- Audio `\_SB.PC00.HDAS` (00:1F.3) [V]
- Effects seen in macOS: `PNLF` backlight, `EC`, `USBX` 2100 mA port limits, RTC, `ALS0`, `plugin-type=1` + X86PlatformPlugin (`xcpm.mode` 1) [V 2026-12-31 ioreg, sysctl]

## Details
How it works: `ACPI→Add` injects SSDTs (most gate on `_OSI("Darwin")`); `ACPI→Patch` renames firmware objects so an SSDT can replace them. In-memory only; each entry can be disabled for debugging. Purposes are generic OpenCore/Dortania rationale [R].

| SSDT (SSDTTime menu, bytes) | Why | If omitted |
|---|---|---|
| PNLF (0, 105) `_UID 19` | No PNLF device; firmware has a root field `\PNLF` → needs `PNLF→XNLF` | No brightness control |
| EC (3, 125) | Darwin-only fake `EC`; real EC0 untouched | Installer EC hang, no VirtualSMC EC |
| USBX (4, 216) | USB power props for Skylake+ SMBIOS | USB power/wake issues |
| RTCAWAC (7, 78) | Sets `STAS=1` on Darwin → AWAC off, RTC on | Clock/wake problems |
| USB-Reset (8, 110) | `XHCI.RHUB._STA=0` on Darwin (TXHC/TBDU RHUBs not covered). **Disabled**: USBToolBox does this; re-enable only with both USB kexts off | Ports may not enumerate |
| XOSI (A, 287) | Answers Windows `_OSI` strings up to 2015 on Darwin | Legacy ACPI paths; touchpad has no I2C resource |
| SBUS-MCHC (C, 232) | Adds `MCHC` (if absent) + `SBUS.BUS0` | AppleSMBus won't attach |
| PLUG-ALT (5, 4120) | 64 Darwin `Processor` C000–C03F + `plugin-type=1` (CPU is `ACPI0007` devices) | No native CPU PM |
| ALS0 (F, 132) | Fake ambient light sensor | No auto-brightness option |
| CHGLIMIT (own, 436) | `CHGL` device with `SETL`/`GETL` for BBAsusChargeLimit.kext, Darwin only | No charge limit → [battery-charge-limit](battery-charge-limit.md) |

Firmware facts: DSDT 712,040 bytes, OEM `_ASUS_`/`Notebook`; 30 tables dumped. `DD1F` defines `_BCL/_BCM/_BQC`. DMAR present in the dump (taken with VT-d on). Decompile: all-tables `iasl -da` fails (`_SB.UBTC` duplicate in SSDT9); DSDT alone decompiles. Search the git-ignored dump with `grep -a` in Bash (Grep tool skips ignored folders).

## Decisions
- Skipped SSDTTime: FixHPET, PMC, PCI Bridge, IMEI (not applicable); FixDMAR → handled by `DisableIoMapper` instead.
- Don't add `SSDT-DEEPIDLE` / `SSDT-BRTN` / `SSDT-GPI0` from the same-model repo — fork-specific. OpCore Simplify adds GPI0 for any I2C input, but `GPI0._STA` returns `0x0F` unless `GPHD==1` (DSDT.dsl:14938), so not needed [V 2026-12-20].
- OpCore Simplify picks the same 9 SSDTTime SSDT purposes for this hardware; its BATP check needs an `EmbeddedControl` region, so it too would skip ECEnabler [R its source 2026-12-20].

## Open
- [ ] If symptoms: TXHC.RHUB not reset, battery SSDT-BATC fixes, S0ix sleep SSDTs.

## Log
- 2026-12-22 — SSDT-CHGLIMIT added (iasl 20251212, 0 warnings); 9 of 10 enabled, ocvalidate exit 0.
- 2026-12-20 — SSDT-USB-Reset disabled (fallback for USBToolBox + UTBMap); 8 of 9 enabled, ocvalidate exit 0.
- 2026-12-20 — Cross-checked SSDT set against OpCore Simplify source; GPI0 need re-checked in DSDT.
- 2026-12-20 — Restructured to token-lean layout.
- 2026-12-20 — Re-verified XOSI need and no `EmbeddedControl` region; ECEnabler removed; Sample ACPI leftovers deleted from config.
- 2026-12-16 — 9 SSDTs + 2 patches merged into config.plist.
- 2026-12-15 — All 9 SSDTs generated and decompile-verified; bodies match same-model repo except OEM ID (Reported cross-check).
- 2026-12-15 — Created: tables dumped with SSDTTime, decompiled with bundled iasl.
