# Handoff — OpenCore EFI for ASUS ExpertBook B1402CBA

- **Date:** 2026-12-20
- **Machine:** ASUS ExpertBook B1402CBA — i5-1235U Alder Lake-U (2P+8E, HT **on**, 10C/12T), UHD `8086:4628`, AX201, ALC256, I219-V `8086:1A1F`, Micron 2400 NVMe, I2C-HID touchpad `ASUF1300` on `8086:51C5`, PS/2 keyboard
- **Branch:** `rework/efi-config`. The audit cleanup (2026-12-20) is committed locally; push only when the user asks. Working tree clean except the local-only SMBIOS in skip-worktree `EFI/OC/config.plist`.
- **Read first:** `AGENTS.md`, then the topic file you need. For OpenCore key semantics use `knowledge/opencore-reference/` (Configuration.pdf as markdown) instead of the PDF.

## Goal

An OpenCore 1.0.8 EFI (config.plist, ACPI, Kexts, Drivers, Tools) that boots and installs **macOS Tahoe 26** from Recovery/Installer, and:
- spoofs the CPU to **Comet Lake** (`0x000A0655`);
- uses **WhateverXe** for the iGPU;
- uses native macOS paths wherever possible;
- **writes OpenCore log files** for troubleshooting.

Sources, in order: OpenCore manual / Dortania → upstream kext READMEs → independent same-hardware repos (Reported only).
**Never use as references:** the `baobaoit` ExpertBook repo and `USB.OC.EFI-BACKUP`. Both are the user's old OpCore Simplify (automation) output.

## Current state (committed + local)

- OpenCore **1.0.8 RELEASE** binaries.
- 9 SSDTs + 2 ACPI renames.
- 5 drivers.
- 1 tool: `OpenShell.efi` (auxiliary, shown with Space).
- 19 kext bundles / 23 `Kernel > Add` entries; ForbiddenItlwm loads last.
- `ocvalidate` exit 0.
- **CPUID:** `Cpuid1Data=55060a00000080000000000000000000`, `Cpuid1Mask=ffffffff0000ff000000000000000000`. EAX spoofs Comet Lake. EBX[23:16]=0x80 avoids OpenCore 1.0.8's `ProvideCurrentCpuInfo` divide-by-zero: native EBX[23:16] is `0x40` with HT on, and the upstream fix (OpenCorePkg PR #661) landed only after 1.0.8.
- **Kernel > Patch:** only `force HT enabled for Sequoia or later`, identical to b00t0x `CpuTopologyRebuild/patches_ht.plist`. The AMD-only `laobamac thread_invoke` patch was removed. CpuTscSync is not added; add it only if a panic shows "Non-monotonic time" or the machine panics on wake.
- **Logging (RELEASE):**
  - `Target=65` (file only), `DisplayLevel=2147483714`, `AppleDebug=true`, `ApplePanic=true`.
  - `HaltLevel=0` **must stay 0**, so OpenCore doesn't halt on error lines now that logging is on.
  - Logs are written as `opencore-*.txt` / `panic-*.txt` on the EFI partition OpenCore booted from.
- **SMBIOS:** `MacBookPro16,2`, `UpdateSMBIOSMode=Create`, `CustomSMBIOSGuid=false` (Windows is booted from the BIOS menu, not via OpenCore).
- **Boot status:** last real boot (DEBUG build, earlier config) reached `macOS Base System`. The current config is **not booted yet**.
- **BIOS:** Secure Boot, Fast Boot and VT-d off; Hyper-Threading **on**.

## Audit changes 1–11 — APPLIED 2026-12-20 (except #3)

User answers: Windows boots from the BIOS menu (→ #4 Create); locale `en-US:0`; skip #3; keep the 26.6 USB for now.

| # | Change | Result |
|---|---|---|
| 1 | `ProvideCustomSlide` → false | Applied. `EnableSafeModeSlide` also → false: it requires `ProvideCustomSlide` (`ocvalidate` error otherwise) |
| 2 | `DisableRtcChecksum` → false | Applied. Re-enable if the BIOS resets after a macOS shutdown |
| 3 | `DisableIoMapper` → false | **Skipped by user.** Stays `true` as a Wi-Fi safety net |
| 4 | `UpdateSMBIOSMode=Create`, `CustomSMBIOSGuid=false` | Applied |
| 5 | `AllowSetDefault` → true | Applied |
| 6 | `prev-lang:kbd` → `en-US:0` | Applied. `prev-lang:kbd` also added to `NVRAM > Delete`, so it overrides the `ru-RU:252` that earlier boots stored |
| 7 | Remove `ECEnabler.kext` | Applied. DSDT re-checked: no `EmbeddedControl` region in any table |
| 8 | Remove `RestrictEvents.kext` | Applied. Re-add after install with `revpatch=sbvmm` if OTA updates aren't offered |
| 9 | ForbiddenItlwm after the Bluetooth kexts | Applied: now the last entry (#23) |
| 10 | Enable `OpenShell.efi`, delete `ResetSystem.efi` | Applied |
| 11 | Delete disabled Sample.plist leftovers | Applied |

Validation: RELEASE `ocvalidate` exit 0 on the local real-SMBIOS config. Parity: every `Kernel > Add`/ACPI/driver/tool entry exists on disk, and nothing on disk is unlisted. Knowledge files are updated (`opencore-efi.md`, `kexts.md`, `acpi-ssdts.md`, `usb-mapping.md`, `AGENTS.md`).

**Verified and kept by the audit:**
- **ACPI:** `SSDT-XOSI` + `_OSI→XOSI` are required: `TPD0._CRS` (DSDT.dsl:97762) returns no I2C resource when `OSYS < 0x07DC`. Also kept: PNLF + rename, EC, USBX, RTCAWAC, USB-Reset, PLUG-ALT, SBUS-MCHC, ALS0.
- **`csr-active-config=03080000`:** required by the WhateverXe README.
- **`FixupAppleEfiImages=true`:** required with `SecureBootModel=Disabled`.
- **Drivers:** HfsPlus, Ps2KeyboardDxe (needed with `KeySupport`), FirmwareSettingsEntry.
- **Unchanged pending tests:** `SetupVirtualMap=true` and `DevirtualiseMmio=false`, because they already boot.

## Open decisions

- **macOS version (deferred by user):** install from the current 26.6 USB (graphics unaccelerated; WhateverXe needs 26.7+), then update to 26.7.x inside macOS. A fresh recovery image via `OpenCore-1.0.8-RELEASE/Utilities/macrecovery` stays an option.

## Next steps

1. Push `rework/efi-config` when the user asks.
2. Copy `EFI/` (with the **local** real-SMBIOS `config.plist`) to the installer USB and boot. Then read `opencore-*.txt` and any `panic-*.txt` from the USB EFI partition, and log the attempt in a new `knowledge/install-log.md`.
   - Expect the picker language/keyboard to be English (US) now; NVRAM `prev-lang:kbd` is deleted and rewritten on each boot.
3. Install from the 26.6 USB, then update to Tahoe 26.7.x. Then test:
   - WhateverXe (install `WhateverXe-Graphics-0.4.6.pkg`)
   - AMFIAnchor (`ioreg -r -c AMFIAnchor -l` → `InstallStatus=1`)
   - touchpad, audio layout 41, Bluetooth
   - ForbiddenItlwm Wi-Fi from Recovery
   - battery (if it fails, re-add ECEnabler), brightness, sleep
4. Build the USB map (plan in `knowledge/usb-mapping.md`): `UTBMap.kext` + `USBToolBox.kext` 1.2.0+ from Windows USBToolBox. The USB-C SS ports still need testing with a USB 3 USB-C device.
5. After install, optional:
   - `RestrictEvents` + `revpatch=sbvmm` for OTA updates.
   - Test `DisableIoMapper=false` once Wi-Fi works (Dortania default with VT-d off).
   - Set `Target=0` once the system is stable.

## Secrets / git rule

- Real serial/MLB/ROM/UUID exist **only** in the local `EFI/OC/config.plist` (`git update-index --skip-worktree`). The committed copy keeps placeholders: `W00000000001`, `M0000000000000001`, `112233445566`, zero UUID.
- **To commit config changes:**
  1. Back up the local file to the scratchpad without printing it.
  2. Build a copy with the 4 secrets swapped for HEAD's placeholders (text substitution).
  3. Verify that copy: `ocvalidate` exit 0, it differs from local only in those 4 keys, and no real value appears in it.
  4. `--no-skip-worktree`, copy it in, commit.
  5. Restore the backup, `--skip-worktree`, check the hash, delete the backup.

## Local-only assets

- Git-ignored at repo root: `OpenCore-1.0.8-RELEASE/`, `OpenCore-1.0.8-DEBUG/`, `ProperTree-master/`, `SSDTTime/` (OEM ACPI dump + decompiled DSDT at `SSDTTime/Results/OEM/`).
- **Search caveat:** the Grep tool skips git-ignored folders. Use `grep -a` in Bash for `SSDTTime/`.
