# OpenCore EFI — ASUS ExpertBook B1402CBA

Updated: 2026-12-22 · Status: OpenCore 1.0.8 RELEASE, ocvalidate clean; current config boots from USB

## Now
- OpenCore **1.0.8 RELEASE** binaries (converted from DEBUG 2026-12-19, SHA256 parity with the release package) [V]
- `ocvalidate` 1.0.8 RELEASE → exit 0 on the local real-SMBIOS config [V 2026-12-22]
- Last boot 2026-12-22 from USB, with BBAsusChargeLimit + SSDT-CHGLIMIT: macOS up, kext loaded [V 2026-12-22 `kmutil showloaded`].
- Internal EFI (`disk0s1`) = USB EFI except `Target=3`; FAT32 repaired, verifies clean [V 2026-12-22 `diskutil verifyVolume`, `diff -r`]. Not boot-tested from internal yet.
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
| `EFI/OC/Kexts/` | 25 bundles |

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

## Decisions
- RELEASE over DEBUG (2026-12-19): DEBUG served for the first boot logs; RELEASE + file logging is enough for now.
- `PickerMode=Builtin`, no OpenCanopy while debugging.

**Copy to USB from Windows:** `core.autocrlf=true` makes working-copy plists CRLF (the USB has LF). Never copy `EFI/` straight over: stage with `git -c core.autocrlf=false archive HEAD EFI` (plain `git archive` still converts) + the local config.plist converted CRLF→LF, check by hash against the USB, copy only what differs [V 2026-12-21].

## Open
- [ ] Boot-test macOS and Windows from the internal EFI (USB kept as fallback).

## Log
- 2026-12-22 — Internal EFI: FAT damage (`USBToolBox.kext` unreadable, start cluster free; 13 orphaned clusters; cause [?]) fixed with `diskutil repairVolume disk0s1` x2 (pass 2 removes a leftover long-filename entry). Then synced from USB: USBToolBox.kext, BBAsusChargeLimit.kext, SSDT-CHGLIMIT, config with `Target=3`; ocvalidate exit 0; `Boot/`, `Microsoft/` unchanged by hash. Mounting needed `sudo diskutil mount disk0s1`. Backups in `~/OC-backups/`: `EFI-internal-2026-12-22-pre-chargelimit/` (233 files, no USBToolBox.kext) and raw `disk0s1-pre-repair.img` (real SMBIOS, never commit).
- 2026-12-22 — ChargeLimit.kext renamed to BBAsusChargeLimit.kext in the repo and USB EFI (2 config entries; USB backup `~/OC-backups/EFI-usb-2026-12-22-pre-rename/`, real SMBIOS, never commit); parity unchanged, ocvalidate exit 0 on local + committed copy.
- 2026-12-22 — SSDT-CHGLIMIT + ChargeLimit.kext added to the repo EFI; parity 29 Add (28 enabled) / 25 bundles / 10 ACPI (9 enabled); ocvalidate exit 0 on local + committed copy. USB `D:\EFI` updated the same day: all 91 files match staging by hash, SMBIOS unchanged, ocvalidate exit 0; macOS files in `D:\charge-limit`. USB backup `C:\Users\ExpertBook\OC-backups\EFI-usb-2026-12-22-pre-chargelimit\` (88 files; real SMBIOS, never commit). Booted the same day.
- 2026-12-21 — Internal SSD EFI (`disk0s1`, `/Volumes/SYSTEM/EFI/OC`) synced from USB: +USBToolBox.kext, +UTBMap.kext (identical to USB), USB config with `Target=3`; only diff vs USB: `Target`. SMBIOS unchanged, 28 entries/9 ACPI on disk, ocvalidate 1.0.8 exit 0. `Boot/`, `Microsoft/`, `Resources/` untouched. Backup `~/OC-backups/EFI-internal-2026-12-21-pre-usbtoolbox/` (82 files hash-verified; real SMBIOS, never commit). Not boot-tested from internal yet.
- 2026-12-21 — Booted USB with USBToolBox + UTBMap: macOS up, map active ([usb-mapping](usb-mapping.md)). `opencore-2026-12-21-125643.txt` held only the boot.efi part (no OC lines, no errors).
- 2026-12-21 — USB `D:\EFI` (OPENCORE, from Windows) updated: +USBToolBox.kext, +UTBMap.kext, config.plist (SSDT-USB-Reset off). All 88 files match the staging copy by hash, 24 kexts, SMBIOS hash unchanged, ocvalidate 1.0.8 exit 0 on the USB. `OC/Resources/` kept. Backup `C:\Users\ExpertBook\OC-backups\EFI-usb-2026-12-21-pre-usbtoolbox\` (real SMBIOS, never commit). Not booted yet.
- 2026-12-20 — USBToolBox + UTBMap added, SSDT-USB-Reset disabled; parity 28 Add (27 enabled) / 24 bundles / 9 ACPI (8 enabled); ocvalidate exit 0 on local + committed copy. Internal EFI not updated yet.
- 2026-12-20 — Internal SSD EFI (`/Volumes/SYSTEM`; `disk1s1` when booted from USB — disk numbers shift, check `diskutil info`) synced: VoodooI2C + VoodooI2CHID master `f8371ef3`, `ProvideCustomSlide`/`EnableSafeModeSlide`=true. Only diff vs local: `Target=3`. ocvalidate 1.0.8 exit 0. Backup `~/OC-backups/EFI-internal-2026-12-20-pre-trackpad/` (real SMBIOS, never commit). Not boot-tested from internal yet.
- 2026-12-20 — USB `/Volumes/OPENCORE/EFI` got VoodooI2C + VoodooI2CHID master CI `f8371ef3` (trackpad fix, [kexts](kexts.md)); bundles identical to local, config unchanged. USB boot test passed (trackpad works).
- 2026-12-20 — Internal SSD EFI (`disk0s1`, `/Volumes/SYSTEM/EFI/OC`) synced from USB: added `RestrictEvents.kext` + USB `config.plist`, then `Misc > Debug > Target` set back to 3 (USB keeps 65). Only diff vs USB: `Target`. SMBIOS unchanged, ocvalidate 1.0.8 exit 0. `Boot/`, `Microsoft/`, `Resources/` untouched. Backup `~/OC-backups/EFI-internal-2026-12-20-pre-restrictevents/` (real SMBIOS, never commit). Not boot-tested from internal yet.
