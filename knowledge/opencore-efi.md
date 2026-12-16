# OpenCore EFI — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-16
- Status: In progress — skeleton, ACPI merge, Drivers + Tools filtering
  Verified on disk 2026-12-16 (`ocvalidate` 1.0.8 exit 0); rest of
  `config.plist` still Sample defaults; nothing booted yet

## Summary

`EFI/` is built from OpenCore **1.0.8 DEBUG** (`X64\EFI\` + the
same-version `Docs/Sample.plist` as `config.plist`). DEBUG is used for
installation because RELEASE compiles out INFO logging. So far only
the ACPI section has been edited (9 SSDTs + 2 patches merged);
Drivers and Tools are filtered to exact folder ↔ config parity.
Kernel/Booter/Misc/NVRAM/PlatformInfo/UEFI remain Sample defaults
pending the config-build step — see Unknowns. Why this machine
targets Tahoe 26 + WhateverXe is in [compatibility.md](compatibility.md);
why each SSDT exists is in [acpi-ssdts.md](acpi-ssdts.md).

## Details

| Item | Value | How verified / source |
|---|---|---|
| Skeleton source | Copied from `OpenCore-1.0.8-DEBUG\X64\EFI\`; `config.plist` = byte-identical copy of same-version `Docs\Sample.plist` (SHA256 `A58CA93E…96A58`) | Verified 2026-12-15 — hash check; commit `e88a3a3` |
| DEBUG vs RELEASE | DEBUG for install/first-boot debugging; swap same-version RELEASE binaries back only after a stable install (`Target=0`, `AppleDebug/ApplePanic=false`). Never mix versions between binaries and `Sample.plist` | Decision 2026-12-16 — `HANDOFF.md` "Decision made: use OpenCore DEBUG build" |
| Picker | `PickerMode=Builtin` (text picker, keyboard only); no `OpenCanopy.efi` during debugging — re-add RELEASE OpenCanopy + `PickerMode=External` only after stable. `HideAuxiliary=true`, `ShowPicker=true` | Verified 2026-12-16 — `config.plist` Misc > Boot; decision 2026-12-16 |
| Validation rule | Run same-version `ocvalidate.exe` (1.0.8, in the local DEBUG folder) after every `config.plist` change; keep folder ↔ config entries in exact parity | Verified 2026-12-16 — exit 0 after ACPI merge, Drivers and Tools filtering |
| Secrets | SMBIOS serial/MLB/ROM/UUID are generated later and **never committed** (local password manager only) | Repo rule — `AGENTS.md` rule 6 |

### EFI layout (on disk 2026-12-16)

| Path | Contents |
|---|---|
| `EFI/BOOT/BOOTx64.efi` | Stock bootloader; `.contentFlavour`/`.contentVisibility` kept at stock defaults (inert under the Builtin picker) |
| `EFI/OC/OpenCore.efi` | OpenCore 1.0.8 DEBUG binary |
| `EFI/OC/config.plist` | Only `ACPI→Add/Patch` edited so far; everything else = Sample defaults |
| `EFI/OC/ACPI/` | 9 SSDTs: `SSDT-PNLF`, `SSDT-EC`, `SSDT-USBX`, `SSDT-RTCAWAC`, `SSDT-USB-Reset`, `SSDT-XOSI`, `SSDT-SBUS-MCHC`, `SSDT-PLUG-ALT`, `SSDT-ALS0` |
| `EFI/OC/Drivers/` | 5 enabled drivers (below) |
| `EFI/OC/Tools/` | 2 tools, kept disabled (below) |
| `EFI/OC/Kexts/` | Empty — no kexts yet (gathering is a later step, see `knowledge/kexts.md` when created) |

### ACPI section (merged 2026-12-16)

9 `Add` entries Enabled + 2 `Patch` entries Enabled (`PNLF→XNLF`,
`_OSI→XOSI`); merged via SSDTTime PatchMerge in non-overwrite mode,
semantic diff vs. the original Sample config was ACPI-only
(deep-compare verified). Purpose of each SSDT/patch:
[acpi-ssdts.md](acpi-ssdts.md). The `.aml` files in `EFI/OC/ACPI/`
are the repo copies (git-ignored `SSDTTime/Results/` holds the
regeneration sources). Verified 2026-12-16 — `ocvalidate` exit 0,
commit `3ef3b30`.

### Drivers (filtered 2026-12-16)

Walked one-by-one against the Dortania universal/laptop lists
(Ice Lake is the latest laptop page Dortania covers; Alder Lake
adapts it). Kept + enabled (5 files = 5 config entries,
`ConnectDrivers=true`, all `LoadEarly=false`):

| Driver | Why |
|---|---|
| `OpenRuntime.efi` | Mandatory for proper OpenCore operation |
| `HfsPlus.efi` | Mandatory HFS+ driver (file was missing from the Sample set; added from acidanthera/OcBinaryData, 37,892 B, SHA256 `A55B5FFF…36C31D8F`) |
| `Ps2KeyboardDxe.efi` | User-enabled: needed for the internal PS/2 keyboard (`MSFT0001`) in the Builtin picker |
| `ResetNvramEntry.efi` | User-enabled picker entry: reset NVRAM from the picker |
| `FirmwareSettingsEntry.efi` | User-enabled picker entry: reboot into firmware settings |

48 original Sample drivers removed (incl. `OpenCanopy` deferred for
DEBUG, `OpenHfsPlus` replaced by `HfsPlus`, PS/2 mouse/USB mouse —
trackpad is I2C-HID, legacy/storage set, network-boot and VirtIO
stacks), plus the orphan `ExFatDxe` entry (file never present).
Verified 2026-12-16 — `ocvalidate` exit 0, commit `98833d1`.

### Tools (filtered 2026-12-16)

Per the Dortania base-files keep-list (only `OpenShell.efi`;
laptop pages don't change the Tools list), accepted by user:

| Tool | State | Why |
|---|---|---|
| `OpenShell.efi` | Kept, `Enabled=false`, `Auxiliary=true` | UEFI Shell for easier debugging; unsigned — enable temporarily only when actively debugging |
| `ResetSystem.efi` | Kept, `Enabled=false`, `Auxiliary=true` | Sample "Shutdown" picker entry; handy power-off, not needed for boot (physical power button does the same) |

Removed 13 files: `BootKicker`, `ChipTune`, `CleanNvram` (duplicates
the `ResetNvramEntry` driver), `ControlMsrE2`, `CsrUtil`,
`FontTester`, `GopStop`, `KeyTester`, `ListPartitions`, `MmapDump`,
`OpenControl` (unlocks NVRAM protection — risky), `RtcRw` (raw
RTC/CMOS writes — dangerous), `TpmInfo`. Also removed the dangling
`memtest86/BOOTX64.efi` Sample entry (file never present). Removed
tools remain in the git-ignored `OpenCore-1.0.8-DEBUG/` folder.
Verified 2026-12-16 — `ocvalidate` exit 0, folder ↔ config 2 ↔ 2,
commit `039819d`.

### Debug logging (planned, NOT yet set)

Current `Misc > Debug` values are still Sample defaults. For the
install phase the plan (decision 2026-12-16) is:
`AppleDebug=true`, `ApplePanic=true`, `DisableWatchdog=true`,
`Target=67`, `DisplayLevel=2147483714`, keep `keepsyms=1` in
boot-args; the log lands as `opencore-*.txt` on the EFI partition.
**Not yet applied** — set during the config-build step.

## Unknowns

- [ ] Kernel section: kexts + load order and quirks (incl.
  `ProvideCurrentCpuInfo` for Alder Lake hybrid topology) — not built yet
- [ ] Booter section beyond Sample defaults
- [ ] Misc > Debug install values above — planned, not yet set
- [ ] NVRAM boot-args beyond the Sample `-v keepsyms=1`
  (`-allow3d -disablegfxfirmware` core is planned for WhateverXe —
  see [compatibility.md](compatibility.md))
- [ ] PlatformInfo: SMBIOS choice + generating own serials (never commit)
- [ ] UEFI section beyond the filtered Drivers list (e.g. `SecureBootModel`
  decision vs. BIOS Secure Boot Reported enabled — decide, do not guess)
- [ ] DMAR decision: `DisableIoMapper` quirk vs. FixDMAR (VT-d Reported enabled)
- [ ] RELEASE swap timing after a stable install
- [ ] Everything is untested in macOS — nothing has booted yet
- [ ] Existing installer USB (user-reported 2026-12-16, not in this
  repo): macOS version/creation method unknown, and whether it
  carries an OpenCore EFI of its own or only installer media —
  confirm before the first-boot test; this repo's `EFI/` is the
  config under construction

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
  re-verified on disk the same day (EFI directory listing, `config.plist`
  Misc > Boot read); `ocvalidate` 1.0.8 exit 0 on the final config.
- 2026-12-16 — User reported an installer USB already exists
  (method not recorded; see Unknowns). Scope confirmed: build this
  OpenCore EFI only; install-media creation is out of scope.
