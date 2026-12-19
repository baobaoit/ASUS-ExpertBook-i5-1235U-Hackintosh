# AGENTS.md — knowledge base entry point

Machine: **ASUS ExpertBook B1402CBA** (Intel Core i5-1235U, Alder Lake-U)
Goal: build/learn OpenCore EFI, keeping verified machine knowledge in markdown.

This file is the **map**, not the encyclopedia. Details live in `knowledge/`.
Read this file first, then open only the linked topic file you need.

## Knowledge index

| Topic | File | Status | Last updated |
|---|---|---|---|
| Verified hardware inventory | [knowledge/hardware.md](knowledge/hardware.md) | Verified (Windows inventory) | 2026-12-14 |
| Compatibility & decisions | [knowledge/compatibility.md](knowledge/compatibility.md) | Dortania checked; Tahoe 26 + WhateverXe, CPUID Comet Lake spoof + ForbiddenItlwm Wi-Fi implemented 2026-12-19 (boots Base System; install pending) | 2026-12-19 |
| BIOS settings | [knowledge/bios.md](knowledge/bios.md) | User-reported settings; Secure Boot/Fast Boot/VT-d/HT disabled 2026-12-19; logged VT-d/HT off | 2026-12-19 |
| USB mapping | [knowledge/usb-mapping.md](knowledge/usb-mapping.md) | Windows plug tests done (4/4); USB-C SS + macOS map pending; kext choice answered 2026-12-19 | 2026-12-19 |
| ACPI SSDTs | [knowledge/acpi-ssdts.md](knowledge/acpi-ssdts.md) | DSDT dumped & verified 2026-12-15; 9 SSDTs built & merged into config.plist 2026-12-16, untested in macOS | 2026-12-16 |
| Kexts | [knowledge/kexts.md](knowledge/kexts.md) | 21 bundles / 25 Add entries installed & ocvalidate-clean 2026-12-18; ForbiddenItlwm AX201 Wi-Fi + VoodooI2C patched; untested in macOS | 2026-12-18 |
| OpenCore EFI & config.plist | [knowledge/opencore-efi.md](knowledge/opencore-efi.md) | Converted to OpenCore 1.0.8 RELEASE 2026-12-19 (ocvalidate exit 0; real SMBIOS local-only skip-worktree); boots to macOS Base System, install pending; CPUID Comet Lake + EBX[23:16]=0x80 (HT on), file logging Target=65, thread_invoke patch removed 2026-12-19 | 2026-12-19 |
| OpenCore 1.0.8 Reference Manual (Configuration.pdf as markdown, per section) | [knowledge/opencore-reference/README.md](knowledge/opencore-reference/README.md) | Reported (upstream docs, generated — read this instead of the PDF) | 2026-12-19 |

Planned topics (create a file only when work starts on them — see rule 3):
- `knowledge/install-log.md` — dated install attempts, what booted/failed
- `knowledge/troubleshooting.md` — symptom → cause → fix log

## How knowledge grows

1. **Find before you write.** Search the index + `knowledge/` for the topic.
   Update the existing file instead of creating a duplicate.
2. **One topic = one flat file** in `knowledge/`, kebab-case name
   (e.g. `bios.md`, `usb-mapping.md`). No deep nesting until there are
   ~15+ files; then subfolder by area and update this index.
3. **New topic:** copy [templates/note.md](templates/note.md) to
   `knowledge/<topic>.md`, fill it in, add **one row** to the index above,
   and bump that row's `Last updated` date.
4. **Mark every claim's confidence:**
   - `Verified` — checked on this machine (say how + date)
   - `Reported` — from a source (link it: Dortania, vendor, community EFI)
   - `Unknown` — not checked yet; add it to that file's "Unknowns" list
5. **Date your changes.** Append to the file's `log` section with
   `YYYY-MM-DD — what changed / how verified`. Never silently rewrite history.
6. **Never commit secrets:** SMBIOS serial / MLB / ROM / UUID, BitLocker
   recovery keys, passwords, Wi-Fi passwords. Keep them in a local
   password manager, not in this repo. Machine serial numbers also stay out.
7. **Keep `AGENTS.md` short.** If a detail matters, it belongs in a
   `knowledge/` file linked from the index — not pasted here.

## Current snapshot (details in hardware.md)

- CPU: i5-1235U Alder Lake-U (2P + 8E, 10C/12T) · RAM 16GB DDR4-3200
- GPU: Intel UHD Graphics `8086:4628` · Panel: Innolux N140HGA-EA1 eDP (CMN1468) 1920×1080/60Hz
- Storage: Micron 2400 512GB NVMe (GPT)
- Ethernet: Intel I219-V · Wi-Fi/BT: Intel AX201 · Audio: Realtek ALC256
- BIOS: B1402CBA.317 (2026-04-27, AMI)
- ⚠️ Dortania vanilla guide does **not** cover Alder Lake laptops and lists
  this iGPU as unsupported — see `knowledge/compatibility.md` before
  downloading any EFI or `config.plist`.
