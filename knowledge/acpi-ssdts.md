# ACPI SSDTs — ASUS ExpertBook B1402CBA

- Last updated: 2026-12-20
- Status: Verified (own DSDT/SSDT dump 2026-12-15; all 9 planned SSDTs built 2026-12-15, untested in macOS; XOSI need + no-ECEnabler re-verified in DSDT 2026-12-20)

## Summary

Firmware ACPI tables dumped from Windows via SSDTTime (press `P`),
stored locally in `SSDTTime/Results/OEM/` (git-ignored). Key results:
real EC present at `\_SB.PC00.LPCB.EC0`, no PNLF device exists
anywhere, Intel's firmware `IgfxSsdt` defines the GFX0 children.

## Details

| Item | Value | How verified / source |
|---|---|---|
| DSDT | 712,040 bytes, OEM `_ASUS_` / `Notebook`, INTL 2020-07-17 | Verified 2026-12-15 — `acpidump` via SSDTTime on Windows; header in decompiled DSDT.dsl |
| All firmware tables dumped | DSDT + FACP, APIC, DMAR, HPET, LPIT, MCFG, NHLT, PHAT, SSDT, SSDT1–SSDT12 (30 files) | Verified 2026-12-15 — `SSDTTime/Results/OEM/*.aml` |
| iGPU device | `\_SB.PC00.GFX0`, `_ADR 0x00020000` (00:02.0); minimal in DSDT, children (`_DOD`, DD1F/DD2F …) defined by firmware SSDT4 `IgfxSsdt` (`INTEL`) | Verified 2026-12-15 — DSDT.dsl `Scope (\_SB.PC00) Device (GFX0)`; SSDT4.dsl `Scope (\_SB.PC00.GFX0)` |
| PNLF / backlight | **No PNLF device in any table**, but a 16-bit root-namespace SystemMemory field `\PNLF` exists (in `PNVA` field, DSDT.dsl:10106; used at DSDT.dsl:22612) → SSDT-PNLF's `Device (PNLF)` needs the `PNLF→XNLF` rename. `DD1F` in firmware SSDT4 *does* define `_BCL/_BCM/_BQC` (SSDT4.dsl:1506/1623/1632). `SSDT-PNLF.aml` built via SSDTTime menu 0, `_UID 19 (0x13)` | Verified 2026-12-15 — `Device (PNLF)` search: none; SSDT-PNLF decompiled back with bundled `iasl` (105 bytes, `CORP/PNLF`, `_UID 0x13`, Darwin-only `_STA`); `patches_OC.plist` Add + rename both Enabled |
| EC | Real EC at `\_SB.PC00.LPCB.EC0` (`PNP0C09`, IO `0x62`/`0x66`, no `_STA` gate → present). Second device `\_SB.PC00.LPCB.H_EC` (`PNP0C09`) is disabled (`_STA` returns 0) | Verified 2026-12-15 — DSDT.dsl `Scope (_SB.PC00.LPCB) Device (EC0)` / `Device (H_EC)` |
| EC battery fields / ECEnabler | **No `EmbeddedControl` OperationRegion in any dumped table** (DSDT + all SSDTs). EC0's multi-byte battery fields sit in `OperationRegion (ECW1, SystemMemory, 0xFE0D0380, 0x80)` (DSDT.dsl:128574), which macOS reads directly → `ECEnabler.kext` (splits >8-bit *EC-space* reads) has nothing to do; removed from EFI 2026-12-20 | Verified 2026-12-20 — `grep -a -c EmbeddedControl *.dsl` all 0; DSDT.dsl:128574 |
| Touchpad `TPD0` OS gate (why XOSI) | `\_SB.PC00.I2C4.TPD0._CRS` (DSDT.dsl:97762): `If (OSYS < 0x07DC) Return (SBFI)` — interrupt only, **no I2C serial-bus resource** — else returns `I2CM(...)` + GPIO/interrupt. `_INI` has the same gate. macOS without XOSI leaves `OSYS` below Windows 2012 (`0x07DC`), so VoodooI2CHID would find no I2C address → `SSDT-XOSI` + `_OSI→XOSI` are required | Verified 2026-12-20 — DSDT.dsl lines 97583–97790 |
| Audio device | `\_SB.PC00.HDAS`, `_ADR 0x001F0003` (00:1F.3) | Verified 2026-12-15 — DSDT.dsl `Device (HDAS)` |
| DMAR | Present (136 bytes, `INTEL EDK2`) — consistent with VT-d enabled in BIOS | Verified 2026-12-15 — dump file header |
| Decompile caveat | All-tables `iasl -da` fails: `_SB.UBTC` `AE_ALREADY_EXISTS` (SSDT9 `UsbCTabl` vs another table). DSDT decompiles cleanly alone (`iasl -d`, 243 unresolved externals expected vs firmware SSDTs) | Verified 2026-12-15 — iasl 20251212 |

## Built SSDTs & OC patches — purpose

Firmware ACPI describes hardware **for Windows**; macOS expects some
Apple-style devices/properties that are missing, or finds
Windows-oriented ones in the way. OpenCore fixes this at boot, in
memory only (firmware tables on disk are never modified):

- **`ACPI→Add`** — OpenCore injects extra SSDT tables before macOS
  loads the ACPI namespace. Each SSDT adds/overrides one small piece;
  most gate on `_OSI("Darwin")` in `_STA` (active only under macOS).
- **`ACPI→Patch`** — byte-level Find/Replace (`Count=0` = all
  occurrences) applied to the *firmware* tables at boot, used to
  disable/redirect a firmware object so an injected SSDT can replace
  it. Each SSDT/patch is individually reversible (`Enabled=false`)
  for debugging after first boot.
- An SSDT only changes the hardware *description* — actual drivers
  still come from kexts (VirtualSMC, WhateverXe, …).

Presence/content of the 9 SSDTs + 2 patches below is **Verified**
2026-12-15 (build log at the bottom); the purpose rationale is
generic ACPI/OpenCore mechanism (**Reported**); effect in macOS is
untested until first boot.

| SSDT (menu, bytes) | Problem it solves | What it does | If omitted |
|---|---|---|---|
| `SSDT-PNLF` (0, 105) | No `PNLF` backlight device exists (only `DD1F` display outputs) | Adds `PNLF` (`APP0002`/`backlight`, `_UID 19`) that Apple's backlight driver + WhateverGreen/Xe bind to; UID 19 = Coffee Lake+ PWMMax `0xFFFF` | No brightness slider/keys; brightness uncontrollable |
| `SSDT-EC` (3, 125) | macOS EC driver expects a fake EC; real `EC0` is for Windows/firmware methods | Adds Darwin-only fake `EC` (`ACID0001`) under LPCB; **leaves real EC0 untouched** (its methods remain callable for battery later) | Installer may hang at EC init; VirtualSMC EC services missing |
| `SSDT-USBX` (4, 216) | No `USBX` device with USB power properties (required for Skylake+ SMBIOS) | Adds `\_SB.USBX` `_DSM` returning sleep/wake power supply + port current limits | USB power/wake limits wrong; charging/sleep USB issues |
| `SSDT-RTCAWAC` (7, 78) | PCH offers AWAC *or* legacy RTC selected by the `STAS` byte; firmware defaults to AWAC (Windows mode), which macOS handles badly | Root `_INI` sets `STAS=1` on Darwin only → AWAC `_STA` off, RTC `_STA` on | Clock/time problems, possible hangs on wake |
| `SSDT-USB-Reset` (8, 110) | Firmware `XHCI.RHUB` (+ Windows HSxx port children) confuses macOS XHCI driver, which creates its own root hub | Sets `XHCI.RHUB._STA = 0` on Darwin only | USB ports may fail to enumerate/map correctly |
| `SSDT-XOSI` (A, 287) (+ patch below) | Firmware branches on `_OSI("Windows 2015")` etc. and sets an `OSYS` version variable used throughout; macOS `_OSI` only answers true for "Darwin", so those branches fall back to legacy paths | Provides `XOSI()`: on Darwin returns true for Windows strings up to 2015; otherwise delegates to real `_OSI` | Firmware silently takes old/legacy ACPI paths; some features may not enable |
| `SSDT-SBUS-MCHC` (C, 232) | SMBus controller exists at `00:1f.4`, but the child devices Apple's SMBus driver looks for do not | Adds `PC00.MCHC` (only if absent) + `SBUS.BUS0` (`_CID "smbus"`), Darwin-only | AppleSMBus won't attach (mostly harmless; some sensors) |
| `SSDT-PLUG-ALT` (5, 4120) | CPU objects are `Device(PR00…PR63, ACPI0007)`, but macOS CPU PM expects legacy `Processor` objects | Redefines 64 Darwin-only `Processor(C000…C03F)` objects mirroring PR `_UID`s + `plugin-type=1` on first; P/E topology via CpuTopologyRebuild.kext | No native CPU power management (turbo/idle broken, heat/power) |
| `SSDT-ALS0` (F, 132) | No ambient-light-sensor device at all | Fakes `ALS0` (`ACPI0008`, `_CID "smc-als"`, fixed illuminance) so macOS offers automatic brightness | No auto-brightness option (cosmetic) |

| OC patch (`ACPI→Patch`) | Why it is needed |
|---|---|
| `PNLF→XNLF` | Firmware already has a root field `\PNLF` (SystemMemory, `PNVA`); SSDT-PNLF's `Device(PNLF)` in the same root namespace would fail to load (`AE_ALREADY_EXISTS`). Rename changes the firmware field and all its references to inert `XNLF`, freeing `PNLF` for the injected device. |
| `_OSI→XOSI` (`5F4F5349→584F5349`) | Redirects every `_OSI(...)` call in firmware tables to the injected `XOSI()` from SSDT-XOSI; the injected SSDT itself still uses real `_OSI("Darwin")` internally. |

## Unknowns

- [x] FakeEC decision — built SSDTTime menu 3 (FakeEC Laptop →
  `SSDT-EC`, leaves EC0 untouched, adds Darwin-only fake `EC`);
  test in macOS, disable/remove if it causes issues
- [x] `SSDT-PNLF` variant (SSDTTime menu 0, `_UID 19`) — built
  2026-12-15; test brightness in macOS
- [x] USBX — built SSDTTime menu 4 (`SSDT-USBX`, default power
  props); wake/sleep USB power untested in macOS
- [x] RTCAWAC — built SSDTTime menu 7 (`SSDT-RTCAWAC`: Darwin
  sets `STAS=1`, AWAC off / RTC on); clock/wake untested in macOS
- [x] USB-Reset — built SSDTTime menu 8 (`SSDT-USB-Reset` disables
  only main `XHCI.RHUB` on Darwin; `TXHC.RHUB`/TBDU RHUBs not
  covered — test USB-C/TXHC ports in macOS, revisit if dead)
- [x] XOSI — built SSDTTime menu A Auto-Detected (through
  Windows 2015, the max `_OSI` string in firmware); macOS effect
  untested
- [x] SBUS-MCHC — built SSDTTime menu C (`SSDT-SBUS-MCHC`:
  `PC00.MCHC` CondRefOf-guarded + `SBUS.BUS0`, Darwin-only)
- [x] PluginType — built SSDTTime menu 5 ALT path
  (`SSDT-PLUG-ALT`: 64× Darwin Processor objects C000–C03F mirroring
  PR00–PR63 _UIDs, plugin-type=1 on first); P/E topology via
  CpuTopologyRebuild.kext at kext stage, untested in macOS
- [x] ALS0 — built SSDTTime menu F (`SSDT-ALS0` fake, no ACPI0008
  in firmware)
- [x] SSDTTime build phase complete (9 SSDTs); skipped: 1 FixHPET,
  6 PMC, 9 PCI Bridge, G IMEI (not applicable); B FixDMAR deferred
  to config-stage VT-d/`DisableIoMapper` decision
- [ ] macOS-test fallout to revisit if symptoms appear: TXHC.RHUB
  (USB-Reset covers XHCI only), battery SSDT-BATC class fixes,
  DMAR handling, S0ix sleep SSDTs (same-model DEEPIDLE is
  fork-specific, Reported)
- [ ] DMAR handling (`DisableIoMapper` quirk vs SSDTTime FixDMAR) if
  VT-d causes issues in macOS — decide at install time

## log

- 2026-12-20 — Re-checked the dumped DSDT for the 2026-12-19 audit:
  `TPD0._CRS`/`_INI` gate on `OSYS < 0x07DC` (no I2C resource on old
  OSYS → XOSI kept, required for the touchpad); no `EmbeddedControl`
  region in any table, EC0 battery fields in SystemMemory `ECW1 @
  0xFE0D0380` → `ECEnabler.kext` removed (see [kexts.md](kexts.md)).
  All 9 SSDTs + 2 renames kept unchanged; disabled Sample.plist ACPI
  Add/Delete/Patch leftovers removed from `config.plist`.
- 2026-12-15 — Recorded "Built SSDTs & OC patches — purpose" section
  above: mechanism (ACPI Add vs Patch, Darwin-only `_STA`),
  per-SSDT problem/fix/omission-symptom table, and the 2 rename
  patches explained. Presence Verified; rationale Reported;
  macOS effect still untested.
- 2026-12-15 — `SSDT-ALS0` generated (menu F) and verified:
  132-byte AML (`CORP/ALS0`), `\_SB.ALS0` `_HID ACPI0008`,
  `_CID smc-als`, `_ALI 0x012C`, single `_ALR` entry, Darwin-only
  `_STA`; body byte-identical to same-model repo's file except
  OEM ID + checksum (Reported). `patches_OC.plist` final state:
  9 Adds (PNLF, EC, USBX, RTCAWAC, USB-Reset, XOSI, SBUS-MCHC,
  PLUG-ALT, ALS0 — all Enabled/true) + 2 Patches (PNLF→XNLF,
  _OSI→XOSI — both Enabled). SSDTTime build phase complete;
  all untested until macOS boot.
- 2026-12-15 — `SSDT-PLUG-ALT` generated (menu 5 ALT path) and
  verified: 4120-byte AML (`CORP/CpuPlugA`), 64 Darwin-only
  `Processor (C000–C03F, _UID 0–0x3F)` mirroring firmware
  ACPI0007 devices PR00–PR63 (`DSDT.dsl:34729+`), `plugin-type=1`
  `_DSM` on C000 only; body byte-identical to same-model repo's
  file except OEM ID (`CORP` vs `ZPSS`) + checksum (Reported).
  `patches_OC.plist` now 8 Adds (all Enabled) + 2 Patches.
- 2026-12-15 — `SSDT-SBUS-MCHC` generated (menu C) and verified:
  232-byte AML (`CORP/SBUSMCHC`), located bus at
  `\_SB.PC00.SBUS` (0x001F0004, DSDT.dsl:11356); `PC00.MCHC`
  created only if absent (`CondRefOf` guard; no MCHC/BUS0 in
  firmware), `SBUS.BUS0` `_CID smbus`, both `_STA` Darwin-only;
  no DVL0/diagsvault. `patches_OC.plist` now 7 Adds (all Enabled)
  + 2 Patches (PNLF→XNLF, _OSI→XOSI).
- 2026-12-15 — `SSDT-XOSI` generated (menu A Auto-Detected =
  Windows 2015, max `_OSI` string in any firmware table) and
  verified: 287-byte AML (`CORP/XOSI`), `XOSI` package lists
  Windows 2000→2015 (13 strings; same-model repo's 219-byte file
  prunes to the 9 actually queried — functionally equivalent,
  extra entries never match). Darwin branch matches list, else
  real `_OSI`. `patches_OC.plist` now 6 Adds + 2 Patches (all
  Enabled): `PNLF→XNLF`, `_OSI→XOSI`; no OSID→XSID (no OSID
  method in firmware).
- 2026-12-15 — `SSDT-USB-Reset` generated (menu 8) and verified:
  110-byte AML (`CORP/UsbReset`), only adds `_STA` (Darwin=0 else
  0x0F) to `\_SB.PC00.XHCI.RHUB` (original has no `_STA`, only
  `_ADR/_PSx` → no XSTA patch, no controller rename). Body
  byte-identical to same-model repo's file except OEM ID
  (`CORP` vs `ZPSS`) + checksum (Reported cross-check).
  `TXHC.RHUB` (SSDT5) and 9× TBDU.XHCI.RHUB (SSDT8) not covered.
  `patches_OC.plist` now 5 Adds (all Enabled) + 1 Patch.
- 2026-12-15 — `SSDT-RTCAWAC` generated (menu 7) and verified:
  78-byte AML (`CORP/RTCAWAC`), only `External (STAS, IntObj)` +
  root `_INI` `If (_OSI ("Darwin")) Store (One, STAS)` — flips
  AWAC `_STA` off / RTC `_STA` on (`STAS` is root GNVS field,
  DSDT.dsl:1724/3122); no patches (both devices use STAS var,
  RTC `_CRS` single 0x70/8 range). `patches_OC.plist` now 4 Adds
  (all Enabled) + 1 Patch (PNLF→XNLF).
- 2026-12-15 — `SSDT-USBX` generated (menu 4, default props) and
  verified: 216-byte AML (`CORP/SsdtUsbx`), `\_SB.USBX` `_ADR 0`,
  `_DSM` returns `kUSBSleep/WakePowerSupply=0x13EC`,
  `PortCurrentLimit=0x0834`, `_STA` Darwin-only; no firmware USBX
  device exists to collide with. `patches_OC.plist` now 3 Adds
  (PNLF+EC+USBX, Enabled) + 1 Patch (PNLF→XNLF, Enabled).
- 2026-12-15 — `SSDT-EC` generated (menu 3 FakeEC Laptop) and
  verified: 125-byte AML (`CORP /SsdtEC`, INTL 20251212), only
  `External (\_SB.PC00.LPCB)` + `Device (EC)` `_HID ACID0001`,
  `_STA` Darwin=0x0F else 0; no EC0 `_STA` override/XSTA — real
  EC0 untouched. `patches_OC.plist` now accumulates both Adds
  (PNLF + EC, Enabled) and the single `PNLF→XNLF` Patch (Enabled);
  EC laptop mode correctly generates no renames. macOS attach test
  pending.
- 2026-12-15 — `SSDT-PNLF` generated (menu 0, `_UID 19` = CoffeeLake+
  per SSDTTime table) and verified: 105-byte AML, valid header,
  `_HID APP0002`, `_CID backlight`, `_STA` Darwin=0x0B else 0, no
  `_INI` register block (correct for non-14 UID); OC snippet enables
  SSDT-PNLF + `PNLF→XNLF` rename (needed for root `\PNLF` field).
  Corrects PNLF row above (`_BCL` exists in SSDT4; field is root
  SystemMemory, not EC). Brightness pending macOS test.
- 2026-12-15 — Created. SSDTTime cloned to `SSDTTime/` (git-ignored,
  commit c804115), tables dumped from Windows as Administrator
  (menu `P`), verified by decompiling DSDT + SSDTs with bundled
  `iasl.exe`. Dump is local-only; this file records the findings.
