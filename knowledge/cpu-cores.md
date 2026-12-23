# CPU cores - P/E scheduling with IntelHybridCores

Updated: 2026-12-23 · Status: **CpuTopologyRebuild is the active setup**; IntelHybridCores 0.5.1 present but disabled (slower), retest with a newer release

## Now
- **Component:** original `rodgod-rr/IntelHybridCores` **0.5.1**, unmodified release bundle; every file matches the release zip, zip SHA-256 = [research R10](../specs/004-intel-hybrid-cores/research.md) [V 2026-12-23 sha256sum]. Never use 0.5.0 or older: intermittent start failure [R issue #5]
- `CpuTopologyRebuild` on, `IntelHybridCores` off (entry and bundle kept) in the project and USB EFI. Never enable both [V 2026-12-23 config.plist]
- No boot-args added: default mode 2, background work prefers E-cores and may use P-cores when they are full [R README]
- When enabled, it works on 26.7.4: `state 1`, selftest `ok`, 2 P-cores / 4 threads, 8 E-cores / 8 threads [V 2026-12-23 `hctest.sh info`]
- Same layout (i5-1335U, 2P+8E) works on macOS 26.7.3 [R issue #6]
- **Test script:** `tools/hybrid-cores/hctest.sh` (`info`, `place`, `speed`), [contract](../specs/004-intel-hybrid-cores/contracts/test-script.md). `info` works in macOS [V 2026-12-23]; `place` and `speed` refuse to run above 0.5 busy CPUs, so wait some minutes after a start and close all apps
- **Slower:** foreground task with 8 background loads: median 39.97 s against 20.26 s with CpuTopologyRebuild (+97 %, limit +5 %) [V 2026-12-23 `hctest.sh speed`]. No mode fixes it, see "Speed by mode"
- **Before every macOS update:** do the update check below

## Details
**Results** (limits: [data model](../specs/004-intel-hybrid-cores/data-model.md))

| Test | Current setup (CpuTopologyRebuild) | IntelHybridCores |
|---|---|---|
| macOS version and build | 26.7.4 (25G429) | 26.7.4 (25G429) |
| Activation (state, selftest, `tab`/`sig`) | - | state 1, ok, `tab` |
| Core counts, P and E, cores / threads | - | P 2 / 4, E 8 / 8, total 10 / 12 |
| Placement: E share, P share | - | no result (idle 0.51 busy CPUs, limit 0.5) |
| Speed: 3 runs, median, difference | 20.78 / 20.26 / 19.92 s, **20.26 s** | 46.34 / 39.97 / 30.43 s, **39.97 s**, +97 % **FAILED** |
| Starts: total, from power-off, failures | - | 1 start, 0 failures; series not begun |

`tab` = known kernel table used, `sig` = offsets read from instruction signatures; both are fine. States and actions: data model.

**Speed by mode** (USB start, charger, switched live with `sudo sysctl debug.hc_mode=N`) [V 2026-12-23 `hctest.sh speed`]

| Mode | Runs | Median | Against 20.26 s |
|---|---|---|---|
| 0, scheduling off | 27.04 / 37.83 / 32.19 s | 32.19 s | +59 % |
| 2, default | 46.34 / 39.97 / 30.43 s | 39.97 s | +97 % |
| 4, background only on E-cores | 38.83 / 28.21 / 25.76 s | 28.21 s | +39 % |

Cause, narrowed down: mode 0 is slow too, and placement works (8 background loads: 7.67 of 8 E-cores busy). The task is slow even without load: 50M loops in 6.2-6.4 s, about 25 s for the 200M of `speed`; 9.4 s right after the load [V 2026-12-23 `hc_stat`, `time`; Claude Code open, so indicative only]. So the core running it is slower, probably through lower frequency [?]. CpuTopologyRebuild's README says the real topology (`ctrsmt=off`) degrades performance, without a reason [R]. To confirm: P-core frequency on both setups with `powermetrics`. Runs vary a lot, so the order of the modes is not certain. Power limits: PL1 30 W, PL2 55 W, MMIO = MSR, not locked [V 2026-12-23 `debug.hc_pl1_info`]. Boot-args and install match the upstream README; it requires no boot-arg [V 2026-12-23].

**Off for one start** [?]: picker > Space > "UEFI Shell" > `fs0:\hcoff.nsh` (else `fs1:`, `fs2:`), then choose macOS. It sets `boot-args` to the config value plus ` -hcoff`; the next normal start uses the config again. If the script prints `FAILED`, nothing was changed.

**Rule:** `tools/hybrid-cores/hcoff.nsh` contains a copy of `boot-args`. Update it, and the copy on the USB root, whenever `boot-args` in `config.plist` changes.

**Switch setups:** swap `Enabled` of the two entries; the commands for the current state (rollback) are in [quickstart section 7](../specs/004-intel-hybrid-cores/quickstart.md).

**macOS update check**
1. Before: install a version only if the [Compatibility section](https://github.com/rodgod-rr/IntelHybridCores#compatibility) of the upstream README lists it. Keep automatic installation of macOS updates off. Also follow the `-btleadv` update rule in [kexts](kexts.md).
2. After: `sh hctest.sh info` must exit 0 and print `state 1: scheduling active` and `feature: active, all checks passed`. `feature: not loaded` also exits 0, but is not a pass.
3. Anything else: save the output, roll back, report upstream.

Upstream lists 26.7.2 (25G332) and 26.7.3 (25G342) [V 2026-12-23 README]. 26.7.4 is not listed; it was installed before this rule, and the tests of spec 004 decide whether it works.

## Decisions
- Original, not a fork (2026-12-23): it reads core types from CPUID, with no CPU model list. All 8 public forks were checked; none adds something this CPU needs → [research R9](../specs/004-intel-hybrid-cores/research.md)
- Back to CpuTopologyRebuild (owner, 2026-12-23): IntelHybridCores 0.5.1 fails the speed test. Wait for a better upstream release, no fork.
- With IntelHybridCores: CpuTopologyRebuild off, not `ctrsmt=off` (2026-12-23): its default mode shows E-cores as secondary threads, so scheduling turns off (`state 6`). `ctrsmt=off` works too, but keeps a second topology component and its random start failures with `-v` [R README, issue #1]
- A fork makes sense only for `state 3`, `7` or `4` here with no upstream fix. Report upstream first.
- `hcpl1`, `-hctput`, `hcpower`, `hcboost` and mode 4 stay off: not needed for correct placement.

## Open
- Steps to continue in macOS: [tasks.md, "Continue here"](../specs/004-intel-hybrid-cores/tasks.md)
- [ ] First USB start after the rollback: `sh tools/hybrid-cores/hctest.sh info` prints `feature: not loaded`.
- [ ] Retest when upstream releases a version newer than 0.5.1: replace the bundle, copy `hctest.sh` and `hcoff.nsh` to the USB root again (not there since 2026-12-23), swap the two entries, then `info`, `place`, `speed 20.26`. A P-core frequency fix ([issue #6](https://github.com/rodgod-rr/IntelHybridCores/issues/6)) is the most relevant change.
- [ ] Not tested: placement, off switch, rollback, 10 starts (T023-T028).
- [ ] P-cores may stay below full turbo: macOS sends one frequency request to both core types [R issue #6]. Out of scope.

## Log
- 2026-12-23 - Spec 004 closed as blocked, not complete.
- 2026-12-23 - Rolled back to CpuTopologyRebuild in the project and USB EFI; IntelHybridCores kept, disabled.
- 2026-12-23 - Modes 0 and 4 measured to find the cause: both also fail the +5 % limit.
- 2026-12-23 - Speed measured on both setups (charger, idle check passed): IntelHybridCores fails SC-004.
- 2026-12-23 - First start from USB: `info` exit 0, all checks passed. Owner: 12 graphs in CPU History (4 P, 8 E), same CPU name, all devices work. `place` and `speed` exit 3 (laptop not idle), no result.
- 2026-12-23 - USB EFI updated before the comparison value was measured (owner decision). T006 is still possible from the internal EFI, which keeps the old setup.
- 2026-12-23 - IntelHybridCores 0.5.1 added to the project EFI, CpuTopologyRebuild disabled, scripts written. Not started yet.
