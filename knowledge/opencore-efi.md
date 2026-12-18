# OpenCore EFI — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-18
- Status: In progress — DEBUG 1.0.8 EFI fully assembled (ACPI 9 SSDTs,
  5 drivers, 2 tools kept disabled, 21 top-level kext bundles / 25
  `Kernel > Add` entries, CPUID spoofed to 10th-gen Ice Lake, native
  ForbiddenItlwm Wi-Fi, `config.plist` sections built). Verified on disk
  2026-12-18: `ocvalidate` 1.0.8 exit 0; **nothing booted yet**
- Secrets: real SMBIOS values exist only in the local working copy;
  committed `config.plist` keeps placeholders (see "Secrets" below)

## Summary

`EFI/` is built from OpenCore **1.0.8 DEBUG** (`X64\EFI\` + same-version
`Sample.plist` as starting config). The config now targets experimental
**Tahoe 26 + WhateverXe 0.9.0** per
[compatibility.md](compatibility.md); kext details and load order are in
[kexts.md](kexts.md), SSDT/patch purposes in
[acpi-ssdts.md](acpi-ssdts.md). Everything below was validated with the
same-version `ocvalidate` (exit 0, "No issues found") on both the
committed placeholder config and the local config with real SMBIOS.

## Details

| Item | Value | How verified / source |
|---|---|---|
| Skeleton source | Copied from `OpenCore-1.0.8-DEBUG\X64\EFI\`; initial `config.plist` = byte-identical copy of same-version `Docs\Sample.plist` | Verified 2026-12-15 — hash check; commit `e88a3a3` |
| DEBUG vs RELEASE | DEBUG stays for install/first-boot debugging; swap same-version RELEASE binaries + `Target=0`, `AppleDebug/ApplePanic=false` only after a stable install. Never mix versions | Decision 2026-12-16 — `HANDOFF.md` |
| Picker | `PickerMode=Builtin` (text picker, keyboard only); no `OpenCanopy.efi` while debugging. `ShowPicker=true`, `Timeout=5`, `HideAuxiliary=true`, `PickerAttributes=17`, `LauncherOption=Disabled`, `LauncherPath=Default`, `TakeoffDelay=0` | Verified 2026-12-18 — `config.plist` `Misc > Boot`; decisions |
| Validation | `OpenCore-1.0.8-DEBUG\Utilities\ocvalidate\ocvalidate.exe EFI\OC\config.plist` → exit 0, "No issues found" (both placeholder and local-real-SMBIOS config) | Verified 2026-12-18 |
| Final local config apply | Real SMBIOS is written into the working-tree config only, then `git update-index --skip-worktree EFI/OC/config.plist` keeps it out of `git status`/commits. Before any later commit that touches `config.plist`, restore placeholders or unset skip-worktree carefully | Verified procedure 2026-12-18; repo rule 6 |

### EFI layout (on disk 2026-12-18)

| Path | Contents |
|---|---|
| `EFI/BOOT/BOOTx64.efi` | Stock 1.0.8 DEBUG bootloader |
| `EFI/OC/OpenCore.efi` | OpenCore 1.0.8 DEBUG binary |
| `EFI/OC/config.plist` | Fully built config; committed copy has placeholder SMBIOS, local working copy has real SMBIOS (skip-worktree) |
| `EFI/OC/ACPI/` | 9 SSDTs: `SSDT-PNLF`, `SSDT-EC`, `SSDT-USBX`, `SSDT-RTCAWAC`, `SSDT-USB-Reset`, `SSDT-XOSI`, `SSDT-SBUS-MCHC`, `SSDT-PLUG-ALT`, `SSDT-ALS0` (9 enabled Adds + 2 enabled patches `PNLF→XNLF`, `_OSI→XOSI`; 12 disabled Sample Adds remain) |
| `EFI/OC/Drivers/` | 5 enabled drivers: `OpenRuntime.efi`, `HfsPlus.efi`, `Ps2KeyboardDxe.efi`, `ResetNvramEntry.efi`, `FirmwareSettingsEntry.efi` |
| `EFI/OC/Tools/` | 2 files kept disabled: `OpenShell.efi`, `ResetSystem.efi` |
| `EFI/OC/Kexts/` | 21 top-level kext bundles (incl. nested plugins); 25 enabled `Kernel > Add` entries — see [kexts.md](kexts.md) |

### Config sections (set 2026-12-18)

**Booter > Quirks:** `AvoidRuntimeDefrag=true`, `EnableWriteUnprotector=false`,
`ProtectUefiServices=true`, `EnableSafeModeSlide=true`,
`ProvideCustomSlide=true`, `RebuildAppleMemoryMap=true`,
`SetupVirtualMap=true`, `SyncRuntimePermissions=true`,
`FixupAppleEfiImages=true`, `DevirtualiseMmio=false`,
`ResizeAppleGpuBars=-1`, `ProtectMemoryRegions=false`. (`DevirtualiseMmio`
stays false per this ASUS unit / same-model Reported config; Ice Lake
Dortania page enables it — needs test.)

**Kernel > Quirks:** `AppleXcpmCfgLock=true` (BIOS has no CFG Lock toggle),
`DisableIoMapper=true` (VT-d reported enabled; avoids needing FixDMAR),
`DisableLinkeditJettison=true`, `CustomSMBIOSGuid=true`,
`DisableRtcChecksum=true`, `PanicNoKextDump=true`,
`PowerTimeoutKernelPanic=true`, `ProvideCurrentCpuInfo=true` (Alder Lake hybrid topology),
`ExtendBTFeatureFlags=false`, `XhciPortLimit=false`,
`SetApfsTrimTimeout=-1`. `Emulate`: `Cpuid1Data=<e5060700000000000000000000000000>`
+ `Cpuid1Mask=<ffffffff000000000000000000000000>` spoof CPUID(1) EAX to
`0x000706E5` — 10th-gen Ice Lake, the CPU generation used by
`MacBookPro16,2` (same as the same-model kohaku Reported config; user
requirement 2026-12-18), masking only EAX so EBX/ECX/EDX stay native;
`DummyPowerManagement=false`. `ProvideCurrentCpuInfo` and
`CpuTopologyRebuild` remain for this Alder Lake 2P+8E CPU.
`Scheme`: Sample defaults (`FuzzyMatch=true`, `KernelArch=Auto`,
`KernelCache=Auto`, `CustomKernel=false`).

**DeviceProperties > Add:** `PciRoot(0x0)/Pci(0x2,0x0)`:
`framebuffer-patch-enable=<01000000>`,
`framebuffer-stolenmem=<0000C003>` (DVMT 60 MB fallback, paired with
`-igfxdvmt`; no `AAPL,ig-platform-id`/`device-id` spoof for `4628`);
`PciRoot(0x0)/Pci(0x1F,0x3)`: `layout-id=<29000000>` (41, ALC256).
The Sample `PciRoot(0x0)/Pci(0x1b,0x0)` entry was removed.

**Misc > Debug (install logging):** `AppleDebug=true`, `ApplePanic=true`,
`DisableWatchDog=true`, `DisplayDelay=0`, `Target=67` (0x43 = log enable +
console + file), `DisplayLevel=2147483714` (0x80000042 = ERROR|WARN|INFO),
`LogModules=*`, `SysReport=false`. Logs land as `opencore-YYYY-MM-DD-HHMMSS.txt`
and `panic-YYYY-MM-DD-HHMMSS.txt` on the EFI partition.

**Misc > Security:** `SecureBootModel=Disabled` (Dortania Tahoe guidance),
`Vault=Optional`, `ScanPolicy=0` (install USB visible),
`DmgLoading=Signed`, `ExposeSensitiveData=6`, `BlacklistAppleUpdate=true`,
`AllowSetDefault=false`, `EnablePassword=false`, `AuthRestart=false`,
`ApECID=0`, `HaltLevel=0` (so OpenCore does not halt the CPU on
`DEBUG_ERROR` even though `Target` bit 0 is set — keeps a panic from
freezing the machine and lets macOS auto-restart). Note: BIOS **Secure
Boot must be disabled** to load unsigned OpenCore — see
[bios.md](bios.md).

**NVRAM:** `boot-args = -v keepsyms=1 -allow3d -disablegfxfirmware -igfxdvmt`
(no `debug=0x100` — that would disable macOS kernel panic auto-restart; no
old `amfi=0x80`/`AMFIPass`); `csr-active-config=<03080000>`;
`prev-lang:kbd=<72752d52553a323532>` (ru-RU:252); `run-efi-updater=No`;
`WriteFlash=true`; Delete `7C436110-...` removes/refreshes `boot-args`,
`csr-active-config`, `ForceDisplayRotationInEFI`. Native Wi-Fi
(`ForbiddenItlwm.kext` 0.8.0-alpha.1, retropineaple Tahoe fork) needs no
boot-arg; `-btleadv` is not set (no `BTLEAdvFixup`; `IntelBTPatcher`
kept) and optional `-itlwmwpa3` is not set.

**PlatformInfo:** `SystemProductName=MacBookPro16,2`, `Automatic=true`,
`UpdateSMBIOSMode=Custom` (with Kernel `CustomSMBIOSGuid=true`),
`UpdateDataHub/UpdateNVRAM/UpdateSMBIOS=true`, `SpoofVendor=true`,
`AdviseFeatures=false`, `ProcessorType=0`, `MaxBIOSVersion=false`,
`UseRawUuidEncoding=false`. Serial/MLB/ROM/UUID generated locally
(2026-12-18, `macserial.exe -m MacBookPro16,2`) and **not committed**.

**UEFI > Quirks / APFS:** `ReleaseUsbOwnership=true` (Dortania laptop
recommendation / both Alder Lake reference configs), `RequestBootVarRouting=true`,
`ResizeGpuBars=-1`, `EnableVectorAcceleration=true`. APFS:
`EnableJumpstart=true`, `GlobalConnect=false`, `HideVerbose=true`,
`JumpstartHotPlug=false`, `MinDate=0`, `MinVersion=0` (OpenCore 1.0.8
recommended defaults for current APFS; `-1` strongly discouraged by docs).
`ConnectDrivers=true`; `AppleInput.AppleEvent=Builtin`;
`Output.ProvideConsoleGop=true`, `TextRenderer=BuiltinGraphics`,
`Resolution=Max`; `ProtocolOverrides.FirmwareVolume=true`.

### Secrets handling (repo rule 6)

- Committed `EFI/OC/config.plist` keeps Sample placeholders:
  serial `W00000000001`, MLB `M0000000000000001`, ROM `112233445566`,
  UUID all zeroes. It passes `ocvalidate`.
- Local working copy (not committed, hidden with
  `git update-index --skip-worktree EFI/OC/config.plist`) contains the
  fresh generated MacBookPro16,2 serial + MLB, a random 6-byte ROM and a
  random UUID v4; it also passes `ocvalidate`.
- User earlier asked to "ensure the serial is invalid when checking
  checkcoverage of Apple" (2026-12-16), then on 2026-12-18 said
  "you can ignore the checkcoverage apple". So Apple checkcoverage
  validation is **not** a requirement for the generated serial; do not
  rely on it. Still never reuse someone else's SMBIOS or commit these
  values.
- To edit/commit `config.plist` later: first save real values locally,
  restore placeholder values (`git show HEAD:EFI/OC/config.plist`) or
  unset skip-worktree, commit, then re-apply real values locally and
  re-enable skip-worktree.

### Existing validation evidence (2026-12-18)

- `Python 3.15 verify_efi.py` (local temp): 25 enabled Kernel Adds = 25
  bundle/executable/Info.plist checks OK; 21 top-level kexts = 21
  referenced; ACPI 9 enabled = 9 files; Drivers 5 enabled = 5 files;
  Tools 2 kept disabled = 2 files; VoodooI2C `Info.plist` contains
  `VoodooI2CPCIAlderLakeController`; `ForbiddenItlwm.kext` x86_64 kext
  bundle present with `0x51F08086` AX201 PCI match in its Info.plist.
- `ocvalidate.exe` 1.0.8: exit 0 on final committed-placeholder config
  and on final local-real-SMBIOS config.
- Kext archive hashes and VoodooI2C Info.plist patch hashes are in
  [kexts.md](kexts.md).

## Unknowns

- [x] Kernel section kexts/load order/quirks built (`ProvideCurrentCpuInfo`
      enabled) — 2026-12-18
- [x] CPUID spoof to 10th-gen Ice Lake (`MacBookPro16,2` CPU generation)
      set in `Kernel > Emulate` per user requirement — 2026-12-18; not
      booted yet (watch for boot/panic regressions; EAX-only mask)
- [x] Booter quirks set — 2026-12-18 (but runtime behavior untested;
      `DevirtualiseMmio=false` vs Dortania Ice Lake `true` needs test)
- [x] Misc > Debug install values — set 2026-12-18
- [x] NVRAM boot-args set — 2026-12-18
- [x] PlatformInfo SMBIOS generated locally with placeholders committed
      — 2026-12-18
- [x] Secure Boot / `SecureBootModel=Disabled` decision + BIOS note —
      2026-12-18 (see [bios.md](bios.md))
- [x] DMAR decision `DisableIoMapper=true` + `AppleXcpmCfgLock=true`
      — 2026-12-18
- [ ] Everything is untested in macOS — first-boot test pending:
      verbose boot, picker, ACPI/SMBIOS logs, WhateverXe display,
      VoodooI2C touchpad attach, audio layout 41, Bluetooth, battery
- [ ] Native Wi-Fi (`ForbiddenItlwm.kext` 0.8.0-alpha.1 retropineaple
      Tahoe fork; user reports prior Recovery/Installer boots with it):
      injects and joins WPA2 network from Recovery/Installer on AX201;
      check boot log / Wi-Fi menu; if needed test `DisableIoMapper=false`
      or laobamac AirportItlwm fallback; WPA3-only needs optional
      `-itlwmwpa3` (not set; no AirDrop/BTLE without BTLEAdvFixup +
      `-btleadv`)
- [ ] After first successful boot: run `ioreg -r -c AMFIAnchor -l`
      (`InstallStatus=1`), inspect `opencore-*.txt` / `panic-*.txt` from
      EFI, install `WhateverXe-Graphics-0.4.6.pkg` in macOS
- [ ] USB map / port check and S0ix sleep behavior (expected issues)
- [ ] RELEASE swap timing after a stable install
- [ ] Existing installer USB: whether it carries its own OpenCore EFI or
      only installer media — put this repo's EFI on the USB/ESP or use it
      as intended before first boot (confirm contents)

## log

- 2026-12-15 — EFI skeleton created from OpenCore 1.0.8 DEBUG +
  same-version `Sample.plist` (hash-verified); committed `e88a3a3`.
- 2026-12-16 — 9 SSDTs copied to `EFI/OC/ACPI/` and ACPI Adds/Patches
  merged into `config.plist` via PatchMerge (ACPI-only semantic diff);
  committed `3ef3b30`.
- 2026-12-16 — Drivers filtered 52 → 5 enabled; committed `98833d1`.
- 2026-12-16 — Tools filtered 15 → 2 kept-disabled (+ dangling
  `memtest86` entry removed); committed `039819d`.
- 2026-12-16 — Created from `templates/note.md`. Current-state facts
  re-verified on disk the same day; `ocvalidate` 1.0.8 exit 0.
- 2026-12-16 — User reported an installer USB already exists (method not
  recorded); scope narrowed to EFI build only.
- 2026-12-18 — Completed config build: installed 20 kext bundles (24
  `Kernel > Add` entries), patched VoodooI2C Info.plist for Alder Lake
  (`8086:51C5`), set Booter/Kernel/DeviceProperties/Misc/NVRAM/PlatformInfo/
  UEFI per decisions above; generated fresh local SMBIOS hidden from git
  with skip-worktree; placeholders remain in committed config.
  `ocvalidate` 1.0.8 exit 0 on both configs; file ↔ config parity
  verified (24/24 kernel, 20/20 top-level kexts, 9/9 ACPI, 5/5 drivers,
  2/2 disabled tools). Nothing booted yet.
- 2026-12-18 — Per user ("CPU spoof to a gen 10 that uses MacBookPro16,2"
  + native Wi-Fi kext that works in Installer without an app): set
  `Kernel > Emulate > Cpuid1Data=e5060700…` / `Cpuid1Mask=ffffffff00000000…`
  (Ice Lake 0x000706E5 EAX spoof); added `AirportItlwm.kext` 2.4.0
  (laobamac Tahoe fork, native WCL, AX201 `8086:51F0` in IOPCIMatch,
  no Lilu/HeliPort) to `EFI/OC/Kexts/` and `Kernel > Add` #2 with
  `MinKernel=25.0.0`, `MaxKernel=25.99.99`; boot-args and
  `DisableIoMapper=true` unchanged. Now 21 top-level bundles / 25
  entries. `ocvalidate` 1.0.8 exit 0 on placeholder and real-SMBIOS local
  configs; parity 25/25 kernel, 21/21 top-level kexts. Nothing booted yet.
- 2026-12-18 — Per user ("I used to boot into recovery mode installer
  macOS with this kext ForbiddenItlwm"): swapped `AirportItlwm.kext` 2.4.0
  for `ForbiddenItlwm.kext` 0.8.0-alpha.1 (retropineaple Tahoe fork, native
  WCL, AX201 `8086:51F0` in IOPCIMatch, x86_64, no HeliPort) in
  `EFI/OC/Kexts/` and `Kernel > Add` #2 with `MinKernel=25.0.0`,
  `MaxKernel=25.99.99`; Wi-Fi-only (no `BTLEAdvFixup`/`-btleadv`,
  `IntelBTPatcher` kept). CPUID Ice Lake spoof, boot-args and
  `DisableIoMapper=true` unchanged. 21 top-level bundles / 25 entries.
  `ocvalidate` 1.0.8 exit 0 on placeholder and local real-SMBIOS configs;
  parity 25/25 kernel, 21/21 top-level kexts. Nothing booted yet.
