# Handoff — OpenCore EFI for ASUS ExpertBook B1402CBA

- **Date:** 2026-12-18
- **Machine:** ASUS ExpertBook B1402CBA (i5-1235U Alder Lake-U, UHD `4628`, AX201, ALC256, I219-V, Micron NVMe, I2C-HID touchpad `8086:51C5`, PS/2 keyboard)
- **Repo:** branch `rework/efi-config` (EFI state committed at `005aa16`, pushed; clean except local-only SMBIOS in skip-worktree `EFI/OC/config.plist`)
- **Read first:** `AGENTS.md`, then `knowledge/compatibility.md`, `knowledge/kexts.md`, `knowledge/opencore-efi.md`, `knowledge/acpi-ssdts.md`, `knowledge/bios.md`, `knowledge/usb-mapping.md`.

## Current state: EFI assembled (2026-12-18) — nothing booted yet

- OpenCore **1.0.8 DEBUG** EFI fully assembled: 9 SSDTs + 2 ACPI patches, 5 enabled drivers, 2 tools kept disabled, **21 top-level kext bundles / 25 enabled `Kernel > Add` entries**.
- **Tahoe 26 + WhateverXe 0.9.0** path; **AMFI kept enabled** via AMFIAnchor 0.1.2 + codeless `AMFIAnchorInjector.kext`; no WhateverGreen, no `amfi=0x80`/`AMFIPass`, no `debug=0x100`.
- Boot-args: `-v keepsyms=1 -allow3d -disablegfxfirmware -igfxdvmt`; `csr-active-config=03080000`; `DisableIoMapper=true`; `AppleXcpmCfgLock=true`; `ProvideCurrentCpuInfo=true`; `DummyPowerManagement=false`.
- **CPUID spoof** (user requirement) in `Kernel > Emulate`: `Cpuid1Data=e5060700000000000000000000000000`, `Cpuid1Mask=ffffffff000000000000000000000000` → EAX `0x000706E5` (10th-gen Ice Lake, CPU generation of `MacBookPro16,2`). `CpuTopologyRebuild.kext` remains for Alder Lake 2P+8E.
- **Native Wi-Fi:** `ForbiddenItlwm.kext` 0.8.0-alpha.1 Tahoe (`retropineaple/ForbiddenItlwm`; asset SHA256 `fa90e0cdf6266542ab7fe9f0f29167481305776c9206bb3276b7736741f14d10`, matches upstream `SHA256SUMS`; AX201 `0x51F08086` in Info.plist; x86_64) — chosen per user's prior Recovery-mode installer success. `Kernel > Add` #2 after Lilu, `MinKernel=25.0.0`, `MaxKernel=25.99.99`, no HeliPort. Wi-Fi-only setup: no `BTLEAdvFixup`, no `-btleadv`, `IntelBTPatcher` stays enabled; optional `-itlwmwpa3` not set.
- **Touchpad:** stock VoodooI2C 2.9.1 Info.plist patched with one Alder Lake PCI-id personality (`0x51c58086` / `8086:51C5`) + VoodooGPIO/VoodooI2CHID. Movesxml fork held as fallback.
- **SMBIOS:** `MacBookPro16,2`, `Automatic=true`, `UpdateSMBIOSMode=Custom`, `CustomSMBIOSGuid=true`; `SecureBootModel=Disabled`, `Vault=Optional`, `ScanPolicy=0`, `HaltLevel=0`, `Target=67`, `DisplayLevel=2147483714`, `AppleDebug/ApplePanic/DisableWatchDog=true`. User waived Apple checkcoverage validation.
- **Validation:** `ocvalidate.exe` 1.0.8 exit 0 (“No issues found”) on placeholder and local real-SMBIOS configs; parity verified 25/25 Kernel entries, 21/21 top-level kexts, 9/9 ACPI, 5/5 drivers, 2 tools disabled intentionally.

## Secrets / git rule

- Real serial/MLB/ROM/UUID exist **only** in local working-tree `EFI/OC/config.plist`, hidden with `git update-index --skip-worktree EFI/OC/config.plist`. Committed config keeps placeholders (`W00000000001`, `M0000000000000001`, `112233445566`, zero UUID).
- Never print or commit real SMBIOS values. Before editing/committing `config.plist`: back up values to temp without printing, `git update-index --no-skip-worktree EFI/OC/config.plist`, `git checkout HEAD -- EFI/OC/config.plist`, edit/validate/commit with placeholders, reapply local values, `git update-index --skip-worktree EFI/OC/config.plist`, delete temp backup.

## Next steps — first boot

1. Copy updated `EFI/` to the existing installer USB using the local real-SMBIOS config. Disable **BIOS Secure Boot**; VT-d stays enabled.
2. Boot into Recovery/Installer and test: picker/verbose boot, ACPI/SMBIOS logs, display (`-igfxdvmt` + stolenmem; post-install `WhateverXe-Graphics-0.4.6.pkg`), touchpad attach, audio layout 41, Bluetooth, battery, USB map, sleep (S0ix expected issues).
3. Test Wi-Fi join from Recovery/Installer. If no interface: try `DisableIoMapper=false`, then fallback to laobamac `AirportItlwm.kext` 2.4.0 (local staging only, not in EFI) or stock `itlwm` 2.3.0 + HeliPort; Ethernet I219-V is backup. Never load two Wi-Fi kexts together. For AirDrop later: replace IntelBTPatcher with `BTLEAdvFixup.kext` + `-btleadv`.
4. Inspect `opencore-*.txt` / `panic-*.txt` on the EFI partition; verify AMFIAnchor via `ioreg -r -c AMFIAnchor -l` (`InstallStatus=1`). Log attempts in `knowledge/install-log.md` and symptoms in `knowledge/troubleshooting.md`.
5. After a stable install: swap same-version RELEASE OpenCore binaries, set `Target=0`, `AppleDebug/ApplePanic=false`.

## Local-only assets / references

- `OpenCore-1.0.8-DEBUG/` and `ProperTree-master/` at repo root (git-ignored).
- `SSDTTime/` holds OEM ACPI dump and generated SSDTs (git-ignored; copies are committed under `EFI/OC/ACPI/`).
- Kext archive hashes, load order, Wi-Fi caveats: `knowledge/kexts.md`; config details: `knowledge/opencore-efi.md`; full provenance/decisions: `knowledge/compatibility.md`.
