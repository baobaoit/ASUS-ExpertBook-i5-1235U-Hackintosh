# Research: P-core and E-core awareness on the i5-1235U

**Date**: 2026-12-23 · Read from source, docs, issues and fork history. Nothing was tested on this laptop yet.

Sources: [IntelHybridCores](https://github.com/rodgod-rr/IntelHybridCores) at `6d2631b` (IHC), [CpuTopologyRebuild](https://github.com/b00t0x/CpuTopologyRebuild) at `fe58fd8` (CTR), xnu `12377.121.6`, RestrictEvents, OpenCorePkg 1.0.8 and edk2.

## R1 - Which component

- **Decision**: Use the original IHC **0.5.1** (MIT). Do not fork.
- **Rationale**:
  - **No CPU model list.** It checks the hybrid flag (CPUID 7, EDX bit 15), then reads the type of each CPU (CPUID `0x1A`: `0x40` = P, `0x20` = E). The i5-1235U uses the same two types.
  - **Core counts are not fixed.** It handles up to 64 CPUs and finds HyperThreading pairs from CPUID `0xB`.
  - **Same layout reported working**: i5-1335U (2P+8E), SMBIOS `MacBookPro16,2`, IHC 0.5.1, macOS 26.7.3: `hc_selftest = ok`, `state 1 strict-ok smt mode 2` (upstream issue #6, 2026-12-22). Also reported: i5-13450HX and i5-13400TEF (6P+4E), i9-13900H (6P+8E), i7-12700F (8P+4E).
  - **The Comet Lake override should not matter.** The kext runs the CPUID instruction itself; OpenCore `Emulate` changes only what the kernel sees for leaf 1. `[?]` until tested.
  - Lilu 1.7.2 and Tahoe meet its requirements.
- **Alternatives considered**: the forks in R9.

## R2 - What to do with CpuTopologyRebuild

- **Decision**: Set its entry to `Enabled=false`. Keep the bundle and the entry for rollback, as was done with IntelBTPatcher.
- **Rationale**:
  - Its default mode makes E-cores secondary threads of P-cores. IHC then stops with `state 6`. `ctrsmt=full` does the same (issue #1).
  - Without it the kernel sees 12 separate cores. That is the topology IHC was written for: it finds the P-core pairs itself and corrects the reported totals.
  - Upstream reports for 0.5.0 (issue #5) and 0.3.0 (issue #2) ran without it.
  - The `ProvideCurrentCpuInfo` quirk stays on. It is not part of CTR: it lets the kernel use both P-cores and E-cores, all as equal CPUs, and CTR only rebuilds the topology on top of that (CTR README). The issue #5 setup had the quirk on and CTR removed.
  - Its README lists random start failures with `-v`, which our boot-args contain. Disabling it removes that risk from the 10-start test.
- **Alternatives considered**: `ctrsmt=off` also gives `state 1` (issue #1), but keeps a second component that rewrites the topology and the `-v` risk, for no known gain.

## R3 - The "force HT" kernel patch

- **Decision**: Keep it unchanged.
- **Rationale**: In `cpu_thread_alloc` the patch replaces the thread count used by `cpu_is_hyperthreaded()`. In the xnu source that only sets `cpu_threadtype`, which feeds `hw.cputhreadtype` and `host_info`. It does not change cores, siblings or the scheduler, so it cannot cause `state 6`. Changing one thing at a time also keeps the comparison with the current setup clean.
- **Alternatives considered**: Removing it: no expected gain, one more variable.

## R4 - CPU name in About This Mac

- **Decision**: No change. Leave `hcperf` at its default (2).
- **Rationale**: The name depends on `machdep.cpu.core_count` and `ProcessorType`. RestrictEvents picks its patch from the same kernel value. CTR changes that value only with `-ctrfixcnt`, which we do not use, and IHC leaves it alone unless `hcperf` is 1 or 3. So disabling one and adding the other should not change the name. Still checked in the test.
- **Alternatives considered**: `hcperf=1`: makes the total 10, which can show "Xeon W 10-Core".

## R5 - Settings

- **Decision**: No new boot-args. The default is mode 2: background work prefers E-cores and may use P-cores when they are full (FR-006). `hcpl1`, `-hctput`, `hcpower`, `hcboost` and mode 4 stay off (FR-008).
- **Rationale**: Upstream measured no gain from `-hctput`. Mode 4 makes background work slower.

## R6 - macOS 26.7.4

- **Decision**: Test directly. The kext's own checks are the gate.
- **Rationale**: Offsets were checked on 26.7.2 (25G332) and 26.7.3 (25G342). On another build IHC reads them from instruction signatures and stays off if one is missing or ambiguous (`state 7`), so macOS should still start. `hc_selftest` shows `tab` (known table) or `sig` (signatures); both are accepted.
- **Alternatives considered**: Running upstream's `check-layout.py` first. It needs Python and `nm`, so the Xcode command line tools. Its "NO" also does not mean failure, because it ignores the signature path. Use it only to collect evidence for an upstream report.

## R7 - How to measure

- **Decision**: One shell script, `tools/hybrid-cores/hctest.sh`, that uses only programs included in macOS ([contract](contracts/test-script.md)).
- **Rationale**:
  - **Placement (SC-002, SC-003)**: `sysctl debug.hc_stat=20` samples all CPUs every 10 ms for 20 s, and works without root. It then reports the average busy P-cores (`P`), P-cores with both threads busy (`HT pair`) and busy E-cores (`E`). Busy CPUs on P-cores are `P + HT pair`, so the E share is `E / (P + HT pair + E)`.
  - **Limit**: the sample covers the whole system, not only the test load. The script samples an idle period first and refuses to judge if the laptop is not idle.
  - **Background load**: `taskpolicy -c background yes`, as in the upstream tests. Foreground load: plain `yes`.
  - **Speed (SC-004)**: `time -p` on a fixed `awk` loop, after an idle check with `top`. This needs no IHC, so it gives the same test on the current setup.
- **Alternatives considered**: upstream's `cpuuse.c` (needs a compiler); `hc_stat` choice counters (they count decisions, not time).

## R8 - Turning the feature off for one start

- **Decision**: A UEFI Shell script, `hcoff.nsh`, on the USB disk. It writes `boot-args` plus `-hcoff`, then returns to the picker. The owner starts it from the existing "UEFI Shell" picker entry.
- **Rationale**: OpenCore writes NVRAM before it shows the picker, and does not write it again afterwards (`OpenCore.c`: `OcLoadNvramSupport`, then `OcMiscBoot`). So a change made in the shell applies to this start, and the next start writes the config value again. `-hcoff` turns off the whole kext, which is the safest choice if it stops macOS from starting. `[?]` until tested.
- **Alternatives considered**:
  - Safe mode (`-x`): the kext does not load there, but many others do not either.
  - A second `Tools` entry with arguments: one more config change for a rare action.
  - Typing the command by hand: about 90 characters, easy to get wrong.

## R9 - Forks

All 8 public forks on GitHub on 2026-12-23. None mentions the i5-1235U or macOS 26.7.4 in the parts read.

| Fork | What it adds | Needed here |
|---|---|---|
| adjirade | 0.8.0: power profiles, PL1 control, telemetry, scripts; tested on a Katana laptop (per its commit log). Its signature offsets are already in the original | No; second choice if the original fails |
| bangmaple | 0.5.4: LP E-core class for Arrow Lake, plus moving a lone foreground thread back to a P-core | No; the i5-1235U has no LP E-cores. The foreground change is worth a look if SC-003 fails |
| laeo | LP-E tier for Panther Lake (upstream PR #7) | No |
| lamjiidii1 | Label fix and `check-layout.py`, both already in the original | No |
| jujulxgq | Same as the original | No |
| Unreal-3D, ebonato, Thatisjigen | Older copies by last push date (2026-11-15 to 2026-11-28); code not compared | No |

**When a fork would make sense**: only if `hc_selftest` and `hc_log` on this laptop show `state 3` or `7` (26.7.4 layout not recognised) or `state 4` (core types not found), and upstream does not fix it. Report upstream first.

## R10 - Release file

- **Decision**: `IntelHybridCores-0.5.1-macOS-26.7.3-25G342.zip` from the upstream release `v0.5.1`.
- **Checked 2026-12-23**: the downloaded file's SHA-256 is `00acf4a3d04849c5f9ef8a9db6c6bccc6b670b030a3fa905d0d3604b197d4a95`. It matches the release notes, GitHub's asset digest and upstream's `SHA256SUMS`. The program is x86_64 only.
- 0.5.1 contains the fix for the intermittent start failure (issue #5). Do not use 0.5.0 or older.

## Known limit, out of scope

Issue #6 also reports that macOS writes the same frequency request to both core types, which held that i5-1335U's P-cores to about 3.6 GHz. Its author's trial fix did not restore full turbo. IHC does not change this, so correct placement does not mean full P-core speed.
