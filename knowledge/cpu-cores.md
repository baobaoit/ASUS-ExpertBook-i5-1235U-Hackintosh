# CPU cores - P/E scheduling with IntelHybridCores

Updated: 2026-12-23 · Status: in the project EFI, not started yet; internal EFI keeps the old setup

## Now
- **Component:** original `rodgod-rr/IntelHybridCores` **0.5.1**, unmodified release bundle; every file matches the release zip, zip SHA-256 = [research R10](../specs/004-intel-hybrid-cores/research.md) [V 2026-12-23 sha256sum]. Never use 0.5.0 or older: intermittent start failure [R issue #5]
- `CpuTopologyRebuild` is off (entry and bundle kept for rollback). Never enable both [V 2026-12-23 config.plist]
- No boot-args added: default mode 2, background work prefers E-cores and may use P-cores when they are full [R README]
- Expected here: 2 P-cores / 4 threads, 8 E-cores / 8 threads, `state 1`, selftest `ok` [?]
- Same layout (i5-1335U, 2P+8E) works on macOS 26.7.3 [R issue #6]. i5-1235U with 26.7.4: no report found; full activation [?]
- **Test script:** `tools/hybrid-cores/hctest.sh` (`info`, `place`, `speed`), [contract](../specs/004-intel-hybrid-cores/contracts/test-script.md). Checked with fake commands in Windows [V 2026-12-23]; real run in macOS [?]
- **Before every macOS update:** do the update check below

## Details
**Results** (limits: [data model](../specs/004-intel-hybrid-cores/data-model.md))

| Test | Current setup (CpuTopologyRebuild) | IntelHybridCores |
|---|---|---|
| macOS version and build | not measured | not tested |
| Activation (state, selftest, `tab`/`sig`) | - | not tested |
| Core counts, P and E, cores / threads | - | not tested |
| Placement: E share, P share | - | not tested |
| Speed: median of 3, difference | not measured | not tested |
| Starts: total, from power-off, failures | - | not tested |

`tab` = known kernel table used, `sig` = offsets read from instruction signatures; both are fine. States and actions: data model.

**Off for one start** [?]: picker > Space > "UEFI Shell" > `fs0:\hcoff.nsh` (else `fs1:`, `fs2:`), then choose macOS. It sets `boot-args` to the config value plus ` -hcoff`; the next normal start uses the config again. If the script prints `FAILED`, nothing was changed.

**Rule:** `tools/hybrid-cores/hcoff.nsh` contains a copy of `boot-args`. Update it, and the copy on the USB root, whenever `boot-args` in `config.plist` changes.

**Rollback:** `CpuTopologyRebuild` `Enabled=true`, `IntelHybridCores` `Enabled=false`; commands in [quickstart section 7](../specs/004-intel-hybrid-cores/quickstart.md).

**macOS update check**
1. Before: install a version only if the [Compatibility section](https://github.com/rodgod-rr/IntelHybridCores#compatibility) of the upstream README lists it. Keep automatic installation of macOS updates off. Also follow the `-btleadv` update rule in [kexts](kexts.md).
2. After: `sh hctest.sh info` must exit 0 and print `state 1: scheduling active` and `feature: active, all checks passed`. `feature: not loaded` also exits 0, but is not a pass.
3. Anything else: save the output, roll back, report upstream.

Upstream lists 26.7.2 (25G332) and 26.7.3 (25G342) [V 2026-12-23 README]. 26.7.4 is not listed; it was installed before this rule, and the tests of spec 004 decide whether it works.

## Decisions
- Original, not a fork (2026-12-23): it reads core types from CPUID, with no CPU model list. All 8 public forks were checked; none adds something this CPU needs → [research R9](../specs/004-intel-hybrid-cores/research.md)
- CpuTopologyRebuild off, not `ctrsmt=off` (2026-12-23): its default mode shows E-cores as secondary threads, so scheduling turns off (`state 6`). `ctrsmt=off` works too, but keeps a second topology component and its random start failures with `-v` [R README, issue #1]
- A fork makes sense only for `state 3`, `7` or `4` here with no upstream fix. Report upstream first.
- `hcpl1`, `-hctput`, `hcpower`, `hcboost` and mode 4 stay off: not needed for correct placement.

## Open
- Steps to continue in macOS: [tasks.md, "Continue here"](../specs/004-intel-hybrid-cores/tasks.md)
- [ ] Comparison value with the current setup, from the internal disk (spec 004, T006).
- [ ] First start from USB, placement, speed, off switch, rollback, 10 starts (T022-T028).
- [ ] P-cores may stay below full turbo: macOS sends one frequency request to both core types [R issue #6]. Out of scope.

## Log
- 2026-12-23 - IntelHybridCores 0.5.1 added to the project EFI, CpuTopologyRebuild disabled, scripts written. Not started yet.
