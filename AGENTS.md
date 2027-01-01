# AGENTS.md

ASUS ExpertBook B1402CBA (i5-1235U Alder Lake-U). Goal: OpenCore EFI for macOS Tahoe.

## Rules
- Lookup: Index -> topic `## Now` -> `## Details` -> one reference section -> web. Don't re-research `[V]` facts.
- After any EFI/config/kext/SSDT/BIOS change or troubleshooting: update the owning topic before saying done.
- Every edit: delete superseded facts, resolved `## Open` items, logs past 10. Git is the archive.
- Disk wins: if a topic disagrees with `EFI/`, fix the topic.
- One owner per fact; link, don't copy. New topic: copy `templates/note.md`, add an Index line.
- Budgets: topic <=150 lines/8 KB, `## Now` <=25 lines; split when over. Run `python scripts/kb_lint.py`.
- Tags: `[V date how]` verified here, `[R source]` reported, `[?]` unknown.
- Never write secrets: SMBIOS serial/MLB/ROM/UUID, recovery keys, passwords, machine serials.
- On macOS never write to, or mount writable, any EFI partition (internal SSD or USB): FAT corruption. `readOnly` mount only; the user copies, or use Windows.
- Never use as reference: `baobaoit` repo, `USB.OC.EFI-BACKUP`.

## Index
- [hardware](knowledge/hardware.md) - components, PCI IDs, panel, ports
- [bios](knowledge/bios.md) - BIOS settings
- [compatibility](knowledge/compatibility.md) - path, macOS target, sources
- [config-plist](knowledge/config-plist.md) - values and why
- [opencore-efi](knowledge/opencore-efi.md) - EFI layout, validate, logging, secrets
- [kexts](knowledge/kexts.md) - kext set, load order, patches
- [acpi-ssdts](knowledge/acpi-ssdts.md) - SSDTs, renames, DSDT facts
- [display-scaling](knowledge/display-scaling.md) - Skalea, 1.125x
- [xegfx](knowledge/xegfx.md) - GPU driver, signing
- [usb-mapping](knowledge/usb-mapping.md) - ports, map plan
- [sleep-s0ix](knowledge/sleep-s0ix.md) - sleep disabled, why
- [battery-charge-limit](knowledge/battery-charge-limit.md) - 80/100 %
- [troubleshooting](knowledge/troubleshooting.md) - symptom, cause, fix
- [OpenCore 1.0.8 manual](knowledge/opencore-reference/README.md) - read one section only
