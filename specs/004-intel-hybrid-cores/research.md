# Research: which IntelHybridCores for the i5-1235U

**Date**: 2026-12-23 · Read from source, docs, issues and fork history. Nothing was tested on this laptop yet.

## Decision

Use the original, [rodgod-rr/IntelHybridCores](https://github.com/rodgod-rr/IntelHybridCores) **0.5.1** (MIT). Do not fork.

## Why it should support this CPU

- **No CPU model list.** It checks the hybrid flag (CPUID 7, EDX bit 15), then reads the type of each CPU (CPUID `0x1A`: `0x40` = P, `0x20` = E). The i5-1235U uses the same two types as the tested chips.
- **Core counts are not fixed.** It handles up to 64 CPUs and finds HyperThreading pairs from CPUID `0xB`. Reported working: i5-13450HX (6P+4E), i9-13900H (6P+8E), i7-12700F (8P+4E, Alder Lake). None has 2P+8E.
- **The Comet Lake CPUID override should not matter.** The kext runs the CPUID instruction itself, while OpenCore `Emulate` changes what the kernel sees for leaf 1. `[?]` until tested.
- **Requirements met**: Lilu 1.6.4 or newer (we have 1.7.2) and Tahoe.

## Open risks

| Risk | Detail | How to check |
|---|---|---|
| macOS 26.7.4 | Offsets were checked on 26.7.2 (25G332) and 26.7.3 (25G342). On other builds it reads them from instruction signatures and stays off if unclear (`state 7`) | `tools/check-layout.py` in macOS before install, then `sysctl debug.hc_selftest` |
| CpuTopologyRebuild conflict | We run 2.0.2 in its default mode, which gives `state 6` (scheduler off). Needs `ctrsmt=off` or the kext disabled; `ctrsmt=full` also fails (upstream issue #1) | `sysctl debug.hc_stat` shows `state 1` |
| CPU name | `ProcessorType=0x0F01` with 10 cores can show "Xeon W 10-Core". The default `hcperf=2` avoids changing the total About This Mac uses, but disabling CpuTopologyRebuild may change that total too | About This Mac |
| Start failure | Race at early boot, fixed in 0.5.1 (issue #5). Do not use 0.5.0 or older | Repeated starts |

## Forks

All 8 public forks on GitHub on 2026-12-23. None mentions the i5-1235U or macOS 26.7.4 in the parts read.

| Fork | What it adds | Needed here |
|---|---|---|
| adjirade | 0.8.0: power profiles, PL1 control, telemetry, scripts; tested on a Katana laptop (per its commit log). Its signature offsets are already in the original | No; second choice if the original fails |
| bangmaple | 0.5.4: LP E-core class for Arrow Lake, plus moving a lone foreground thread back to a P-core | No; the i5-1235U has no LP E-cores. The foreground change is worth a look if SC-003 fails |
| laeo | LP-E tier for Panther Lake (upstream PR #7) | No |
| lamjiidii1 | Label fix and `check-layout.py`, both already in the original | No |
| jujulxgq | Same as the original | No |
| Unreal-3D, ebonato, Thatisjigen | Older copies by last push date (2026-11-15 to 2026-11-28); code not compared | No |

## When a fork would make sense

Only if `debug.hc_selftest` / `debug.hc_log` on this laptop shows `state 3` or `7` (26.7.4 layout not recognised), or `state 4` (core types not found), and upstream does not fix it. Report upstream first.

## For planning

- Choose between disabling CpuTopologyRebuild and `ctrsmt=off`. Its README says `off` needs HyperThreading on, and lists random start failures with `-v`, which our boot-args include. Later upstream reports (issues #2 and #5) ran without it.
- Decide whether the "force HT" kernel patch stays; it comes from the CpuTopologyRebuild project.
- Release zip SHA-256: `00acf4a3d04849c5f9ef8a9db6c6bccc6b670b030a3fa905d0d3604b197d4a95` (`IntelHybridCores-0.5.1-macOS-26.7.3-25G342.zip`).
