# Baseline (T001) — 2026-12-20

Commit: `4ba952d4f82038850888128e6e739987321825cf`

| File | Lines | Bytes |
|---|---|---|
| AGENTS.md | 57 | 4310 |
| HANDOFF.md | 98 | 7407 |
| knowledge/acpi-ssdts.md | 188 | 14857 |
| knowledge/bios.md | 75 | 4603 |
| knowledge/compatibility.md | 188 | 12175 |
| knowledge/hardware.md | 130 | 12437 |
| knowledge/kexts.md | 264 | 18952 |
| knowledge/opencore-efi.md | 415 | 26636 |
| knowledge/usb-mapping.md | 102 | 5968 |

Topic total bytes: 95628

## kb_lint before migration (T005) — exit 1

```text
file                        lines  bytes
AGENTS.md                      57   4310
knowledge/acpi-ssdts.md       188  14857
knowledge/bios.md              75   4603
knowledge/compatibility.md    188  12175
knowledge/hardware.md         130  12437
knowledge/kexts.md            264  18952
knowledge/opencore-efi.md     415  26636
knowledge/usb-mapping.md      102   5968
HANDOFF.md                     98   7407
topic total                  1362  95628
AGENTS.md: E1 4310 bytes > 2048
knowledge/acpi-ssdts.md: T1 188 lines > 150
knowledge/acpi-ssdts.md: T1 14857 bytes > 8192
knowledge/acpi-ssdts.md: T2 sections ['Summary', 'Details', 'Built SSDTs & OC patches — purpose', 'Unknowns', 'log'] != ['Now', 'Details', 'Decisions', 'Open', 'Log']
knowledge/bios.md: T2 sections ['Summary', 'Details', 'Unknowns', 'log'] != ['Now', 'Details', 'Decisions', 'Open', 'Log']
knowledge/compatibility.md: T1 188 lines > 150
knowledge/compatibility.md: T1 12175 bytes > 8192
knowledge/compatibility.md: T2 sections ['Dortania vanilla guide: NOT covered', 'Prerequisites still to satisfy (Dortania steps 1–8)', 'Experimental community path (Reported, NOT locally verified)', 'Decisions pending', 'log'] != ['Now', 'Details', 'Decisions', 'Open', 'Log']
knowledge/hardware.md: T1 12437 bytes > 8192
knowledge/hardware.md: T2 sections ['Identity', 'Components', 'Unknowns (check before/during EFI build — do not guess)', 'log'] != ['Now', 'Details', 'Decisions', 'Open', 'Log']
knowledge/kexts.md: T1 264 lines > 150
knowledge/kexts.md: T1 18952 bytes > 8192
knowledge/kexts.md: T2 sections ['Summary', 'Load order (`Kernel > Add`, all Enabled, `Arch=Any`, `PlistPath=Contents/Info.plist`)', 'Upstream archives (downloaded 2026-12-18, local staging only — not in repo)', 'Native Wi-Fi — `ForbiddenItlwm.kext` (retropineaple; Reported, user-tested in Recovery)', 'Touchpad patch — `VoodooI2C.kext/Contents/Info.plist` (Reported, needs test)', 'Excluded / deferred on purpose', 'Unknowns', 'log'] != ['Now', 'Details', 'Decisions', 'Open', 'Log']
knowledge/opencore-efi.md: T1 415 lines > 150
knowledge/opencore-efi.md: T1 26636 bytes > 8192
knowledge/opencore-efi.md: T2 sections ['Summary', 'Details', 'Unknowns', 'log'] != ['Now', 'Details', 'Decisions', 'Open', 'Log']
knowledge/usb-mapping.md: T2 sections ['Summary', 'Details', 'Mapping kexts — do we need USBToolBox / UTBDefault?', 'Map plan (2026-12-20 — planned, not built)', 'Unknowns', 'log'] != ['Now', 'Details', 'Decisions', 'Open', 'Log']
HANDOFF.md: H1 98 lines > 60
HANDOFF.md: H1 7407 bytes > 3072
HANDOFF.md: H2 missing sections ['Where we stopped']
kb_lint: 9 files, 20 problems
```

## T018 — update dry run (scratch copy, 2026-12-20)

Fake change "Fast Boot Disabled → Enabled" in a copy of bios.md: `## Now` line replaced
(old value gone), one dated `## Log` line added, kb_lint showed no topic problems (the only
problem was E2 for opencore-reference/, which was not copied into the scratch root). Copy deleted.

## T036 — drift test

11+ log lines → `T5` reported, exit 1. `- [x]` under `## Open` → `T4` reported, exit 1.

## T035 — secrets scan

Local config has real SMBIOS values; none of them appear in AGENTS.md, HANDOFF.md,
templates/note.md, knowledge/*.md or the spec files.

## T034 — after migration (exit 0)

```text
file                          lines  bytes
AGENTS.md                        27   1791
knowledge/acpi-ssdts.md          45   3454
knowledge/bios.md                31   1564
knowledge/compatibility.md       46   3628
knowledge/config-plist.md        48   4546
knowledge/hardware.md            48   3206
knowledge/kexts.md               61   4734
knowledge/opencore-efi.md        56   3768
knowledge/troubleshooting.md     26   1958
knowledge/usb-mapping.md         43   2282
HANDOFF.md                       27   1989
topic total                     404  29140
kb_lint: 11 files, 0 problems
```

| Measure | Before | After | Change | Target |
|---|---|---|---|---|
| AGENTS.md bytes | 4310 | 1791 | −58% | ≥ 50% (SC-001) |
| Topic files bytes | 95628 | 29140 | −69% | ≥ 40% (SC-002) |
| HANDOFF.md bytes | 7407 | 1989 | −73% | ≤ 3072 |
| Facts kept (fact-checklist.md) | — | 22/22 | | 20/20 (SC-006) |
