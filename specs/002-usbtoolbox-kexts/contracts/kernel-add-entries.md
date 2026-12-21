# Contract: `Kernel > Add` entries for USBToolBox

Insert these two entries **after** the `VoodooI2CHID.kext` entry and **before** the `IntelBluetoothFirmware.kext` entry, in this order. Use the same tab indentation as the neighbouring entries.

```xml
<dict>
	<key>Arch</key>
	<string>Any</string>
	<key>BundlePath</key>
	<string>USBToolBox.kext</string>
	<key>Comment</key>
	<string>USBToolBox 1.2.0 - USB map driver (required by UTBMap; Tahoe support WIP)</string>
	<key>Enabled</key>
	<true/>
	<key>ExecutablePath</key>
	<string>Contents/MacOS/USBToolBox</string>
	<key>MaxKernel</key>
	<string></string>
	<key>MinKernel</key>
	<string></string>
	<key>PlistPath</key>
	<string>Contents/Info.plist</string>
</dict>
<dict>
	<key>Arch</key>
	<string>Any</string>
	<key>BundlePath</key>
	<string>UTBMap.kext</string>
	<key>Comment</key>
	<string>UTBMap - codeless USB port map (XHCI 9 ports + TXHC 1), after USBToolBox</string>
	<key>Enabled</key>
	<true/>
	<key>ExecutablePath</key>
	<string></string>
	<key>MaxKernel</key>
	<string></string>
	<key>MinKernel</key>
	<string></string>
	<key>PlistPath</key>
	<string>Contents/Info.plist</string>
</dict>
```

## `ACPI > Add` change

In the existing `SSDT-USB-Reset.aml` entry, change only these two values:

```xml
<key>Comment</key>
<string>FALLBACK for USBToolBox: disabled while USBToolBox+UTBMap are enabled; re-enable if they are disabled</string>
<key>Enabled</key>
<false/>
```

## Fallback (3 toggles)

`USBToolBox.kext` → `<false/>`, `UTBMap.kext` → `<false/>`, `SSDT-USB-Reset.aml` → `<true/>`.

## Invariants

- The resulting `Kernel > Add` has 28 entries. `USBToolBox` is at #22, `UTBMap` at #23 and `ForbiddenItlwm` at #28.
- 8 of 9 `ACPI > Add` entries are enabled; `SSDT-USB-Reset.aml` is present but disabled.
- No other key in `config.plist` changes. In particular `Kernel > Quirks > XhciPortLimit` stays `false`, and `PlatformInfo` is untouched.
- The committed copy and the local real-SMBIOS copy get identical `Kernel > Add` and `ACPI > Add` arrays.
