# Troubleshooting — symptom → cause → fix

Updated: 2027-01-02 · Status: 10 records, 2 being watched

## Now
- Watching: Safari grid lines (workaround in use); login wallpaper ACL after a wallpaper change. Sleep is disabled on purpose (no working S3) → [sleep-s0ix](sleep-s0ix.md)
- Format: `symptom → cause → fix · status · date`. Link from the affected topic; don't copy.

## Details
- **Hang right after `EXITBS:START` with HT on** → OpenCore 1.0.8 `ProvideCurrentCpuInfo` divide-by-zero (CPUID.1 EBX[23:16]=0x40 vs cores_per_package=128) → 1.0.8: CPUID EBX[23:16]=0x80 in `Cpuid1Data/Mask`; 1.0.9 fixes it without the mask. Also seen if 1.0.8 binaries get the 1.0.9 config ([config-plist](config-plist.md)) · **fixed on 1.0.8** [V 2027-01-02 running with HT on, sysctl 128/128]; 1.0.9 not booted yet · 2026-12-19
- **Auxiliary `OPENCORE` recovery entry fails** (`OCB: Unable to find any DMG`, `LoadImage failed - Unsupported`) → `com.apple.recovery.boot` on the USB lacks `BaseSystem.dmg` → USB content issue, not EFI; boot the macOS Base System entry · **not an EFI fault** · 2026-12-19
- **Picker/keyboard language Russian** → Sample leftover `prev-lang:kbd=ru-RU:252` stored in NVRAM → set `en-US:0` and add the key to NVRAM Delete · **fixed in config, not boot-tested** · 2026-12-20

- **About This Mac "Processor: Unknown" with RestrictEvents + `revcpu=1` loaded** → SMBIOS ProcessorType auto `0x0605`; RestrictEvents needs `0x0F01` (10 cores) → `ProcessorType=3841` ([config-plist](config-plist.md)) · **fixed** [V 2026-12-20 user booted macOS 26.7.4 from USB: About This Mac shows the CPU] · 2026-12-20
- **Windows-added OpenCore boot entry gone after Reset NVRAM** → ResetNvramEntry clears BIOS boot options unless `--preserve-boot` → argument added; re-add the entry once (bcdedit/BIOS) · 2026-12-20
- **Trackpad not detected (Settings shows no trackpad)** → VoodooI2C release 2.9.1 VoodooGPIO has no `VoodooGPIOTigerLakeLP` class (`Couldn't alloc class` in kernel log) → GPI0 `INTC1055` unbound → no TPD0 device nub → swapped to upstream master CI build ([kexts](kexts.md)) · **fixed** [V 2026-12-20 USB boot macOS 26.7.4: ioreg `VoodooGPIOTigerLakeLP` + `TPD0`→`VoodooI2CHIDDevice`→`VoodooInput`; user: trackpad works] · 2026-12-20
- **`opencore-*.txt` has only `AAPL:` (boot.efi) lines** → RELEASE logs WARN/ERROR only; no OC lines means no OC warnings · normal · 2026-12-20

- **Apple menu → Sleep, key to wake → laptop reboots** → macOS uses S3 because DSDT has an unconditional `_S3_` (SLP_TYP 5), but the firmware is Modern Standby only (FADT `LOW_POWER_S0_IDLE_CAPABLE=1`, Windows `powercfg /a` has no S3, [hardware](hardware.md)) and has no S3 resume path → cold boot on wake. Evidence [V 2026-12-21 USB boot]: `pmset -g log` `Failure during sleep: 0x1F : EFI/Bootrom Failure after last point of entry to sleep`, `Sleep Wake Failure…diag` "Sleep Wake failure in EFI"; sleep 20:07:58 → boot 20:09:00. Not USB-map related. Fix: sleep disabled with `pmset` (S0ix rejected: GPU wake risk) → [sleep-s0ix](sleep-s0ix.md) · **firmware limit; workaround**  · 2026-12-21
- **Black grid lines in Safari, sometimes** → likely WebKit tile seams at Skalea 1.20× → use 1.125× ([display-scaling](display-scaling.md)) · **workaround, watching** · 2027-01-01
- **Login screen after boot shows Tahoe Day, later locks show the chosen wallpaper** → `SecurityAgent` (uid 92) can't open the exported `/var/db/Wallpapers/<user UUID>/Wallpaper.png`; PNG exists, but folder, user folder (`0700`) and PNG (`0600`) are all `root:wheel`, no ACL → falls back to the default [V 2027-01-02 unified log: same failure on every logged boot 2026-12-26 to the fix; FileVault off]. Not an EFI fault. Fix: `sudo chmod -R +a "user:_securityagent allow read,execute,readattr,readextattr,readsecurity,file_inherit,directory_inherit" /var/db/Wallpapers`; undo `sudo chmod -R -N /var/db/Wallpapers` · **fixed** [V 2027-01-02 reboot: user saw Pro Black, no load error in log] · 2027-01-02

Benign log noise (ignore): `OCPE: PeCoff has no SecDir`, `OCVAR: Locate emulated NVRAM protocol - Not Found`, `OCBP: Blessed file/folder is missing`, `OCAK: Patching invalid size`.

Boot log `092955` (VT-d off) also showed `AppleIoMapper` patch `replace count - 1` and `AppleXcpmCfgLock` `EIST CFG Lock 1` → both kernel quirks apply.

## Decisions
- None yet.

## Open
- Login wallpaper: does the ACL survive a new export (wallpaper change, then reboot)? If not, rerun the fix. [?]

## Log
- 2027-01-02 — Login wallpaper root-caused from the unified log; ACL fix verified on reboot.
- 2026-12-21 — Sleep→reboot root-caused: S3 advertised in DSDT, not implemented (S0ix-only firmware).
- 2026-12-20 — Trackpad fix verified on USB boot.
- 2026-12-20 — Trackpad record added from live macOS 26.7.4 kernel log + ioreg.
- 2026-12-20 — CPU-name, boot-entry, and RELEASE-log records added from log `083429` + live macOS 26.7.4.
- 2026-12-20 — Created from opencore-efi.md boot-log findings and HANDOFF.md.
