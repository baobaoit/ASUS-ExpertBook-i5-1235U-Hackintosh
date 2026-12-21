# Research: Add USBToolBox USB map to the OpenCore EFI

Sources: local `USBToolBox/` files (read 2026-12-20). The upstream README (github.com/USBToolBox/kext) and the 1.2.0 release page were read 2026-12-20.

## R1 — What to install

- **Decision**: Add `USBToolBox.kext` (from `USBToolBox-1.2.0-RELEASE.zip`) and `USBToolBox/UTBMap.kext` to `EFI/OC/Kexts/`. Do not add `UTBDefault.kext` or `USBToolBox.kext.dSYM`.
- **Rationale**: The README's flow for a finished map is: remove `UTBDefault.kext` and add your `UTBMap.kext` next to `USBToolBox.kext`. `UTBMap.kext` declares `OSBundleLibraries` → `com.dhinakg.USBToolBox.kext` 1.0.0, so it does nothing without the driver [V Info.plist]. The `.dSYM` holds debug symbols only.
- **Alternatives**: `UTBDefault.kext` (all ports, discovery only, conflicts with a map); native `USBMap.kext` (SMBIOS-bound, needs a rebuild per SMBIOS).

## R2 — `Kernel > Add` entry fields

- **Decision**:

  | Bundle | ExecutablePath | PlistPath | Min/MaxKernel |
  |---|---|---|---|
  | `USBToolBox.kext` | `Contents/MacOS/USBToolBox` | `Contents/Info.plist` | empty |
  | `UTBMap.kext` | `""` (codeless) | `Contents/Info.plist` | empty |

  Both use `Arch=Any` and `Enabled=true`.
- **Rationale**: These fields match the on-disk layouts [V zip listing + Info.plist: `CFBundleExecutable=USBToolBox`; UTBMap has no `CFBundleExecutable` or `MacOS/`]. `LSMinimumSystemVersion` is 10.11, so no kernel bounds are needed. Codeless entries follow the same pattern as the existing `AMFIAnchorInjector`.

## R3 — Load-order slot

- **Decision**: Insert the pair right after `VoodooI2CHID` (#21) and before `IntelBluetoothFirmware` (#22). They become entries #22 and #23, the Bluetooth/Wi-Fi block shifts to #24–#28, and `ForbiddenItlwm` stays last.
- **Rationale**: The README gives no order. OpenCore only requires a dependency to come before its dependent, so `USBToolBox` goes before `UTBMap`. The pair has no Lilu dependency. Bluetooth (`IntelBluetoothFirmware` on HS10) is a USB device, so placing the map before it keeps the "map → USB devices" reading order. The existing 26 entries keep their relative order (FR-005).
- **Alternatives**: Right after Lilu/VirtualSMC (also valid, but it would renumber more of the topic table). At the very end (would break the "ForbiddenItlwm last" rule).

## R4 — Interaction with `SSDT-USB-Reset` and `XhciPortLimit`

- **Decision** (owner, 2026-12-20): **Disable** the `SSDT-USB-Reset` entry (`Enabled=false`) and keep `SSDT-USB-Reset.aml` on disk as the fallback. Keep `XhciPortLimit=false`.
- **Rationale**: The SSDT sets `XHCI.RHUB._STA=0` on Darwin, which removes the root hub's ACPI port list. The README lists "Replaces SSDT-RHUB" as a USBToolBox feature: the driver removes RHUB from the ACPI plane by default (it can be turned off with `-utbacpioff`). Disabling the SSDT therefore loses no function, and leaves exactly one mechanism owning RHUB removal. That makes problems easier to attribute and gives a clean A/B switch. The README says the driver "does **not** patch the port limit". That is fine here, because the map lists only 9 XHCI ports (`port-count` 14 ≤ 15) and 1 TXHC port.
- **Alternatives**: Keep both enabled (works, double RHUB removal, muddier debugging). Delete the SSDT file (rejected: the owner wants an SSDT fallback).

## R5 — Tahoe support level

- **Decision**: Treat USBToolBox 1.2.0 on Tahoe as **"WIP"** (release notes: "Tahoe support (WIP)", "Update logging").
- **Finding**: Neither the README nor the release page mentions the `usb-port-number`/`usb-port-type` key mapping. `knowledge/usb-mapping.md` reports that mapping as `[R USBToolBox README, 2026-12-19]`, which is wrong. The topic must be downgraded to `[R 1.2.0 release notes: "Tahoe support (WIP)"]` and the key-mapping claim removed or marked `[?]`.
- **Impact**: Story 2 (hardware test) is the real proof. Fallback options are in R6.

## R6 — Fallback

- **Decision**: Three steps, from least to most change. All of them leave the files in place.
  1. **Test without the map**: add `-utbmapoff` to `boot-args`. The driver stays loaded and keeps removing RHUB, but the map isn't applied. This is functionally the same as the old SSDT-only state, so it tells you whether the *map* is the problem.
  2. **Full fallback to the SSDT** (FR-009, SC-005): `Kernel > Add` → `USBToolBox.kext` and `UTBMap.kext` `Enabled=false`; `ACPI > Add` → `SSDT-USB-Reset.aml` `Enabled=true`. That is 3 toggles, giving exactly the pre-feature config.
  3. If something is still wrong after step 2, the cause isn't USB mapping.
- **Note**: `-utboff` alone is **not** a full fallback now, because the SSDT is disabled: with USBToolBox off, nothing removes RHUB. Use step 2 instead.
- **Rationale**: The boot-args come from the README's argument list [R README 2026-12-20].

## R7 — Editing the skip-worktree `config.plist`

- **Decision**: Apply the same edits (the two `Kernel > Add` entries plus the `SSDT-USB-Reset` `ACPI > Add` change) to (a) the local real-SMBIOS `EFI/OC/config.plist` on disk, and (b) the committed placeholder version (`git show HEAD:EFI/OC/config.plist`). Stage (b) with `git hash-object -w` + `git update-index --cacheinfo` so the worktree file and its secrets are never staged.
- **Rationale**: `git ls-files -v` shows `S` (skip-worktree) [V 2026-12-20]. Memory `config-plist-skip-worktree` says real SMBIOS lives on disk only. One script applied to both copies guarantees identical `Kernel > Add` and `ACPI > Add` arrays (FR-010).
- **Check**: Diff the Kernel `Add` arrays of both copies; they must be equal. Run `git diff --cached` and confirm no serial, MLB, ROM or UUID values appear.

## R8 — `.gitignore`

- **Decision**: Add `USBToolBox/` under "Downloaded tools (local only)". (Clarification 2.)
