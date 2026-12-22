# Implementation Plan: Battery charge limit (80 % / 100 %) with a command-line control

**Branch**: `003-charge-limit-cli` | **Date**: 2026-12-22 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/003-charge-limit-cli/spec.md`

## Summary

The `chargelimit` command asks a small kext to call the laptop's own firmware method through an added SSDT. The kext checks for root, and reports success only when the battery controller holds the new value. A LaunchDaemon sends the saved choice at each start. The draft in `tools/charge-limit/` already has this structure. The work is to fix the nine gaps found in review ([research R11](research.md)), build on GitHub's Intel macOS 26 runner, check the result, add it to the EFI, and test from the USB disk.

## Technical Context

**Language/Version**: C++17 (kext), C (CLI), ASL (SSDT, iasl 20251212), POSIX sh (installer), GitHub Actions YAML

**Primary Dependencies**: MacKernelSDK at `3f75008`; IOKit and CoreFoundation; OpenCore 1.0.8

**Storage**: One-line text file `/Library/Preferences/io.github.baobaoit.chargelimit`

**Testing**: CLI exit-code checks in the remote build; `iasl`; `ocvalidate` 1.0.8; entry/disk parity check; `scripts/kb_lint.py`; owner's hardware tests ([quickstart.md](quickstart.md))

**Target Platform**: macOS Tahoe 26 (Darwin 25), x86_64, ASUS ExpertBook B1402CBA with BIOS 317

**Project Type**: Kernel extension + CLI + ACPI table, delivered in an OpenCore EFI repo

**Performance Goals**: Verified change within 5 s (nominal firmware worst case about 1.3 s); saved limit active within 1 minute of login

**Constraints**: Only 80 and 100; writes only through `SRSC`; root always required; no write at load; internal EFI unchanged; no secrets in a public repo; no developer tools needed on the laptop

**Scale/Scope**: One laptop, one user; about 350 lines of source; +1 SSDT, +1 kext, 4 topics

No NEEDS CLARIFICATION items remain. Three questions need the hardware and are part of the tests.

## Constitution Check

`.specify/memory/constitution.md` is still the unfilled template, so the rules in `AGENTS.md` act as the gates.

| Gate (AGENTS.md) | Before research | After design |
|---|---|---|
| Update the owning topic after any EFI/config/kext/SSDT change | Planned | ✅ steps 6 and 8 |
| Delete superseded facts; disk wins | Planned | ✅ counts and "EFI unchanged" status are replaced in step 6 |
| One owner per fact | ✅ | ✅ design files link to the topic for background |
| Never write secrets | ✅ | ✅ secret scan before the push; staging procedure for `config.plist` |
| Never use `baobaoit` / `USB.OC.EFI-BACKUP` as reference | ✅ | ✅ sources are the local DSDT, Apple's xnu source, MacKernelSDK and runner-images |
| Topic budgets and `kb_lint.py` | Planned | ✅ quickstart section 2 |
| Tags `[V]` / `[R]` / `[?]` | ✅ | ✅ hardware results become `[V]` only after the tests |

No violations.

## Project Structure

### Documentation (this feature)

```text
specs/003-charge-limit-cli/
├── spec.md
├── plan.md                      # this file
├── research.md                  # R1-R11: decisions and draft review
├── data-model.md                # registers, reading, saved choice
├── quickstart.md                # build, install, test, remove
├── contracts/
│   ├── cli.md                   # commands, JSON, exit codes
│   ├── kext-acpi.md             # kext properties, SSDT methods
│   ├── efi-entries.md           # config.plist entries, invariants
│   └── build-artifact.md        # build result, checks, installed files
└── checklists/requirements.md
```

### Source Code (repository root)

```text
tools/charge-limit/
├── acpi/SSDT-CHGLIMIT.dsl               # unchanged
├── kext/BBAsusChargeLimit.cpp                 # G1, G2
├── kext/Info.plist                      # unchanged
├── cli/chargelimit.c                    # G3, G4, G5
├── cli/io.github.baobaoit.chargelimit.plist   # G6: root-owned path
├── install.sh                           # NEW, G6 and G7
├── tests/cli.sh                         # NEW, G8: checks without the kext
├── tests/rootcheck.c                    # NEW: root check in the kext, without the CLI
├── Makefile                             # install/uninstall call install.sh
└── README.md                            # G9
.github/workflows/charge-limit.yml       # G8
EFI/OC/
├── ACPI/SSDT-CHGLIMIT.aml               # NEW
├── Kexts/BBAsusChargeLimit.kext/              # NEW, from the checked build
└── config.plist                         # +2 entries, local and committed copies
knowledge/                               # battery-charge-limit, kexts, acpi-ssdts, opencore-efi
```

**Structure Decision**: Keep the draft's layout. Source stays in `tools/charge-limit/`; the EFI holds only built files.

## Implementation order

1. Fix the kext and CLI (G1-G5).
2. Add `install.sh`, change the daemon path, and update the Makefile and README (G6, G7, G9).
3. Add `tests/cli.sh` and update the workflow (G8).
4. Scan for secrets, commit, tell the owner, push. Fix the build until it passes.
5. Download and check the result; compile the SSDT.
6. Update the EFI and both configs, validate, update the topics.
7. Owner: copy to USB and run quickstart sections 3-7.
8. Record the results in the topics.

Steps 1-3 can be reviewed in Windows. Step 4 is the first proof that the kext links, and step 7 the first proof that it loads.

## Risks

| Risk | Effect | Response |
|---|---|---|
| Kext does not link on the runner | No build | Fix flags; fallback: build in macOS (needs the Xcode command line tools on the laptop) |
| Kext stops macOS from starting | USB disk unusable | Start from the unchanged internal disk; disable the entry |
| Controller changes a register after a set | False failure | Compare raw values; adjust the match rule (R4) |
| Charging does not stop at 80 % | SC-001 fails | Compare with the raw value MyASUS leaves; the feature is not finished |

## Complexity Tracking

None.
