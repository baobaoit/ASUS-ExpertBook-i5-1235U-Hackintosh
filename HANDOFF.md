# Handoff — continue building the OpenCore EFI

- Date: 2026-12-18
- Machine: ASUS ExpertBook B1402CBA (Intel i5-1235U Alder Lake-U, UHD `4628`)
- Branch: `rework/efi-config` (pushed through 2026-12-18)
- Read first: `AGENTS.md`, then `knowledge/hardware.md`,
  `knowledge/compatibility.md`, `knowledge/acpi-ssdts.md`,
  `knowledge/bios.md`, `knowledge/kexts.md`, `knowledge/opencore-efi.md`,
  `knowledge/usb-mapping.md`.

## Status: EFI CONFIG BUILD DONE (2026-12-18, updated) — unbooted; next = first-boot test on existing installer USB

- `EFI/` is fully assembled from OpenCore 1.0.8 DEBUG: 9 SSDTs + 2
  patches, 5 enabled drivers, 2 disabled tools, **21 top-level kext
  bundles / 25 enabled `Kernel > Add` entries** (see
  `knowledge/kexts.md`), and all `config.plist` sections set per
  decisions (see `knowledge/opencore-efi.md`).
- **2026-12-18 update:** (1) CPUID spoofed to 10th-gen Ice Lake
  (`Kernel > Emulate`: `Cpuid1Data=e5060700000000000000000000000000`,
  `Cpuid1Mask=ffffffff000000000000000000000000`, EAX `0x000706E5`, as
  used by `MacBookPro16,2`); (2) native Wi-Fi `ForbiddenItlwm.kext`
  0.8.0-alpha.1 added from `retropineaple/ForbiddenItlwm` Tahoe release
  (replaced laobamac AirportItlwm 2.4.0 per user's prior Recovery/Installer
  experience; native Apple WCL, AX201 `8086:51F0` in IOPCIMatch,
  `Kernel > Add` #2, `MinKernel=25.0.0`, `MaxKernel=25.99.99`, no HeliPort;
  works from Recovery/Installer Wi-Fi menu — untested with this EFI).
  Wi-Fi-only: no `BTLEAdvFixup`/`-btleadv`, `IntelBTPatcher` kept. Boot-args
  unchanged; `DisableIoMapper=true` kept (can try `false` if no interface).
- Experimental path: **Tahoe 26 + WhateverXe 0.9.0** with **AMFI kept
  enabled** (AMFIAnchor 0.1.2 + codeless `AMFIAnchorInjector.kext`; no
  WhateverGreen, no old `amfi=0x80`/`AMFIPass`, no `debug=0x100`).
  Boot-args: `-v keepsyms=1 -allow3d -disablegfxfirmware -igfxdvmt`;
  `csr-active-config=03080000`; `MacBookPro16,2`, `UpdateSMBIOSMode=Custom`,
  `CustomSMBIOSGuid=true`; `SecureBootModel=Disabled`, `Vault=Optional`,
  `ScanPolicy=0`, `HaltLevel=0`, `Target=67`,
  `DisplayLevel=2147483714`, `AppleDebug/ApplePanic/DisableWatchDog=true`.
- **Real SMBIOS is local-only:** fresh serial/MLB/ROM/UUID generated
  2026-12-18 are in the working-tree `EFI/OC/config.plist` only and hidden
  with `git update-index --skip-worktree EFI/OC/config.plist`; the
  committed config carries placeholders (`W00000000001` etc.) and is
  `ocvalidate`-clean. User waived Apple checkcoverage validation
  2026-12-18. Never commit real SMBIOS values.
- Validation 2026-12-18: `ocvalidate.exe` 1.0.8 exit 0 ("No issues
  found") on both placeholder and local-real-SMBIOS configs; script
  check confirmed 25/25 Kernel Add bundles+executables+Info.plist,
  21/21 top-level kext dirs referenced, 9/9 ACPI files, 5/5 drivers,
  2 kept tool files disabled. Nothing tested in macOS yet.
- **BIOS prerequisite before first boot:** disable **Secure Boot** in
  BIOS (unsigned OpenCore will not load otherwise) — user-reported
  enabled 2026-12-15. VT-d stays enabled (`DisableIoMapper=true`);
  no CFG Lock toggle (`AppleXcpmCfgLock=true`); DVMT fallback is built
  into config from first boot (`-igfxdvmt` + stolenmem patch, untested).
- After macOS installs: run `WhateverXe-Graphics-0.4.6.pkg` inside
  macOS (local staging temp only); verify AMFIAnchor via
  `ioreg -r -c AMFIAnchor -l` (`InstallStatus=1`); inspect
  `opencore-*.txt`/`panic-*.txt` from the EFI partition. Wi-Fi now uses
  `ForbiddenItlwm.kext` 0.8.0-alpha.1 (retropineaple Tahoe fork, native
  WCL, no HeliPort; user reports Recovery/Installer boots with it; Wi-Fi
  only — no AirDrop/BTLE, optional `-itlwmwpa3` for WPA3-only, not set) so
  the Recovery/Installer can connect. laobamac `AirportItlwm` 2.4.0 /
  stock `itlwm` 2.3.0 + HeliPort remain fallbacks; Ethernet I219-V still
  works. Touchpad uses stock VoodooI2C with one
  added Alder Lake PCI-ID personality + VoodooGPIO/VoodooI2CHID —
  untested; Movesxml fork held as fallback. USB map / sleep still
  pending/expected issues.

## Earlier status context

- Firmware ACPI dumped via SSDTTime (`SSDTTime/Results/OEM/`, git-ignored).
- **9 SSDTs built + verified** (local-only in `SSDTTime/Results/`, git-ignored
  along with the whole `SSDTTime/` tree — regenerate with the SSDTTime menu
  numbers below if the files are missing):
  `SSDT-PNLF` (menu 0, 105 B, `_UID 19`), `SSDT-EC` (menu 3 FakeEC Laptop,
  125 B), `SSDT-USBX` (menu 4, 216 B), `SSDT-RTCAWAC` (menu 7, 78 B),
  `SSDT-USB-Reset` (menu 8, 110 B, XHCI.RHUB only), `SSDT-XOSI` (menu A
  Auto-Detected/Windows 2015, 287 B), `SSDT-SBUS-MCHC` (menu C, 232 B),
  `SSDT-PLUG-ALT` (menu 5 ALT, 4120 B), `SSDT-ALS0` (menu F, 132 B).
- `SSDTTime/Results/patches_OC.plist` final state: **9 Adds** (all above,
  Enabled) + **2 Patches** (Enabled): `PNLF→XNLF`, `_OSI→XOSI`
  (`5F4F5349→584F5349`). Merged into the real `config.plist`
  2026-12-16 (see bullet below).
- Skipped SSDTTime items: FixHPET, PMC, PCI Bridge, IMEI (n/a);
  FixDMAR deferred to the VT-d/`DisableIoMapper` decision below.
- Nothing is tested in macOS yet. `EFI/` skeleton exists in the repo
  (below); the 9 `.aml` files are now in `EFI/OC/ACPI/` and the ACPI
  Adds/Patches are merged + enabled in `EFI/OC/config.plist` (see
  2026-12-16 bullet below), but no kexts are in it yet, the rest of
  `config.plist` is still Sample defaults, Drivers are filtered
  (2026-12-16, see bullet below), and Tools are filtered too
  (2026-12-16, see bullet below).
- **2026-12-15 downloads (local-only, git-ignored, at repo root):**
  OpenCore **1.0.8 DEBUG** (`OpenCore-1.0.8-DEBUG.zip` +
  `OpenCore-1.0.8-DEBUG/`, extracted flat then grouped into that folder;
  `ocvalidate.exe` verified exit 0 on `Sample.plist`) and
  **ProperTree** `master` source (`ProperTree-master.zip` +
  `ProperTree-master/` — upstream publishes no release assets; verified
  `ProperTree.py` parses under Python 3.15, launch via
  `ProperTree-master\ProperTree.bat`). `.gitignore` entries added in
  `d1427c3`.
- **2026-12-15 EFI skeleton committed (`e88a3a3`):** `EFI/` copied from
  `OpenCore-1.0.8-DEBUG\X64\EFI\` (source untouched), plus
  `EFI\OC\config.plist` = byte-identical copy of same-version
  `Docs\Sample.plist` (SHA256 `A58CA93E…96A58`). 52 drivers + 15 tools
  still present **unfiltered** — user will filter them later following
  the OC guide; only entries enabled in `config.plist` load.
  `.contentFlavour` (`OpenCore`) / `.contentVisibility` (`Disabled`)
  kept at stock defaults in `BOOT/` and `OC/` — inert under the
  Builtin text picker, relevant when OpenCanopy returns. Empty
  `ACPI/`/`Kexts/`/`Resources/` dirs exist on disk but are not
  git-tracked.
- **2026-12-16 ACPI merge committed (`3ef3b30`, pushed):** the 9 `.aml`
  files were copied `SSDTTime/Results/` → `EFI/OC/ACPI/` (SHA256 of
  every copy matches its source), then PatchMerge was run in
  non-overwrite mode (`SSDTTime\PatchMerge.bat`, target =
  `EFI/OC/config.plist`, Results folder auto-detected) →
  `SSDTTime/Results/config.plist`. Semantic plist diff vs. the original
  `EFI/OC/config.plist` (deep compare, not text): **only ACPI changed**
  — Booter/Kernel/Misc/NVRAM/PlatformInfo/UEFI and ACPI Quirks
  (`NormalizeHeaders = false`) are identical. `ACPI/Add` 16 entries /
  0 enabled → 21 / **9 enabled** (4 Sample placeholders sharing paths —
  `SSDT-ALS0`, `SSDT-EC`, `SSDT-PNLF`, `SSDT-SBUS-MCHC` — replaced;
  5 appended; 12 Sample entries remain disabled), `ACPI/Patch` 3 / 0 →
  5 / **2 enabled** (`PNLF→XNLF`, `_OSI→XOSI`), `ACPI/Delete` unchanged
  (2 / 0). The enabled entries are exactly equal (incl. order) to the
  `patches_OC.plist` entries. The merged output was then promoted to
  `EFI/OC/config.plist` (SHA256 `700F3891…D754BCB`; a temporary `.bak`
  was removed — the Sample original is recoverable via git). ocvalidate
  1.0.8 exit 0 ("No issues found") on the Results output, the original,
  and the promoted config. Note: PatchMerge's `plist.dump` rewriting
  makes the git diff noisy (359 insertions / 109 deletions) despite the
  semantic ACPI-only change.
- **2026-12-16 Drivers filtered:** all 52 Sample drivers walked
  one-by-one per the Dortania universal/laptop lists (Ice Lake page is
  the latest Dortania covers; Alder Lake adapts it). Rule set by user:
  mandatory drivers applied per guide by the agent, every other driver
  kept/removed only by user decision. **Kept + enabled (5 files =
  5 config entries, `ConnectDrivers=true`, all `LoadEarly=false`):**
  `OpenRuntime` (mandatory, verified), `HfsPlus` (mandatory; file was
  missing though Sample enables it — downloaded from
  acidanthera/OcBinaryData per Dortania link, 37,892 B, SHA256
  `A55B5FFF…36C31D8F`), `Ps2KeyboardDxe` (user-enabled: needed last
  time for the internal PS/2 keyboard `MSFT0001` in the Builtin picker),
  `ResetNvramEntry` + `FirmwareSettingsEntry` (user-enabled picker
  entries despite Sample `Enabled=false` defaults). **Removed 48
  original drivers** (files + entries): `OpenCanopy` (deferred for
  DEBUG per decision below), `OpenHfsPlus` (replaced by `HfsPlus`;
  Tahoe same-model/community evidence still prefers the proprietary
  driver), `Ps2Mouse`/`UsbMouse` (no graphical picker; the trackpad
  is I2C-HID driven by VoodooI2C in macOS — Verified in
  `hardware.md`), `XhciDxe`/`OpenUsbKbDxe`, `AudioDxe`,
  `ToggleSipEntry`, `CrScreenshotDxe`, the legacy/storage set
  (`BiosVideo`, `NvmExpressDxe`, `RamDiskDxe`, `OpenNtfsDxe`,
  `Ext4Dxe`, `OpenPartitionDxe`, `OpenLinuxBoot`, `OpenLegacyBoot`,
  `OpenVariableRuntimeDxe`, `RngDxe`, `DpcDxe`, `HiiDatabase`), the
  entire network-boot stack (20, batch-removed per user), and the
  VirtIO group (7, batch-removed per user). Also removed the orphan
  `ExFatDxe` disabled Sample entry (file never present) so folder ↔
  config match exactly. ocvalidate 1.0.8 exit 0 after every step and
  at the final state. Tools (15) still unfiltered — next pass.
- **2026-12-16 Tools filtered:** per Dortania universal base-files
  keep-list (only `OpenShell.efi`; laptop pages don't change the Tools
  list — latest laptop page is Ice Lake, Alder Lake uncovered).
  **Kept disabled (2 files = 2 config entries, both `Enabled=false`):**
  `OpenShell.efi` (Dortania keep; enable temporarily only for
  debugging) and `ResetSystem.efi` (Sample "Shutdown" entry; handy
  picker power-off). **Removed 13 files:** `BootKicker`, `ChipTune`,
  `CleanNvram` (dup of `ResetNvramEntry` driver), `ControlMsrE2`,
  `CsrUtil`, `FontTester`, `GopStop`, `KeyTester`, `ListPartitions`,
  `MmapDump`, `OpenControl`, `RtcRw`, `TpmInfo` — all remain in the
  local `OpenCore-1.0.8-DEBUG/` folder if ever needed. Also removed
  the dangling `memtest86/BOOTX64.efi` Sample entry (file never
  present) so folder ↔ config match exactly (2 ↔ 2). ocvalidate
  1.0.8 exit 0 at the final state.

## Decision made: use OpenCore DEBUG build for installation

- Download the **DEBUG** zip of one OpenCore version from
  [OpenCorePkg releases](https://github.com/acidanthera/OpenCorePkg/releases);
  use its `BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`.
  Do not mix versions between binaries and `Sample.plist`.
  RELEASE only logs WARN/ERROR (INFO compiled out) — insufficient for
  first-boot stalls on this experimental platform.
- **No OpenCanopy during debugging:** omit `OpenCanopy.efi`, set
  `Misc > Boot > PickerMode = Builtin` (text picker; keyboard only).
  Re-add RELEASE OpenCanopy + `PickerMode = External` only after stable.
- `Misc > Debug` for install: `AppleDebug=true`, `ApplePanic=true`,
  `DisableWatchdog=true`, `Target=67` (0x01+0x02+0x40),
  `DisplayLevel=2147483714` (0x80000042); keep `keepsyms=1` in boot-args.
  Log lands as `opencore-*.txt` on the EFI partition.
- After a stable install: swap same-version RELEASE binaries back and set
  `Target=0`, `AppleDebug/ApplePanic=false`.

## Next steps (in order)

> Scope note 2026-12-16: an installer USB already exists
> (user-reported; creation method not recorded). Focus is building
> the OpenCore EFI only — Steps 3–4 below, then the Step 5 first-boot
> test using that USB. Install-media creation is done/out of scope;
> the disk plan stays undecided until the actual install step.
>
> **Update 2026-12-18:** Steps 1–4 are done — EFI fully assembled
> (21 top-level kexts / 25 entries, CPUID Ice Lake spoof, ForbiddenItlwm
> native Wi-Fi). Only Step 5 first-boot test remains
> (Installer Wi-Fi join, CPUID-spoof boot check, then post-install
> items/USB mapping/sleep). The numbered items below are kept as
> historical planning context.

1. ~~**Create the EFI skeleton + `config.plist`**~~ **PARTLY DONE
   2026-12-15 (`e88a3a3`); ACPI merge DONE 2026-12-16 (`3ef3b30`):**
   skeleton copied from DEBUG `X64\EFI\` and same-version
   `Docs/Sample.plist` → `EFI/OC/config.plist`; the 9 `.aml` files are
   copied into `EFI/OC/ACPI/` and merged (9 Adds + 2 Patches, enabled)
   into `config.plist` via PatchMerge, ocvalidate-clean. Drivers +
   Tools filtering DONE 2026-12-16 (see status bullets);
   `knowledge/opencore-efi.md` created + indexed in `AGENTS.md`
   2026-12-16. **Step 1 complete** — remaining `config.plist` section
   editing is Step 4. (Dortania "Creating your config.plist".)
2. ~~**Settle pending decisions first** (`knowledge/compatibility.md` #1/#2)~~
   **DECIDED 2026-12-16:** experimental Tahoe 26 + WhateverXe path
   (Reported, same-model repo
   `kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh`), not vanilla/VESA.
   This drives SMBIOS, boot-args (`-allow3d -disablegfxfirmware` core for
   WhateverXe; DVMT 60 MB fallback `-igfxdvmt` +
   `framebuffer-stolenmem=0000C003` if needed — BIOS exposes no DVMT/CFG
   Lock setting, Reported in `bios.md`), and kernel quirks
   (`ProvideCurrentCpuInfo` for Alder Lake hybrid topology).
   Dortania's vanilla laptop guide ends at Ice Lake — adapt, don't copy
   a same-model EFI wholesale; same-model display override (`0x14e5`)
   does **not** match this unit's panel (`0x1468`, see `hardware.md`).
3. **Gather kexts/drivers** matched to the chosen macOS target (create
   `knowledge/kexts.md` then): Lilu, VirtualSMC (+SMCBatteryManager,
   SMCProcessor as needed), WhateverGreen/WhateverXe, AppleALC
   (ALC256 layout-id 41 Reported), VoodooI2C+GPIO (I2C-HID trackpad),
   VoodooPS2 (keyboard), BrightnessKeys, NVMeFix, IntelMausiEthernet (I219-V),
   itlwm/AirportItlwm (AX201), IntelBluetoothFirmware + patcher/fixup,
   CpuTopologyRebuild (Alder P/E topology), RestrictEvents as needed;
   drivers HfsPlus + OpenRuntime (no OpenCanopy per above). USB map
   (USBToolBox/UTBMap) only after mapping in macOS — see
   `knowledge/usb-mapping.md` (Windows plug tests done, macOS map pending).
4. **Build `config.plist` sections** in guide order: ACPI (9 Adds +
   2 Patches already merged 2026-12-16; decide DMAR: `DisableIoMapper` quirk vs
   FixDMAR — VT-d Reported enabled, no CFG Lock toggle; also
   `SecureBootModel` vs BIOS Secure Boot Reported enabled — decide, do
   not guess), Kernel (kexts in load order + quirks), Booter, Misc
   (Debug values above), NVRAM (boot-args), PlatformInfo (generate your
   own SMBIOS serials with GenSMBIOS — **never commit serial/MLB/ROM/UUID**),
   UEFI (drivers). Validate with `ocvalidate` (same version as binaries).
5. **First boot + test checklist** (using the existing installer
   USB), logging each attempt in
   `knowledge/install-log.md`: installer reaches GUI? brightness slider/
   keys (PNLF), EC attach (no hang), RTC clock advancing (RTCAWAC),
   all USB ports incl. TXHC USB-C (USB-Reset covers XHCI.RHUB only),
   battery % (real EC0 path), internal mic (expected dead — Intel SST),
   sleep (S0ix only firmware; same-model DEEPIDLE is fork-specific,
   Reported — expect sleep issues). File symptoms → fixes in
   `knowledge/troubleshooting.md`.

## Repo conventions to keep

- One topic = one flat file in `knowledge/`; update existing files, log
  dated entries, mark claims Verified/Reported/Unknown (`AGENTS.md` rules).
- `SSDTTime/` (dump + generated SSDTs) stays git-ignored/local.
- Commit style: `docs: …` / `chore: …`, as in recent history.

## Progress log

- 2026-12-15 — Downloaded + extracted OpenCore 1.0.8 DEBUG and
  ProperTree master at repo root (git-ignored); `ocvalidate` exit 0 on
  `Sample.plist`, ProperTree parses under Python 3.15. Committed
  `.gitignore` in `d1427c3`, pushed.
- 2026-12-15 — Created `EFI/` skeleton from DEBUG `X64\EFI\` +
  same-version `Sample.plist` as `EFI/OC/config.plist` (hash-verified
  identical); committed `e88a3a3`, pushed. Drivers/tools unfiltered by
  design (to filter per OC guide); nothing edited in config yet,
  nothing booted.
- 2026-12-16 — Copied the 9 SSDTs `SSDTTime/Results/` →
  `EFI/OC/ACPI/` (SHA256-verified per file). Ran PatchMerge
  (non-overwrite) merging `patches_OC.plist` (9 Adds + 2 Patches) into
  a copy of the Sample config; deep plist diff confirmed an ACPI-only
  change (Add 16/0 → 21/9 enabled, Patch 3/0 → 5/2 enabled, Delete and
  all other sections identical). ocvalidate 1.0.8 exit 0 on the merged
  output. Promoted it to `EFI/OC/config.plist` (SHA256
  `700F3891…D754BCB`), re-validated exit 0, removed the temporary
  `.bak` (original recoverable via git). Committed `3ef3b30`
  (`chore: merge 9 SSDTs and ACPI patches into config.plist`), pushed;
  working tree clean. Still nothing booted; Drivers/Tools filtering,
  `knowledge/opencore-efi.md`, and Decisions #1/#2 remain open.
- 2026-12-16 — Decisions #1/#2 decided by user: Tahoe 26 + WhateverXe
  (experimental Alder Lake build, not vanilla/VESA); recorded in
  `knowledge/compatibility.md`. Decisions #3 (install media) and #4
  (disk plan) remain open. Next: finish Step 1 remainder (filter
  Drivers/Tools, `knowledge/opencore-efi.md`), then Step 3 (Tahoe-matched
  kexts) and Step 4 (`config.plist`: `-allow3d -disablegfxfirmware`,
  `ProvideCurrentCpuInfo`, SMBIOS).
- 2026-12-16 — Drivers filtering DONE (one-by-one walkthrough, 52/52):
  `EFI/OC/Drivers/` reduced to the 5 enabled drivers listed in the
  status bullet; 48 Sample drivers and the orphan `ExFatDxe` entry
  removed; `HfsPlus.efi` added from OcBinaryData (SHA256
  `A55B5FFF…36C31D8F`). Final `ocvalidate` 1.0.8 exit 0, config
  Drivers entries (5 enabled) exactly match files on disk. Supersedes
  the Step-1 remainder above: Tools filtering and
  `knowledge/opencore-efi.md` remain open. Nothing booted yet.
- 2026-12-16 — Tools filtering DONE (proposal presented one-by-one,
  accepted by user): `EFI/OC/Tools/` reduced 15 → 2 files
  (`OpenShell.efi`, `ResetSystem.efi`, kept disabled per Sample);
  13 tool files removed (listed in the status bullet; copies remain
  in the git-ignored `OpenCore-1.0.8-DEBUG/` tree) and the dangling
  `memtest86` config entry removed. `ocvalidate` 1.0.8 exit 0;
  config Tools entries (2) exactly match files on disk. Supersedes
  the remainder above: only `knowledge/opencore-efi.md` remains open
  in Step 1. Nothing booted yet.
- 2026-12-16 — `knowledge/opencore-efi.md` created (from
  `templates/note.md`) + one `AGENTS.md` index row (planned-topic
  line removed). Records EFI layout (1.0.8 DEBUG), ACPI merge,
  filtered Drivers (5 enabled) and Tools (2 kept disabled), planned
  Misc > Debug values (marked NOT yet set), and Unknowns for the
  remaining config sections. Facts re-verified on disk same day.
  Step 1 now complete; next is Step 3 (kexts) / Step 4 (config
  sections). Nothing booted yet.
- 2026-12-16 — User reported an installer USB already exists:
  install-media creation removed from remaining work (Decision #3 in
  `knowledge/compatibility.md` superseded; method not recorded).
  Scope narrowed to building the OpenCore EFI only (Steps 3–4, then
  Step 5 first-boot test on the existing USB). Disk plan (#4) still
  undecided, deferred to the install step. Nothing booted yet.
- 2026-12-18 — **EFI config build completed.** Installed 20 upstream kext
  bundles (Lilu 1.7.2, AMFIAnchor 0.1.2 + injector, VirtualSMC 1.3.8 +
  SMCBatteryManager/SMCProcessor, WhateverXe 0.9.0, AppleALC 1.9.8,
  ECEnabler 1.0.6, BrightnessKeys 1.0.3, RestrictEvents 1.1.6, NVMeFix
  1.1.3, CpuTopologyRebuild 2.0.2, IntelMausi 1.0.8, VoodooPS2Controller
  2.3.7 + Keyboard plugin, VoodooI2C 2.9.1 + Services/GPIO/Input plugins,
  VoodooI2CHID, IntelBluetoothFirmware/IntelBTPatcher 2.4.0,
  BlueToolFixup 2.7.2); patched VoodooI2C Info.plist with one Alder Lake
  PCI personality (`8086:51C5`); 24 enabled `Kernel > Add` entries.
  Set Booter/Kernel/DeviceProperties/Misc/NVRAM/PlatformInfo/UEFI per
  decisions; generated local-only SMBIOS `MacBookPro16,2` hidden with
  skip-worktree, committed config has placeholders. Updated
  `knowledge/kexts.md` (new), `opencore-efi.md`, `compatibility.md`,
  `bios.md`, `AGENTS.md`. `ocvalidate` 1.0.8 exit 0 on both configs;
  parity verified. Nothing booted yet — next is Step 5 first-boot test
  after disabling BIOS Secure Boot.
- 2026-12-18 (update) — Per user: CPUID spoof to 10th-gen Ice Lake
  (`Cpuid1Data=e5060700…`, `Cpuid1Mask=ffffffff00000000…`) added in
  `Kernel > Emulate`; added native Wi-Fi `AirportItlwm.kext` 2.4.0
  (laobamac/itlwm `v2.4.0-alpha` Tahoe release, SHA256
  `a5d098e6752592435c021aa6e8d08c64ee6aab9f2786660a6c72d7af1218fcf9`,
  AX201 `8086:51F0` match, x86_64) to `EFI/OC/Kexts/` and `Kernel > Add`
  #2 (`MinKernel=25.0.0`, `MaxKernel=25.99.99`, no boot-arg/HeliPort).
  Now 21 top-level kext bundles / 25 entries. `ocvalidate` 1.0.8 exit 0
  on placeholder and local real-SMBIOS configs; parity verified
  25/25 kernel, 21/21 top-level kexts. Updated `knowledge/kexts.md`,
  `opencore-efi.md`, `compatibility.md`, `AGENTS.md`, `HANDOFF.md`.
  Nothing booted yet — next: first boot + Installer Wi-Fi join test.
- 2026-12-18 (update) — Per user ("I used to boot into recovery mode
  installer macOS with this kext ForbiddenItlwm"): replaced AirportItlwm
  with `ForbiddenItlwm.kext` 0.8.0-alpha.1 (retropineaple/ForbiddenItlwm
  `v0.8.0-alpha.1` Tahoe release, SHA256
  `fa90e0cdf6266542ab7fe9f0f29167481305776c9206bb3276b7736741f14d10`,
  matches upstream SHA256SUMS; AX201 `8086:51F0` match in IOPCIMatch,
  x86_64) in `EFI/OC/Kexts/` and `Kernel > Add` #2 (`MinKernel=25.0.0`,
  `MaxKernel=25.99.99`, no HeliPort). Wi-Fi-only: no `BTLEAdvFixup`, no
  `-btleadv`, `IntelBTPatcher` kept enabled; boot-args and
  `DisableIoMapper=true` unchanged. AirportItlwm removed from EFI (local
  staging only as fallback). Still 21 top-level kext bundles / 25 entries.
  `ocvalidate` 1.0.8 exit 0 on placeholder and local real-SMBIOS configs;
  parity 25/25 kernel, 21/21 top-level kexts. Updated `knowledge/kexts.md`,
  `opencore-efi.md`, `compatibility.md`, `AGENTS.md`, `HANDOFF.md`.
  Nothing booted yet — next: first boot + Recovery/Installer Wi-Fi join
  test.
