# config.plist values — ASUS ExpertBook B1402CBA

Updated: 2027-01-02 · Status: committed config (WhateverXe) is for OpenCore 1.0.9, not booted yet; local config ([XeGfx](xegfx.md)) still has the 1.0.8 values and boots from USB

## Now
Key non-default values [V 2026-12-20, read from `EFI/OC/config.plist`]:
- CPUID (OpenCore 1.0.9): `Cpuid1Data=55060a00000000000000000000000000`, `Cpuid1Mask=ffffffff000000000000000000000000` → EAX Comet Lake `0x000A0655` only. **OpenCore 1.0.8 needs** `55060a00000080000000000000000000` / `ffffffff0000ff000000000000000000` (EBX[23:16]=0x80, see Details)
- `ProvideCurrentCpuInfo=true`, `AppleXcpmCfgLock=true`, `DisableIoMapper=true`
- Kernel > Patch: only `force HT enabled for Sequoia or later`
- SMBIOS `MacBookPro16,2`, `UpdateSMBIOSMode=Create`, `CustomSMBIOSGuid=false`, `Generic > ProcessorType=3841` (`0x0F01`; auto gave `0x0605`, RestrictEvents needs `0x0F01` for 8+ cores, see [kexts](kexts.md))
- `SecureBootModel=Disabled`, `HaltLevel=0`, `ScanPolicy=0`, `AllowSetDefault=true`
- `ResetNvramEntry.efi` Arguments `--preserve-boot`: Reset NVRAM keeps BIOS boot entries (e.g. one added from Windows). `LauncherOption=Disabled`
- boot-args `-v keepsyms=1 -btleadv revcpu=1 -xegfxteste xegfxboot=1` (WhateverXe rollback: `-allow3d -disablegfxfirmware -igfxdvmt` in place of the last two; `revcpu=1` → RestrictEvents CPU name, [kexts](kexts.md)); `csr-active-config=03080000`; `prev-lang:kbd=en-US:0`; BT NVRAM `bluetoothExternalDongleFailed=00`, `bluetoothInternalControllerInfo=00×14` ([kexts](kexts.md))
- iGPU `Pci(0x2,0x0)`: `device-id=FFFF0000` only, for XeGfx [R XeGfx 0.2.1-2 INSTALL.md] (WhateverXe rollback: instead `framebuffer-patch-enable=01000000`, `framebuffer-stolenmem=0000C003`); audio `Pci(0x1F,0x3)`: `layout-id=29000000` (41)
- Booter: `ProvideCustomSlide=true`, `EnableSafeModeSlide=true`, `SetupVirtualMap=true`, `DevirtualiseMmio=false`, `FixupAppleEfiImages=true`

## Details
**Kernel / CPU.** CPUID.1 EBX[23:16] is `0x40` with HT on [V 2027-01-02 native CPUID from macOS]. 1.0.8 `ProvideCurrentCpuInfo` hard-codes cores_per_package=128 → threads/core = 64/128 = 0 → divide-by-zero (hang after `EXITBS:START`), so 1.0.8 needs the EBX mask. 1.0.9 uses the real value (OpenCorePkg #661): 64/64 = 1, L3 sharing 64 → 1 die; its `V1_5` pattern matches the 26.7.4 kernel once [V 2027-01-02]. Keeping the mask on 1.0.9 would give 128/64 = 2 threads/core [R source]. Check after boot: `sysctl machdep.cpu.cores_per_package machdep.cpu.logical_per_package` → both 64 on 1.0.9 (both 128 on 1.0.8 + mask [V 2027-01-02]). Force-HT patch (still needed, not replaced by 1.0.9) is byte-identical to b00t0x `CpuTopologyRebuild/patches_ht.plist` (`_cpu_thread_alloc`, `MinKernel=24.0.0`, `Skip=1`) [V 2026-12-19]. Other Kernel quirks: `DisableLinkeditJettison=true`, `PanicNoKextDump=true`, `PowerTimeoutKernelPanic=true`, `DisableRtcChecksum=false`, `XhciPortLimit=false`, `SetApfsTrimTimeout=-1`, `DummyPowerManagement=false`.

**Booter.** Also `AvoidRuntimeDefrag`, `ProtectUefiServices`, `RebuildAppleMemoryMap`, `SyncRuntimePermissions` = true; `EnableWriteUnprotector=false`, `ResizeAppleGpuBars=-1`. `FixupAppleEfiImages` is required with `SecureBootModel=Disabled`.

**Misc.** Security: `Vault=Optional`, `DmgLoading=Signed`, `ExposeSensitiveData=6`, `BlacklistAppleUpdate=true`. Boot: `PickerMode=Builtin`, `ShowPicker=true`, `Timeout=5`, `HideAuxiliary=true`, `PickerAttributes=17`. Debug values → [opencore-efi](opencore-efi.md).

**NVRAM.** No `debug=0x100` (keeps panic auto-restart). `csr-active-config=03080000` is required by WhateverXe. NVRAM Delete covers `boot-args`, `csr-active-config`, `prev-lang:kbd` and both BT keys so new values replace old ones. `-btleadv` must be removed for macOS updates ([kexts](kexts.md)). `WriteFlash=true`.

**PlatformInfo.** `DeviceColors` empty = automatic (silver icon in About This Mac). `Automatic=true`, `UpdateDataHub/NVRAM/SMBIOS=true`, `SpoofVendor=true`. Create mode because Windows is booted from the BIOS menu, not via OpenCore.

**UEFI.** `SimpleTextInputEx=Disabled` (default). `ReleaseUsbOwnership=true`, `RequestBootVarRouting=true`, `EnableVectorAcceleration=true`, `ProvideConsoleGop=true`, `TextRenderer=BuiltinGraphics`, `Resolution=Max`. APFS `MinDate=0`, `MinVersion=0`, `EnableJumpstart=true`.

## Decisions
- Keep `-v`: shows where a boot gets stuck (user, 2026-12-31).
- iServices (iCloud, iMessage) not used (user, 2026-12-31).
- `DisableIoMapper`: audit proposed `false` (VT-d off); user kept `true` as a Wi-Fi safety net (2026-12-20). Try `false` once Wi-Fi works.
- Don't retry: `laobamac thread_invoke` kernel patch — AMD TSC-desync patch (AMD_Vanilla PR #215), no Intel need; removed 2026-12-19.
- `CpuTscSync` not added: invariant TSC, no symptom. Add only if a panic shows "Non-monotonic time" or wake panics (user, 2026-12-19).
- `ProvideCustomSlide` + `EnableSafeModeSlide` → true (2026-12-20, user tweak on USB, adopted): Dortania default; harmless when all slides are usable, needed if a slide collides with firmware memory. Keep the pair together (ocvalidate) [V 2026-12-20 USB boot macOS 26.7.4]
- `DisableRtcChecksum` → false; re-enable only if BIOS resets after a macOS shutdown.
- `UpdateSMBIOSMode` Custom → Create, `CustomSMBIOSGuid` → false (2026-12-20).
- All disabled Sample.plist leftovers deleted (2026-12-20).
- Not tested yet, so unchanged: `SetupVirtualMap=true`, `DevirtualiseMmio=false` (Ice Lake Dortania page uses `true`).
- OpCore Simplify differences [R its source 2026-12-20]: masks EAX only, as we do since 1.0.9. It also uses `apfs_aligned.efi` + `EnableJumpstart=false` on Tahoe, APFS `MinDate/MinVersion=-1`, `DisableRtcChecksum=true` for ASUS, `debug=0x100`, `csr=030A0000`, OpenCanopy. Our values are recorded decisions; revisit apfs only if APFS isn't found (last boot reached Base System with Jumpstart).

## Open
- [ ] TSC_ADJUST=0 was read under Hyper-V in Windows; not confirmed natively.
- [ ] Whether the 60 MB DVMT stolenmem fallback is needed on this unit.

## Log
- 2027-01-02 — OpenCore 1.0.9: EBX mask removed, `DeviceColors` and `SimpleTextInputEx` added at defaults; ocvalidate 1.0.9 exit 0. Other values unchanged.
- 2026-12-20 — `ProvideCustomSlide` + `EnableSafeModeSlide` → true, adopted from USB; local config now byte-identical to USB. ocvalidate 1.0.8 exit 0.
- 2026-12-20 — `ProcessorType=0x0F01` + ResetNvramEntry `--preserve-boot`; ocvalidate exit 0. CPU name shown after USB boot (user verified).
- 2026-12-20 — `revcpu=1` added (RestrictEvents CPU name); ocvalidate exit 0.
- 2026-12-20 — `-btleadv` + BT NVRAM keys added (SimpleHDA/BTLEAdvFixup change); ocvalidate exit 0.
- 2026-12-20 — Cross-checked against OpCore Simplify source; ocvalidate 1.0.8 still exit 0, no value changes.
- 2026-12-20 — Created by splitting opencore-efi.md; values re-read from config.plist (CPUID EBX fix confirmed on disk).
- 2026-12-20 — Audit changes 1–11 applied except #3 (DisableIoMapper kept).
- 2026-12-19 — CPUID EBX fix + file logging applied; thread_invoke patch removed.
- 2026-12-19 — CPUID switched Ice Lake → Comet Lake.
