# Kexts — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-18
- Status: In progress — 20 top-level kext bundles copied into
  `EFI/OC/Kexts/` and 24 `Kernel > Add` entries enabled; verified on disk
  + `ocvalidate` 1.0.8 exit 0 on 2026-12-18; nothing booted in macOS yet

## Summary

Experimental **macOS Tahoe 26 + WhateverXe 0.9.0** kext set (AMD/Intel
vanilla Dortania guide has no Alder Lake laptop page; Alder Lake is
adapted from the Ice Lake baseline — see
[compatibility.md](compatibility.md)). All bundles were downloaded from
official upstream releases on 2026-12-18 (archive SHA256 recorded below)
and copied from the local staging folder into `EFI/OC/Kexts/`; only
`WhateverXe`, `AMFIAnchor` + its codeless injector, `CpuTopologyRebuild`
and the reported touchpad PCI-ID patch are non-stock choices. Every
enabled `Kernel > Add` entry has an existing bundle, Info.plist and (where
listed) executable; 20 top-level bundles = 20 top-level references, plus
4 enabled nested plugins (`VoodooPS2Keyboard`, `VoodooI2CServices`,
`VoodooGPIO`, `VoodooInput`) = **24 entries**.

## Load order (`Kernel > Add`, all Enabled, `Arch=Any`, `PlistPath=Contents/Info.plist`)

`MinKernel`/`MaxKernel` empty unless shown. `Contents/MacOS/...` is the
`ExecutablePath` unless shown.

| # | BundlePath | Version | MinKernel | MaxKernel | Notes |
|---:|---|---|---|---|---|
| 1 | `Lilu.kext` | 1.7.2 | — | — | Required by AppleALC, WhateverXe, VirtualSMC, RestrictEvents, AMFIAnchor (1.7.2+) |
| 2 | `AMFIAnchor.kext` | 0.1.2 | `20.0.0` | `25.99.99` | Lilu plugin; kept AMFI enabled (no old `amfi=0x80`/AMFIPass); upstream table order Lilu → AMFIAnchor → injector |
| 3 | `AMFIAnchorInjector.kext` | 1.0.0 | `20.0.0` | `25.99.99` | Codeless anchor; `ExecutablePath=""`, `CFBundleIdentifier=org.b00t0x.AMFIAnchorInjector`, depends `org.b00t0x.AMFIAnchor 0.1.0`; from upstream source archive `AMFIAnchor-src-0.1.2` |
| 4 | `VirtualSMC.kext` | 1.3.8 | — | — | SMC emulator |
| 5 | `SMCBatteryManager.kext` | 1.3.8 | — | — | Battery status (real EC path; ECEnabler for >8-bit fields) |
| 6 | `SMCProcessor.kext` | 1.3.8 | — | — | CPU temperature sensors |
| 7 | `WhateverXe.kext` | 0.9.0 | `20.0.0` | — | Intel UHD `4628` backend auto-selected; **never load WhateverGreen with it**; requires post-install `WhateverXe-Graphics-0.4.6.pkg` inside macOS |
| 8 | `AppleALC.kext` | 1.9.8 | — | — | ALC256; layout-id `41` (`29000000`) set in `DeviceProperties` at `PciRoot(0x0)/Pci(0x1F,0x3)` |
| 9 | `ECEnabler.kext` | 1.0.6 | — | — | Allows >8-bit EC fields for battery |
| 10 | `BrightnessKeys.kext` | 1.0.3 | — | — | Brightness hotkeys; requires `SSDT-PNLF` |
| 11 | `RestrictEvents.kext` | 1.1.6 | — | — | Restricts macOS update/CPU-name quirks |
| 12 | `NVMeFix.kext` | 1.1.3 | `18.0.0` | — | NVMe power management (Micron 2400) |
| 13 | `CpuTopologyRebuild.kext` | 2.0.2 | — | — | Alder Lake 2P+8E topology; pairs with `ProvideCurrentCpuInfo=true` |
| 14 | `IntelMausi.kext` | 1.0.8 | — | — | I219-V Ethernet (install network) |
| 15 | `VoodooPS2Controller.kext` | 2.3.7 | — | — | PS/2 keyboard base; only Keyboard plugin enabled, Mouse/Trackpad skipped (trackpad is I2C-HID) |
| 16 | `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Keyboard.kext` | 2.3.7 | — | — | Internal PS/2 keyboard; depends PS2Controller 2.3.7 |
| 17 | `VoodooI2C.kext/Contents/PlugIns/VoodooI2CServices.kext` | 1.0 | — | — | Must load before `VoodooGPIO`/`VoodooI2C` |
| 18 | `VoodooI2C.kext/Contents/PlugIns/VoodooGPIO.kext` | 1.1 | — | — | `VoodooGPIOTigerLakeLP` matches DSDT `GPI0` `_HID="INTC1055"` |
| 19 | `VoodooI2C.kext` | 2.9.1 | — | — | Controller driver; **Info.plist patched** for Alder Lake PCI ID (below) |
| 20 | `VoodooI2C.kext/Contents/PlugIns/VoodooInput.kext` | 1.1.6 | — | — | Multitouch engine; only one VoodooInput copy enabled (PS/2 bundle's copy is left unloaded) |
| 21 | `VoodooI2CHID.kext` | 1.0 | — | — | I2C-HID touchpad `ACPI\ASUF1300` (`PNP0C50`) on I2C `8086:51C5` |
| 22 | `IntelBluetoothFirmware.kext` | 2.4.0 | — | — | AX201 firmware |
| 23 | `IntelBTPatcher.kext` | 2.4.0 | — | — | Intel Bluetooth patch |
| 24 | `BlueToolFixup.kext` | 2.7.2 | `21.0.0` | — | Bluetooth stack fixes (Monterey+); replaces old `IntelBluetoothInjector` |

Exact MinKernel/MaxKernel/Executable values live in `EFI/OC/config.plist`.
Verified 2026-12-18 — every enabled entry's bundle, Info.plist and
executable exist under `EFI/OC/Kexts/`, and each `CFBundleExecutable`
matches the configured executable name (`verify_efi.py` in local temp);
`ocvalidate` 1.0.8 exit 0.

## Upstream archives (downloaded 2026-12-18, local staging only — not in repo)

| Archive | SHA256 |
|---|---|
| `Lilu-1.7.2-RELEASE.zip` | `53967d7dcfaab01023a33df2e969a89522f13d6654a6a56ac4711b62dabf3ab8` |
| `VirtualSMC-1.3.8-RELEASE.zip` | `2e29a8aaf91b4eb0bcdf5913ed17e70f5cf76531122acd4132eff7813a54de8b` |
| `WhateverXe-0.9.0-RELEASE.zip` | `cd360df8065b0a4a2ee360885f3b4eff20736e8a9a4dccc229e9bafc14c33e28` (matches upstream `WhateverXe-SHA256SUMS`) |
| `AMFIAnchor-0.1.2-Release.zip` | `7c4f416bf97e599cf9fe85347ad55a3c454e0eb9944a439a1b04ad16e8beb8bd` |
| `AMFIAnchor-src-0.1.2.zip` | `278d5c891e0c92874135f3ad6996ba5b2f62522dd21de256e6ae0128f9908235` (source for `Injectors/AMFIAnchorInjector.kext`) |
| `AppleALC-1.9.8-RELEASE.zip` | `d4d36cd2da7863cf7cbfcb0892d45c08457f4f4ddd065a073dd010e46bd63bcb` |
| `ECEnabler-1.0.6-RELEASE.zip` | `e21149519856308c6c4c06e0917aef9e3423ff3e23b6ea77989099f4f2cf0f0a` |
| `BrightnessKeys-1.0.3-RELEASE.zip` | `c9a80f6275e39c18886087a70ba0fe615ce45f83b7afa254b74335f7a92b8544` |
| `RestrictEvents-1.1.6-RELEASE.zip` | `98170dfae195ddd28b5d95e3f040125a13ca783bcb9bd1e5b8c588e217b14ee6` |
| `NVMeFix-1.1.3-RELEASE.zip` | `e1d5657ab7ac31f69771708f7b80bf218ab9aa0b8e4c4fe6ff943983037e3dfb` |
| `CpuTopologyRebuild-2.0.2-RELEASE.zip` | `c25d07464d2c9adf120dbf13a50321ff1bdb273290a5e82235eef4740db7b911` |
| `IntelMausi-1.0.8-RELEASE.zip` | `cc02ea7e972ead536a51e5f6725e79f121026dbf36a766e97044ef2483fd29bc` |
| `VoodooPS2Controller-2.3.7-RELEASE.zip` | `d5483298736ba4b3b82c7203d9a46968c668fb7af732b8b22c2096deb0acf83f` |
| `VoodooI2C-2.9.1-RELEASE.zip` | `368e5eb60794583c340764813bd7e8244e94d3d3c06ea5b67034addd539487f4` |
| `IntelBluetooth-v2.4.0.zip` | `78418daa11f620012fc53ba68cbd643c2642a45f2f96c594fd01aaf2bc68fe2b` |
| `BrcmPatchRAM-2.7.2-RELEASE.zip` | `e1c1c55347526d031a8ae2fdd1f52efa3019161e497fb38e1cfa809752f8af21` |
| `itlwm_v2.3.0_stable.kext.zip` | `31ed2e5b4bca92645bfab0a397a1f50212c72a04ea15591c061fe74233e4f82b` (staged, **not** copied into `EFI/OC/Kexts/`) |
| `WhateverXe-Graphics-0.4.6.pkg` | `70d5045937c3d34dabf6c5b7faf001bec904f6c64b6c1d4d0d350bea62200933` (macOS userspace install, not EFI) |

Sources: official upstream release assets from `acidanthera` (Lilu,
VirtualSMC, AppleALC, BrightnessKeys, RestrictEvents, NVMeFix, IntelMausi,
VoodooPS2, BrcmPatchRAM), `b00t0x` (WhateverXe, AMFIAnchor,
CpuTopologyRebuild, WhateverXe-Graphics), `1Revenger1/ECEnabler`,
`VoodooI2C/VoodooI2C`, `OpenIntelWireless/IntelBluetoothFirmware`,
`OpenIntelWireless/itlwm`. Reported provenance via release metadata;
archive hashes locally Verified 2026-12-18.

## Touchpad patch — `VoodooI2C.kext/Contents/Info.plist` (Reported, needs test)

- Stock `VoodooI2C 2.9.1` Info.plist only matches Ice Lake and older Intel
  PCI IDs (`VoodooI2CPCIController`, `VoodooI2CPCILakeController`); it does
  **not** list this unit's I2C controller `8086:51C5`.
- Patch applied 2026-12-18: added one personality
  `VoodooI2CPCIAlderLakeController` after `VoodooI2CPCIController`:
  `IOClass=VoodooI2CPCIController`,
  `IOProviderClass=IOPCIDevice`, `IOProbeScore=9999`,
  `CFBundleIdentifier=com.alexandred.VoodooI2C`,
  `IOPCIMatch=0x51e88086&0xFFFCFFFF 0x51c58086 0x7acc8086&0xFFFCFFFF 0x54e88086&0xFFFCFFFF`
  (same PCI-match pattern as external Alder Lake reference configs;
  `0x51c58086` is this unit's verified controller).
- Semantic diff vs stock (Verified 2026-12-18 via plistlib): only that
  one personality added; no existing personalities/top-level keys changed.
  Original Info.plist SHA256 `5aebc0b113bed3e90a037398de1a80d2b48813c069c4d955200720057725235c`;
  patched SHA256 `d4582e396fd27a3249ff3078272d67bfd153386b6cbf24455779fe32f0e8fdf2`.
- Alternative considered: Movesxml `VoodooI2C` fork (adds Alder Lake/Raptor
  Lake entries + OSYS-gated `_CRS` fallback). Not adopted initially: our
  `SSDT-XOSI` maps Windows and `VoodooGPIO` has `INTC1055` support, so the
  minimal stock+ID patch is tried first. If HID still fails to attach,
  diagnose `-vi2c-force-polling` / fork before assuming the patch is enough.
  Untested in macOS — see Unknowns.

## Excluded / deferred on purpose

- **WhateverGreen** — do not install alongside WhateverXe.
- `SMCSuperIO`, `SMCDellSensors` — no supported SuperIO/needed sensors.
- `IntelBluetoothInjector` — obsolete on Monterey+; BlueToolFixup is used.
- `BrcmPatchRAM*` (Broadcom), `AirportItlwm` — hardware is Intel AX201;
  `AirportItlwm` has no Tahoe release.
- `itlwm.kext` 2.3.0 — stock release predates Tahoe; user accepted
  deferring internal Wi-Fi until Ethernet-based install (also needs
  HeliPort app). Not in `EFI/OC/Kexts/`.
- `HibernationFixup`, `AppleMCEReporterDisabler`, `FeatureUnlock`,
  `CPUFriend` — not needed for this build.
- Same-model fork-only components/flags (`-wex-*`, `-s0ix*`,
  `SSDT-DEEPIDLE`, `SSDT-BRTN`, `SSDT-GPI0`, `IOAudioHDA`, `TGLDmic`,
  patched WhateverXe fork, `ForbiddenItlwm`, `AMFIPass`, old
  `amfi=0x80`/`ipc_control_port_options=0`, `debug=0x100`) — deliberately
  not copied; see [compatibility.md](compatibility.md).
- `UTBMap.kext` / `USBToolBox` — USB map is machine-specific; deferred
  until mapping in macOS ([usb-mapping.md](usb-mapping.md)).

## Unknowns

- [ ] Nothing booted in macOS yet — kext load order, AMFIAnchor trust
      registration (`ioreg -r -c AMFIAnchor -l` → `InstallStatus=1`), and
      whether `WhateverXe.kext` + post-install `WhateverXe-Graphics` pkg
      work on this unit.
- [ ] Alder Lake `VoodooI2C` path: whether the patched PCI match +
      `VoodooGPIO`/`VoodooI2CHID` attach touchpad on Tahoe 26; fallback
      options are `-vi2c-force-polling` or Movesxml fork.
- [ ] Audio layout-id 41 on this ALC256 (speakers/headphones/jack).
- [ ] AX201 Bluetooth with IntelBluetoothFirmware + IntelBTPatcher +
      BlueToolFixup on Tahoe (Wi-Fi deferred).
- [ ] `NVMeFix` behavior with Micron 2400 and APFS TRIM timing.
- [ ] `itlwm.kext` / HeliPort enablement after install (if wanted).

## log

- 2026-12-18 — Created from `templates/note.md`. Copied 20 upstream kext
  bundles into `EFI/OC/Kexts/` (24 `Kernel > Add` entries incl. 4 nested
  plugins, all enabled), patched VoodooI2C Info.plist with one Alder Lake
  PCI personality, verified bundle/exe/plist presence + `ocvalidate`
  1.0.8 exit 0, recorded archive SHA256s. Not booted yet.
