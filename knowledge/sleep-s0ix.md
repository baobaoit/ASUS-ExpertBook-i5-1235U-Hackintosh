# Sleep (S0ix / Deep Idle)

Updated: 2026-12-23 · Status: sleep disabled by choice; S0ix not installed

## Now
- Firmware has no working S3: sleep → wake = reboot (`0x1F` EFI failure) → [troubleshooting](troubleshooting.md)
- **Chosen fix: sleep off in macOS** (user, 2026-12-21): `sudo pmset -a sleep 0 standby 0 hibernatemode 0 powernap 0 disablesleep 1`; display still sleeps (`displaysleep`). Applied [V 2026-12-21 USB boot `pmset -g`: SleepDisabled 1, sleep 0, standby 0, hibernatemode 0, powernap 0]. Applies to starts from either EFI: there is only one macOS ([compatibility](compatibility.md))
- No S0ix kext/SSDT/patch in the EFI (Stage 1 was built, never booted, reverted; configs back to prior hashes) [V 2026-12-21 diff + ocvalidate exit 0]

## Details
If S0ix is revisited, facts already checked [V 2026-12-21 DSDT dump + live ioreg]:
- `\_SB.PEPD` (`INT33A1`, `_CID PNP0D80`) visible in macOS, `_STA=15` → SSDT-PEPFWD not needed; no `\_SB.LPS0` / `\_GPE.LXEN` in firmware; LPIT present
- Safety patch: DSDT `_S3_` Find `5F53335F1207040A05` → Replace `...0A07` (S3 fallback = soft-off), occurs once
- Candidate: labrouss/S0ixStandby 0.10.14 (`SSDT-DEEPIDLE` + kext) + DeepIdleInputWake 1.1.1; Ice Lake CPUID with our EBX fix `E5060700 00008000 …`, Mask `FFFFFFFF 0000FF00 …` [R S0ixStandby SETUP.md]
- Blocker: WhateverXe 0.9.0 has no Deep Idle wake/power-well fixes (only unmerged WhateverXe #299 branches) [V 2026-12-21 source grep] → black screen after wake possible

## Decisions
- Sleep disabled instead of S0ix (2026-12-21): a black screen after wake needs a forced power-off — too risky. Revisit only when WhateverXe ships the #299 sleep fixes upstream.

## Open
- None.

## Log
- 2026-12-21 — S0ix Stage 1 reverted before testing; sleep-off chosen.
- 2026-12-21 — Created from S0ixStandby / S0ixSleep / WhateverXe research.
