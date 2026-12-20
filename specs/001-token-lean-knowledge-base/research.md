# Research: Token-Lean Agent Knowledge Base

All Technical Context items were resolvable from the repo; no open NEEDS CLARIFICATION.
Measurements taken 2026-12-20 on branch `rework/efi-config`.

## R1 — What is actually loaded each session

- **Decision**: Treat `AGENTS.md` as the only always-loaded file and do not add a
  second agent-specific entry file (`CLAUDE.md`).
- **Rationale**: Both agents used on this repo (opencode, per `.specify/init-options.json`,
  and Claude Code) load `AGENTS.md` at session start. A second entry file would
  double the always-loaded cost and could drift.
- **Alternatives considered**: `CLAUDE.md` that imports `AGENTS.md`. Rejected because
  it is not needed today; add it only if an agent stops reading `AGENTS.md` (spec assumption).

## R2 — Where the tokens go

| File | Lines | Bytes | Log lines | Note |
|---|---|---|---|---|
| AGENTS.md | ~70 | 4.3 KB | — | index "Status" cells are a changelog |
| HANDOFF.md | ~100 | 7.4 KB | — | repeats current state that is also in topic files |
| opencore-efi.md | 415 | 26.6 KB | ~150 | ~12 resolved `[x]` Unknowns |
| kexts.md | 264 | 19.0 KB | ~33 | "Upstream archives" = local download staging |
| acpi-ssdts.md | 188 | 14.9 KB | ~85 | |
| compatibility.md | 188 | 12.2 KB | ~84 | |
| hardware.md | 130 | 12.4 KB | ~62 | |
| usb-mapping.md | 102 | 6.0 KB | ~20 | |
| bios.md | 75 | 4.6 KB | ~24 | |

- **Decision**: The biggest savings come from (1) cutting logs to 10 lines, (2) removing
  resolved Unknowns, (3) removing transient content (download staging, applied-audit
  tables), and (4) splitting `opencore-efi.md`. Shrinking `AGENTS.md` matters because it
  is paid every session, but it is the smaller absolute win.
- **Rationale**: ~470 of ~1,360 topic-file lines are log entries; logs are almost never
  needed to answer "what is true now".

## R3 — `HANDOFF.md`

- **Decision**: Keep `HANDOFF.md` at the repo root as the user's **session-to-session
  continuation file** (user, 2026-12-20). Make it lean: ≤ 60 lines / ~3 KB, holding only
  session state: goal (1–2 lines), where we stopped, last real boot result, what changed
  since that boot, next steps, open decisions, local-only assets. Machine facts and config
  values are **linked** to their owning topic file, not copied. The agent rewrites it
  (not appends) at the end of each working session, so it always describes the latest
  session only.
- **Rationale**: The user relies on it to start a new session. Today it is 7.4 KB and
  repeats facts owned by topic files (CPUID values, audit table, kext counts), which goes
  stale and doubles reading cost. Pointers keep it short and keep one owner per fact (FR-007).
- **Alternatives considered**: Delete it and move content to `knowledge/status.md`:
  rejected by the user (it is their workflow). Keep it as is: rejected (duplication,
  grows each session). Fold into `AGENTS.md`: rejected (breaks the 2 KB budget).

## R4 — Splitting oversize files

- **Decision**:
  - `opencore-efi.md` → `opencore-efi.md` (version, EFI layout, build/validate
    procedure, logging, secrets handling) + `config-plist.md` (per-section key values
    and the reason for each non-default).
  - "Boot log findings" → new `troubleshooting.md` (symptom → cause → fix).
  - `kexts.md`: prune first (drop download staging, condense the Wi-Fi/touchpad patch
    notes). Split out `kexts-patched.md` (ForbiddenItlwm + VoodooI2C patch) **only if**
    still over 150 lines after pruning.
  - Other files: prune only; split only if still over budget.
- **Rationale**: Split by the question an agent asks ("what's in the EFI / how to
  validate" vs "what is key X set to and why"), so one lookup opens one file.
- **Alternatives considered**: Subfolders per area. Rejected: the existing rule says flat
  until ~15+ files; after migration there are ~10.

## R5 — Topic file layout

- **Decision**: Fixed section order: title + one meta line → `## Now` (≤ 25 lines) →
  `## Details` → `## Decisions` (incl. don't-retry) → `## Open` → `## Log` (≤ 10 one-liners).
- **Rationale**: Putting current state first lets an agent stop reading after ~30 lines
  for most questions (FR-004). Short fixed headings make the linter simple.
- **Alternatives considered**: Keep `Summary / Details / Unknowns / log`. Rejected: no
  place for don't-retry lessons, and "Summary" was used for prose rather than state.

## R6 — Compact confidence labels

- **Decision**: Inline tags: `[V <date> <how>]`, `[R <link or source>]`, `[?]` (also
  listed under `## Open`). Legend lives once in `AGENTS.md`.
- **Rationale**: Keeps FR-006 (every fact labelled) at a fraction of the current wording.

## R7 — Deleting outdated information vs. "never rewrite history"

- **Decision**: Replace rule 5 with "prune on every edit; git is the archive". Superseded
  facts leave at most one line in `## Decisions` ("X → Y because Z") when the reason still
  matters.
- **Rationale**: User explicitly asked for deletion; git keeps everything recoverable.

## R8 — Making the budgets checkable

- **Decision**: A small stdlib-only Python checker `scripts/kb_lint.py` (contract in
  [contracts/kb-lint.md](contracts/kb-lint.md)). The agent runs it after editing knowledge.
- **Rationale**: Budgets that are not measured drift. Python is already required by
  Spec Kit here (3.15 installed). No dependencies, read-only, exit code 0/1.
- **Alternatives considered**: Agent-specific hooks (e.g. a Claude Code Stop hook) to
  force updates. Rejected for now: agent-specific, and the rule + linter cover both agents.
  Can be added later.

## R9 — Where the detailed ruleset lives

- **Decision**: `AGENTS.md` holds the short rules (≤ ~15 lines). The full topic-file format
  lives in `templates/note.md`, which agents open only when creating or restructuring a
  topic file.
- **Rationale**: Rules needed every session stay always-loaded; formatting detail is paid
  for only when writing.
