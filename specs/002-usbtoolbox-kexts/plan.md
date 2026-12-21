# Implementation Plan: Add USBToolBox USB map to the OpenCore EFI

**Branch**: `002-usbtoolbox-kexts` | **Date**: 2026-12-20 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-usbtoolbox-kexts/spec.md`

## Summary

Copy `USBToolBox.kext` 1.2.0 (from the release zip) and the owner-built codeless `UTBMap.kext` into `EFI/OC/Kexts/`. Register both in `Kernel > Add` right after `VoodooI2CHID`, with the driver before the map. Disable the `SSDT-USB-Reset` entry and keep its file as the fallback, because USBToolBox removes RHUB itself. Fallback = 2 kext entries off + SSDT on. Apply the same edits to the local real-SMBIOS config and to the committed placeholder config without staging secrets. Ignore `USBToolBox/` in git, validate with `ocvalidate` 1.0.8, and update the `kexts`, `usb-mapping`, `opencore-efi` and `acpi-ssdts` topics. Research turned up two facts the topics must absorb: USBToolBox 1.2.0's Tahoe support is "WIP", and the driver replaces `SSDT-USB-Reset`'s RHUB removal.

## Technical Context

**Language/Version**: Apple XML plist (OpenCore 1.0.8 `config.plist`); Markdown topics

**Primary Dependencies**: OpenCore 1.0.8 RELEASE; USBToolBox kext 1.2.0; owner's `UTBMap.kext` (v1.1, built 2026-12-20)

**Storage**: Files in `EFI/OC/` and `knowledge/`

**Testing**: `ocvalidate` 1.0.8 (exit 0), a kext↔entry parity check, `scripts/kb_lint.py`, and the owner's hardware test ([quickstart.md](quickstart.md))

**Target Platform**: macOS Tahoe 26.x on ASUS ExpertBook B1402CBA (XHCI 8086:51ED, TXHC 8086:461E)

**Project Type**: OpenCore EFI configuration repo + knowledge base

**Performance Goals**: N/A (boot-time kext; no measurable perf target)

**Constraints**: `XhciPortLimit=false`; ≤15 ports per controller (map: XHCI `port-count` 14, TXHC 2); `ForbiddenItlwm` last; no secrets in git; `config.plist` is skip-worktree

**Scale/Scope**: +2 bundles (22→24), +2 entries (26→28), 1 ACPI entry disabled (9 files / 8 enabled), 4 topics, 1 `.gitignore` line

## Constitution Check

`.specify/memory/constitution.md` is still the unfilled template, so the project rules in `AGENTS.md` act as the gates.

| Gate (AGENTS.md) | Pre-design | Post-design |
|---|---|---|
| Update the owning topic after any EFI/config/kext change | Planned (Story 3) | ✅ research R5 adds a topic correction |
| Delete superseded facts | Planned | ✅ "no USB kexts" plan, "UTBMap excluded" and the wrong README claim are listed for removal |
| Disk wins | ✅ | ✅ topics updated from disk after the edit |
| Never write secrets | ✅ | ✅ R7 staging path keeps real SMBIOS out of the index |
| Never use `baobaoit` / `USB.OC.EFI-BACKUP` as reference | ✅ | ✅ sources are the local zip, the owner-built map and upstream README |
| Topic budgets + `kb_lint.py` | Planned | ✅ quickstart §5 |
| Tags `[V]/[R]/[?]` | ✅ | ✅ R5 downgrades an over-claimed `[R]` |

No violations.

## Project Structure

### Documentation (this feature)

```text
specs/002-usbtoolbox-kexts/
├── spec.md
├── plan.md                         # this file
├── research.md                     # R1–R8 decisions
├── data-model.md                   # bundles, entries, port map, states
├── quickstart.md                   # validation run
├── contracts/kernel-add-entries.md # exact plist entries + invariants
└── checklists/requirements.md
```

### Source (repository root)

```text
EFI/OC/
├── Kexts/
│   ├── USBToolBox.kext/     # NEW, from USBToolBox-1.2.0-RELEASE.zip
│   └── UTBMap.kext/         # NEW, from USBToolBox/UTBMap.kext
├── ACPI/SSDT-USB-Reset.aml  # kept on disk (fallback)
└── config.plist             # Kernel > Add +2; ACPI SSDT-USB-Reset Enabled=false (local real copy + committed placeholder)
knowledge/
├── kexts.md                 # count 24/28, table rows #22–23, remove "UTBMap/USBToolBox excluded"
├── usb-mapping.md           # status "in EFI", drop "no USB kexts" plan, fix Tahoe claim, fallback steps
├── opencore-efi.md          # Kexts row 22 → 24 bundles
└── acpi-ssdts.md            # USB-Reset disabled = fallback for USBToolBox
.gitignore                   # + USBToolBox/
```

**Structure Decision**: No new code. The change edits the EFI tree, `config.plist` and the knowledge topics in place.

## Implementation order

1. Add `USBToolBox/` to `.gitignore` (R8).
2. Unzip `USBToolBox.kext` only to a temp dir, then copy it and `UTBMap.kext` into `EFI/OC/Kexts/` (R1); verify hashes.
3. Insert the contract entries and disable `SSDT-USB-Reset` in the local `config.plist` with a script, then apply the same edits to `HEAD:EFI/OC/config.plist`, and stage the latter via `--cacheinfo` (R7).
4. Run `ocvalidate`, the parity check and the secret scan (quickstart §1–3).
5. Update the topics, then run `kb_lint.py` (quickstart §5).
6. Owner: hardware test (quickstart §4).

## Complexity Tracking

None.
