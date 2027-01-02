# OpenCore EFI — ASUS ExpertBook B1402CBA

Updated: 2027-01-02 · Status: repo EFI on OpenCore 1.0.9, ocvalidate clean, **not booted yet**; USB and internal EFI still on 1.0.8

## Now
- Repo: OpenCore **1.0.9 RELEASE** binaries, equal to the release zip (sha256 `ea38bcea…02a52b`); `BOOTx64` and `OpenRuntime` are byte-identical to 1.0.8 [V 2027-01-02]
- `ocvalidate` 1.0.9 → exit 0 on the committed and the real-SMBIOS XeGfx config [V 2027-01-02]
- **Binaries and `config.plist` move together**, also on rollback: 1.0.8 with the 1.0.9 config hangs at `EXITBS:START` ([config-plist](config-plist.md))
- Last boot 2026-12-31 from USB with the local XeGfx config ([xegfx](xegfx.md)) [V sysctl]. USB files not re-hashed since Skalea was added. Its `OPENCORE` partition type is `EFI` [V 2026-12-26 diskutil], so Windows may not give it a drive letter [?].
- Internal EFI (`disk0s1`) `EFI/OC` = repo EFI before Skalea (ForbiddenItlwm alpha.2) + real SMBIOS + `Target=3`; `chkdsk` clean, hashes match after remount, ocvalidate exit 0 [V 2026-12-24]. Boots without the USB [R user 2026-12-31; whether since XeGfx was installed, and Windows: [?]]. USB boot stays in use only to test other configs.
- **Agents never write to an EFI partition from macOS, internal or USB** (USB: user rule 2026-12-31): the FAT driver corrupted the internal one [V 2026-12-23 user, macOS logs]. Even a normal mount writes metadata; to look: `sudo diskutil mount readOnly <id>`. Windows → Details. Hook `.claude/hooks/efi_guard.py` blocks likely writes by Claude Code [V 2026-12-31 macOS].
- File logging ON (RELEASE): `Target=65` (file only) — logs land on the booted EFI partition as `opencore-*.txt` / `panic-*.txt` [V config]
- Committed `config.plist` has placeholder SMBIOS; real values only in the local copy (skip-worktree) [V]
- Config values and why → [config-plist](config-plist.md); kexts → [kexts](kexts.md); SSDTs → [acpi-ssdts](acpi-ssdts.md)

## Details
**EFI layout (on disk 2027-01-02)**

| Path | Contents |
|---|---|
| `EFI/BOOT/BOOTx64.efi` | 1.0.9 RELEASE |
| `EFI/OC/OpenCore.efi` | 1.0.9 RELEASE |
| `EFI/OC/ACPI/` | 10 SSDTs (9 enabled; USB-Reset = fallback) |
| `EFI/OC/Drivers/` | `OpenRuntime`, `HfsPlus` (not OpenCorePkg), `Ps2KeyboardDxe` (needed with KeySupport), `ResetNvramEntry`, `FirmwareSettingsEntry` |
| `EFI/OC/Tools/` | `OpenShell.efi` only (auxiliary, Space in picker) |
| `EFI/OC/Kexts/` | 28 bundles |

Never mix OpenCore versions between binaries, drivers and `ocvalidate`.

**Validate:** `Utilities/ocvalidate/ocvalidate` (`.exe` on Windows) from the same release zip, on `EFI/OC/config.plist` → must exit 0. Also check parity: every `Kernel > Add`/ACPI/driver/tool entry exists on disk and nothing on disk is unlisted.

**Logging:** `Target=65`, `DisplayLevel=2147483714`, `AppleDebug=true`, `ApplePanic=true`, `DisableWatchDog=true`, `SysReport=false`. RELEASE logs carry WARN/ERROR only (`DEBUG_INFO` needs a DEBUG build). `HaltLevel=0` must stay 0 with logging on. Set `Target=0` once stable.

**Secrets (repo rule):** committed placeholders are the Sample values (`W00000000001`, `M0000000000000001`, `112233445566`, zero UUID). Real values were generated locally with `macserial -m MacBookPro16,2` and are never committed. Apple checkcoverage is not a requirement (user, 2026-12-18).

To commit a `config.plist` change (safest in a separate `git worktree`, which holds only the placeholder config: in the main checkout the commit clears skip-worktree and switching branches then fails [V 2027-01-02 test clone]):
1. Back up the local file to the scratchpad without printing it.
2. Make a copy with the 4 secret values swapped for HEAD's placeholders.
3. Verify the copy: `ocvalidate` exit 0, differs from local only in those 4 keys, no real value in it.
4. `git update-index --no-skip-worktree EFI/OC/config.plist`, copy it in, commit.
5. Restore the backup, `--skip-worktree` again, check the hash, delete the backup.

Alternative (used 2026-12-20): apply the same edit script to `git show HEAD:EFI/OC/config.plist`, then `git update-index --cacheinfo 100644,$(git hash-object -w <copy>),EFI/OC/config.plist`; the worktree is never touched. This **clears skip-worktree** — re-run `git update-index --skip-worktree EFI/OC/config.plist` and confirm `S` in `git ls-files -v` [V 2026-12-20].

**Local-only assets (git-ignored):** `OpenCore-*-RELEASE/`, `OpenCore-*-DEBUG/`, `ProperTree-master/`, `SSDTTime/`. Not in the macOS checkout; get them with `gh release download 1.0.9 -R acidanthera/OpenCorePkg`.

**Modify the internal EFI (Windows, admin shell):** `mountvol S: /S` (visible to admin processes only) → back up `S:\EFI` → copy only what differs (LF rules below) → `fsutil volume flush S:` → `mountvol S: /D`, remount → `chkdsk S:` must exit 0. `chkdsk /F` drops the long name of folders with duplicate 8.3 names (`VOODO~60.KE0`): run it twice, rename them back, then compare hashes [V 2026-12-23].

## Decisions
- RELEASE over DEBUG (2026-12-19): DEBUG served for the first boot logs; RELEASE + file logging is enough for now.
- `PickerMode=Builtin` for good, no OpenCanopy: no benefit seen (user, 2026-12-31).
- No Time Machine, SSD space (user, 2026-12-31).

**Copy to USB from Windows:** `core.autocrlf=true` makes working-copy plists CRLF (the USB has LF). Never copy `EFI/` straight over: stage with `git -c core.autocrlf=false archive HEAD EFI` (plain `git archive` still converts) + the local config.plist converted CRLF→LF, check by hash against the USB, copy only what differs [V 2026-12-21].

## Open
- [ ] Boot the internal EFI (1.0.8, WhateverXe) once with XeGfx installed: it is the way back. Do this before the USB gets 1.0.9.
- [ ] Boot 1.0.9 from USB with the XeGfx config, then with the committed WhateverXe config. Internal EFI only after both, and some stable days.

## Log
- 2027-01-02 — Repo EFI updated to OpenCore 1.0.9 (5 binaries differ); parity 31 Add / 27 bundles / 10 ACPI / 5 drivers / 1 tool.
- 2026-12-24 — Internal EFI updated from Windows to ForbiddenItlwm alpha.2: 4 files (3 kext files + config.plist comments); `Boot/`, `Microsoft/` unchanged by hash (live BCD not compared). Backup `C:\Users\ExpertBook\OC-backups\EFI-internal-2026-12-24-pre-alpha2\` (raw image, files, BCD export; real SMBIOS, never commit).
- 2026-12-24 — USB `D:\EFI` synced to `main` (LF): IntelHybridCores removed; 91 files match, ocvalidate exit 0, not booted. Duplicate 8.3 names fixed: `chkdsk /F` x2, VoodooI2CHID + VoodooI2CServices renamed back; `chkdsk` clean, hashes unchanged. Backup `OC-backups\EFI-usb-2026-12-24-pre-main-sync\` (real SMBIOS, never commit).
- 2026-12-23 — Internal EFI damaged again after the macOS repair + sync: `USBToolBox.kext` unreadable, cross-links, 7 lost chains, duplicate 8.3 names in `Kexts/` and 2 `PlugIns/`. Bluetooth kexts were intact by hash. Fixed from Windows: `chkdsk /F` x2, 3 Voodoo folder names restored, USBToolBox.kext from git. `Boot/`, `Microsoft/` unchanged by hash (live BCD not compared). `S:\FOUND.000` = chkdsk fragments. Backup `C:\Users\ExpertBook\OC-backups\EFI-internal-2026-12-23-pre-chkdsk\` (raw image, files, BCD export; real SMBIOS, never commit).
- 2026-12-22 — Internal EFI: first FAT damage (`USBToolBox.kext`), repaired with `diskutil` and synced from USB, both from macOS; did not hold. Backups in `~/OC-backups/`: `EFI-internal-2026-12-22-pre-chargelimit/`, `disk0s1-pre-repair.img` (real SMBIOS, never commit).
