---

description: "Task list for the token-lean agent knowledge base"
---

# Tasks: Token-Lean Agent Knowledge Base

**Input**: Design documents from `specs/001-token-lean-knowledge-base/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/ (entry-file, topic-file, handoff, kb-lint), quickstart.md

**Tests**: No automated test suite was requested. Validation is the read-only checker
`scripts/kb_lint.py` plus the manual scenarios in `quickstart.md`.

**Organization**: Tasks are grouped by user story (spec.md US1–US4).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: US1 fast answer · US2 update on change/handoff · US3 prune · US4 migration/splits
- Paths are relative to the repo root.

## Global rules for every task that edits knowledge

- Never write secrets (SMBIOS serial/MLB/ROM/UUID, recovery keys, passwords, machine serials).
- Never use the `baobaoit` repo or `USB.OC.EFI-BACKUP` as a reference.
- If a knowledge file disagrees with `EFI/` on disk, the disk wins; fix the file.
- Do not touch `knowledge/opencore-reference/**` (generated, exempt).
- Confidence tags: `[V date how]`, `[R source]`, `[?]` (research.md R6).

---

## Phase 1: Setup

**Purpose**: Freeze a baseline so fact loss can be checked later.

- [X] T001 Record the baseline in specs/001-token-lean-knowledge-base/baseline.md: current `git rev-parse HEAD`, and lines/bytes of AGENTS.md, HANDOFF.md and each knowledge/*.md (top level), per quickstart.md §0
- [X] T002 [P] Pick 20 currently-true facts from the baseline files (CPUID data/mask, SMBIOS model, `csr-active-config`, `HaltLevel=0`, logging Target, kext count + last kext, SSDT list, XOSI reason, BIOS Secure Boot/Fast Boot/VT-d/HT, panel ID, iGPU ID, USB port plan, `DisableIoMapper` decision, OpenCore version, ECEnabler/RestrictEvents removal reasons, …) and list each with its expected owning file in specs/001-token-lean-knowledge-base/fact-checklist.md

---

## Phase 2: Foundational (blocking)

**Purpose**: The checker and template every later task uses.

- [X] T003 Implement scripts/kb_lint.py per contracts/kb-lint.md (checks E1, E2, T1–T6, H1, H2; `--root`, `--sizes`; exit codes 0/1/2; Python stdlib only; skip knowledge/opencore-reference/). Limits come from data-model.md: Entry file.Budget (E1), Topic file.Whole file (T1), Topic file section order (T2), Topic file.`## Now` (T3), Topic file.`## Open` (T4), Topic file.`## Log` (T5), Session handoff budget and sections (H1, H2)
- [X] T004 [P] Rewrite templates/note.md to exactly the layout in contracts/topic-file.md (sections per data-model.md Topic file: title + meta line, `## Now`, `## Details`, `## Decisions`, `## Open`, `## Log`), with the limits as short HTML comments
- [X] T005 Run `python scripts/kb_lint.py --sizes` on the unchanged tree and append the output to specs/001-token-lean-knowledge-base/baseline.md (expected: exit 1 with E1/T1/T2/T5 problems — proves the checker detects drift)

**Checkpoint**: checker + template ready.

---

## Phase 3: User Story 1 — Fast answer from existing knowledge (P1) 🎯 MVP

**Goal**: A fresh session answers recorded questions from `AGENTS.md` + one topic file's `## Now`.

**Independent Test**: quickstart.md §3 (≥ 9/10 questions answered opening ≤ 2 files); `kb_lint` reports no T2/T3 problems.

Per-file tasks below convert the file to the new heading layout and write `## Now` (≤ 25
non-blank lines, data-model.md Topic file.`## Now`) from facts already in the file. Move
content into `## Details` / `## Decisions` / `## Open` / `## Log` without deleting facts yet
(pruning is US3; an implementer may do US1 + US3 for one file in a single pass).

- [X] T006 [P] [US1] Restructure knowledge/hardware.md to the topic layout with a `## Now` summary of the verified inventory
- [X] T007 [P] [US1] Restructure knowledge/bios.md to the topic layout with a `## Now` list of current BIOS settings
- [X] T008 [P] [US1] Restructure knowledge/compatibility.md to the topic layout with a `## Now` of current decisions (Tahoe 26, WhateverXe, Comet Lake CPUID, ForbiddenItlwm) and the never-use-as-reference exclusion (FR-019)
- [X] T009 [P] [US1] Restructure knowledge/acpi-ssdts.md to the topic layout with a `## Now` list of active SSDTs/renames and why each is needed
- [X] T010 [P] [US1] Restructure knowledge/usb-mapping.md to the topic layout with a `## Now` of the current map status and plan
- [X] T011 [P] [US1] Restructure knowledge/kexts.md to the topic layout with a `## Now` of bundle/entry counts, load-order essentials and patched kexts
- [X] T012 [P] [US1] Restructure knowledge/opencore-efi.md to the topic layout with a `## Now` of OpenCore version, validation state, last boot result and key non-default choices
- [X] T013 [US1] Rewrite AGENTS.md per contracts/entry-file.md: identity (data-model.md Entry file.Machine line), `## Rules` (data-model.md Entry file.Rules: handoff, lookup order, update, prune, disk wins, budgets, one owner, labels legend, secrets, never-use-as-reference), `## Index` (data-model.md Entry file.Index: one line per topic, no dates/status; `opencore-reference/README.md` marked "read one section only"); stay within data-model.md Entry file.Budget. Depends on T006–T012 only for file names
- [X] T014 [US1] Run `python scripts/kb_lint.py`; fix any E1/E2/T2/T3/T6 problems in AGENTS.md or knowledge/*.md

**Checkpoint**: US1 works on its own: entry file is small and every topic answers "what is true now" in its first ~30 lines.

---

## Phase 4: User Story 2 — Knowledge updated on every change; handoff on request (P1)

**Goal**: Changes and troubleshooting land in the owning file; `HANDOFF.md` carries sessions.

**Independent Test**: quickstart.md §1b and §4 (one small change → `## Now` + one log line updated; "write a handoff" → lean `HANDOFF.md` with links; `kb_lint` exit 0 for H1/H2).

- [X] T015 [US2] Create knowledge/troubleshooting.md from templates/note.md and move the "Boot log findings" block out of knowledge/opencore-efi.md into it as symptom → cause → fix · status · date records (data-model.md Troubleshooting record); leave a one-line link in opencore-efi.md
- [X] T016 [US2] Move "don't retry" lessons found in knowledge/*.md, HANDOFF.md (e.g. AMD-only thread_invoke patch removed, CpuTscSync only on "Non-monotonic time") into the owning file's `## Decisions` (data-model.md Topic file.`## Decisions`)
- [X] T017 [US2] Add the troubleshooting.md line to the `## Index` of AGENTS.md and confirm the `## Rules` "update" and "handoff" lines match contracts/entry-file.md and contracts/handoff.md
- [X] T018 [US2] Dry-run the update discipline on a scratch copy of the repo's AGENTS.md + one topic file in a temporary directory (`kb_lint --root <tmp>`): apply a fake value change, check `## Now` + one `## Log` line + `kb_lint`, then delete the temp directory (never change the real tree or git state); record the result in specs/001-token-lean-knowledge-base/baseline.md

**Checkpoint**: rules + troubleshooting home in place; handoff format defined.

---

## Phase 5: User Story 3 — Outdated information is removed (P2)

**Goal**: Each topic holds only current state, open items and ≤ 10 log lines.

**Independent Test**: `kb_lint` shows no T4/T5 problems; resolved items and superseded values are gone (spot-check against baseline commit).

For each file: delete resolved `- [x]` items from `## Open` and make sure their answer is in
`## Now`/`## Details` (data-model.md Topic file.`## Open`); keep only the 10 newest log
lines, one line each, newest first, plus `YYYY-MM-DD — Restructured to token-lean layout`
(data-model.md Topic file.`## Log`); replace superseded values with the current value and,
when the reason still matters, one `X → Y because Z` line in `## Decisions`; delete
transient content (download staging, applied-audit tables).

- [X] T019 [P] [US3] Prune knowledge/hardware.md
- [X] T020 [P] [US3] Prune knowledge/bios.md
- [X] T021 [P] [US3] Prune knowledge/compatibility.md
- [X] T022 [P] [US3] Prune knowledge/acpi-ssdts.md
- [X] T023 [P] [US3] Prune knowledge/usb-mapping.md
- [X] T024 [P] [US3] Prune knowledge/kexts.md (remove the "Upstream archives" local download-staging section; keep versions in the load-order table)
- [X] T025 [P] [US3] Prune knowledge/opencore-efi.md (≈ 12 resolved Unknowns, ≈ 150 log lines)
- [X] T026 [US3] Run `python scripts/kb_lint.py --sizes`; fix remaining T3/T4/T5 problems; note which files still fail T1 (input to US4)

**Checkpoint**: no stale items; remaining size problems are only files that need splitting.

---

## Phase 6: User Story 4 — One-time migration: splits, handoff, no fact loss (P2)

**Goal**: Every file within budget; `HANDOFF.md` lean; no currently-true fact lost.

**Independent Test**: quickstart.md §1, §1b, §2 (`kb_lint` exit 0; 20/20 facts found; topic total ≥ 40% smaller).

- [X] T027 [US4] Split knowledge/opencore-efi.md: move per-section config key values and reasons ("Config sections") into new knowledge/config-plist.md (topic layout); keep version, EFI layout, build/validate, logging and secrets handling in opencore-efi.md; both within data-model.md Topic file.Whole file
- [X] T028 [US4] If knowledge/kexts.md still fails T1, move the ForbiddenItlwm and VoodooI2C patch notes into new knowledge/kexts-patched.md (research.md R4); otherwise skip and note why in the kexts.md log
- [X] T029 [US4] Split any other topic still failing T1 by the question it answers (research.md R4); create files from templates/note.md
- [X] T030 [US4] Move any fact that exists only in HANDOFF.md into its owning topic file (current state, audit outcomes that are still true, local-only assets description without secret values)
- [X] T031 [US4] Rewrite HANDOFF.md per contracts/handoff.md: Goal, Where we stopped, Next steps, Open decisions, Local-only assets; facts as links to topic files; within data-model.md Session handoff budget
- [X] T032 [US4] Update AGENTS.md `## Index` with config-plist.md (and any file from T028/T029); fix links in other topic files that pointed to moved sections
- [X] T033 [US4] Check every fact in specs/001-token-lean-knowledge-base/fact-checklist.md with `git grep` in knowledge/ (quickstart.md §2); restore any missing fact to its owning file

**Checkpoint**: migration complete; all budgets met.

---

## Phase 7: Polish & cross-cutting

- [X] T034 Run `python scripts/kb_lint.py --sizes`; must exit 0. Record final sizes vs baseline in specs/001-token-lean-knowledge-base/baseline.md (SC-001 ≥ 50% entry shrink, SC-002 ≥ 40% topic shrink)
- [X] T035 [P] Scan the changed files for secrets (`git diff` review for serial/MLB/ROM/UUID patterns) before commit
- [X] T036 [P] Drift test per quickstart.md §5 (add an 11th log line / a `- [x]` in `## Open`, expect exit 1, revert)
- [X] T037 Commit on `rework/efi-config` with a message describing the restructure (trailer per repo memory: `Co-Authored-By: Claude <noreply@anthropic.com>`), only when the user asks
- [ ] T038 Manual session check by the user: quickstart.md §1b ("continue from HANDOFF.md") and §3 (10 questions) in a fresh session

---

## Dependencies & execution order

```text
Phase 1 (T001–T002) → Phase 2 (T003–T005) → US1 (T006–T014)
US1 → US2 (T015–T018)   [T015 edits opencore-efi.md after T012]
US1 → US3 (T019–T026)   [each prune task after its US1 restructure task]
US2 + US3 → US4 (T027–T033)
US4 → Polish (T034–T038)
```

- Within US1, T006–T012 are independent ([P]); T013 needs their file names; T014 last.
- Within US3, T019–T025 are independent ([P]); T025 after T015 (both touch opencore-efi.md).
- US4 is sequential: splits → HANDOFF facts → HANDOFF rewrite → index → fact check.

## Parallel examples

```text
US1: T006 hardware · T007 bios · T008 compatibility · T009 acpi-ssdts · T010 usb-mapping · T011 kexts · T012 opencore-efi
US3: T019 … T025 (one per topic file)
Setup/Foundation: T002 alongside T001; T004 alongside T003
Polish: T035 alongside T036
```

## Implementation strategy

1. **MVP = Phase 1 + 2 + US1**: small `AGENTS.md` + `## Now` everywhere already cuts most
   per-question reading. Stop and try quickstart.md §3.
2. **US2**: troubleshooting home + update/handoff rules, so new work stays organized.
3. **US3 + US4**: prune and split to hit the size targets; rewrite `HANDOFF.md` lean.
4. To save tokens, one pass per topic file may do its US1 + US3 tasks together (read the
   file once), as long as each task's checkbox is ticked.
