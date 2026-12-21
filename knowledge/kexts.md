# Kexts — ASUS ExpertBook B1402CBA

Updated: 2026-12-20 · Status: 24 bundles / 28 `Kernel > Add` entries (27 enabled), ocvalidate clean; USB map untested in macOS

## Now
- 24 top-level bundles in `EFI/OC/Kexts/`, 28 `Kernel > Add` entries (4 nested plugins), IntelBTPatcher disabled; `ForbiddenItlwm.kext` is **last** [V 2026-12-20 config.plist + ocvalidate]
- USB: `USBToolBox` 1.2.0 (works on 26.x [V 2026-12-21]) + codeless `UTBMap`; SSDT-USB-Reset off = fallback → [usb-mapping](usb-mapping.md)
- All from official upstream releases (2026-12-18; SimpleHDA + BTLEAdvFixup 2026-12-20) [R release metadata]
- Graphics: `WhateverXe` 0.9.0 — **never load WhateverGreen with it**; needs `WhateverXe-Graphics-0.4.6.pkg` installed inside macOS
- AMFI kept on via `AMFIAnchor` 0.1.2 + codeless `AMFIAnchorInjector` — the method WhateverXe 0.9.0 / Graphics 0.4.6 READMEs require; AMFIPass 1.4.1 Mod is the old path ("remove its entry") [R READMEs 2026-12-20]
- Audio: `AppleALC` (layout 41) + `SimpleHDA` 1.0.3 (laobamac), which restores AppleHDA removed in Tahoe; with external AppleALC it runs in cooperation mode (AppleALC patches, SimpleHDA restores the stack). Needs `DisableLinkeditJettison=true` ✓ [R README]. Optional `SimpleHDA-HAL-1.0.3.pkg` inside macOS for AppleHDA controls; fallback `-shdavd` (generic backend)
- Bluetooth: `IntelBluetoothFirmware` 2.4.0 + `BlueToolFixup` + `BTLEAdvFixup` 0.9.14 Tahoe (ForbiddenItlwm 0.8.0-alpha.1 release) + `-btleadv`; IntelBTPatcher disabled (same hook → Lilu panic); NVRAM `bluetoothExternalDongleFailed=00`, `bluetoothInternalControllerInfo=00×14` (BrcmPatchRAM README: required for Intel BT) [R upstream INSTALL.md]
- CPU: `CpuTopologyRebuild` 2.0.2 (pairs with `ProvideCurrentCpuInfo`); `RestrictEvents` 1.1.6 + `revcpu=1` for the CPU name in About This Mac (off by default on Intel) [R README]. Also needs ProcessorType `0x0F01` (was `0x0605` → still "Unknown") [V 2026-12-20 USB boot] → [troubleshooting](troubleshooting.md)
- Wi-Fi: `ForbiddenItlwm` 0.8.0-alpha.1 Tahoe (retropineaple), native Wi-Fi + AirDrop via BTLEAdvFixup, no HeliPort [R user booted Recovery with it]. AirDrop only on listed 26.7.x builds; other Tahoe builds (26.6) run as plain Wi-Fi. Joins 2.4 + 5 GHz [V 2026-12-20 user test]
- **Before every macOS update:** boot once without `-btleadv` (and its flags), else an incremental update can fail; if it still fails, also disable BlueToolFixup + BTLEAdvFixup [R INSTALL.md]
- Touchpad: `VoodooI2C` + `VoodooI2CHID` from **upstream master CI `f8371ef3`** (labelled 2.9.1). Release 2.9.1 lacks the `VoodooGPIOTigerLakeLP` class → no trackpad ([troubleshooting](troubleshooting.md)). Master has it and matches `51C5` natively. Chain: `TPD0`→XOSI GpioInt→VoodooGPIO `INTC1055`→VoodooI2CHID → `VoodooInput` [V 2026-12-20 USB boot, macOS 26.7.4 ioreg + user: trackpad works]

## Details
Load order (all `Arch=Any`; Min/MaxKernel empty unless shown; exact values in `EFI/OC/config.plist`):

| # | Bundle | Ver | Note |
|---:|---|---|---|
| 1 | Lilu | 1.7.2 | |
| 2 | AMFIAnchor | 0.1.2 | Min 20.0.0, Max 25.99.99 |
| 3 | AMFIAnchorInjector | 1.0.0 | codeless, `ExecutablePath=""`; Min 20 / Max 25.99.99 |
| 4–6 | VirtualSMC, SMCBatteryManager, SMCProcessor | 1.3.8 | |
| 7 | WhateverXe | 0.9.0 | Min 20.0.0 |
| 8 | AppleALC | 1.9.8 | layout-id 41 in DeviceProperties |
| 9 | SimpleHDA | 1.0.3 | Min 25.0.0 (upstream sample) |
| 10 | BrightnessKeys | 1.0.3 | needs SSDT-PNLF |
| 11 | NVMeFix | 1.1.3 | Min 18.0.0 |
| 12 | CpuTopologyRebuild | 2.0.2 | |
| 13 | RestrictEvents | 1.1.6 | `revcpu=1` (CPU name only) |
| 14 | IntelMausi | 1.0.8 | I219-V Ethernet (install fallback) |
| 15–16 | VoodooPS2Controller + PlugIns/VoodooPS2Keyboard | 2.3.7 | keyboard only |
| 17 | VoodooI2C/PlugIns/VoodooI2CServices | 1.0 | before GPIO/I2C |
| 18 | VoodooI2C/PlugIns/VoodooGPIO | 1.1 (master) | `TigerLakeLP` matches `INTC1055` |
| 19 | VoodooI2C | 2.9.1 (master `f8371ef3`) | stock, matches `51C5` |
| 20 | VoodooI2C/PlugIns/VoodooInput | 1.1.7 | only one VoodooInput enabled |
| 21 | VoodooI2CHID | 1.0 | `ASUF1300` |
| 22 | USBToolBox | 1.2.0 | USB map driver, "Tahoe WIP"; before UTBMap |
| 23 | UTBMap | 1.1 | codeless, `ExecutablePath=""`; owner-built map |
| 24 | IntelBluetoothFirmware | 2.4.0 | |
| 25 | IntelBTPatcher | 2.4.0 | **Enabled=false** (rollback only) |
| 26 | BlueToolFixup | 2.7.2 | Min 21.0.0 (upstream tested 2.7.3) |
| 27 | BTLEAdvFixup | 0.9.14 Tahoe | Min 25.0.0, Max 25.99.99; after BlueToolFixup |
| 28 | ForbiddenItlwm | 0.8.0 | Min 25.0.0, Max 25.99.99 |

**ForbiddenItlwm:** fork of laobamac AirportItlwm on Apple's native WCL stack; AX201 `0x51f08086` is in its `IOPCIMatch` [V Info.plist]. Last in order per upstream `docs/INSTALL.md`. BTLEAdvFixup must be the same release's Tahoe build (patterns are per macOS build). Optional later: `-itlwmwpa3` (WPA3-only), `-btleadvlocalkeys -btleadvirklist` (Instant Hotspot). Rollback to Wi-Fi-only: disable BTLEAdvFixup, remove `-btleadv`, re-enable IntelBTPatcher. Links system `IOSkywalkFamily` — do **not** inject legacy IOSkywalk/IO80211FamilyLegacy or apply OCLP wireless patches. Never load with `itlwm` or `AirportItlwm`.

**VoodooI2C source:** `gh run download 49455138626 -R VoodooI2C/VoodooI2C` → `Release/VoodooI2C-2.9.1-RELEASE.zip` (artifacts expire; else build master). Don't revert to release 2.9.1. No local patches.

## Decisions
- Excluded: WhateverGreen (conflicts), SMCSuperIO (desktop Super I/O chip; laptop fans/sensors are behind the EC, nothing to attach)/SMCDellSensors, IntelBluetoothInjector (obsolete), BrcmPatchRAM (Broadcom), HibernationFixup/FeatureUnlock/CPUFriend (not needed), UTBDefault (discovery-only; conflicts with UTBMap).
- Don't copy same-model fork items: `-wex-*`, `-s0ix*`, `IOAudioHDA`, `TGLDmic`, patched WhateverXe fork, `AMFIPass`, `amfi=0x80`, `debug=0x100`.
- ECEnabler removed (2026-12-20; no EC-space fields, [acpi-ssdts](acpi-ssdts.md)) — re-add only if battery status fails.
- RestrictEvents back (2026-12-20) only for the CPU name; add `revpatch=sbvmm` too if OTA updates aren't offered.
- Wi-Fi fallbacks if no interface: try `DisableIoMapper=false` first, then laobamac AirportItlwm 2.4.0 (local staging), then stock `itlwm` 2.3.0 + HeliPort after install.
- Touchpad fallback if HID won't attach: `-vi2c-force-polling`, then Movesxml VoodooI2C fork.
- OpCore Simplify picks we skip on purpose [R its source 2026-12-20]: `AMFIPass` mod (outdated vs WhateverXe docs), `ForgedInvariant` (blanket rule for every ASUS laptop since 2024-10 with no stated reason; this CPU has invariant TSC → same rule as CpuTscSync, add only on "Non-monotonic time"/wake panics; its license also forbids AI-assisted use), `SMCLightSensor` (no real ALS; SSDT-ALS0 is a fake), `UTBDefault` (temporary all-ports map; use only if ports are missing before mapping), `ctrsmt=full` (only changes System Information to show P-cores; default topology preferred per CpuTopologyRebuild README).
- `-btlfxboardid` (BlueToolFixup, macOS 14+) not set; try it if Bluetooth stays off with MacBookPro16,2.

## Open
- [ ] Boot test: load order, AMFIAnchor (`ioreg -r -c AMFIAnchor -l` → `InstallStatus=1`), WhateverXe + pkg.
- [ ] NVMeFix with Micron 2400.
- [ ] Audio: `ioreg` `SimpleHDAALCProvider`=AppleALC id, `SimpleHDAState`; speakers/headphones on layout 41 (SimpleHDA real-hardware playback still unverified upstream).
- [ ] Bluetooth on + `BTLEAdvHookRouted=1`; AirDrop on 26.7.x (`ITLAWDLCoexChannel` 149/44).

## Log
- 2026-12-20 — Added USBToolBox 1.2.0 + UTBMap (sha256 match), SSDT-USB-Reset off. 24/28, ocvalidate exit 0.
- 2026-12-20 — VoodooI2C + HID → master CI `f8371ef3`; trackpad verified on USB boot.
- 2026-12-20 — RestrictEvents 1.1.6 + `revcpu=1` re-added. 22/26.
- 2026-12-20 — User test: ForbiddenItlwm joins 2.4 + 5 GHz; Wi-Fi open item closed.
- 2026-12-20 — Added SimpleHDA + BTLEAdvFixup, IntelBTPatcher off, BT NVRAM keys. 21/25.
- 2026-12-20 — ECEnabler + RestrictEvents removed; ForbiddenItlwm last. 19/23.
- 2026-12-18 — AirportItlwm 2.4.0 replaced by ForbiddenItlwm per user.
- 2026-12-18 — Created from upstream bundles.
