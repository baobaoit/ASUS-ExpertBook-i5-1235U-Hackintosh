# Compatibility & decisions

- Last updated: 2026-12-19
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
- Intel AX201 Wi-Fi has no Apple-shipped driver. Upstream `itlwm` is
  Ethernet-style and needs HeliPort (can't run from the Installer screen,
  no AirDrop/Handoff). For Sequoia/Tahoe, native WCL forks such as
  `ForbiddenItlwm` (based on laobamac's `AirportItlwm`) integrate with
  Apple's native Wi-Fi stack (no HeliPort) so Wi-Fi can be joined from
  Recovery/Installer. This build now uses `ForbiddenItlwm.kext`
  0.8.0-alpha.1 Tahoe — user reports previously booting Recovery-mode
  installer macOS with it (Reported; untested with this EFI — see
  [kexts.md](kexts.md)). Intel SST audio: internal mic typically dead.
  Fingerprint/Windows Hello: unsupported.

## Prerequisites still to satisfy (Dortania steps 1–8)

- [ ] Time/patience; this is experimental — not a daily-driver guarantee
- [x] Hardware known → see [hardware.md](hardware.md)
- [ ] Back up Windows (BitLocker recovery key N/A — see BitLocker line below)
- [x] USB stick: installer USB already prepared (user-reported
      2026-12-16; creation method/size not recorded). Original sizing
      guidance: 16GB if creating installer on macOS; smaller OK from
      Windows (online installer only — needs Internet in macOS setup)
- [ ] Ethernet cable for I219-V (was disconnected at inventory)
- [x] BIOS: B1402CBA.317 confirmed latest on ASUS support 2026-12-14 (ASUS lists 317, 2026/09/16, above 316 — see log); record settings in future `bios.md`
- [x] BitLocker: **OFF on C:** — verified 2026-12-14 via elevated `manage-bde -status C:` (Conversion Status: Fully Decrypted, 0.0% encrypted, Protection Off, no key protectors). No recovery key to save; re-check if Windows ever enables Device Encryption.

## Experimental community path (Reported, NOT locally verified)

- 2026 community reports claim Metal acceleration on this exact model
  (i5-1235U / UHD 4628) via experimental `WhateverXe` on **macOS Tahoe**,
  e.g. [kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh](https://github.com/kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh),
  listed in `daliansky/Hackintosh`. Similar WhateverXe builds exist for other
  Alder Lake-U laptops (46A8 Iris Xe variants).
- Treat as *Reported*: may differ by BIOS/panel/audio revision, and
  sleep usually broken. Copying someone else's EFI wholesale is against
  Dortania/r/Hackintosh practice — build/adapt, and generate your own SMBIOS.

### Framebuffer decision (panel now known — 2026-12-14)

Panel is **Innolux N140HGA-EA1, eDP** (Verified EDID in hardware.md;
eDP 2-lane connector Reported from panel spec and the same-model repo
above, which lists this exact panel as its internal eDP display).
Consequences, for the experimental path chosen in Decision #1/#2
(2026-12-16):

- **Use the WhateverXe Alder Lake-U eDP backend for `4628`, automatic
  selection.** Upstream WhateverXe lists `4628` (Alder Lake-H/P/U) as an
  implemented backend selected by physical PCI ID — no `device-id` or
  `AAPL,ig-platform-id` spoof normally needed, and obsolete Ice Lake /
  other-GPU spoofs must be removed if a borrowed config carries them
  ([device-selection.md](https://github.com/b00t0x/WhateverXe/blob/main/docs/device-selection.md)).
  The same-model repo's `config.plist` likewise has **no** device-id /
  ig-platform-id for `Pci(0x2,0x0)` (Reported).
- **Not MIPI-DSI.** WhateverXe's experimental MIPI path is limited to
  specific tested GPD/Chuwi panels; an Alder Lake-U laptop panel like
  this one is eDP. Do not add `-wex-no-edp` (panel-absent case) or
  `-wex-tgl-edp-keep` (Tiger Lake case) ([WhateverXe README](https://github.com/b00t0x/WhateverXe)).
- **Core boot-args (upstream):** `-allow3d -disablegfxfirmware`.
  DVMT: prefer BIOS DVMT Pre-Allocated **96 MB** if this BIOS exposes it
  (Unknown — check when `bios.md` is created). Fallback if DVMT is fixed
  at 60 MB: also `-igfxdvmt` + `framebuffer-patch-enable = 01000000` and
  `framebuffer-stolenmem = 0000C003` at `PciRoot(0x0)/Pci(0x2,0x0)` —
  upstream-documented, and exactly the pair in the same-model repo's
  config (Reported; not yet verified needed on *this* unit).
- **Brightness:** internal eDP brightness needs `SSDT-PNLF` (upstream;
  same-model repo uses `SSDT-PNLF.aml` + `PNLF→XNLF` rename, Reported).
- **Fork-specific, not basic framebuffer:** the same-model repo's
  `-wex-d13-dc9-pwroff` / `-wex-s0-csb-resync` etc. belong to its patched
  WhateverXe fork for S0ix sleep on "Display 13" — treat as Reported
  sleep-work, not a requirement just to light the panel.
- **Display-name override caution:** macOS may show this panel as
  "Unknown". The same-model repo ships an override for
  `DisplayVendorID-dae` / `DisplayProductID-14e5`, but this unit's EDID
  product is `0x1468` — do **not** copy that override blindly; confirm
  the product ID macOS actually reports on this unit first.
- If the vanilla/VESA path is chosen instead, the panel changes
  nothing: `4628` stays unaccelerated, GOP/VESA gives native
  1920×1080, and older-laptop Intel framebuffer patches don't apply.

## Decisions pending

| # | Decision | Options | Status |
|---|---|---|---|
| 1 | Path | Experimental Alder Lake build vs inventory-only vs stop | **Decided 2026-12-16 — experimental Alder Lake build** |
| 2 | Target macOS | Tahoe 26 (WhateverXe builds) vs Sequoia/Sonoma (VESA likely) | **Decided 2026-12-16 — Tahoe 26 + WhateverXe** |
| 3 | Install media | Windows online installer vs macOS-made offline installer | **Installer USB already exists (user-reported 2026-12-16); creation method not recorded** |
| 4 | Disk plan | Separate SSD vs shrink Windows on Micron 2400 | **Undecided** |

## log

- 2026-12-14 — Created. Dortania prerequisites + hardware-limits pages read;
  GPU support checked; no EFI downloaded or built yet.
- 2026-12-14 — BIOS .317 confirmed latest on ASUS support page (317 dated
  2026/09/16 vs 316, 2026/06/23); installed BIOS matches. BitLocker status
  checked non-elevated: access denied, still Unknown — needs admin run.
- 2026-12-14 — BitLocker verified OFF on C: via elevated `manage-bde -status`
  (Fully Decrypted, Protection Off, no key protectors). Supersedes Unknown above.
- 2026-12-14 — Panel verified Innolux N140HGA-EA1 eDP (see hardware.md log
  for EDID evidence). Framebuffer decision recorded above under
  "Experimental community path": WhateverXe Alder Lake-U `4628` eDP
  backend, automatic selection, no device-id/ig-platform-id spoof;
  DVMT 96 MB preferred / 60 MB stolenmem fallback still to confirm
  against this unit's BIOS. Overall path/target decisions below remain
  undecided.
- 2026-12-16 — Decisions #1/#2 decided by user: experimental Alder Lake
  build on Tahoe 26 with WhateverXe (not vanilla/VESA). Consequences:
  target Tahoe 26 kexts/builds, core boot-args `-allow3d
  -disablegfxfirmware`, `ProvideCurrentCpuInfo` for Alder Lake hybrid
  topology, no `device-id`/`AAPL,ig-platform-id` spoof for `4628`.
  DVMT 60 MB stolenmem fallback (`-igfxdvmt` +
  `framebuffer-stolenmem=0000C003`) only if needed on this unit.
  Decisions #3 (install media) and #4 (disk plan) remain undecided.
- 2026-12-16 — User reported an installer USB already exists, so
  Decision #3 is superseded (creation method/size not recorded) and
  the USB-stick prerequisite is satisfied. Current focus is building
  the OpenCore EFI only (kexts + remaining config sections); the
  disk plan (#4) stays undecided and is deferred to the actual
  install step.
- 2026-12-18 — Experimental Tahoe 26 + WhateverXe 0.9.0 path implemented
  in `EFI/OC/` per user decisions: **AMFI kept enabled** with
  AMFIAnchor 0.1.2 + codeless `AMFIAnchorInjector.kext` (no old
  `amfi=0x80`/`ipc_control_port_options=0`/`AMFIPass`); no WhateverGreen.
  Boot-args baseline `-v keepsyms=1 -allow3d -disablegfxfirmware
  -igfxdvmt` (no `debug=0x100`, so macOS can auto-restart after panic);
  `csr-active-config=03080000`; DVMT 60 MB fallback properties
  (`framebuffer-patch-enable=01000000`, `framebuffer-stolenmem=0000C003`)
  set from first boot — needs-unit-verification; audio layout-id 41 at
  `PciRoot(0x0)/Pci(0x1F,0x3)`; `MacBookPro16,2` with `UpdateSMBIOSMode=Custom`
  + `CustomSMBIOSGuid=true`; local-only generated SMBIOS (committed config
  keeps placeholders; checkcoverage requirement waived by user 2026-12-18).
  Kernel/Booter/Misc/UEFI values and kext set are in
  [opencore-efi.md](opencore-efi.md) / [kexts.md](kexts.md). Touchpad:
  stock VoodooI2C 2.9.1 + minimal Info.plist Alder Lake PCI-ID patch
  (`8086:51C5`) + VoodooGPIO/VoodooI2CHID (Reported, untested; Movesxml
  fork held as fallback). Stock `itlwm` 2.3.0 deferred (no Tahoe release;
  Ethernet I219-V used for install; HeliPort needed if enabled later).
  BIOS Secure Boot must be disabled for unsigned OpenCore; OpenCore
  `SecureBootModel=Disabled`. `ocvalidate` 1.0.8 exit 0; nothing booted
  yet — experimental status unchanged.
- 2026-12-18 — User required (a) CPUID spoof to the 10th-gen CPU used by
  `MacBookPro16,2` and (b) a native macOS Wi-Fi kext from laobamac so
  Wi-Fi can be joined in the Installer screen without HeliPort. Applied:
  `Kernel > Emulate > Cpuid1Data=e5060700000000000000000000000000`,
  `Cpuid1Mask=ffffffff000000000000000000000000` (EAX-only spoof to Ice
  Lake `0x000706E5`, same as same-model Reported config); added
  `AirportItlwm.kext` 2.4.0 from `laobamac/itlwm` `v2.4.0-alpha` Tahoe
  release (native WCL, AX201 `8086:51F0` match, `MinKernel=25.0.0`,
  `MaxKernel=25.99.99`, no boot-args). Old stock `itlwm` 2.3.0/HeliPort
  remains excluded as fallback; `DisableIoMapper=true` retained. Pending
  first-boot test (Installer Wi-Fi join, CPUID spoof stability). See
  [kexts.md](kexts.md) / [opencore-efi.md](opencore-efi.md).
- 2026-12-18 — User reported previously booting Recovery-mode installer
  macOS with `ForbiddenItlwm.kext`; switched Wi-Fi kext from laobamac
  AirportItlwm 2.4.0 to `retropineaple/ForbiddenItlwm` 0.8.0-alpha.1
  Tahoe build (asset SHA256 `fa90e0cdf6266542ab7fe9f0f29167481305776c9206bb3276b7736741f14d10`,
  AX201 `8086:51F0` in Info.plist, x86_64) at `EFI/OC/Kexts/` and
  `Kernel > Add` #2 (`MinKernel=25.0.0`, `MaxKernel=25.99.99`).
  AirportItlwm removed from EFI (staged local fallback only). Wi-Fi-only
  config: no `BTLEAdvFixup`/`-btleadv`, `IntelBTPatcher` kept enabled; no
  boot-arg or `DisableIoMapper=true` change; CPUID Ice Lake spoof
  unchanged. `ocvalidate` 1.0.8 exit 0 / parity 25/25 + 21/21 verified;
  still untested with this EFI.
- 2026-12-18 — Linked the same-model reference repo URL explicitly in
  the community-path section and recorded it in [hardware.md](hardware.md)
  instead of `AGENTS.md`; no change to compatibility findings.
- 2026-12-19 — Compared current EFI with the known-good backup
  (`USB.OC.EFI-BACKUP\EFI`, previously booted to Recovery/Installer) and
  other Alder Lake / i5-1235U repos (baobaoit ExpertBook, jigyanshu
  X1504ZA, SchmockLord base; all use Comet Lake `0x000A0655`). User chose
  Comet Lake: switched `Kernel > Emulate > Cpuid1Data=55060a00000000000000000000000000`
  (`Cpuid1Mask=ffffffff000000000000000000000000` unchanged, EAX-only).
  Ice Lake `0x000706E5` recorded above as the prior experiment; may be
  revisited for S0ix/deep idle after install. `ocvalidate` 1.0.8 exit 0.
