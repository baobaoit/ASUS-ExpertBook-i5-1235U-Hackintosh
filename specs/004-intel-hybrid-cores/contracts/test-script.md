# Contract: `hctest.sh`

`tools/hybrid-cores/hctest.sh`: POSIX sh, only programs included in macOS, no root, no installation. It changes no setting; it only starts the counters in `debug.hc_stat`.

| Command | Works on | Effect |
|---|---|---|
| `sh hctest.sh info` | both setups | Prints macOS build, CPU name, core counts, activation state and log; checks SC-001 counts and FR-007 |
| `sh hctest.sh place` | feature only | Measures SC-002 and SC-003 |
| `sh hctest.sh speed [seconds]` | both setups | Measures SC-004. With the current setup's median as argument, also prints the difference in % |

## Measurements

- **place**: sample 20 s idle; 4 background loads, wait 2 s, sample 20 s; rest 30 s; 1 foreground load, wait 2 s, sample 20 s. Shares are calculated as in [research R7](../research.md).
- **speed**: 3 runs. Each run starts 8 background loads, waits 5 s, times a fixed `awk` loop, stops the loads and, except after the last run, rests 60 s. Prints the 3 times and the median. The loop count is a constant in the script and must give at least 10 s per run. If it is changed, all earlier results are invalid.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Measured; no result blocks the feature (a result below target prints `BELOW TARGET`) |
| 1 | A result blocks the feature ([limits](../data-model.md)) |
| 2 | Wrong usage |
| 3 | Cannot measure: not on the charger, laptop not idle (more than 0.5 CPUs busy), or scheduling not active |

`info` also runs on battery. On the current setup it prints `feature: not loaded` and exits 0.

## Rules

- Every load it started is stopped at the end, on errors and on Ctrl-C.
- Output contains no serial number or other machine identifier, so it can be pasted into the knowledge base or an upstream report.
