# Contract: EFI entries

## `Kernel > Add`: change entry 12, `CpuTopologyRebuild.kext`

| Key | Value |
|---|---|
| Comment | `Disabled: its default mode turns IntelHybridCores scheduling off. Re-enable only if IntelHybridCores is disabled` |
| Enabled | `false` |

## `Kernel > Add`: new entry 13, directly after it

| Key | Value |
|---|---|
| Arch | `x86_64` |
| BundlePath | `IntelHybridCores.kext` |
| Comment | `IntelHybridCores 0.5.1 - P/E core scheduling and labels; not with CpuTopologyRebuild enabled` |
| Enabled | `true` |
| ExecutablePath | `Contents/MacOS/IntelHybridCores` |
| MinKernel | `25.0.0` |
| MaxKernel | `25.99.99` |
| PlistPath | `Contents/Info.plist` |

The bundle comes unmodified from the release zip whose SHA-256 is in [research R10](../research.md).

## Invariants

- Exactly one of the two entries is enabled.
- Totals: kexts 25 -> 26 bundles; `Kernel > Add` 29 -> 30 entries; enabled stays 28.
- `Lilu.kext` stays first and `ForbiddenItlwm.kext` stays last.
- Nothing else in `config.plist` changes: boot-args, `Emulate`, quirks, the "force HT" patch and `ProcessorType` stay as they are.
- The local config and the committed placeholder config get the same edit. They still differ only in the four SMBIOS secrets, and `config.plist` ends as skip-worktree (`S`).
- `ocvalidate` 1.0.8 exits 0 for both, and every entry exists on disk.

## One start without the feature: `hcoff.nsh`

Source `tools/hybrid-cores/hcoff.nsh`, copied to the root of the USB EFI partition. It is started from the picker's "UEFI Shell" entry.

- It sets `7C436110-AB2A-4BBB-A880-FE41995C9F82:boot-args` to the config's `boot-args` plus ` -hcoff`, shows the result, and exits to the picker.
- It writes nothing else, and it contains no secret.
- Its text must equal the config value plus ` -hcoff`. Update it whenever `boot-args` changes.
- The next normal start uses the config value again.

## Rollback

`CpuTopologyRebuild.kext` -> `Enabled=true`, `IntelHybridCores.kext` -> `Enabled=false`. No file has to be removed.
