# Kexts — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-20
- Status: In progress — 19 top-level kext bundles in `EFI/OC/Kexts/` and
  23 `Kernel > Add` entries enabled (native Wi-Fi =
  `ForbiddenItlwm.kext` 0.8.0-alpha.1, now loaded last; ECEnabler and
  RestrictEvents removed 2026-12-20); verified on disk + RELEASE
  `ocvalidate` 1.0.8 exit 0 on 2026-12-20; nothing booted with this EFI
  yet

## Summary

Experimental **macOS Tahoe 26 + WhateverXe 0.9.0** kext set (AMD/Intel
vanilla Dortania guide has no Alder Lake laptop page; Alder Lake is
adapted from the Ice Lake baseline — see
[compatibility.md](compatibility.md)). All bundles were downloaded from
official upstream releases on 2026-12-18 (archive SHA256 recorded below)
and copied from the local staging folder into `EFI/OC/Kexts/`; the
non-stock choices are `WhateverXe`, `AMFIAnchor` + its codeless injector,
`CpuTopologyRebuild`, `ForbiddenItlwm` native Wi-Fi (fork of
AirportItlwm, per user's prior Recovery/Installer experience) and the
reported touchpad PCI-ID patch. Every enabled `Kernel > Add` entry has an
existing bundle, Info.plist and (where listed) executable; 19 top-level
bundles = 19 top-level references, plus 4 enabled nested plugins
(`VoodooPS2Keyboard`, `VoodooI2CServices`, `VoodooGPIO`, `VoodooInput`)
= **23 entries** (Verified 2026-12-20).

## Load order (`Kernel > Add`, all Enabled, `Arch=Any`, `PlistPath=Contents/Info.plist`)

`MinKernel`/`MaxKernel` empty unless shown. `Contents/MacOS/...` is the
`ExecutablePath` unless shown.

| # | BundlePath | Version | MinKernel | MaxKernel | Notes |
|---:|---|---|---|---|---|
| 1 | `Lilu.kext` | 1.7.2 | — | — | Required by AppleALC, WhateverXe, VirtualSMC, AMFIAnchor (1.7.2+), IntelBTPatcher; ForbiddenItlwm install guide lists Lilu first |
| 2 | `AMFIAnchor.kext` | 0.1.2 | `20.0.0` | `25.99.99` | Lilu plugin; kept AMFI enabled (no old `amfi=0x80`/AMFIPass); upstream table order Lilu → AMFIAnchor → injector |
| 3 | `AMFIAnchorInjector.kext` | 1.0.0 | `20.0.0` | `25.99.99` | Codeless anchor; `ExecutablePath=""`, `CFBundleIdentifier=org.b00t0x.AMFIAnchorInjector`, depends `org.b00t0x.AMFIAnchor 0.1.0`; from upstream source archive `AMFIAnchor-src-0.1.2` |
| 4 | `VirtualSMC.kext` | 1.3.8 | — | — | SMC emulator |
| 5 | `SMCBatteryManager.kext` | 1.3.8 | — | — | Battery status (real EC path; no ECEnabler — battery fields are in SystemMemory, see [acpi-ssdts.md](acpi-ssdts.md)) |
| 6 | `SMCProcessor.kext` | 1.3.8 | — | — | CPU temperature sensors |
| 7 | `WhateverXe.kext` | 0.9.0 | `20.0.0` | — | Intel UHD `4628` backend auto-selected; **never load WhateverGreen with it**; requires post-install `WhateverXe-Graphics-0.4.6.pkg` inside macOS |
| 8 | `AppleALC.kext` | 1.9.8 | — | — | ALC256; layout-id `41` (`29000000`) set in `DeviceProperties` at `PciRoot(0x0)/Pci(0x1F,0x3)` |
| 9 | `BrightnessKeys.kext` | 1.0.3 | — | — | Brightness hotkeys; requires `SSDT-PNLF` |
| 10 | `NVMeFix.kext` | 1.1.3 | `18.0.0` | — | NVMe power management (Micron 2400) |
| 11 | `CpuTopologyRebuild.kext` | 2.0.2 | — | — | Alder Lake 2P+8E topology; pairs with `ProvideCurrentCpuInfo=true` |
| 12 | `IntelMausi.kext` | 1.0.8 | — | — | I219-V Ethernet (install network fallback) |
| 13 | `VoodooPS2Controller.kext` | 2.3.7 | — | — | PS/2 keyboard base; only Keyboard plugin enabled, Mouse/Trackpad skipped (trackpad is I2C-HID) |
| 14 | `VoodooPS2Controller.kext/Contents/PlugIns/VoodooPS2Keyboard.kext` | 2.3.7 | — | — | Internal PS/2 keyboard; depends PS2Controller 2.3.7 |
| 15 | `VoodooI2C.kext/Contents/PlugIns/VoodooI2CServices.kext` | 1.0 | — | — | Must load before `VoodooGPIO`/`VoodooI2C` |
| 16 | `VoodooI2C.kext/Contents/PlugIns/VoodooGPIO.kext` | 1.1 | — | — | `VoodooGPIOTigerLakeLP` matches DSDT `GPI0` `_HID="INTC1055"` |
| 17 | `VoodooI2C.kext` | 2.9.1 | — | — | Controller driver; **Info.plist patched** for Alder Lake PCI ID (below) |
| 18 | `VoodooI2C.kext/Contents/PlugIns/VoodooInput.kext` | 1.1.6 | — | — | Multitouch engine; only one VoodooInput copy enabled (PS/2 bundle's copy is left unloaded) |
| 19 | `VoodooI2CHID.kext` | 1.0 | — | — | I2C-HID touchpad `ACPI\ASUF1300` (`PNP0C50`) on I2C `8086:51C5` |
| 20 | `IntelBluetoothFirmware.kext` | 2.4.0 | — | — | AX201 firmware |
| 21 | `IntelBTPatcher.kext` | 2.4.0 | — | — | Intel Bluetooth patch; kept enabled because BTLEAdvFixup is not installed |
| 22 | `BlueToolFixup.kext` | 2.7.2 | `21.0.0` | — | Bluetooth stack fixes (Monterey+); replaces old `IntelBluetoothInjector` |
| 23 | `ForbiddenItlwm.kext` | 0.8.0 | `25.0.0` | `25.99.99` | Native Apple Wi-Fi WCL for Intel AX201 (`8086:51F0`), retropineaple fork of AirportItlwm; user reports prior Recovery/Installer boots with it; Wi-Fi works from Recovery/Installer with no HeliPort; installed alone (no BTLEAdvFixup/`-btleadv`, IntelBTPatcher kept); never load alongside `itlwm.kext` or `AirportItlwm.kext` |

Exact MinKernel/MaxKernel/Executable values live in `EFI/OC/config.plist`.
Verified 2026-12-18 — every enabled entry's bundle, Info.plist and
executable exist under `EFI/OC/Kexts/`, and each `CFBundleExecutable`
matches the configured executable name (`verify_efi.py` in local temp);
`ocvalidate` 1.0.8 exit 0.

## Upstream archives (downloaded 2026-12-18, local staging only — not in repo)

| Archive | SHA256 |
|---|---|
| `Lilu-1.7.2-RELEASE.zip` | `53967d7dcfaab01023a33df2e969a89522f13d6654a6a56ac4711b62dabf3ab8` |
| `ForbiddenItlwm-0.8.0-alpha.1-Tahoe.zip` | `fa90e0cdf6266542ab7fe9f0f29167481305776c9206bb3276b7736741f14d10` (matches upstream `SHA256SUMS.txt`; bundle `ForbiddenItlwm.kext` 0.8.0; executable SHA256 `e45273cc3a77a5af0768a9255c6275544b7bd4042bd5e00638706519a26d325d`; Info.plist SHA256 `85a0cbfdad25a34e44d133961d0367e6450367544aea2476bcaaf529b4e8705e`) |
| `AirportItlwm-Tahoe-v2.4.0-RELEASE-alpha-7204c69.zip` | `a5d098e6752592435c021aa6e8d08c64ee6aab9f2786660a6c72d7af1218fcf9` (local staging only, **not** in `EFI/OC/Kexts/`; replaced by ForbiddenItlwm; executable SHA256 `34e757cd087673e341f070a7af801db947d8607269b2862f5933bbf81836b06c`) |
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
CpuTopologyRebuild, WhateverXe-Graphics), `retropineaple/ForbiddenItlwm`
v0.8.0-alpha.1 (Tahoe build, installed), `laobamac/itlwm` v2.4.0-alpha
(AirportItlwm Tahoe fork, local fallback only), `1Revenger1/ECEnabler`,
`VoodooI2C/VoodooI2C`, `OpenIntelWireless/IntelBluetoothFirmware`,
`OpenIntelWireless/itlwm` (stock itlwm staged only). Reported provenance
via release metadata; archive hashes locally Verified 2026-12-18.

## Native Wi-Fi — `ForbiddenItlwm.kext` (retropineaple; Reported, user-tested in Recovery)

- **Why:** stock upstream `itlwm.kext` exposes an Ethernet-style interface
  and needs the HeliPort app to join networks — that cannot run from
  Recovery/macOS Installer. `ForbiddenItlwm` is a fork of AirportItlwm
  using Apple's native Wi-Fi WCL stack, so Recovery/Installer Wi-Fi can
  scan/join networks with no extra app. User reports previously booting
  Recovery-mode installer macOS with ForbiddenItlwm.
- **Source:** `retropineaple/ForbiddenItlwm` release `v0.8.0-alpha.1`,
  Tahoe asset `ForbiddenItlwm-0.8.0-alpha.1-Tahoe.zip` (SHA256 above).
  Fork of laobamac's AirportItlwm Tahoe base that adds AWDL/AirDrop.
  Upstream docs tested on OpenCore 1.0.8 / Tahoe 26.7.1 with AX211; users
  report AX201 working. Bundle metadata: `CFBundleIdentifier=com.retropineaple.ForbiddenItlwm`,
  `CFBundleVersion=0.8.0`, `OSBundleRequired=Network-Root`, Mach-O
  x86_64 kext. Its `OSBundleLibraries` links macOS's system
  `IOSkywalkFamily` 1.0 etc. — **do not** inject legacy
  `IOSkywalkFamily.kext` / `IO80211FamilyLegacy.kext` or apply OCLP
  Modern Wireless root patches.
- **Hardware match Verified in Info.plist:** personality `itlwm`
  `IOPCIMatch` has 87 IDs and includes `0x51f08086` = Intel AX201
  (`8086:51F0`, Wi-Fi 6).
- **Config:** top-level `EFI/OC/Kexts/ForbiddenItlwm.kext`; `Kernel > Add`
  **#23 (last)** since 2026-12-20, after the Bluetooth kexts per upstream
  `docs/INSTALL.md` order (Lilu → IntelBluetoothFirmware → BlueToolFixup →
  ForbiddenItlwm); its `OSBundleLibraries` are Apple-only (was #2 after
  `Lilu.kext`); `MinKernel=25.0.0`, `MaxKernel=25.99.99`
  (Tahoe only, per ForbiddenItlwm INSTALL table);
  `ExecutablePath=Contents/MacOS/ForbiddenItlwm`,
  `PlistPath=Contents/Info.plist`, `Arch=Any`.
- **Wi-Fi-only setup:** no `boot-args` added — no `-btleadv`; **no
  `BTLEAdvFixup.kext`**; `IntelBTPatcher.kext` stays enabled. Upstream
  INSTALL says: if you only want the Wi-Fi driver and don't use
  `-btleadv`, leave BTLEAdvFixup out and keep IntelBTPatcher enabled.
  AirDrop/AWDL is therefore not active. Optional future add-ons:
  `-itlwmwpa3` for WPA3-only networks (not set), or BTLEAdvFixup +
  `-btleadv` (then disable IntelBTPatcher) for AirDrop.
- **macOS build note (Reported from README):** each kext starts only on
  its own macOS version; on another build of a supported version it works
  as plain Wi-Fi with AirDrop off. `MinKernel/MaxKernel` restrict this
  Tahoe build to kernel 25.x (Tahoe 26).
- **Quirk note:** config keeps `Kernel > Quirks > DisableIoMapper=true`
  (same-model kohaku Reported config uses ForbiddenItlwm with `true`; no
  Wi-Fi-specific quirk requirement in ForbiddenItlwm INSTALL). If no
  interface appears, test `DisableIoMapper=false` before changing kexts.
- **Fallback if no interface/association:** laobamac `AirportItlwm.kext`
  2.4.0 (previous choice; local staging only; issue #47 vtable-patch risk
  on some Tahoe builds), or stock `itlwm.kext` 2.3.0 + HeliPort after
  installation. Keep `IntelMausi.kext`/Ethernet as backup. Never load
  `ForbiddenItlwm.kext`, `AirportItlwm.kext` and `itlwm.kext` together.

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
- `BrcmPatchRAM*` (Broadcom) — not applicable (Intel AX201). Upstream
  non-Tahoe `AirportItlwm` builds and root-patch stacks are not used;
  ForbiddenItlwm Tahoe native WCL is used instead.
- `AirportItlwm.kext` (laobamac 2.4.0) — removed from EFI and `Kernel > Add`
  when switching to ForbiddenItlwm per user; staged local-only as Wi-Fi
  fallback. Do not load together with ForbiddenItlwm/itlwm.
- `itlwm.kext` 2.3.0 — stock release predates Tahoe and needs HeliPort;
  staged only, **not** in `EFI/OC/Kexts/`. Deferred as a post-install
  fallback if native Wi-Fi cannot work.
- `BTLEAdvFixup.kext` — not installed: Wi-Fi-only setup, no `-btleadv`,
  `IntelBTPatcher.kext` stays enabled. Needed only if AirDrop/BTLE later
  wanted (would replace IntelBTPatcher and add `-btleadv`).
- `ECEnabler.kext` 1.0.6 — removed 2026-12-20: the DSDT has no
  `EmbeddedControl` OperationRegion; EC0's 16-bit battery fields live in
  SystemMemory (`ECW1 @ 0xFE0D0380`), which VirtualSMC reads without it.
  Re-add only if battery status fails in macOS.
- `RestrictEvents.kext` 1.1.6 — removed 2026-12-20: no-op by default on
  Intel + MacBookPro16,2. Re-add after install with `revpatch=sbvmm` if
  OTA updates are not offered.
- `HibernationFixup`, `AppleMCEReporterDisabler`, `FeatureUnlock`,
  `CPUFriend` — not needed for this build.
- Same-model fork-only components/flags (`-wex-*`, `-s0ix*`,
  `SSDT-DEEPIDLE`, `SSDT-BRTN`, `SSDT-GPI0`, `IOAudioHDA`, `TGLDmic`,
  patched WhateverXe fork, `AMFIPass`, old
  `amfi=0x80`/`ipc_control_port_options=0`, `debug=0x100`) — deliberately
  not copied; see [compatibility.md](compatibility.md).
- `UTBMap.kext` / `USBToolBox` — USB map is machine-specific; deferred
  until mapping in macOS ([usb-mapping.md](usb-mapping.md)).

## Unknowns

- [ ] Nothing booted in macOS yet — kext load order, AMFIAnchor trust
      registration (`ioreg -r -c AMFIAnchor -l` → `InstallStatus=1`), and
      whether `WhateverXe.kext` + post-install `WhateverXe-Graphics` pkg
      work on this unit.
- [ ] `ForbiddenItlwm.kext` (0.8.0-alpha.1 Tahoe): whether it injects
      cleanly and joins a Wi-Fi network from the **Recovery/Installer**
      screen and installed system on AX201/Tahoe 26; check boot log for
      load/attach errors, Wi-Fi menu status, and 2.4/5 GHz. User reports
      prior Recovery/Installer boots with ForbiddenItlwm — not yet verified
      with this EFI. If no interface: try `DisableIoMapper=false`, then
      laobamac AirportItlwm 2.4.0 or `itlwm` + HeliPort fallback.
- [ ] Alder Lake `VoodooI2C` path: whether the patched PCI match +
      `VoodooGPIO`/`VoodooI2CHID` attach touchpad on Tahoe 26; fallback
      options are `-vi2c-force-polling` or Movesxml fork.
- [ ] Audio layout-id 41 on this ALC256 (speakers/headphones/jack).
- [ ] AX201 Bluetooth with IntelBluetoothFirmware + IntelBTPatcher +
      BlueToolFixup on Tahoe.
- [ ] `NVMeFix` behavior with Micron 2400 and APFS TRIM timing.
- [ ] WPA3-only network needs optional `-itlwmwpa3` (not set); fallback
      `itlwm.kext` / HeliPort only if native Wi-Fi does not work.

## log

- 2026-12-18 — Created from `templates/note.md`. Copied 20 upstream kext
  bundles into `EFI/OC/Kexts/` (24 `Kernel > Add` entries incl. 4 nested
  plugins, all enabled), patched VoodooI2C Info.plist with one Alder Lake
  PCI personality, verified bundle/exe/plist presence + `ocvalidate`
  1.0.8 exit 0, recorded archive SHA256s. Not booted yet.
- 2026-12-18 — Per user: added native-Wi-Fi `AirportItlwm.kext` 2.4.0
  from `laobamac/itlwm` release `v2.4.0-alpha` (Tahoe build, asset hash
  above; AX201 ID `8086:51F0` verified in Info.plist; x86_64 Mach-O), at
  `Kernel > Add` #2 after Lilu with `MinKernel=25.0.0`,
  `MaxKernel=25.99.99`, no extra boot-args. Now 21 top-level bundles / 25
  entries. Remove stale note that AX201 Wi-Fi is deferred: stock
  `itlwm`+HeliPort remains excluded as fallback. CPUID spoof to 10th-gen
  Ice Lake is recorded in [opencore-efi.md](opencore-efi.md). Re-validated
  both configs `ocvalidate` 1.0.8 exit 0; nothing booted in macOS yet.
- 2026-12-18 — Per user ("I used to boot into recovery mode installer
  macOS with this kext ForbiddenItlwm"): replaced `AirportItlwm.kext`
  2.4.0 with `ForbiddenItlwm.kext` 0.8.0-alpha.1 (Tahoe build from
  `retropineaple/ForbiddenItlwm`, asset SHA256 above; AX201 `0x51F08086`
  in IOPCIMatch; x86_64; no HeliPort) in `EFI/OC/Kexts/` and
  `Kernel > Add` #2 after Lilu (`MinKernel=25.0.0`,
  `MaxKernel=25.99.99`). Kept Wi-Fi-only: no `BTLEAdvFixup.kext`, no
  `-btleadv`, `IntelBTPatcher.kext` enabled; boot-args and
  `DisableIoMapper=true` unchanged. Still 21 top-level bundles / 25
  enabled entries. `ocvalidate` 1.0.8 exit 0 and bundle/plist/executable
  parity 25/25, 21/21 verified; nothing booted with this EFI yet.
- 2026-12-20 — Per user (audit changes 7–9): deleted `ECEnabler.kext` and
  `RestrictEvents.kext` from `EFI/OC/Kexts/` and `Kernel > Add` (reasons
  under "Excluded"); moved `ForbiddenItlwm.kext` from #2 to the last entry
  (after BlueToolFixup) per its `docs/INSTALL.md`. Now 19 top-level
  bundles / 23 entries. RELEASE `ocvalidate` 1.0.8 exit 0; parity
  verified (every entry's bundle/exe/plist exists; no unlisted bundle on
  disk). Not booted yet.
