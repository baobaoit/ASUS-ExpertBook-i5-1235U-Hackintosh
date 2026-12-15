# Handoff — continue building the OpenCore EFI

- Date: 2026-12-15
- Machine: ASUS ExpertBook B1402CBA (Intel i5-1235U Alder Lake-U, UHD `4628`)
- Branch: `rework/efi-config` (pushed; HEAD `e88a3a3` at last update)
- Read first: `AGENTS.md`, then `knowledge/hardware.md`,
  `knowledge/compatibility.md`, `knowledge/acpi-ssdts.md` (contains the
  per-SSDT/patch purpose tables), `knowledge/bios.md`,
  `knowledge/usb-mapping.md`.

## Status: SSDT phase DONE; EFI skeleton DONE, config.plist editing NOT started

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
  (`5F4F5349→584F5349`). Merge these into the real `config.plist`.
- Skipped SSDTTime items: FixHPET, PMC, PCI Bridge, IMEI (n/a);
  FixDMAR deferred to the VT-d/`DisableIoMapper` decision below.
- Nothing is tested in macOS yet. `EFI/` skeleton + unedited
  `config.plist` now exist in the repo (below), but no kexts or `.aml`
  files are in it yet, and drivers/tools are still unfiltered.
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

1. ~~**Create the EFI skeleton + `config.plist`**~~ **PARTLY DONE
   2026-12-15 (`e88a3a3`):** skeleton copied from DEBUG `X64\EFI\` and
   same-version `Docs/Sample.plist` → `EFI/OC/config.plist`. **Remaining
   when resuming:** copy the 9 `.aml` files into `EFI/OC/ACPI/`, filter
   `Drivers/`/`Tools/` per the OC guide, create
   `knowledge/opencore-efi.md` (from `templates/note.md`) + one AGENTS.md
   index row. (Dortania "Creating your config.plist".)
2. **Settle pending decisions first** (`knowledge/compatibility.md` #1/#2):
   experimental Tahoe + WhateverXe path (Reported, same-model repo
   `kohakutiger/ASUS-B1402CBA-AlderLake-Hackintosh`) vs vanilla/VESA.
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
4. **Build `config.plist` sections** in guide order: ACPI (merge the 9
   Adds + 2 Patches above; decide DMAR: `DisableIoMapper` quirk vs
   FixDMAR — VT-d Reported enabled, no CFG Lock toggle; also
   `SecureBootModel` vs BIOS Secure Boot Reported enabled — decide, do
   not guess), Kernel (kexts in load order + quirks), Booter, Misc
   (Debug values above), NVRAM (boot-args), PlatformInfo (generate your
   own SMBIOS serials with GenSMBIOS — **never commit serial/MLB/ROM/UUID**),
   UEFI (drivers). Validate with `ocvalidate` (same version as binaries).
5. **First boot + test checklist**, logging each attempt in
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
