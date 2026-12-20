# Data Model: USBToolBox kexts in the EFI

## Entities

### KextBundle (on disk, `EFI/OC/Kexts/`)

| Bundle | Source | Executable | Identifier | Depends on |
|---|---|---|---|---|
| `USBToolBox.kext` | `USBToolBox-1.2.0-RELEASE.zip` (unchanged) | `Contents/MacOS/USBToolBox` | `com.dhinakg.USBToolBox.kext` 1.2.0 | Apple `AppleUSBHostMergeProperties`, `IOPCIFamily` |
| `UTBMap.kext` | `USBToolBox/UTBMap.kext` (unchanged) | none (codeless) | `com.dhinakg.USBToolBox.map` 1.1 | `com.dhinakg.USBToolBox.kext` ≥ 1.0.0 |

**Validation**: Each bundle must match its source byte for byte (hash compare). No other files from the zip may be in `EFI/`.

### KernelAddEntry (`config.plist` → `Kernel > Add[]`)

Fields: `Arch`, `BundlePath`, `Comment`, `Enabled`, `ExecutablePath`, `MaxKernel`, `MinKernel`, `PlistPath`. Values are in [contracts/kernel-add-entries.md](contracts/kernel-add-entries.md).

**Rules**:
- Index of `USBToolBox.kext` < index of `UTBMap.kext`.
- `ForbiddenItlwm.kext` stays the last index.
- The 26 existing entries keep their relative order and their values.
- Entries and bundles are in 1:1 parity.

### AcpiAddEntry `SSDT-USB-Reset.aml` (`config.plist` → `ACPI > Add[]`)

| Field | Before | After |
|---|---|---|
| `Enabled` | `true` | `false` |
| `Comment` | `SSDT to disable USB RHUB/HUBN/URTH and rename devices` | `FALLBACK for USBToolBox: disabled while USBToolBox+UTBMap are enabled; re-enable if they are disabled` |
| `Path` | unchanged | unchanged (file stays on disk) |

**Rule**: Exactly one RHUB mechanism is active, either (USBToolBox + UTBMap) or SSDT-USB-Reset.

### PortMap (inside `UTBMap.kext` Info.plist; read-only here)

| Controller (IONameMatch) | port-count | Ports (`port` → `UsbConnector`) |
|---|---|---|
| `XHCI` (8086:51ED) | 14 | 1→3, 2→255, 5→9, 6→9, 7→255, 8→0, 10→255, 13→3, 14→9 |
| `TXHC` (8086:461E) | 2 | 2→9 |

USBToolBox renames ports sequentially (HS01–HS07, SS01–SS02), so plist names ≠ ACPI names; the `port` number is what counts. Map to physical ports: `knowledge/usb-mapping.md`.

## State transitions

```text
SSDT-only (current)  --add bundles + 2 entries, SSDT Enabled=false-->  Map active
Map active           --boot-arg -utbmapoff-->                         Driver removes RHUB, no map (≈ SSDT-only; test)
Map active           --2 kext entries off + SSDT on (3 toggles)-->     SSDT-only (full fallback)
```
`-utboff` alone with the SSDT disabled gives "no RHUB removal at all". This is not a supported state.
