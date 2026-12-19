# OpenCore EFI — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-20
- Status: In progress — OpenCore 1.0.8 **RELEASE** EFI assembled (ACPI 9
  SSDTs, 5 drivers, 1 tool (`OpenShell`, auxiliary), 19 top-level kext
  bundles / 23 `Kernel > Add` entries after the 2026-12-20 audit cleanup,
  CPUID spoofed to 10th-gen Comet Lake, native
  ForbiddenItlwm Wi-Fi, `config.plist` sections built). Swapped from
  DEBUG to RELEASE 2026-12-19 and validated: `ocvalidate` 1.0.8 exit 0;
  **boots to macOS Base System** (Recovery/Installer boot logged
  2026-12-19; full install not yet done)
- Secrets: real SMBIOS values exist only in the local working copy;
  committed `config.plist` keeps placeholders (see "Secrets" below)

## Summary

`EFI/` was built from OpenCore **1.0.8 DEBUG** and converted to
same-version **1.0.8 RELEASE** on 2026-12-19 (`X64\EFI\` binaries;
`Sample.plist` was the starting config). The config now targets experimental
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
| DEBUG vs RELEASE | **Converted to RELEASE 2026-12-19**: same-version `OpenCore-1.0.8-RELEASE\X64\EFI` binaries for `BOOTx64.efi`, `OpenCore.efi`, the 4 package drivers and 2 tools; `HfsPlus.efi` kept (not part of OpenCorePkg). `Target=0`, `DisplayLevel=0`, `AppleDebug/ApplePanic=false`; `DisableWatchDog=true` kept. Never mix versions | Verified 2026-12-19 — SHA256 parity with release package; `ocvalidate` exit 0 |
| Picker | `PickerMode=Builtin` (text picker, keyboard only); no `OpenCanopy.efi` while debugging. `ShowPicker=true`, `Timeout=5`, `HideAuxiliary=true`, `PickerAttributes=17`, `LauncherOption=Disabled`, `LauncherPath=Default`, `TakeoffDelay=0` | Verified 2026-12-18 — `config.plist` `Misc > Boot`; decisions |
| Validation | `OpenCore-1.0.8-RELEASE\Utilities\ocvalidate\ocvalidate.exe EFI\OC\config.plist` → exit 0, "No issues found" (local-real-SMBIOS config, 2026-12-19); DEBUG validator exit 0 on both configs 2026-12-18 | Verified 2026-12-19 |
| Final local config apply | Real SMBIOS is written into the working-tree config only, then `git update-index --skip-worktree EFI/OC/config.plist` keeps it out of `git status`/commits. Before any later commit that touches `config.plist`, restore placeholders or unset skip-worktree carefully | Verified procedure 2026-12-18; repo rule 6 |

### EFI layout (on disk 2026-12-20)

| Path | Contents |
|---|---|
| `EFI/BOOT/BOOTx64.efi` | Stock 1.0.8 RELEASE bootloader |
| `EFI/OC/OpenCore.efi` | OpenCore 1.0.8 RELEASE binary (626,688 bytes vs 868,352 DEBUG) |
| `EFI/OC/config.plist` | Fully built config; committed copy has placeholder SMBIOS, local working copy has real SMBIOS (skip-worktree) |
| `EFI/OC/ACPI/` | 9 SSDTs: `SSDT-PNLF`, `SSDT-EC`, `SSDT-USBX`, `SSDT-RTCAWAC`, `SSDT-USB-Reset`, `SSDT-XOSI`, `SSDT-SBUS-MCHC`, `SSDT-PLUG-ALT`, `SSDT-ALS0` (9 enabled Adds + 2 enabled patches `PNLF→XNLF`, `_OSI→XOSI`; disabled Sample Adds/Deletes/Patches removed 2026-12-20) |
| `EFI/OC/Drivers/` | 5 enabled drivers: `OpenRuntime.efi`, `HfsPlus.efi`, `Ps2KeyboardDxe.efi`, `ResetNvramEntry.efi`, `FirmwareSettingsEntry.efi`. All RELEASE 1.0.8 except `HfsPlus.efi` (Apple HFS+ driver, not part of OpenCorePkg) |
| `EFI/OC/Tools/` | `OpenShell.efi` (RELEASE 1.0.8), **enabled** 2026-12-20 as auxiliary entry "UEFI Shell" (hidden until Space in picker); `ResetSystem.efi` deleted 2026-12-20 |
| `EFI/OC/Kexts/` | 19 top-level kext bundles (incl. nested plugins); 23 enabled `Kernel > Add` entries (ECEnabler + RestrictEvents removed 2026-12-20) — see [kexts.md](kexts.md) |

### Config sections (set 2026-12-18)

**Booter > Quirks:** `AvoidRuntimeDefrag=true`, `EnableWriteUnprotector=false`,
`ProtectUefiServices=true`, `EnableSafeModeSlide=false`,
`ProvideCustomSlide=false` (both were `true` until 2026-12-20: boot log
said `All slides are usable!`; `EnableSafeModeSlide` requires
`ProvideCustomSlide`, so `ocvalidate` forces them together),
`RebuildAppleMemoryMap=true`,
`SetupVirtualMap=true`, `SyncRuntimePermissions=true`,
`FixupAppleEfiImages=true`, `DevirtualiseMmio=false`,
`ResizeAppleGpuBars=-1`, `ProtectMemoryRegions=false`. (`DevirtualiseMmio`
stays false per this ASUS unit / same-model Reported config; Ice Lake
Dortania page enables it — needs test.)

**Kernel > Quirks:** `AppleXcpmCfgLock=true` (BIOS has no CFG Lock toggle),
`DisableIoMapper=true` (kept even though VT-d is now disabled in BIOS —
harmless, patch still applies; avoids needing FixDMAR if VT-d is re-enabled;
2026-12-20 audit proposed `false` per Dortania, user chose to **keep
`true`** as a safety net for ForbiddenItlwm Wi-Fi),
`DisableLinkeditJettison=true`, `CustomSMBIOSGuid=false` (was `true`
until 2026-12-20),
`DisableRtcChecksum=false` (was `true` until 2026-12-20; re-enable only if
BIOS resets after a macOS shutdown), `PanicNoKextDump=true`,
`PowerTimeoutKernelPanic=true`, `ProvideCurrentCpuInfo=true` (Alder Lake hybrid topology),
`ExtendBTFeatureFlags=false`, `XhciPortLimit=false`,
`SetApfsTrimTimeout=-1`. `Emulate`: `Cpuid1Data=<55060a00000000000000000000000000>`
+ `Cpuid1Mask=<ffffffff000000000000000000000000>` spoof CPUID(1) EAX to
`0x000A0655` — 10th-gen Comet Lake (user switched from Ice Lake on
2026-12-19 to match the known-good backup and other Alder Lake /
i5-1235U repos), masking only EAX so EBX/ECX/EDX stay native;
`DummyPowerManagement=false`. `ProvideCurrentCpuInfo` and
`CpuTopologyRebuild` remain for this Alder Lake 2P+8E CPU.

**Kernel > Patch (updated 2026-12-19):** now **1** enabled entry —
`force HT enabled for Sequoia or later`, verified identical to upstream
b00t0x CpuTopologyRebuild `patches_ht.plist`; the `thread_invoke` entry was
removed (see log). Original note, kept for history — 2 enabled entries
copied from the backup (2026-12-19), Tahoe 26–relevant only; lower-kernel
variants omitted:
`force HT enabled for Sequoia or later` (`_cpu_thread_alloc`,
`MinKernel=24.0.0`, `Skip=1`) and
`laobamac | thread_invoke, thread_dispatch | Remove non-monotonic time panic | 26.4+`
(`x86_64`, `Count=2`, `MinKernel=25.4.0`, `MaxKernel=25.99.99`; matches
the Base System kernel 25.6.0 = Tahoe 26.6). All 13 stock sample patches
remain `Enabled=false` (2026-12-20: deleted, together with the disabled
Sample `Kernel > Block`/`Force` entries). Note the force-HT patch is only effective if BIOS
Hyper-Threading is re-enabled (currently disabled); `ocvalidate` 1.0.8
exit 0; not yet booted with these patches.
`Scheme`: Sample defaults (`FuzzyMatch=true`, `KernelArch=Auto`,
`KernelCache=Auto`, `CustomKernel=false`).

**DeviceProperties > Add:** `PciRoot(0x0)/Pci(0x2,0x0)`:
`framebuffer-patch-enable=<01000000>`,
`framebuffer-stolenmem=<0000C003>` (DVMT 60 MB fallback, paired with
`-igfxdvmt`; no `AAPL,ig-platform-id`/`device-id` spoof for `4628`);
`PciRoot(0x0)/Pci(0x1F,0x3)`: `layout-id=<29000000>` (41, ALC256).
The Sample `PciRoot(0x0)/Pci(0x1b,0x0)` entry was removed.

**Misc > Debug — superseded 2026-12-19 (later):** file logging now ON:
`Target=65`, `DisplayLevel=2147483714`, `AppleDebug=true`,
`ApplePanic=true` (see log). Earlier RELEASE values, kept for history:
`AppleDebug=false`,
`ApplePanic=false`, `DisableWatchDog=true`, `DisplayDelay=0`, `Target=0`,
`DisplayLevel=0`, `LogModules=*`, `SysReport=false`. This is the release
configuration: no OpenCore log/panic files are written and the picker is
quiet. (DEBUG values used for the 2026-12-19 boot logs were `Target=67`,
`DisplayLevel=2147483714`, `AppleDebug/ApplePanic=true`.)

**Misc > Security:** `SecureBootModel=Disabled` (Dortania Tahoe guidance),
`Vault=Optional`, `ScanPolicy=0` (install USB visible),
`DmgLoading=Signed`, `ExposeSensitiveData=6`, `BlacklistAppleUpdate=true`,
`AllowSetDefault=true` (was `false` until 2026-12-20; Ctrl+Enter sets the
default picker entry), `EnablePassword=false`, `AuthRestart=false`,
`ApECID=0`, `HaltLevel=0` (so OpenCore does not halt the CPU on
`DEBUG_ERROR` — keeps a panic from freezing the machine and lets macOS
auto-restart). Note: BIOS **Secure Boot must be disabled** to load
unsigned OpenCore — user disabled it 2026-12-19; see
[bios.md](bios.md).

**NVRAM:** `boot-args = -v keepsyms=1 -allow3d -disablegfxfirmware -igfxdvmt`
(no `debug=0x100` — that would disable macOS kernel panic auto-restart; no
old `amfi=0x80`/`AMFIPass`); `csr-active-config=<03080000>`;
`prev-lang:kbd=en-US:0` (was Sample leftover `ru-RU:252` until
2026-12-20); `run-efi-updater=No`;
`WriteFlash=true`; Delete `7C436110-...` removes/refreshes `boot-args`,
`csr-active-config`, `ForceDisplayRotationInEFI`, `prev-lang:kbd` (added
2026-12-20 so `en-US:0` replaces a `ru-RU:252` already stored by earlier
boots; not in upstream Sample.plist's Delete list). Native Wi-Fi
(`ForbiddenItlwm.kext` 0.8.0-alpha.1, retropineaple Tahoe fork) needs no
boot-arg; `-btleadv` is not set (no `BTLEAdvFixup`; `IntelBTPatcher`
kept) and optional `-itlwmwpa3` is not set.

**PlatformInfo:** `SystemProductName=MacBookPro16,2`, `Automatic=true`,
`UpdateSMBIOSMode=Create` (with Kernel `CustomSMBIOSGuid=false`; was
`Custom`/`true` until 2026-12-20 — user boots Windows from the BIOS boot
menu, not through OpenCore, so the Dell/Windows-isolation mode is not
needed),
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

### Boot log findings (2026-12-19, DEBUG EFI)

Two DEBUG-build logs were captured after BIOS Secure Boot/Fast Boot/VT-d/HT
were disabled:

- `opencore-2026-12-19-092231.txt` — HT and VT-d still on at capture
  (12 threads, DMAR present). Booted **macOS Base System** successfully;
  auxiliary `OPENCORE` recovery entry failed (`OCB: Unable to find any DMG
  at`, `OCB: LoadImage failed - Unsupported`) because
  `com.apple.recovery.boot` on the USB EFI partition lacks
  `BaseSystem.dmg`. Not an EFI fault.
- `opencore-2026-12-19-092955.txt` — VT-d off (no DMAR), HT off
  (10 threads); clean **macOS Base System** boot, no `LoadImage failed`.
  OpenCore patched MSR 35h to `000A000A` (HT-off topology) and both
  `AppleIoMapper` (`replace count - 1`) and `AppleXcpmCfgLock`
  (`EIST CFG Lock 1`) patches succeeded.
- Both logs end normally at `AAPL: #[EB|LOG:EXITBS:START]`; no panic log.
- Benign noise seen in both: `OCPE: PeCoff has no SecDir`,
  `OCVAR: Locate emulated NVRAM protocol - Not Found`,
  `OCBP: Blessed file/folder is missing`, `OCAK: Patching invalid size`,
  `OCABC: All slides are usable! You can disable ProvideCustomSlide!`.

### Existing validation evidence (2026-12-18/19)

- `Python 3.15 verify_efi.py` (local temp): 25 enabled Kernel Adds = 25
  bundle/executable/Info.plist checks OK; 21 top-level kexts = 21
  referenced; ACPI 9 enabled = 9 files; Drivers 5 enabled = 5 files;
  Tools 2 kept disabled = 2 files; VoodooI2C `Info.plist` contains
  `VoodooI2CPCIAlderLakeController`; `ForbiddenItlwm.kext` x86_64 kext
  bundle present with `0x51F08086` AX201 PCI match in its Info.plist.
- `ocvalidate.exe` 1.0.8: exit 0 on final committed-placeholder config
  and on final local-real-SMBIOS config (2026-12-18); RELEASE
  `ocvalidate.exe` exit 0 on the local real-SMBIOS config after the
  DEBUG→RELEASE swap (2026-12-19).
- RELEASE swap evidence (2026-12-19): all 8 replaced EFI binaries are
  SHA256-identical to `OpenCore-1.0.8-RELEASE\X64\EFI`; no DEBUG-package
  binary remains in `EFI/` (only `HfsPlus.efi`, which is not part of
  OpenCorePkg). Config diff vs pre-swap backup = exactly `AppleDebug`,
  `ApplePanic`, `DisplayLevel`, `Target`.
- Kext archive hashes and VoodooI2C Info.plist patch hashes are in
  [kexts.md](kexts.md).

## Unknowns

- [x] Kernel section kexts/load order/quirks built (`ProvideCurrentCpuInfo`
      enabled) — 2026-12-18
- [x] CPUID spoof to 10th-gen Comet Lake `0x000A0655`
      (`Cpuid1Data=55060a00000000000000000000000000`, EAX-only mask) in
      `Kernel > Emulate` — switched 2026-12-19 from Ice Lake per user
      (matches known-good backup and other Alder Lake / i5-1235U repos)
- [x] Booter quirks set — 2026-12-18 (but runtime behavior untested;
      `DevirtualiseMmio=false` vs Dortania Ice Lake `true` needs test)
- [x] Misc > Debug install values — set 2026-12-18; converted to RELEASE
      values (`Target=0`, `DisplayLevel=0`, `AppleDebug/ApplePanic=false`)
      2026-12-19
- [x] NVRAM boot-args set — 2026-12-18
- [x] PlatformInfo SMBIOS generated locally with placeholders committed
      — 2026-12-18
- [x] Secure Boot / `SecureBootModel=Disabled` decision + BIOS note —
      2026-12-18 (see [bios.md](bios.md))
- [x] DMAR decision `DisableIoMapper=true` + `AppleXcpmCfgLock=true`
      — 2026-12-18
- [x] OpenCore loads and boots to **macOS Base System** (Recovery/
      Installer) with Secure Boot/VT-d/HT off — logged 2026-12-19 (DEBUG
      build); macOS install and post-install still untested
- [ ] In-macOS checks still pending: verbose boot behavior on RELEASE,
      ACPI/SMBIOS logs, WhateverXe display, VoodooI2C touchpad attach,
      audio layout 41, Bluetooth, battery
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
- [x] RELEASE swap — done 2026-12-19 (same-version 1.0.8, release config
      values, `ocvalidate` exit 0, no DEBUG binaries left)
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
- 2026-12-19 — Analyzed two DEBUG boot logs after user disabled BIOS
  Secure Boot, Fast Boot, VT-d and Hyper-Threading: `macOS Base System`
  boots cleanly (HT off → 10 threads, MSR 35h `000A000A`; VT-d off → no
  DMAR; `AppleIoMapper`/`AppleXcpmCfgLock` patches OK; no panic). Only
  failure is the auxiliary `OPENCORE` entry missing `BaseSystem.dmg` —
  USB content issue, not EFI. Converted EFI from DEBUG to same-version
  RELEASE 1.0.8 (`BOOTx64.efi`, `OpenCore.efi`, 4 package drivers,
  `OpenShell.efi`, `ResetSystem.efi` SHA256-identical to
  `OpenCore-1.0.8-RELEASE\X64\EFI`; `HfsPlus.efi` kept); config
  `Target=0`, `DisplayLevel=0`, `AppleDebug/ApplePanic=false`,
  `DisableWatchDog=true` unchanged; RELEASE `ocvalidate` exit 0. Added
  `OpenCore-*-RELEASE.zip` and `OpenCore-*-RELEASE/` to `.gitignore`.
- 2026-12-19 — Switched `Kernel > Emulate` CPUID spoof from Ice Lake
  (`0x000706E5`) to Comet Lake (`0x000A0655`) per user:
  `Cpuid1Data=55060a00000000000000000000000000`, `Cpuid1Mask` unchanged
  (`ffffffff000000000000000000000000`). Chosen to match the known-good
  backup and other Alder Lake / i5-1235U repos. `ocvalidate` 1.0.8 exit
  0 on local real-SMBIOS config; not yet booted after this change.
- 2026-12-19 — Enabled 2 `Kernel > Patch` entries copied from the backup,
  Tahoe 26 only (lower variants ignored): `force HT enabled for Sequoia
  or later` (`MinKernel=24.0.0`, `_cpu_thread_alloc`, `Skip=1`) and
  `laobamac | thread_invoke, thread_dispatch | Remove non-monotonic time
  panic | 26.4+` (`MinKernel=25.4.0`, `MaxKernel=25.99.99`, `Count=2`),
  matching the Base System kernel 25.6.0 (Tahoe 26.6). `ocvalidate`
  1.0.8 exit 0; not booted yet. Force-HT patch only matters if BIOS HT is
  re-enabled (currently off).
- 2026-12-19 — Verified both `Kernel > Patch` entries against independent
  upstream sources (backup/OpCore Simplify no longer counts as a source):
  (1) `force HT enabled for Sequoia or later` is byte-identical to
  b00t0x `CpuTopologyRebuild/patches_ht.plist` (Find `418B8694010000` →
  `B8FF0000009090`, Base `_cpu_thread_alloc`, `Skip=1`, `MinKernel=24.0.0`);
  upstream README: with `ProvideCurrentCpuInfo` the kernel sees HT as
  disabled because core count is patched to thread count, and this patch
  forces HT to be recognized ("performance effect uncertain"). Keep — user
  keeps BIOS HT **enabled** (Verified 12 logical CPUs). (2) `laobamac |
  thread_invoke, thread_dispatch | 26.4+` is byte-identical to the entry
  added in **AMD-OSX/AMD_Vanilla PR #215** (open/unmerged at check time):
  NOPs (`66 90`×3) the `jb` to the "non-monotonic time" panic after
  `cmp reg,[thread+0x49x]`; written for AMD laptops' TSC desync on Darwin
  25.4+. Loose match (no Base, `Limit=0`, opcode/ModRM/Jcc bytes
  wildcarded, first 2 hits kernel-wide). No Intel need documented →
  recommended to disable (pending user decision); Intel-side remedy if the
  panic ever appears is acidanthera `CpuTscSync.kext`.
- 2026-12-19 — **Found boot blocker for HT on:** CPUID leaf 1 read on this
  CPU in Windows (ctypes CPUID): EAX `000906A4`, EBX `08400800` →
  EBX[23:16] = **0x40 (64)**. OpenCore 1.0.8 `ProvideCurrentCpuInfo`
  hard-codes `cpuid_cores_per_package=128`, so XNU computes
  threads-per-core = 64/128 = 0 → divide-by-zero in `cpu_thread_alloc`
  (hang right after `EXITBS:START`). Fixed upstream in
  acidanthera/OpenCorePkg PR #661 (merged 2026-12-12, **after** 1.0.8 —
  not in 1.0.8 Changelog). Workaround on 1.0.8 (Reported, OpCore-Simplify
  issue #754 / dortania bugtracker #336): `Cpuid1Data=55060a00000080000000000000000000`,
  `Cpuid1Mask=ffffffff0000ff000000000000000000` (EAX Comet Lake + EBX[23:16]=0x80).
  Not applied yet — pending user decision.
- 2026-12-19 — Per user, **removed** the `laobamac | thread_invoke,
  thread_dispatch` entry from `Kernel > Patch` entirely (local working
  copy). Only enabled patch now: `force HT enabled for Sequoia or later`.
  RELEASE `ocvalidate` 1.0.8 exit 0. If a "Non-monotonic time" panic ever
  appears, the planned remedy is acidanthera `CpuTscSync.kext` (not added
  yet — see recommendation in this log's session; README: Lilu plugin,
  VoodooTSCSync + disables `xcpm_urgency` when TSC is out of sync; mainly
  for wake panics; CPUs without MSR `TSC_ADJUST` 03Bh unsupported on 12+).
- 2026-12-19 — CPUID TSC checks in Windows: invariant TSC (0x80000007
  EDX[8]) = 1; leaf 7 EBX[1] (`IA32_TSC_ADJUST`) reads 0, **but** leaf 1
  ECX[31] (hypervisor present) = 1 → Windows runs under Hyper-V/VBS and
  sees hypervisor-filtered CPUID. Intel documents TSC_ADJUST on all CPUs
  since Haswell, so treat the 0 as a Hyper-V artifact (Unknown until read
  natively, e.g. OpenCore SysReport/macOS `sysctl machdep.cpu`). The
  leaf-1 EBX[23:16]=0x40 reading above carries the same caveat, though it
  matches PR #661's "64 on mobile Alder Lake". Recommendation (pending
  user confirmation): **do not add CpuTscSync yet** (invariant TSC, single package, no symptom); add it only
  if a `panic-*.txt` shows "Non-monotonic time" or wake panics.
  User accepted this recommendation 2026-12-19 (CpuTscSync not added).
- 2026-12-19 — Per user (accepted recommendations):
  (a) `Kernel > Emulate`: `Cpuid1Data=55060a00000080000000000000000000`,
  `Cpuid1Mask=ffffffff0000ff000000000000000000` — Comet Lake EAX
  `0x000A0655` + CPUID.1 EBX[23:16]=0x80 so OpenCore 1.0.8
  `ProvideCurrentCpuInfo` (cores_per_package=128) yields 1 thread/core
  instead of a divide-by-zero with HT on. Stays on 1.0.8 RELEASE (no
  nightly). (b) `Misc > Debug` file logging on RELEASE: `Target=65`
  (enable + file, no onscreen), `DisplayLevel=2147483714`,
  `AppleDebug=true`, `ApplePanic=true`; `DisableWatchDog=true`,
  `SysReport=false` (DEBUG-only feature) unchanged. Logs land on the
  booted EFI partition as `opencore-*.txt` / `panic-*.txt`. Note per
  reference `08-misc.md`: `DEBUG_INFO` (0x40) is only emitted by
  DEBUG/NOOPT builds, so RELEASE logs carry WARN/ERROR (+ boot.efi log).
  RELEASE `ocvalidate` 1.0.8 exit 0 on the local config. Not booted yet.
- 2026-12-20 — Applied the 2026-12-19 audit per user (all proposals
  except #3). Answers: Windows is booted from the BIOS menu (not through
  OpenCore); installer locale `en-US:0`; keep the 26.6 USB for now.
  Changes: (1) `Booter > Quirks > ProvideCustomSlide=false` **and**
  `EnableSafeModeSlide=false` (`ocvalidate` error otherwise; manual: safe
  mode slide only "when booting to safe mode fails"); (2)
  `DisableRtcChecksum=false`; (3) **skipped** — `DisableIoMapper=true`
  kept; (4) `UpdateSMBIOSMode=Create`, `CustomSMBIOSGuid=false`; (5)
  `AllowSetDefault=true`; (6) `prev-lang:kbd=en-US:0` + added to NVRAM
  Delete; (7)(8) `ECEnabler.kext` and `RestrictEvents.kext` removed from
  disk and `Kernel > Add`; (9) `ForbiddenItlwm.kext` moved to the end
  (after IntelBluetoothFirmware/IntelBTPatcher/BlueToolFixup, per its
  `docs/INSTALL.md`; its `OSBundleLibraries` are Apple-only); (10)
  `OpenShell.efi` enabled as auxiliary tool, `ResetSystem.efi` deleted;
  (11) all disabled Sample.plist leftovers deleted (ACPI Add 12 / Delete 2
  / Patch 3, Kernel Patch 13 / Block 2 / Force 2, MmioWhitelist 2, Booter
  Patch 1, Misc Entries 1, ReservedMemory 2). Edited with plistlib
  (round-trip of HEAD verified byte-identical first). RELEASE `ocvalidate`
  1.0.8 exit 0 on the local real-SMBIOS config; parity: 23 Kernel Add
  entries / 19 top-level bundles, 9 ACPI, 5 drivers, 1 tool, nothing
  missing or orphaned on disk. Not booted yet.
