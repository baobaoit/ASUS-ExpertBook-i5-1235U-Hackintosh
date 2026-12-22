# Battery charge limit (80 %)

Updated: 2026-12-22 · Status: renamed build runs from USB and is installed; `set 80`/`set 100` verified in the EC, charging stops at 80 % real charge (macOS shows 84 %); restarts and removal untested

## Now
- The EC does the limiting; the OS only sends one command. Firmware path: `ATKD.WMNB(DEVS, 0x00120057, n)` → `ATKD.SRSC(n)` → EC writes [V 2026-12-22 DSDT.dsl:136633, 139227]
- `SRSC` fully handles only `0x50` (80 %), `0x64` (100 %) and `0x80` (extra mode, meaning [?]). Any other value only writes `0x038F` [V 2026-12-22 DSDT]
- **Tool:** [tools/charge-limit](../tools/charge-limit/README.md) = SSDT-CHGLIMIT (`SETL`/`GETL`) + `BBAsusChargeLimit.kext` + `chargelimit` CLI, 80 or 100 only; every write goes through `SRSC`. Repo and USB EFI copy = GitHub run 51085315545, commit `c732223`, hashes checked [V 2026-12-22]
- **Stock AsusSMC 1.4.1 should not work here:** it passes an 8-byte buffer, `WMNB` reads fields up to byte 20 → `AE_AML_BUFFER_LIMIT` before any command [V 2026-12-22 source + DSDT; runtime error R misaka5202 commit `b6ac52b`, other model]
- macOS 26.4+ Charge Limit slider: Apple silicon only [R support.apple.com/102338]. bclm: broken on macOS 15+ [R README]; VirtualSMC has no `BCLM`/`CH0B`/`CHWA` handling, so such apps cannot reach this EC [V 2026-12-22 source grep]
- MyASUS on Windows is set to 80 (`ChargingRate=80`) [V 2026-12-22 registry]
- `set 80` → `50805050`, `set 100` → `64005f64`, each under 0.1 s; all four registers read back as written [V 2026-12-22 CLI in macOS]
- Values other than 80/100 and callers without root are refused, by the CLI and by the kext itself; limit and saved choice unchanged [V 2026-12-22 CLI + `rootcheck`]
- With 80 set, charging stops by itself at 2234/2806 mAh = 79.6 %, 0 mA, but macOS displays **84 %** [V 2026-12-22 `ioreg AppleSmartBattery`, `pmset`]. Why the display is higher: [?] (ratio fits macOS showing 100 % at about 95 % real charge)
- 100 % (`64005f64`) was still set after a warm restart with no start-up job [V 2026-12-22 `chargelimit get`]; 80 % and power-off: [?]
- First macOS start from USB, before any `set`: raw `50805f64` = limit and mode registers at 80 %, start/stop (`07E5`/`07E6`) at their 100 % values, so the tool says `unknown` [V 2026-12-22 `sudo chargelimit get`]. Cause, and whether charging stops at 80 % in this state: [?]

## Details
| Arg | 0x038F | 0x07E7 | 0x07E5 | 0x07E6 |
|---|---|---|---|---|
| 0x50 | 50 | set bit7, clear bit6 | 50 | 50 |
| 0x64 | 64 | clear bits 7,6 | 5F | 64 |
| 0x80 | 80 | set bits 7,6 | 5F | 64 |

- EC access is `EC0.WR_M/RR_M`: memory-mapped mailbox at `0xFE0D0700`, own mutex; no `_REG` dependency, and `EC0._INI` already uses it at boot [V DSDT]
- `_WAK`/`OEMW`/`EC0._INI` never touch these registers; besides `SRSC` only `_QAE` writes them (0x50, when `ATKP`=1) [V DSDT grep]
- `_BST` sets bit 3 when capped (`0x0390`>=80 and `0x038F`==80); VirtualSMC masks it → "not charging" expected [V source; display untested]
- `WMNB` DSTS for this device returns presence bit but not the threshold; `GETL` reads the four registers instead [V DSDT]

**Checked in Windows 2026-12-22:** SSDT compiles (iasl 20251212, 0 warnings); kext source compiles for x86_64 macOS against MacKernelSDK (0 warnings). Linking needs Apple's `ld -kext` (Zig refuses it) → `.github/workflows/charge-limit.yml` builds on a Mac runner; CLI logic tested against a mock kext.

**AsusSMC fork** [misaka5202/AsusSMC](https://github.com/misaka5202/AsusSMC) 1.4.2: 24-byte buffer fix, still sends 80 at start and 100 when macOS key `BDVT`=1 [V source]; untested on this model. The same-model repo's patch does not fix the buffer.

## Decisions
- Own kext + CLI over AsusSMC fork or a fixed-80 SSDT (user, 2026-12-22): switchable from macOS, app planned on top.
- 80/100 only, 81–99 dropped (user, 2026-12-22): ASUS' method does not handle other values.
- Names (user, 2026-12-22): IDs `io.github.baobaoit.*`, kext `BBAsusChargeLimit` (BB = baobaoit). The command and the kext find each other by class name, so old and new builds don't mix; uninstall the old one while its kext still runs.
- Don't load AsusSMC with it: its `INIT` sets `ATKP`, which lets `_QAE` force 80 %, and it sends 80 at start.

## Open
- [ ] Not tested (owner skipped it, 2026-12-22): 80 % applied again after a restart. Check with `sudo chargelimit get`.
- Remaining hardware tests skipped by the owner 2026-12-22 (T034-T036 in [tasks](../specs/003-charge-limit-cli/tasks.md)); run the matching one if a problem appears.
- [ ] Does macOS stop at 80 % with no change, after a warm reboot from Windows? After a full shutdown?

## Log
- 2026-12-22 — Renamed from `org.b1402cba` / `ChargeLimit.kext`; only names changed in the source.
- 2026-12-22 — First tests in macOS passed (set, refused input, stop at 79.6 %, held 18 min); 80 % is judged by real charge.
- 2026-12-22 — Remote build passed; SSDT + kext added to the repo EFI.
- 2026-12-22 — Draft gaps G1-G9 fixed ([research R11](../specs/003-charge-limit-cli/research.md)); CLI re-tested against a mock kext.
- 2026-12-22 — Kext, SSDT and CLI written in `tools/charge-limit/`.
- 2026-12-22 — Created from DSDT trace, AsusSMC/VirtualSMC source and Apple docs.
