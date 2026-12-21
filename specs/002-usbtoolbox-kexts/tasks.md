---

description: "Task list for adding the USBToolBox USB map to the OpenCore EFI"
---

# Tasks: Add USBToolBox USB map to the OpenCore EFI

**Input**: Design documents from `specs/002-usbtoolbox-kexts/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/kernel-add-entries.md, quickstart.md

**Tests**: No automated test suite was requested. Validation is `ocvalidate`, the parity and secret checks, and `kb_lint.py` (quickstart.md §1–3, §5), plus the owner's hardware check (§4).

**Organization**: Tasks are grouped by user story so each story can be implemented and tested independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: The user story the task belongs to (US1, US2, US3)
- Paths are repo-relative. Scratch files go in `$CLAUDE_JOB_DIR/tmp/utb/`, never inside the repo.

**Safety rules for every task**: `EFI/OC/config.plist` is skip-worktree and holds real SMBIOS. Never `git add` it, never print its `PlatformInfo` values, and never `git update-index --no-skip-worktree` it (research.md R7). Do not use the `baobaoit` repo or `USB.OC.EFI-BACKUP` as a reference.

---

## Phase 1: Setup

**Purpose**: Git hygiene, source extraction and a baseline.

- [X] T001 Add `USBToolBox/` under the "Downloaded tools (local only, not part of this repo)" block in `.gitignore`, then confirm `git check-ignore USBToolBox/usb.json` prints the path (spec FR-012, research.md R8).
- [X] T002 [P] Extract **only** the `USBToolBox.kext/` folder from `USBToolBox/USBToolBox-1.2.0-RELEASE.zip` into an empty `$CLAUDE_JOB_DIR/tmp/utb/src/`. Do not extract `UTBDefault.kext` or `USBToolBox.kext.dSYM` (research.md R1). Confirm that `Contents/Info.plist` shows `CFBundleVersion` 1.2.0 and that `Contents/MacOS/USBToolBox` exists (data-model.md `KextBundle.Executable`).
- [X] T003 [P] Record the baseline in `$CLAUDE_JOB_DIR/tmp/utb/baseline.txt`: `ocvalidate` exit code on `EFI/OC/config.plist`, the count of `<string>*.kext</string>` BundlePaths (expect 26), the bundle count in `EFI/OC/Kexts/` (expect 22), and the `SSDT-USB-Reset.aml` entry's `Enabled` value (expect `true`). Use `OpenCore-1.0.8-RELEASE/Utilities/ocvalidate/ocvalidate.exe`.

---

## Phase 2: Foundational (blocks US1)

**Purpose**: One deterministic edit script, so the local real-SMBIOS config and the committed placeholder config get byte-identical `Kernel > Add` and `ACPI > Add` changes (research.md R7).

- [X] T004 Write `$CLAUDE_JOB_DIR/tmp/utb/edit_config.py <in.plist> <out.plist>`. It must use plain-text edits that keep the existing tab indentation; do not re-serialize with plistlib, because that would reformat the whole file. It must:
  - insert the two `<dict>` blocks from `contracts/kernel-add-entries.md` directly after the `VoodooI2CHID.kext` entry's closing `</dict>`, with `USBToolBox.kext` first;
  - in the `SSDT-USB-Reset.aml` entry, change only `Comment` and `Enabled` to the values in data-model.md `AcpiAddEntry.Comment` and `AcpiAddEntry.Enabled` (`Path` stays the same, per `AcpiAddEntry.Path`);
  - refuse to run if the input already contains `USBToolBox.kext`;
  - after editing, parse the output with `plistlib` and assert the contract invariants: 28 `Kernel > Add` entries; index(USBToolBox) < index(UTBMap) and ForbiddenItlwm last (data-model.md `KernelAddEntry` rules); the 26 old entries unchanged and in the same order; 9 `ACPI > Add` entries with 8 enabled; `Kernel > Quirks > XhciPortLimit` false; and every key outside `Kernel > Add` and that one ACPI entry equal to the input.

**Checkpoint**: The script exists and its assertions run. US1 can start.

---

## Phase 3: User Story 1 - EFI carries the finished USB map (Priority: P1) 🎯 MVP

**Goal**: Both kexts are in `EFI/OC/Kexts/` and registered in order, `SSDT-USB-Reset` is disabled but its file is kept, and `ocvalidate` is clean.

**Independent Test**: quickstart.md §1–3 all pass without booting.

- [X] T005 [P] [US1] Copy `$CLAUDE_JOB_DIR/tmp/utb/src/USBToolBox.kext` to `EFI/OC/Kexts/USBToolBox.kext`, unchanged (data-model.md `KextBundle.Source`).
- [X] T006 [P] [US1] Copy `USBToolBox/UTBMap.kext` to `EFI/OC/Kexts/UTBMap.kext`, unchanged (data-model.md `KextBundle.Source`). It is codeless, with no `Contents/MacOS` (data-model.md `KextBundle.Executable`).
- [X] T007 [US1] Verify that the SHA256 of every file in both copied bundles matches its source. Confirm `EFI/OC/Kexts/` now has 24 bundles and no `UTBDefault`/`dSYM`. Confirm no other USB map is present: `grep -rl --include=Info.plist port-count EFI/OC/Kexts` must list only `UTBMap.kext/Contents/Info.plist` (spec FR-007, SC-002).
- [X] T008 [US1] Copy the local `EFI/OC/config.plist` to `$CLAUDE_JOB_DIR/tmp/utb/config.local.bak`. Run `edit_config.py` from that backup into `EFI/OC/config.plist`, and confirm all assertions pass (contracts/kernel-add-entries.md; spec FR-003, FR-004, FR-005, FR-006, FR-013).
- [X] T009 [US1] Run `git show HEAD:EFI/OC/config.plist > $CLAUDE_JOB_DIR/tmp/utb/config.committed.plist`, then run `edit_config.py` on it into `config.committed.new.plist`. Stage the result **without touching the worktree**: `git update-index --cacheinfo 100644,$(git hash-object -w <new>),EFI/OC/config.plist` (research.md R7; spec FR-010).
- [X] T010 [US1] Run `ocvalidate` 1.0.8 on both `EFI/OC/config.plist` and `config.committed.new.plist`; each must exit 0 (spec FR-008, SC-001).
- [X] T011 [US1] Run the cross-checks and print only pass/fail, never SMBIOS values:
  - (a) `Kernel > Add` and `ACPI > Add` are identical in the local and committed copies;
  - (b) parity: every `BundlePath` exists under `EFI/OC/Kexts/`, every top-level `.kext` is listed, and every `ACPI > Add` `Path` exists under `EFI/OC/ACPI/`;
  - (c) `git diff --cached EFI/OC/config.plist` shows only the two new dicts plus the SSDT `Comment`/`Enabled` lines;
  - (d) the staged blob's `SystemSerialNumber`/`MLB`/`ROM`/`SystemUUID` equal those in `HEAD` (spec SC-006).
- [X] T012 [US1] Stage `.gitignore`, `EFI/OC/Kexts/USBToolBox.kext` and `EFI/OC/Kexts/UTBMap.kext` with `git add`. Confirm `git status` lists nothing under `USBToolBox/` and that `EFI/OC/config.plist` is still flagged `S` in `git ls-files -v`.

**Checkpoint**: The repo EFI is ready to copy to a boot disk. Stop here for the MVP.

---

## Phase 4: User Story 2 - USB ports work in macOS with the map (Priority: P2)

**Goal**: The map works on real hardware under macOS Tahoe.

**Independent Test**: quickstart.md §4. The owner does these steps on the laptop.

- [X] T013 [US2] Owner: copy the repo `EFI/` to the USB stick's EFI partition themselves (clarification 3; outside the repo), with the local real-SMBIOS `EFI/OC/config.plist` from T008.
- [X] T014 [US2] Owner: boot macOS and run the checks in quickstart.md §4: 4/4 external ports with a USB 2 device, the right USB-A port at SuperSpeed with a USB 3 device, the webcam and Bluetooth working, and only mapped ports in `ioreg`/Hackintool (spec SC-003, SC-004). Report the results back. — Done 2026-12-21 except USB-C ports; carried as Open items in `knowledge/usb-mapping.md`.
- [X] T015 [US2] If T014 fails, test directly on the **USB stick's** `EFI/OC/config.plist`: first add `-utbmapoff` to `boot-args`. If it still fails, do the 3-toggle fallback (`USBToolBox.kext` and `UTBMap.kext` `Enabled=false`, `SSDT-USB-Reset.aml` `Enabled=true`). Never use `-utboff` alone. Leave the repo untouched while testing. Only if the fallback is kept, mirror the final toggles into the repo: run the same edit on the local `EFI/OC/config.plist` and on the committed copy via the T009 `--cacheinfo` path, then re-run T010–T011. Log the symptom in `knowledge/troubleshooting.md` (research.md R6; spec FR-009, SC-005). — Not needed: T014 passed, no fallback used.

**Checkpoint**: The hardware result is known, as pass, or fail plus fallback.

---

## Phase 5: User Story 3 - Knowledge base reflects the change (Priority: P3)

**Goal**: The topics match the disk ("disk wins"), superseded facts are deleted, and the lint passes.

**Independent Test**: quickstart.md §5, plus reading each topic against `EFI/OC/`.

- [X] T016 [P] [US3] Update `knowledge/kexts.md`:
  - status line and `## Now`: 24 bundles / 28 entries (27 enabled);
  - load-order table: add rows #22 `USBToolBox` 1.2.0 ("Tahoe WIP") and #23 `UTBMap` 1.1 (codeless, `ExecutablePath=""`), and renumber the Bluetooth/Wi-Fi rows to #24–#28;
  - `## Decisions`: remove "UTBMap/USBToolBox (until mapped…)" from the Excluded list, and keep `UTBDefault` excluded;
  - add a Log line.
- [X] T017 [P] [US3] Update `knowledge/usb-mapping.md`:
  - status line: "map in EFI, SSDT-USB-Reset disabled = fallback";
  - replace the "Plan: boot first with no USB kexts" bullet with the active state plus the fallback (`-utbmapoff` test, then 3 toggles; never `-utboff` alone);
  - replace the `**Kexts:**` README claim about `usb-port-number`/`usb-port-type` with `[R 1.2.0 release notes: "Tahoe support (WIP)"]` and mark the key mapping `[?]` (research.md R5);
  - keep the USB-C SuperSpeed Open item, and add a Log line.
- [X] T018 [P] [US3] Update `knowledge/opencore-efi.md`: the EFI layout `Kexts/` row 22 → 24 bundles, and `ACPI/` "9 SSDTs (8 enabled; USB-Reset = fallback)". Add a Log line if the topic has a Log section.
- [X] T019 [P] [US3] Update `knowledge/acpi-ssdts.md`: in `## Now`, change "all enabled" to 8 enabled, with `SSDT-USB-Reset` disabled as the USBToolBox fallback (the driver removes RHUB itself, per README "Replaces SSDT-RHUB"). Update its table row's action column, and add a Log line.
- [X] T020 [US3] Run `python scripts/kb_lint.py`. Fix any budget or format errors in the four topics until it passes (spec FR-011).

**Checkpoint**: The knowledge base is in sync with the disk.

---

## Phase 6: Polish & Cross-Cutting

- [X] T021 Re-run quickstart.md §1–3 and §5 end to end on the final tree, and confirm SC-001, SC-002 and SC-006.
- [X] T022 After T014 reports back, record the hardware results with `[V date how]` tags in `knowledge/usb-mapping.md`. If the USB-C SuperSpeed lanes were tested, resolve or keep the Open item.
- [X] T023 Commit on `002-usbtoolbox-kexts` **only when the owner asks**: stage the `specs/002-usbtoolbox-kexts/` docs and the four topics, and end the message with the generic trailer `Co-Authored-By: Claude <noreply@anthropic.com>` (from memory). The pre-existing uncommitted `knowledge/usb-mapping.md` edits go into this same commit.

---

## Dependencies & Execution Order

- **Setup (T001–T003)**: no dependencies. T002 and T003 can run in parallel.
- **Foundational (T004)**: needs T003, for the baseline to assert against. It blocks T008 and T009.
- **US1 (T005–T012)**: T005 and T006 need T002 (T006 needs only the source) → T007. T008 → T009 → T010 → T011 → T012.
- **US2 (T013–T015)**: needs US1 complete. The owner runs it on hardware.
- **US3 (T016–T020)**: needs US1 complete (topics describe the disk). It does not need US2. T016–T019 run in parallel → T020.
- **Polish**: T021 after US1 and US3. T022 after US2. T023 last, and only on request.

```text
T001 ─┐
T002 ─┼─> T005,T006 ─> T007 ─┐
T003 ─> T004 ────────────────┴─> T008 ─> T009 ─> T010 ─> T011 ─> T012 ─┬─> US2 (T013-T015) ─> T022
                                                                        └─> US3 (T016-T019 ∥) ─> T020 ─> T021 ─> T023
```

## Parallel Examples

- **Setup**: T002 (extract zip) ∥ T003 (baseline).
- **US1**: T005 (copy USBToolBox.kext) ∥ T006 (copy UTBMap.kext).
- **US3**: T016 `kexts.md` ∥ T017 `usb-mapping.md` ∥ T018 `opencore-efi.md` ∥ T019 `acpi-ssdts.md`.

## Implementation Strategy

1. **MVP = US1** (T001–T012): a validated repo EFI with the map, the SSDT disabled, and secrets kept safe.
2. **US3** right after, because the project rule says to update topics before calling an EFI change done.
3. **US2** when the owner can boot the laptop. Record the outcome in T022 and use the fallback (T015) if needed.
