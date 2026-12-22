# Contract: EFI entries

## `ACPI > Add`, last item

| Key | Value |
|---|---|
| Comment | `Battery charge limit methods for BBAsusChargeLimit.kext` |
| Enabled | `true` |
| Path | `SSDT-CHGLIMIT.aml` |

## `Kernel > Add`, directly after `UTBMap.kext`

| Key | Value |
|---|---|
| Arch | `x86_64` |
| BundlePath | `BBAsusChargeLimit.kext` |
| Comment | `Battery charge limit 80/100; do not load with AsusSMC` |
| Enabled | `true` |
| ExecutablePath | `Contents/MacOS/BBAsusChargeLimit` |
| MinKernel | `25.0.0` |
| MaxKernel | `25.99.99` |
| PlistPath | `Contents/Info.plist` |

## Invariants

- Totals: ACPI 9 -> 10 files (8 -> 9 enabled); kexts 24 -> 25 bundles; `Kernel > Add` 28 -> 29 entries (27 -> 28 enabled).
- `ForbiddenItlwm.kext` stays last. No AsusSMC entry exists.
- Nothing else in `config.plist` changes.
- The local config and the committed placeholder config get the same edit. They still differ only in the four SMBIOS secrets, and `config.plist` ends as skip-worktree (`S`).
- `ocvalidate` 1.0.8 exits 0 for both.

Turn off: set both entries to `Enabled=false`, after setting the limit to 100.
