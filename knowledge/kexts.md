# Kexts — ASUS ExpertBook B1402CBA

Updated: 2026-12-20 · Status: 22 bundles / 26 `Kernel > Add` entries (25 enabled), ocvalidate clean; untested in macOS

## Now
- 22 top-level bundles in `EFI/OC/Kexts/`, 26 `Kernel > Add` entries (4 nested plugins), IntelBTPatcher disabled; `ForbiddenItlwm.kext` is **last** [V 2026-12-20 config.plist + ocvalidate]
- All from official upstream releases (2026-12-18; SimpleHDA + BTLEAdvFixup 2026-12-20) [R release metadata]
- Graphics: `WhateverXe` 0.9.0 — **never load WhateverGreen with it**; needs `WhateverXe-Graphics-0.4.6.pkg` installed inside macOS
- AMFI kept on via `AMFIAnchor` 0.1.2 + codeless `AMFIAnchorInjector` — the method WhateverXe 0.9.0 / Graphics 0.4.6 READMEs require; AMFIPass 1.4.1 Mod is the old path ("remove its entry") [R READMEs 2026-12-20]
- Audio: `AppleALC` (layout 41) + `SimpleHDA` 1.0.3 (laobamac), which restores AppleHDA removed in Tahoe; with external AppleALC it runs in cooperation mode (AppleALC patches, SimpleHDA restores the stack). Needs `DisableLinkeditJettison=true` ✓ [R README]. Optional `SimpleHDA-HAL-1.0.3.pkg` inside macOS for AppleHDA controls; fallback `-shdavd` (generic backend)
- Bluetooth: `IntelBluetoothFirmware` 2.4.0 + `BlueToolFixup` + `BTLEAdvFixup` 0.9.14 Tahoe (ForbiddenItlwm 0.8.0-alpha.1 release) + `-btleadv`; IntelBTPatcher disabled (same hook → Lilu panic); NVRAM `bluetoothExternalDongleFailed=00`, `bluetoothInternalControllerInfo=00×14` (BrcmPatchRAM README: required for Intel BT) [R upstream INSTALL.md]
- CPU: `CpuTopologyRebuild` 2.0.2 (pairs with `ProvideCurrentCpuInfo`); `RestrictEvents` 1.1.6 + `revcpu=1` for the CPU name in About This Mac (off by default on Intel) [R README]. Also needs ProcessorType `0x0F01` (was `0x0605` → still "Unknown") [V 2026-12-20 USB boot] → [troubleshooting](troubleshooting.md)
- Wi-Fi: `ForbiddenItlwm` 0.8.0-alpha.1 Tahoe (retropineaple), native Wi-Fi + AirDrop via BTLEAdvFixup, no HeliPort [R user booted Recovery with it]. AirDrop only on listed 26.7.x builds; other Tahoe builds (26.6) run as plain Wi-Fi. Joins 2.4 + 5 GHz [V 2026-12-20 user test]
- **Before every macOS update:** boot once without `-btleadv` (and its flags), else an incremental update can fail; if it still fails, also disable BlueToolFixup + BTLEAdvFixup [R INSTALL.md]
- Touchpad: `VoodooI2C` 2.9.1 with **patched Info.plist** for I2C `8086:51C5` [V patch diff; R works]. Static chain verified 2026-12-20: `TPD0` (`ASUF1300`, `_CID PNP0C50`) on `I2C4`=`51C5`; with XOSI `OSYS=0x07DF` → `_CRS` gives I2C + GpioInt (`TPDM=0`) → VoodooGPIO `INTC1055` → VoodooI2CHID `PNP0C50` [V DSDT.dsl:97762 + Info.plists]. Final proof only in macOS
- Removed 2026-12-20: `ECEnabler` (no EC-space fields, see [acpi-ssdts](acpi-ssdts.md))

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
| 18 | VoodooI2C/PlugIns/VoodooGPIO | 1.1 | `TigerLakeLP` matches `INTC1055` |
| 19 | VoodooI2C | 2.9.1 | patched |
| 20 | VoodooI2C/PlugIns/VoodooInput | 1.1.6 | only one VoodooInput enabled |
| 21 | VoodooI2CHID | 1.0 | `ASUF1300` |
| 22 | IntelBluetoothFirmware | 2.4.0 | |
| 23 | IntelBTPatcher | 2.4.0 | **Enabled=false** (rollback only) |
| 24 | BlueToolFixup | 2.7.2 | Min 21.0.0 (upstream tested 2.7.3) |
| 25 | BTLEAdvFixup | 0.9.14 Tahoe | Min 25.0.0, Max 25.99.99; after BlueToolFixup |
| 26 | ForbiddenItlwm | 0.8.0 | Min 25.0.0, Max 25.99.99 |

**ForbiddenItlwm:** fork of laobamac AirportItlwm on Apple's native WCL stack; AX201 `0x51f08086` is in its `IOPCIMatch` [V Info.plist]. Last in order per upstream `docs/INSTALL.md`. BTLEAdvFixup must be the same release's Tahoe build (patterns are per macOS build). Optional later: `-itlwmwpa3` (WPA3-only), `-btleadvlocalkeys -btleadvirklist` (Instant Hotspot). Rollback to Wi-Fi-only: disable BTLEAdvFixup, remove `-btleadv`, re-enable IntelBTPatcher. Links system `IOSkywalkFamily` — do **not** inject legacy IOSkywalk/IO80211FamilyLegacy or apply OCLP wireless patches. Never load with `itlwm` or `AirportItlwm`.

**VoodooI2C patch:** stock 2.9.1 lacks `8086:51C5`. Added one personality `VoodooI2CPCIAlderLakeController` (`IOClass=VoodooI2CPCIController`, `IOProbeScore=9999`, `IOPCIMatch=0x51e88086&0xFFFCFFFF 0x51c58086 0x7acc8086&0xFFFCFFFF 0x54e88086&0xFFFCFFFF`); nothing else changed [V 2026-12-18 plistlib]. Re-apply after any VoodooI2C update.

## Decisions
- Excluded: WhateverGreen (conflicts), SMCSuperIO (desktop Super I/O chip; laptop fans/sensors are behind the EC, nothing to attach)/SMCDellSensors, IntelBluetoothInjector (obsolete), BrcmPatchRAM (Broadcom), HibernationFixup/FeatureUnlock/CPUFriend (not needed), UTBMap/USBToolBox (until mapped, [usb-mapping](usb-mapping.md)).
- Don't copy same-model fork items: `-wex-*`, `-s0ix*`, `IOAudioHDA`, `TGLDmic`, patched WhateverXe fork, `AMFIPass`, `amfi=0x80`, `debug=0x100`.
- ECEnabler removed (2026-12-20) — re-add only if battery status fails.
- RestrictEvents back (2026-12-20) only for the CPU name; add `revpatch=sbvmm` too if OTA updates aren't offered.
- Wi-Fi fallbacks if no interface: try `DisableIoMapper=false` first, then laobamac AirportItlwm 2.4.0 (local staging), then stock `itlwm` 2.3.0 + HeliPort after install.
- Touchpad fallback if HID won't attach: `-vi2c-force-polling`, then Movesxml VoodooI2C fork.
- OpCore Simplify picks we skip on purpose [R its source 2026-12-20]: `AMFIPass` mod (outdated vs WhateverXe docs), `ForgedInvariant` (blanket rule for every ASUS laptop since 2024-10 with no stated reason; this CPU has invariant TSC → same rule as CpuTscSync, add only on "Non-monotonic time"/wake panics; its license also forbids AI-assisted use), `SMCLightSensor` (no real ALS; SSDT-ALS0 is a fake), `UTBDefault` (temporary all-ports map; use only if ports are missing before mapping), `ctrsmt=full` (only changes System Information to show P-cores; default topology preferred per CpuTopologyRebuild README). It does not patch VoodooI2C for `51C5` (uses `-vi2c-force-polling` instead).
- `-btlfxboardid` (BlueToolFixup, macOS 14+) not set; try it if Bluetooth stays off with MacBookPro16,2.

## Open
- [ ] Boot test: load order, AMFIAnchor (`ioreg -r -c AMFIAnchor -l` → `InstallStatus=1`), WhateverXe + pkg.
- [ ] Touchpad attach; NVMeFix with Micron 2400.
- [ ] Audio: `ioreg` `SimpleHDAALCProvider`=AppleALC id, `SimpleHDAState`; speakers/headphones on layout 41 (SimpleHDA real-hardware playback still unverified upstream).
- [ ] Bluetooth on + `BTLEAdvHookRouted=1`; AirDrop on 26.7.x (`ITLAWDLCoexChannel` 149/44).

## Log
- 2026-12-20 — RestrictEvents 1.1.6 re-added (after CpuTopologyRebuild) + `revcpu=1` for "Unknown" CPU in About This Mac. 22/26, ocvalidate exit 0.
- 2026-12-20 — User test: ForbiddenItlwm joins 2.4 + 5 GHz; Wi-Fi open item closed.
- 2026-12-20 — Added SimpleHDA 1.0.3 + BTLEAdvFixup 0.9.14 Tahoe (sha256 match), disabled IntelBTPatcher, `-btleadv`, BT NVRAM keys. 21/25, ocvalidate exit 0.
- 2026-12-20 — Cross-checked vs OpCore Simplify source; parity re-verified.
- 2026-12-20 — ECEnabler + RestrictEvents removed; ForbiddenItlwm moved to last. 19/23, ocvalidate exit 0, parity verified.
- 2026-12-18 — AirportItlwm 2.4.0 replaced by ForbiddenItlwm per user.
- 2026-12-18 — Created: upstream bundles copied, VoodooI2C patched, ocvalidate exit 0.
