# Compatibility & decisions

- Last updated: 2026-12-14
- Sources checked 2026-12-14: Dortania OpenCore Install Guide
  ([Prerequisites](https://dortania.github.io/OpenCore-Install-Guide/prerequisites.html),
  [Hardware Limitations](https://dortania.github.io/OpenCore-Install-Guide/macos-limits.html))
  and Dortania GPU Buyers Guide (Intel GPUs).

## Dortania vanilla guide: NOT covered

- Dortania laptop CPU support goes up to Ice Lake; Alder Lake is listed
  under "Newer CPUs: N/A" for vanilla kernels. There is **no Alder Lake
  laptop `config.plist` page** — do not force a Comet/Ice Lake laptop page
  onto this machine without adapting for Alder Lake (CPUID/topology/E-cores).
- GPU: Alder Lake UHD/Iris Xe (`4628` here) is Xe-based and listed as
  **unsupported in any macOS version** by the GPU Buyers Guide → vanilla
  macOS = VESA framebuffer only (no Metal acceleration, broken sleep).
- Intel AX201 Wi-Fi has no native Apple driver (3rd-party itlwm only,
  no AirDrop/Handoff). Intel SST audio: internal mic typically dead.
  Fingerprint/Windows Hello: unsupported.

## Prerequisites still to satisfy (Dortania steps 1–8)

- [ ] Time/patience; this is experimental — not a daily-driver guarantee
- [x] Hardware known → see [hardware.md](hardware.md)
- [ ] Back up Windows (BitLocker recovery key N/A — see BitLocker line below)
- [ ] USB stick: 16GB if creating installer on macOS; smaller OK from
      Windows (online installer only — needs Internet in macOS setup)
- [ ] Ethernet cable for I219-V (was disconnected at inventory)
- [x] BIOS: B1402CBA.317 confirmed latest on ASUS support 2026-12-14 (ASUS lists 317, 2026/09/16, above 316 — see log); record settings in future `bios.md`
- [x] BitLocker: **OFF on C:** — verified 2026-12-14 via elevated `manage-bde -status C:` (Conversion Status: Fully Decrypted, 0.0% encrypted, Protection Off, no key protectors). No recovery key to save; re-check if Windows ever enables Device Encryption.

## Experimental community path (Reported, NOT locally verified)

- 2026 community reports claim Metal acceleration on this exact model
  (i5-1235U / UHD 4628) via experimental `WhateverXe` on **macOS Tahoe**,
  e.g. `kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh`, listed in
  `daliansky/Hackintosh`. Similar WhateverXe builds exist for other
  Alder Lake-U laptops (46A8 Iris Xe variants).
- Treat as *Reported*: may differ by BIOS/panel/audio revision, and
  sleep usually broken. Copying someone else's EFI wholesale is against
  Dortania/r/Hackintosh practice — build/adapt, and generate your own SMBIOS.

## Decisions pending

| # | Decision | Options | Status |
|---|---|---|---|
| 1 | Path | Experimental Alder Lake build vs inventory-only vs stop | **Undecided** |
| 2 | Target macOS | Tahoe 26 (WhateverXe builds) vs Sequoia/Sonoma (VESA likely) | **Undecided** |
| 3 | Install media | Windows online installer vs macOS-made offline installer | **Undecided** |
| 4 | Disk plan | Separate SSD vs shrink Windows on Micron 2400 | **Undecided** |

## log

- 2026-12-14 — Created. Dortania prerequisites + hardware-limits pages read;
  GPU support checked; no EFI downloaded or built yet.
- 2026-12-14 — BIOS .317 confirmed latest on ASUS support page (317 dated
  2026/09/16 vs 316, 2026/06/23); installed BIOS matches. BitLocker status
  checked non-elevated: access denied, still Unknown — needs admin run.
- 2026-12-14 — BitLocker verified OFF on C: via elevated `manage-bde -status`
  (Fully Decrypted, Protection Off, no key protectors). Supersedes Unknown above.
