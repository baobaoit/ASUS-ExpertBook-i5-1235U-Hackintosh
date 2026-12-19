# Handoff — OpenCore EFI for ASUS ExpertBook B1402CBA

- **Date:** 2026-12-19
- **Machine:** ASUS ExpertBook B1402CBA (i5-1235U Alder Lake-U, UHD `4628`, AX201, ALC256, I219-V, Micron NVMe, I2C-HID touchpad `8086:51C5`, PS/2 keyboard)
- **Repo:** branch `rework/efi-config` (EFI state committed at `005aa16`, pushed; clean except local-only SMBIOS in skip-worktree `EFI/OC/config.plist`)
- **Read first:** `AGENTS.md`, then `knowledge/compatibility.md`, `knowledge/kexts.md`, `knowledge/opencore-efi.md`, `knowledge/acpi-ssdts.md`, `knowledge/bios.md`, `knowledge/usb-mapping.md`.

## Current state: EFI assembled, RELEASE swap done (2026-12-19) — boots to macOS Base System; install pending

- OpenCore **1.0.8 RELEASE** EFI (converted from DEBUG 2026-12-19): 9 SSDTs + 2 ACPI patches, 5 enabled drivers, 2 tools kept disabled, **21 top-level kext bundles / 25 enabled `Kernel > Add` entries**. `HfsPlus.efi` kept (not part of OpenCorePkg).
- **Boot logs 2026-12-19** (DEBUG build): first log (`092231`, VT-d and HT still on: DMAR present, 12 threads) booted `macOS Base System`; second log (`092955`, after BIOS Secure Boot/Fast Boot/VT-d/HT disabled) booted cleanly (HT off → 10 threads, MSR 35h `000A000A`; VT-d off → no DMAR; `AppleIoMapper`/`AppleXcpmCfgLock` patches OK; no panic; logs end at `AAPL: #[EB|LOG:EXITBS:START]`). Only error: auxiliary `OPENCORE` entry fails (`OCB: Unable to find any DMG at`, `LoadImage failed - Unsupported`) because `com.apple.recovery.boot` on the USB EFI partition lacks `BaseSystem.dmg` — not an EFI fault. Benign log noise: `PeCoff has no SecDir`, emulated NVRAM not found, `Blessed file/folder is missing`, `Patching invalid size`, `All slides are usable`.
- **Later 2026-12-19 changes (current state, not yet booted):** BIOS **Hyper-Threading re-enabled** (user keeps it on; Windows shows 12 logical). CPUID.1 EBX[23:16] read natively = `0x40` → OpenCore 1.0.8 `ProvideCurrentCpuInfo` would divide by zero in `cpu_thread_alloc` (fixed upstream only after 1.0.8, OpenCorePkg PR #661), so `Cpuid1Data=55060a00000080000000000000000000` / `Cpuid1Mask=ffffffff0000ff000000000000000000` (Comet Lake EAX + EBX[23:16]=0x80). `Kernel > Patch`: only `force HT enabled for Sequoia or later` (verified = b00t0x CpuTopologyRebuild `patches_ht.plist`); the `laobamac thread_invoke` patch was **removed** (AMD-only, AMD_Vanilla PR #215). CpuTscSync **not** added (only if a "Non-monotonic time"/wake panic appears). File logging on RELEASE: `Target=65`, `DisplayLevel=2147483714`, `AppleDebug/ApplePanic=true`. OpCore Simplify output (baobaoit repo, `USB.OC.EFI-BACKUP`) is **not** a reference. OpenCore manual as markdown: `knowledge/opencore-reference/`.
- **Tahoe 26 + WhateverXe 0.9.0** path; **AMFI kept enabled** via AMFIAnchor 0.1.2 + codeless `AMFIAnchorInjector.kext`; no WhateverGreen, no `amfi=0x80`/`AMFIPass`, no `debug=0x100`.
- Boot-args: `-v keepsyms=1 -allow3d -disablegfxfirmware -igfxdvmt`; `csr-active-config=03080000`; `DisableIoMapper=true`; `AppleXcpmCfgLock=true`; `ProvideCurrentCpuInfo=true`; `DummyPowerManagement=false`.
- **CPUID spoof** in `Kernel > Emulate` (superseded by the EBX fix above): `Cpuid1Data=55060a00000000000000000000000000`, `Cpuid1Mask=ffffffff000000000000000000000000` → EAX `0x000A0655` (10th-gen Comet Lake; switched from Ice Lake `0x000706E5` 2026-12-19 to match the known-good backup and other i5-1235U repos). `CpuTopologyRebuild.kext` remains for Alder Lake 2P+8E.
- **Native Wi-Fi:** `ForbiddenItlwm.kext` 0.8.0-alpha.1 Tahoe (`retropineaple/ForbiddenItlwm`; asset SHA256 `fa90e0cdf6266542ab7fe9f0f29167481305776c9206bb3276b7736741f14d10`, matches upstream `SHA256SUMS`; AX201 `0x51F08086` in Info.plist; x86_64) — chosen per user's prior Recovery-mode installer success. `Kernel > Add` #2 after Lilu, `MinKernel=25.0.0`, `MaxKernel=25.99.99`, no HeliPort. Wi-Fi-only setup: no `BTLEAdvFixup`, no `-btleadv`, `IntelBTPatcher` stays enabled; optional `-itlwmwpa3` not set.
- **Touchpad:** stock VoodooI2C 2.9.1 Info.plist patched with one Alder Lake PCI-id personality (`0x51c58086` / `8086:51C5`) + VoodooGPIO/VoodooI2CHID. Movesxml fork held as fallback.
- **SMBIOS:** `MacBookPro16,2`, `Automatic=true`, `UpdateSMBIOSMode=Custom`, `CustomSMBIOSGuid=true`; `SecureBootModel=Disabled`, `Vault=Optional`, `ScanPolicy=0`, `HaltLevel=0`, `DisableWatchDog=true`; logging now `Target=65`, `DisplayLevel=2147483714`, `AppleDebug/ApplePanic=true` (was `Target=0`/`DisplayLevel=0`/false). User waived Apple checkcoverage validation.
- **Validation:** RELEASE `ocvalidate.exe` 1.0.8 exit 0 (“No issues found”) on local real-SMBIOS config after the swap; DEBUG validator exit 0 on placeholder and local configs 2026-12-18. Parity verified 25/25 Kernel entries, 21/21 top-level kexts, 9/9 ACPI, 5/5 drivers, 2 tools disabled intentionally. All 8 swapped EFI binaries SHA256-match `OpenCore-1.0.8-RELEASE\X64\EFI`; no DEBUG binary remains.
- **BIOS (user, 2026-12-19):** Secure Boot, Fast Boot, VT-d, Hyper-Threading all **disabled**.

## Secrets / git rule

- Real serial/MLB/ROM/UUID exist **only** in local working-tree `EFI/OC/config.plist`, hidden with `git update-index --skip-worktree EFI/OC/config.plist`. Committed config keeps placeholders (`W00000000001`, `M0000000000000001`, `112233445566`, zero UUID).
- Never print or commit real SMBIOS values. Before editing/committing `config.plist`: back up values to temp without printing, `git update-index --no-skip-worktree EFI/OC/config.plist`, `git checkout HEAD -- EFI/OC/config.plist`, edit/validate/commit with placeholders, reapply local values, `git update-index --skip-worktree EFI/OC/config.plist`, delete temp backup.

## Next steps — install

1. Copy this RELEASE `EFI/` to the installer USB using the local real-SMBIOS config. (BIOS Secure Boot, Fast Boot, VT-d disabled; Hyper-Threading **enabled**.) Then read `opencore-*.txt` / `panic-*.txt` from the USB EFI partition. Pending before/after first boot: full audit of remaining SSDTs/kexts/drivers/config sections against Dortania + `knowledge/opencore-reference/` + upstream READMEs. Optional: fix or remove the `OPENCORE` auxiliary recovery entry by putting `BaseSystem.dmg` in its `com.apple.recovery.boot` folder, or ignore it and boot `macOS Base System`.
2. Install macOS from Recovery/Installer and test: picker/verbose boot, ACPI/SMBIOS logs, display (`-igfxdvmt` + stolenmem; post-install `WhateverXe-Graphics-0.4.6.pkg`), touchpad attach, audio layout 41, Bluetooth, battery, USB map, sleep (S0ix expected issues).
3. Test Wi-Fi join from Recovery/Installer. If no interface: try `DisableIoMapper=false`, then fallback to laobamac `AirportItlwm.kext` 2.4.0 (local staging only, not in EFI) or stock `itlwm` 2.3.0 + HeliPort; Ethernet I219-V is backup. Never load two Wi-Fi kexts together. For AirDrop later: replace IntelBTPatcher with `BTLEAdvFixup.kext` + `-btleadv`.
4. File logging is already on (`Target=65`); logs land on the booted EFI partition. For on-screen output too use `Target=67`; for full INFO-level detail swap to same-version DEBUG binaries. Verify AMFIAnchor via `ioreg -r -c AMFIAnchor -l` (`InstallStatus=1`). Log attempts in `knowledge/install-log.md` and symptoms in `knowledge/troubleshooting.md`.
5. After a stable install: optionally turn logging off (`Target=0`, `DisplayLevel=0`, `AppleDebug/ApplePanic=false`) for faster boot.

## Local-only assets / references

- `OpenCore-1.0.8-RELEASE/`, `OpenCore-1.0.8-DEBUG/` and `ProperTree-master/` at repo root (git-ignored).
- `SSDTTime/` holds OEM ACPI dump and generated SSDTs (git-ignored; copies are committed under `EFI/OC/ACPI/`).
- Kext archive hashes, load order, Wi-Fi caveats: `knowledge/kexts.md`; config details: `knowledge/opencore-efi.md`; full provenance/decisions: `knowledge/compatibility.md`.
