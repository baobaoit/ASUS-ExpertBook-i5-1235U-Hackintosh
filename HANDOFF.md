# Handoff — OpenCore EFI for ASUS ExpertBook B1402CBA

Date: 2026-12-20 · Branch: `rework/efi-config` · Pushed: yes, `1f822d4` on origin (push only when asked)

## Goal
OpenCore 1.0.8 EFI that boots and installs macOS Tahoe 26 (Comet Lake CPUID spoof, WhateverXe, native paths, OpenCore file logging).

## Where we stopped
- EFI built, audit cleanup applied and committed; `ocvalidate` exit 0 → [opencore-efi](knowledge/opencore-efi.md)
- Current config values (CPUID EBX fix, quirks, boot-args) → [config-plist](knowledge/config-plist.md)
- Last real boot reached macOS Base System; current config **not booted yet** → [troubleshooting](knowledge/troubleshooting.md)
- Knowledge base restructured to the token-lean layout (spec `specs/001-token-lean-knowledge-base/`), committed `71ed8b1`.
- Working tree: local real-SMBIOS `EFI/OC/config.plist` is skip-worktree (commit procedure in opencore-efi.md).

## Next steps
1. Copy `EFI/` (local config) to the installer USB, boot, read `opencore-*.txt` / `panic-*.txt`; record results in [troubleshooting](knowledge/troubleshooting.md).
2. Install from the 26.6 USB, update to 26.7.x (**boot without `-btleadv` for every update**), install WhateverXe-Graphics pkg (+ optional SimpleHDA HAL pkg), then test the open items in [kexts](knowledge/kexts.md) (WhateverXe pkg, AMFIAnchor, touchpad, audio, BT, Wi-Fi, battery) and brightness/sleep.
3. Build the USB map if needed → [usb-mapping](knowledge/usb-mapping.md).
4. Post-install options: `revpatch=sbvmm` (RestrictEvents already loaded), `DisableIoMapper=false` test, `Target=0` → [config-plist](knowledge/config-plist.md).

## Open decisions
- macOS version: install from the 26.6 USB (unaccelerated; WhateverXe needs 26.7+) then update, or fetch a fresh recovery with `macrecovery` → [compatibility](knowledge/compatibility.md)
- Disk plan (separate SSD vs shrink Windows) → [compatibility](knowledge/compatibility.md)

## Local-only assets
- Real SMBIOS only in the local `EFI/OC/config.plist` (skip-worktree).
- Git-ignored tools: `OpenCore-1.0.8-*`, `ProperTree-master/`, `SSDTTime/` (ACPI dump; search with `grep -a`); `OpCore-Simplify/` source (in `.git/info/exclude`).
