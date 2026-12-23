# Data Model: P-core and E-core awareness

## Component decision

| Field | Value |
|---|---|
| Source | `rodgod-rr/IntelHybridCores` (original) |
| Version | 0.5.1; never 0.5.0 or older |
| Release SHA-256 | [research R10](research.md) |
| Unproven | Full activation on the i5-1235U with macOS 26.7.4 |

## Core map

| Type | CPUs | Threads | Expected mask |
|---|---|---|---|
| Performance | 2 cores | 4 (2 primary, 2 secondary) | `0xf` |
| Efficiency | 8 cores | 8 | `0xff0` |

Rules: the masks do not overlap and cover all 12 CPUs. The bit counts (4 and 8) are required; the exact mask values are an expectation taken from the CPU numbering of a similar laptop.

## Activation state

First field of `debug.hc_stat`; the reason is in `debug.hc_log`.

| State | Meaning | Action |
|---|---|---|
| 1 | Scheduling active | Continue the tests |
| 6 | E-cores appear as secondary threads | CpuTopologyRebuild is still on: fix the config, start again |
| 4 | Core types not found | Record, roll back, report upstream |
| 3, 7 | Kernel layout not recognised | Record, roll back, report upstream |
| 2, 5 | Kernel symbols not found, or hook failed | Record, roll back, report upstream |
| 0 | Setup did not reach a result | Record, roll back, report upstream |
| no such sysctl | Kext not loaded, or `-hcoff` active | Check the config and boot-args |

Only `state 1` with `hc_selftest` starting with `ok` counts as active (FR-007). `strict-ok` is recorded but not required, because it is needed only for mode 4.

## Test record

Stored in `knowledge/cpu-cores.md`.

| Field | Content |
|---|---|
| macOS | Version and build |
| Activation | State, selftest result, `tab` or `sig` |
| Core counts | Performance and efficiency, cores and threads |
| Placement | E share (4 background loads), P share (1 foreground load) |
| Speed | Median of 3 runs for each setup, difference in % |
| Starts | Total, from power-off, failures |

## Results and what they decide

| Measure | Pass | Accepted, recorded as below target | Blocks the feature |
|---|---|---|---|
| E share, SC-002 | >= 70 % | > 50 % and < 70 % | <= 50 % |
| P share, SC-003 | >= 80 % | > 50 % and < 80 % | <= 50 % |
| Time against current setup, SC-004 | <= +5 % | - | > +5 % |

| Check | Pass | Recorded, needs the owner's waiver | Blocks the feature |
|---|---|---|---|
| Core counts and labels, SC-001 | All correct | - | Any wrong |
| Starts and stability, SC-005 | 10 starts in a row, then 2 hours without a fault | - | A crash, freeze or failed start, and another one in the single retest |
| Devices, SC-007 | All work as before | - | Any listed device stops working |
| CPU name, FR-010 | Same as before | Changed | - |
| Rollback time, SC-006 | < 10 minutes | 10 minutes or more | - |

A blocked result means: roll back the project EFI and the USB config, record the numbers, and leave the feature unfinished.
