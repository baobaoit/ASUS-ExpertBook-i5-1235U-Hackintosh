# Compatibility & decisions

Updated: 2026-12-23 · Status: path decided (experimental Tahoe 26 + WhateverXe); macOS shares the SSD with Windows

## Now
- Path: **experimental Alder Lake build, macOS Tahoe 26 + WhateverXe** [decided by user 2026-12-16]
- Dortania vanilla guide does NOT cover Alder Lake laptops; UHD `4628` is unsupported in vanilla macOS (VESA only) [R Dortania, checked 2026-12-14]
- iGPU: WhateverXe Alder Lake-U eDP backend, auto-selected by PCI ID — **no** `device-id` / `AAPL,ig-platform-id` spoof [R WhateverXe docs]
- CPU: CPUID spoofed to Comet Lake + hybrid topology handling → [config-plist](config-plist.md)
- Wi-Fi: ForbiddenItlwm native WCL (joins from Recovery, no HeliPort) → [kexts](kexts.md)
- Expected unsupported: internal mic (Intel SST), fingerprint; sleep usually broken (S0ix only)
- Disks: one macOS, on the internal Micron 2400 beside Windows (APFS 239 GB, `C:` 238 GB) [V 2026-12-23 `Get-Partition`]; the USB boot disk supplies only the EFI [R user 2026-12-23]
- Installer USB exists (Tahoe 26.6; method not recorded) [R user 2026-12-16]; BitLocker OFF on C: [V 2026-12-14 `manage-bde`]
- **Never use as reference:** `baobaoit` ExpertBook repo and `USB.OC.EFI-BACKUP` — both are the user's own OpCore Simplify (automation) output.
- Sources in order: OpenCore manual / Dortania → upstream kext READMEs → independent same-hardware repos (Reported only).
- OpCore Simplify **source** (local `OpCore-Simplify/`, `.git/info/exclude`, commit `14a09b8`) is a Reported cross-check of its rules, not of its output. 2026-12-20 diff: EFI matches or differs by recorded decision; its 2 gaps (SimpleHDA, BT NVRAM) were added → [kexts](kexts.md).

## Details
**Framebuffer (panel = eDP, see [hardware](hardware.md))**
- Core boot-args (upstream): `-allow3d -disablegfxfirmware`.
- DVMT: BIOS exposes no DVMT setting → 60 MB fallback in use: `-igfxdvmt` + `framebuffer-patch-enable=01000000`, `framebuffer-stolenmem=0000C003` at `PciRoot(0x0)/Pci(0x2,0x0)` [R upstream + same-model repo; need on this unit untested].
- Not MIPI-DSI: do not add `-wex-no-edp` or `-wex-tgl-edp-keep`.
- Brightness: `SSDT-PNLF` + `PNLF→XNLF` ([acpi-ssdts](acpi-ssdts.md)).
- Same-model fork flags (`-wex-d13-dc9-pwroff`, `-wex-s0-csb-resync`, …) are S0ix sleep work of a patched fork, not needed to light the panel.
- Display-name override: same-model repo uses product `0x14e5`; this unit is `0x1468` — don't copy blindly.
- WhateverXe needs macOS 26.7+ for acceleration; the 26.6 USB installs unaccelerated, update afterwards.

**Experimental path (Reported):** community builds claim Metal on this model via WhateverXe on Tahoe ([kohakutiger repo](https://github.com/kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh), listed in `daliansky/Hackintosh`). Build/adapt; never copy an EFI wholesale; generate own SMBIOS.

**Prerequisites:** hardware known ✓, USB stick ✓, BIOS latest ✓, BitLocker off ✓; still to do: Windows backup, Ethernet cable for I219-V.

## Decisions
- Path: experimental build vs inventory-only → experimental (2026-12-16).
- Target: Tahoe 26 + WhateverXe vs Sequoia/Sonoma VESA → Tahoe (2026-12-16).
- AMFI kept enabled via AMFIAnchor; no `amfi=0x80` / `AMFIPass` (2026-12-18).
- CPUID: Ice Lake `0x000706E5` → Comet Lake `0x000A0655` to match independent Alder Lake / i5-1235U repos (2026-12-19). Ice Lake may be revisited for S0ix.
- Wi-Fi: laobamac AirportItlwm 2.4.0 → ForbiddenItlwm (user had booted Recovery with it) (2026-12-18).

## Open
- [ ] Back up Windows; get an Ethernet cable.

## Log
- 2026-12-23 — Disk plan resolved: macOS and Windows share the Micron 2400.
- 2026-12-20 — Cross-checked EFI against OpCore Simplify source rules (see kexts/config-plist/acpi-ssdts).
- 2026-12-20 — Restructured to token-lean layout; never-use-as-reference rule moved here from HANDOFF.md.
- 2026-12-19 — CPUID switched to Comet Lake per user.
- 2026-12-18 — Tahoe 26 + WhateverXe 0.9.0 implemented in `EFI/OC/` (details in config-plist.md, kexts.md).
- 2026-12-16 — Decisions #1/#2 by user; installer USB reported.
- 2026-12-14 — Created from Dortania pages; BIOS latest + BitLocker off verified; framebuffer decision recorded.
