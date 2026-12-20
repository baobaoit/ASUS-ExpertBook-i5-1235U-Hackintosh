# Implementation Plan: Token-Lean Agent Knowledge Base

**Branch**: `rework/efi-config` (spec dir `001-token-lean-knowledge-base`) | **Date**: 2026-12-20 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-token-lean-knowledge-base/spec.md`

## Summary

Cut per-session token cost by shrinking the always-loaded `AGENTS.md` to a ≤ 60-line
ruleset + index, giving every topic file a fixed layout with a ≤ 25-line `## Now`
section first, capping files at 150 lines / 8 KB and logs at 10 entries, and replacing
"never rewrite history" with "prune on every edit, git is the archive". Migrate the 7
existing topic files once (split `opencore-efi.md`, move boot-log findings into
`troubleshooting.md`), keep `HANDOFF.md` as the user's session-continuation file but
rewrite it lean (session state + links to topic files, ≤ 60 lines), and add a small
stdlib Python checker so the budgets stay measurable. Details: [research.md](research.md).

## Technical Context

**Language/Version**: Markdown (knowledge files); Python 3 stdlib for the checker (3.15 installed)

**Primary Dependencies**: None (no third-party packages)

**Storage**: Plain files in git (`AGENTS.md`, `knowledge/*.md`, `templates/note.md`)

**Testing**: `python scripts/kb_lint.py` (budgets/layout) + manual checks in [quickstart.md](quickstart.md)

**Target Platform**: Agents working on this repo (opencode, Claude Code) on Windows 11

**Project Type**: Documentation / agent knowledge base (single repo)

**Performance Goals**: Entry file ≤ 2 KB; ≥ 9/10 recorded questions answered with ≤ 2 files opened

**Constraints**: Entry ≤ 60 lines; topic ≤ 150 lines / 8 KB; `## Now` ≤ 25 lines; log ≤ 10;
no secrets; no fact loss; reference manual exempt

**Scale/Scope**: 1 entry file, 1 handoff file (≤ 60 lines), ~10 topic files after migration, ~96 KB → ≤ ~58 KB

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

`.specify/memory/constitution.md` is an unfilled template, so it defines no gates.
The project's de-facto rules in the current `AGENTS.md` are used as gates instead:

| Gate (current AGENTS.md rule) | Pre-design | Post-design |
|---|---|---|
| 1. Find before write | Pass | Pass — kept in rules (lookup order) |
| 2. One topic = one flat kebab-case file | Pass | Pass — new files flat; no subfolders |
| 3. New topic from template + index row | Pass | Pass — template rewritten, index kept |
| 4. Confidence labels | Pass | Pass — compact `[V]`/`[R]`/`[?]` tags |
| 5. Date changes, never rewrite history | **Changed by spec** | Justified below |
| 6. Never commit secrets | Pass | Pass — kept verbatim in meaning |
| 7. Keep AGENTS.md short | Pass | Pass — now measured (≤ 60 lines / 2 KB) |

## Project Structure

### Documentation (this feature)

```text
specs/001-token-lean-knowledge-base/
├── plan.md              # This file
├── research.md          # Phase 0
├── data-model.md        # Phase 1
├── quickstart.md        # Phase 1
├── contracts/
│   ├── entry-file.md    # AGENTS.md format
│   ├── topic-file.md    # topic layout (= new templates/note.md)
│   ├── handoff.md       # HANDOFF.md session-continuation format
│   └── kb-lint.md       # checker CLI
├── checklists/requirements.md
└── tasks.md             # Phase 2 (/speckit-tasks)
```

### Repository files touched

```text
AGENTS.md                      # rewritten: identity + rules + index (≤ 60 lines)
HANDOFF.md                     # kept (user's session handoff), rewritten lean: state + links, ≤ 60 lines
templates/note.md              # rewritten to contracts/topic-file.md layout
scripts/kb_lint.py             # new checker
knowledge/
├── troubleshooting.md         # new: symptom → cause → fix (from boot-log findings)
├── config-plist.md            # new: split from opencore-efi.md (per-section values + why)
├── opencore-efi.md            # pruned: version, EFI layout, build/validate, logging, secrets
├── kexts.md                   # pruned (kexts-patched.md only if still > 150 lines)
├── acpi-ssdts.md              # pruned
├── compatibility.md           # pruned
├── hardware.md                # pruned
├── usb-mapping.md             # pruned
├── bios.md                    # pruned
└── opencore-reference/        # unchanged, exempt
```

**Structure Decision**: Flat `knowledge/` (≈ 10 files, below the 15-file subfolder
threshold). Migration order: checker + template first (so each migrated file can be
checked), then one topic file at a time (moving any fact found only in `HANDOFF.md`
into its owning topic), then rewrite `HANDOFF.md` with links, then `AGENTS.md` last
(index must point at final file names).

## Migration method (per topic file)

1. Read the file once; classify each block as **now**, **detail**, **decision /
   don't-retry**, **open**, **resolved**, **transient** (download staging, applied-audit
   tables), or **log**.
2. Keep now/detail/decision/open; delete resolved and transient; keep the 10 newest log
   lines condensed to one line each, plus one `Restructured to token-lean layout` entry.
3. Verify facts against on-disk `EFI/` where cheap (disk wins).
4. Run `kb_lint`; split by question if still over budget.
5. Spot-check facts against the baseline commit (quickstart §2).

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| Rule 5 "never silently rewrite history" replaced by "prune on every edit" | User requires outdated info to be deleted; logs are ~35% of topic lines | Keeping full history in files defeats the token goal; git already keeps full history |
| New script `scripts/kb_lint.py` | Budgets drift unless measured (SC-001/002/005) | Manual counting is skipped in practice; agent-specific hooks only cover one agent |
