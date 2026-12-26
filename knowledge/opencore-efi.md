# OpenCore EFI — ASUS ExpertBook B1402CBA

Updated: 2026-12-26 · Status: OpenCore 1.0.8 RELEASE, ocvalidate clean; current config boots from USB

## Now
- OpenCore **1.0.8 RELEASE** binaries (converted from DEBUG 2026-12-19, SHA256 parity with the release package) [V]
- `ocvalidate` 1.0.8 RELEASE → exit 0 on the local real-SMBIOS config [V 2026-12-26]
- Last boot 2026-12-26 from USB with Skalea: macOS up, Wi-Fi works [V 2026-12-26 ioreg, route]. USB files not re-hashed since Skalea was added. Its `OPENCORE` partition type is now `EFI` (was Microsoft Basic Data) [V 2026-12-26 diskutil], so Windows may not give it a drive letter [?].
- Internal EFI (`disk0s1`) `EFI/OC` = repo EFI before Skalea (ForbiddenItlwm alpha.2) + real SMBIOS + `Target=3`; `chkdsk` clean, hashes match after remount, ocvalidate exit 0 [V 2026-12-24]. Not boot-tested from internal yet.
- **Never write to the internal EFI from macOS**: its FAT driver fails to flush dirty data and corrupts the partition [V 2026-12-23 user, macOS logs]. Even a normal mount writes metadata; to look: `sudo diskutil mount readOnly <id>`. Windows only → Details. Claude Code hook `.claude/hooks/efi_guard.py` blocks likely writes on macOS (simulated tests only, not run on macOS yet).
- File logging ON (RELEASE): `Target=65` (file only) — logs land on the booted EFI partition as `opencore-*.txt` / `panic-*.txt` [V config]
- Committed `config.plist` has placeholder SMBIOS; real values only in the local copy (skip-worktree) [V]
- Config values and why → [config-plist](config-plist.md); kexts → [kexts](kexts.md); SSDTs → [acpi-ssdts](acpi-ssdts.md)

## Details
**EFI layout (on disk 2026-12-22)**

| Path | Contents |
|---|---|
| `EFI/BOOT/BOOTx64.efi` | 1.0.8 RELEASE |
| `EFI/OC/OpenCore.efi` | 1.0.8 RELEASE |
| `EFI/OC/ACPI/` | 10 SSDTs (9 enabled; USB-Reset = fallback) |
| `EFI/OC/Drivers/` | `OpenRuntime`, `HfsPlus` (not OpenCorePkg), `Ps2KeyboardDxe` (needed with KeySupport), `ResetNvramEntry`, `FirmwareSettingsEntry` |
| `EFI/OC/Tools/` | `OpenShell.efi` only (auxiliary, Space in picker) |
| `EFI/OC/Kexts/` | 26 bundles |

Never mix OpenCore versions between binaries, drivers and `ocvalidate`.

**Validate:** `OpenCore-1.0.8-RELEASE\Utilities\ocvalidate\ocvalidate.exe EFI\OC\config.plist` → must exit 0. Also check parity: every `Kernel > Add`/ACPI/driver/tool entry exists on disk and nothing on disk is unlisted.

**Logging:** `Target=65`, `DisplayLevel=2147483714`, `AppleDebug=true`, `ApplePanic=true`, `DisableWatchDog=true`, `SysReport=false`. RELEASE logs carry WARN/ERROR only (`DEBUG_INFO` needs a DEBUG build). `HaltLevel=0` must stay 0 with logging on. Set `Target=0` once stable.

**Secrets (repo rule):** committed placeholders are the Sample values (`W00000000001`, `M0000000000000001`, `112233445566`, zero UUID). Real values were generated locally with `macserial -m MacBookPro16,2` and are never committed. Apple checkcoverage is not a requirement (user, 2026-12-18).

To commit a `config.plist` change:
1. Back up the local file to the scratchpad without printing it.
2. Make a copy with the 4 secret values swapped for HEAD's placeholders.
3. Verify the copy: `ocvalidate` exit 0, differs from local only in those 4 keys, no real value in it.
4. `git update-index --no-skip-worktree EFI/OC/config.plist`, copy it in, commit.
5. Restore the backup, `--skip-worktree` again, check the hash, delete the backup.

Alternative (used 2026-12-20): apply the same edit script to `git show HEAD:EFI/OC/config.plist`, then `git update-index --cacheinfo 100644,$(git hash-object -w <copy>),EFI/OC/config.plist`; the worktree is never touched. This **clears skip-worktree** — re-run `git update-index --skip-worktree EFI/OC/config.plist` and confirm `S` in `git ls-files -v` [V 2026-12-20].

**Local-only assets (git-ignored):** `OpenCore-1.0.8-RELEASE/`, `OpenCore-1.0.8-DEBUG/`, `ProperTree-master/`, `SSDTTime/`. Absent from the working copy on 2026-12-20; get `ocvalidate` from the 1.0.8 release zip (`gh release download 1.0.8 -R acidanthera/OpenCorePkg`).

**Modify the internal EFI (Windows, admin shell):** `mountvol S: /S` (visible to admin processes only) → back up `S:\EFI` → copy only what differs (LF rules below) → `fsutil volume flush S:` → `mountvol S: /D`, remount → `chkdsk S:` must exit 0. `chkdsk /F` drops the long name of folders with duplicate 8.3 names (`VOODO~60.KE0`): run it twice, rename them back, then compare hashes [V 2026-12-23].

## Decisions
- RELEASE over DEBUG (2026-12-19): DEBUG served for the first boot logs; RELEASE + file logging is enough for now.
- `PickerMode=Builtin`, no OpenCanopy while debugging.

**Copy to USB from Windows:** `core.autocrlf=true` makes working-copy plists CRLF (the USB has LF). Never copy `EFI/` straight over: stage with `git -c core.autocrlf=false archive HEAD EFI` (plain `git archive` still converts) + the local config.plist converted CRLF→LF, check by hash against the USB, copy only what differs [V 2026-12-21].

## Open
- [ ] Boot-test macOS and Windows from the internal EFI (USB kept as fallback).

## Log
- 2026-12-24 — Internal EFI updated from Windows to ForbiddenItlwm alpha.2: 4 files (3 kext files + config.plist comments); `Boot/`, `Microsoft/` unchanged by hash (live BCD not compared). Backup `C:\Users\ExpertBook\OC-backups\EFI-internal-2026-12-24-pre-alpha2\` (raw image, files, BCD export; real SMBIOS, never commit).
- 2026-12-24 — USB `D:\EFI` synced to `main` (LF): IntelHybridCores removed; 91 files match, ocvalidate exit 0, not booted. Duplicate 8.3 names fixed: `chkdsk /F` x2, VoodooI2CHID + VoodooI2CServices renamed back; `chkdsk` clean, hashes unchanged. Backup `OC-backups\EFI-usb-2026-12-24-pre-main-sync\` (real SMBIOS, never commit).
- 2026-12-23 — Internal EFI damaged again after the macOS repair + sync: `USBToolBox.kext` unreadable, cross-links, 7 lost chains, duplicate 8.3 names in `Kexts/` and 2 `PlugIns/`. Bluetooth kexts were intact by hash. Fixed from Windows: `chkdsk /F` x2, 3 Voodoo folder names restored, USBToolBox.kext from git. `Boot/`, `Microsoft/` unchanged by hash (live BCD not compared). `S:\FOUND.000` = chkdsk fragments. Backup `C:\Users\ExpertBook\OC-backups\EFI-internal-2026-12-23-pre-chkdsk\` (raw image, files, BCD export; real SMBIOS, never commit).
- 2026-12-22 — Internal EFI: first FAT damage (`USBToolBox.kext`), repaired with `diskutil` and synced from USB, both from macOS; did not hold. Backups in `~/OC-backups/`: `EFI-internal-2026-12-22-pre-chargelimit/`, `disk0s1-pre-repair.img` (real SMBIOS, never commit).
- 2026-12-22 — ChargeLimit.kext renamed to BBAsusChargeLimit.kext in the repo and USB EFI (2 config entries; USB backup `~/OC-backups/EFI-usb-2026-12-22-pre-rename/`, real SMBIOS, never commit); parity unchanged, ocvalidate exit 0 on local + committed copy.
- 2026-12-22 — SSDT-CHGLIMIT + ChargeLimit.kext added to the repo EFI; parity 29 Add (28 enabled) / 25 bundles / 10 ACPI (9 enabled); ocvalidate exit 0 on local + committed copy. USB `D:\EFI` updated the same day: all 91 files match staging by hash, SMBIOS unchanged, ocvalidate exit 0; macOS files in `D:\charge-limit`. USB backup `C:\Users\ExpertBook\OC-backups\EFI-usb-2026-12-22-pre-chargelimit\` (88 files; real SMBIOS, never commit). Booted the same day.
- 2026-12-21 — Booted USB with USBToolBox + UTBMap: macOS up, map active ([usb-mapping](usb-mapping.md)). `opencore-2026-12-21-125643.txt` held only the boot.efi part (no OC lines, no errors).
- 2026-12-21 — USB `D:\EFI` (OPENCORE, from Windows) updated: +USBToolBox.kext, +UTBMap.kext, config.plist (SSDT-USB-Reset off). All 88 files match the staging copy by hash, 24 kexts, SMBIOS hash unchanged, ocvalidate 1.0.8 exit 0 on the USB. `OC/Resources/` kept. Backup `C:\Users\ExpertBook\OC-backups\EFI-usb-2026-12-21-pre-usbtoolbox\` (real SMBIOS, never commit). Not booted yet.
- 2026-12-20 — USBToolBox + UTBMap added, SSDT-USB-Reset disabled; parity 28 Add (27 enabled) / 24 bundles / 9 ACPI (8 enabled); ocvalidate exit 0 on local + committed copy. Internal EFI not updated yet.
