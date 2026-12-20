# Quickstart: Validate the USBToolBox addition

Run from the repo root (Git Bash).

## 1. Files (Story 1)

```bash
ls EFI/OC/Kexts | grep -c '\.kext$'            # expect 24
ls EFI/OC/Kexts | grep -E 'UTBDefault|dSYM'    # expect nothing
```

To check that both bundles are unchanged, compare hashes with the sources: `USBToolBox/UTBMap.kext` and `USBToolBox.kext` from `USBToolBox-1.2.0-RELEASE.zip`, unzipped to a temp dir.

## 2. Config (Story 1)

```bash
./OpenCore-1.0.8-RELEASE/Utilities/ocvalidate/ocvalidate.exe EFI/OC/config.plist   # expect exit 0
grep -n '<string>[^<]*\.kext</string>' EFI/OC/config.plist   # 28 lines; USBToolBox then UTBMap after VoodooI2CHID; ForbiddenItlwm last
grep -n -A1 XhciPortLimit EFI/OC/config.plist                 # <false/>
grep -n -B5 'SSDT-USB-Reset.aml' EFI/OC/config.plist          # FALLBACK comment, Enabled <false/>
ls EFI/OC/ACPI/SSDT-USB-Reset.aml                             # file still present
```

Parity: every `BundlePath` exists on disk, and every top-level `.kext` on disk is listed. See [contracts/kernel-add-entries.md](contracts/kernel-add-entries.md).

## 3. Git hygiene (FR-010, FR-012, SC-006)

```bash
git check-ignore USBToolBox/usb.json           # prints the path (ignored)
git diff --cached EFI/OC/config.plist          # only the two new <dict> entries + SSDT-USB-Reset Enabled/Comment
git show :EFI/OC/config.plist | grep -A1 -E 'SystemSerialNumber|MLB|SystemUUID'   # placeholder values only
```

## 4. Hardware (Story 2, owner)

Copy the repo `EFI/` to the USB stick yourself, boot macOS, then check:

| Check | Expected |
|---|---|
| USB 2 device in each of the 4 external ports | detected 4/4 |
| USB 3 device in the right USB-A port | SuperSpeed (5 Gb/s) |
| Webcam, Bluetooth | both work |
| `ioreg -p IOService -l -w0 \| grep -i "usb-port\|UsbConnector"` or Hackintool → USB | XHCI: 9 ports (HS01–HS07, SS01–SS02); TXHC: 1 (SS01); connector types as in [data-model.md](data-model.md) PortMap |

If something fails, use the fallback in [research.md](research.md) R6. First test with `-utbmapoff`. If that is still bad, or if you want to go back, do the full fallback: disable both kext entries and re-enable `SSDT-USB-Reset` (3 toggles). Don't use `-utboff` alone, because with the SSDT disabled, nothing would remove RHUB.

## 5. Knowledge base (Story 3)

```bash
python scripts/kb_lint.py      # expect pass
```
