# Troubleshooting — symptom → cause → fix

Updated: 2026-12-31 · Status: 9 records, 1 open (slow shutdown)

## Now
- Open issues: slow shutdown (below). Sleep is disabled on purpose (no working S3) → [sleep-s0ix](sleep-s0ix.md)
- Format: `symptom → cause → fix · status · date`. Link from the affected topic; don't copy.

## Details
- **Hang right after `EXITBS:START` with HT on** → OpenCore 1.0.8 `ProvideCurrentCpuInfo` divide-by-zero (CPUID.1 EBX[23:16]=0x40 vs cores_per_package=128) → CPUID EBX[23:16]=0x80 in `Cpuid1Data/Mask` ([config-plist](config-plist.md)) · **fixed in config, not boot-tested** · 2026-12-19
- **Auxiliary `OPENCORE` recovery entry fails** (`OCB: Unable to find any DMG`, `LoadImage failed - Unsupported`) → `com.apple.recovery.boot` on the USB lacks `BaseSystem.dmg` → USB content issue, not EFI; boot the macOS Base System entry · **not an EFI fault** · 2026-12-19
- **Picker/keyboard language Russian** → Sample leftover `prev-lang:kbd=ru-RU:252` stored in NVRAM → set `en-US:0` and add the key to NVRAM Delete · **fixed in config, not boot-tested** · 2026-12-20

- **About This Mac "Processor: Unknown" with RestrictEvents + `revcpu=1` loaded** → SMBIOS ProcessorType auto `0x0605`; RestrictEvents needs `0x0F01` (10 cores) → `ProcessorType=3841` ([config-plist](config-plist.md)) · **fixed** [V 2026-12-20 user booted macOS 26.7.4 from USB: About This Mac shows the CPU] · 2026-12-20
- **Windows-added OpenCore boot entry gone after Reset NVRAM** → ResetNvramEntry clears BIOS boot options unless `--preserve-boot` → argument added; re-add the entry once (bcdedit/BIOS) · 2026-12-20
- **Trackpad not detected (Settings shows no trackpad)** → VoodooI2C release 2.9.1 VoodooGPIO has no `VoodooGPIOTigerLakeLP` class (`Couldn't alloc class` in kernel log) → GPI0 `INTC1055` unbound → no TPD0 device nub → swapped to upstream master CI build ([kexts](kexts.md)) · **fixed** [V 2026-12-20 USB boot macOS 26.7.4: ioreg `VoodooGPIOTigerLakeLP` + `TPD0`→`VoodooI2CHIDDevice`→`VoodooInput`; user: trackpad works] · 2026-12-20
- **`opencore-*.txt` has only `AAPL:` (boot.efi) lines** → RELEASE logs WARN/ERROR only; no OC lines means no OC warnings · normal · 2026-12-20

- **Apple menu → Sleep, key to wake → laptop reboots** → macOS uses S3 because DSDT has an unconditional `_S3_` (SLP_TYP 5), but the firmware is Modern Standby only (FADT `LOW_POWER_S0_IDLE_CAPABLE=1`, Windows `powercfg /a` has no S3, [hardware](hardware.md)) and has no S3 resume path → cold boot on wake. Evidence [V 2026-12-21 USB boot]: `pmset -g log` `Failure during sleep: 0x1F : EFI/Bootrom Failure after last point of entry to sleep`, `Sleep Wake Failure…diag` "Sleep Wake failure in EFI"; sleep 20:07:58 → boot 20:09:00. Not USB-map related. Fix: sleep disabled with `pmset` (S0ix rejected: GPU wake risk) → [sleep-s0ix](sleep-s0ix.md) · **firmware limit; workaround**  · 2026-12-21

- **Slow shutdown: `shutdown_stall_*` report in `/Library/Logs/DiagnosticReports`** → cause unknown; 8 reports 2026-12-24 to 2026-12-31, the first ones before XeGfx, no panic reports, shutdown cause 5 (normal) [V 2026-12-31 file list, `pmset -g log`]. Reports are binary; do not run `spindump` on them with XeGfx loaded ([xegfx](xegfx.md)) · **open** · 2026-12-31

Benign log noise (ignore): `OCPE: PeCoff has no SecDir`, `OCVAR: Locate emulated NVRAM protocol - Not Found`, `OCBP: Blessed file/folder is missing`, `OCAK: Patching invalid size`.

Boot log `092955` (VT-d off) also showed `AppleIoMapper` patch `replace count - 1` and `AppleXcpmCfgLock` `EIST CFG Lock 1` → both kernel quirks apply.

## Decisions
- None yet.

## Open

## Log
- 2026-12-21 — Sleep→reboot root-caused: S3 advertised in DSDT, not implemented (S0ix-only firmware).
- 2026-12-20 — Trackpad fix verified on USB boot.
- 2026-12-20 — Trackpad record added from live macOS 26.7.4 kernel log + ioreg.
- 2026-12-20 — CPU-name, boot-entry, and RELEASE-log records added from log `083429` + live macOS 26.7.4.
- 2026-12-20 — Created from opencore-efi.md boot-log findings and HANDOFF.md.
