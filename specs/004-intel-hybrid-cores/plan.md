# Implementation Plan: P-core and E-core awareness in macOS

**Branch**: `004-intel-hybrid-cores` | **Date**: 2026-12-23 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/004-intel-hybrid-cores/spec.md`

## Summary

Add the original IntelHybridCores 0.5.1 to the EFI and disable CpuTopologyRebuild, whose default mode turns the new scheduling off. No fork, no new boot-args and no other config change. A small script measures the result with programs included in macOS, and a UEFI Shell script turns the feature off for one start. Everything is tested from the USB disk; the internal disk keeps the current setup as the fallback and as the comparison.

## Technical Context

**Language/Version**: POSIX sh (test script), UEFI Shell script, XML plist

**Primary Dependencies**: IntelHybridCores 0.5.1 (release binary), Lilu 1.7.2, OpenCore 1.0.8

**Storage**: N/A

**Testing**: `ocvalidate` 1.0.8; entry/disk parity check; `scripts/kb_lint.py`; `hctest.sh` and the owner's tests in macOS ([quickstart.md](quickstart.md))

**Target Platform**: macOS Tahoe 26.7.4 (Darwin 25), x86_64, ASUS ExpertBook B1402CBA with i5-1235U (2P+8E, 12 threads)

**Project Type**: OpenCore EFI configuration with a third-party kernel extension

**Performance Goals**: SC-002 to SC-004; limits in the [data model](data-model.md)

**Constraints**: Unmodified release binary; options at their defaults; internal EFI unchanged; no secrets in a public repo; no developer tools needed on the laptop

**Scale/Scope**: One laptop, one owner; +1 kext, 1 entry disabled, 2 small scripts, 1 new topic

No NEEDS CLARIFICATION items remain. Activation on macOS 26.7.4, the effect of the CPUID override and the one-start switch can only be proven on the laptop, and are part of the tests.

## Constitution Check

`.specify/memory/constitution.md` is still the unfilled template, so the rules in `AGENTS.md` act as the gates.

| Gate (AGENTS.md) | Before research | After design |
|---|---|---|
| Update the owning topic after any EFI/config/kext change | Planned | ✅ steps 4 and 6 |
| Delete superseded facts; disk wins | Planned | ✅ counts and the CpuTopologyRebuild line are replaced in step 4 |
| One owner per fact | ✅ | ✅ new topic `cpu-cores` owns this subject; `kexts` links to it |
| Never write secrets | ✅ | ✅ staging procedure for `config.plist`; script output has no identifiers |
| Never use `baobaoit` / `USB.OC.EFI-BACKUP` as reference | ✅ | ✅ sources are upstream projects and Apple's xnu source |
| Topic budgets and `kb_lint.py` | Planned | ✅ see "Size budgets" |
| Tags `[V]` / `[R]` / `[?]` | ✅ | ✅ hardware results become `[V]` only after the tests |

No violations.

**Size budgets**: three files are almost full, so text must be trimmed in the same edit: `AGENTS.md` (32 bytes free, needs an Index line), `kexts.md` (274 bytes) and `opencore-efi.md` (381 bytes; its log already has the maximum number of entries).

## Project Structure

### Documentation (this feature)

```text
specs/004-intel-hybrid-cores/
├── spec.md
├── plan.md                  # this file
├── research.md              # R1-R10: decisions and evidence
├── data-model.md            # core map, activation states, limits
├── quickstart.md            # prepare, test, roll back
├── contracts/
│   ├── efi-entries.md       # config.plist entries, hcoff.nsh, invariants
│   └── test-script.md       # hctest.sh commands and exit codes
└── checklists/requirements.md
```

### Source Code (repository root)

```text
tools/hybrid-cores/
├── hctest.sh                            # NEW: info, place, speed
└── hcoff.nsh                            # NEW: off for one start
EFI/OC/
├── Kexts/IntelHybridCores.kext/         # NEW, from the checked release zip
├── Kexts/CpuTopologyRebuild.kext/       # kept, entry disabled
└── config.plist                         # +1 entry, 1 changed; local and committed copies
knowledge/
├── cpu-cores.md                         # NEW topic: decision, settings, results, update checks
├── kexts.md, opencore-efi.md            # counts, load order, log
├── usb-mapping.md, config-plist.md      # drop kext numbers; pointer to the hcoff.nsh rule
AGENTS.md                                # Index line
```

**Structure Decision**: Same layout as feature 003: own files in `tools/`, only loadable files in `EFI/`.

## Implementation order

1. Write `hctest.sh` and `hcoff.nsh`.
2. Owner: quickstart section 1 (fallback start and comparison value). It must come before the USB disk is changed.
3. Download and check the release; add the kext and edit both configs; validate.
4. Create `knowledge/cpu-cores.md`, update the other topics and the Index; run `kb_lint.py`; commit.
5. Owner: copy to USB and run quickstart sections 3 to 8.
6. Record the results. If a result blocks the feature, roll back the project EFI and record the diagnostics.

Steps 1, 3 and 4 are done in Windows. The scripts can be syntax-checked there, but they run for the first time in steps 2 and 5.

## Risks

| Risk | Effect | Response |
|---|---|---|
| The internal disk does not start macOS (not tested yet) | No fallback | Stop at step 2 and fix that first |
| 26.7.4 kernel layout not recognised | `state 3` or `7`, scheduling off, macOS should still start | Record, roll back, report upstream (FR-007) |
| macOS does not start with the kext | USB disk unusable for macOS | `hcoff.nsh`, or start from the internal disk and roll back |
| `hcoff.nsh` does not work on this firmware | No one-start switch, US3 scenario 3 fails | Edit the USB config from the internal disk; look for another method |
| Foreground task slower than now | SC-004 fails | Roll back and record |
| P-cores stay below full turbo | Less gain than hoped | Known limit, out of scope ([research](research.md)) |

## Complexity Tracking

None.
