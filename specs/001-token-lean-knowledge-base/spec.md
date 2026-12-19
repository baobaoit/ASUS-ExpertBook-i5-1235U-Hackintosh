# Feature Specification: Token-Lean Agent Knowledge Base

**Feature Branch**: `rework/efi-config` (no new branch; spec directory `specs/001-token-lean-knowledge-base`)

**Created**: 2026-12-20

**Status**: Draft

**Input**: User description: "the AGENTS.md is too big that will consume more token each session, analyze to write a suitable ruleset for this project, keep the agent knowledge growth up style so agent don't need to repeate burn token to find knowledge from scratch, it always find in agent knowledge to answer fast. The agent knowledge will be updated everytime i change, update, troubleshoot open core issues. The structur how to effective consume token, don't be a large files so token will burn a lot. If a information is to old - not suitable with current state, you will delete it in the time you change the knowledge files."

## Context (current state, measured 2026-12-20)

- The entry file (`AGENTS.md`, ~4.3 KB) is loaded into **every** session. Over a
  third of it is a long index table whose "Status" cells repeat changelog-style
  history (e.g. "ocvalidate-clean 2026-12-20; VoodooI2C patched; …").
- The real cost is in the topic files the agent then opens: 7 files totalling
  ~96 KB. The largest (`opencore-efi.md`) is 415 lines / ~27 KB, of which ~150
  lines are a dated log and many "Unknowns" are already ticked `[x]` (resolved but
  still read every time).
- Each topic file mixes three kinds of content: **current state** (what is true
  now), **history** (what was tried/changed), and **resolved to-dos**. An agent
  that needs only the current state must read all three.
- The existing rule "never silently rewrite history" conflicts with the user's
  wish to delete outdated information, so stale facts accumulate.
- A generated OpenCore reference manual (~436 KB, split per section) exists and is
  already designed to be read one section at a time.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Fast answer from existing knowledge (Priority: P1)

The user asks a question about the machine or the EFI (e.g. "what CPUID spoof are we
using and why?", "which kexts are loaded?"). The agent reads the small entry file,
follows one pointer to the one topic file that owns that subject, finds the current
answer in that file's top section, and replies — without searching the repo,
re-reading the whole knowledge base, or re-deriving facts from raw sources.

**Why this priority**: This is the main token cost the user wants to cut, and it
happens in nearly every session.

**Independent Test**: Start a fresh session, ask 10 representative questions whose
answers are already recorded; observe which files the agent opens and how much it
reads before answering.

**Acceptance Scenarios**:

1. **Given** a fresh session, **When** the user asks a question whose answer is
   recorded, **Then** the agent answers after opening at most the entry file plus one
   topic file (two for cross-topic questions), and cites the file it used.
2. **Given** a topic file, **When** the agent reads only its "current state" section,
   **Then** that section alone is enough to answer "what is the configuration now?"
   without reading history.
3. **Given** a question whose answer is not recorded, **When** the agent checks the
   owning topic file and finds nothing, **Then** it says so, researches, and records
   the verified answer in that file before finishing.

---

### User Story 2 - Knowledge updated on every change/troubleshoot (Priority: P1)

Whenever the user changes the EFI/config, updates a kext/OpenCore version, changes a
BIOS setting, or troubleshoots a boot/runtime issue with the agent, the agent updates
the owning topic file(s) in the same working session, so the next session starts from
the new truth.

**Why this priority**: Without reliable updates the knowledge base goes stale and the
agent falls back to rediscovering facts from scratch — the cost the user wants to avoid.

**Independent Test**: Make one config change and one troubleshooting session with the
agent; verify both are reflected in the right topic files (current state + one log
line) before the session ends, and that a fresh session answers from them.

**Acceptance Scenarios**:

1. **Given** the agent edits the EFI or config, **When** the work is done, **Then**
   the owning topic file's current-state section reflects the new value and a one-line
   dated log entry records what changed and how it was verified.
2. **Given** a troubleshooting session finds symptom → cause → fix, **When** the
   session ends, **Then** that triplet is recorded once in the troubleshooting topic
   (created on first use) and linked from any topic it affects.
3. **Given** a change that makes an index pointer or one-line status inaccurate,
   **When** the topic file is updated, **Then** the entry file's pointer/status is
   updated in the same change.

---

### User Story 3 - Outdated information is removed, not accumulated (Priority: P2)

When the agent updates a topic file, it removes content that no longer matches the
current state: superseded values, resolved to-dos, and old log detail beyond the
retention window — instead of appending forever.

**Why this priority**: Pruning is what keeps files small over time; without it the
token savings from Story 1 erode within weeks.

**Independent Test**: Take a topic file with a superseded value and resolved
Unknowns; perform an unrelated update to it; verify the superseded value and resolved
items are gone and the file is within its size budget.

**Acceptance Scenarios**:

1. **Given** a fact that was replaced (e.g. CPUID switched from one spoof to another),
   **When** the file is next edited, **Then** only the current value remains in the
   current-state section; the old value survives at most as a one-line reason in the
   log/decisions ("switched from X because Y").
2. **Given** an Unknown that has been resolved, **When** the file is next edited,
   **Then** the item is removed from Unknowns and its answer lives in the
   current-state section.
3. **Given** a log longer than the retention limit, **When** the file is edited,
   **Then** the oldest entries are removed (git history remains the full archive).

---

### User Story 4 - One-time migration of the existing knowledge base (Priority: P2)

The existing entry file and 7 topic files are restructured once to the new rules, so
the savings apply immediately rather than only to future edits.

**Why this priority**: The current files already exceed any reasonable budget; the
rules alone would take many sessions to shrink them.

**Independent Test**: After migration, measure entry-file size and each topic file's
size, and verify that no currently-true verified fact was lost (spot-check against
the pre-migration version).

**Acceptance Scenarios**:

1. **Given** the pre-migration files, **When** migration is done, **Then** every
   currently-true fact with its confidence label is still findable, and every removed
   item is either superseded, resolved, or log detail older than the retention limit.
2. **Given** a topic file that is still over budget after pruning, **When** migrating,
   **Then** it is split into smaller topic files by sub-area, each with its own pointer.

---

### Edge Cases

- **Conflicting facts**: a topic file says X, but the actual EFI/config on disk says Y
  → the on-disk artifact wins; the agent corrects the knowledge file in the same
  session and notes the correction in the log.
- **Unverified change**: the config was changed but not yet booted → the current-state
  entry is marked "set, not yet booted/tested", not "Verified".
- **Cross-topic change** (e.g. a kext change that needs an SSDT and a BIOS setting) →
  each owning file gets its own short update; facts are not duplicated, files link.
- **Failed experiment** worth remembering (so it is not retried) → kept as a one-line
  "tried X, failed because Y" in a "Don't retry" / decisions list, exempt from log
  expiry while still relevant.
- **Secrets**: an update would involve SMBIOS serial/MLB/ROM/UUID, keys or passwords →
  never written; the existing secrets rule is preserved unchanged.
- **Large reference material** (OpenCore manual, long logs, raw dumps) → not loaded
  whole; only the needed section is read, and only conclusions are copied into topic
  files.
- **User asks for history** older than the retention window → the agent uses version
  control history, not the knowledge files.

## Requirements *(mandatory)*

### Functional Requirements

**Entry file (always loaded)**

- **FR-001**: The entry file MUST contain only: machine identity (1–2 lines), the
  ruleset, and a pointer index (one short line per topic: file + what question it
  answers). It MUST NOT contain changelog-style status, dates per change, or details
  that belong in topic files.
- **FR-002**: The entry file MUST stay within **60 lines and ~2 KB**.
- **FR-003**: The entry file MUST state the lookup order: entry index → owning topic
  file's current-state section → that file's details → reference manual section →
  external sources (only if still unanswered).

**Topic files (loaded on demand)**

- **FR-004**: Each topic file MUST start with a **current-state section** that answers
  "what is true now" in ≤ 25 lines, so most questions are answered by reading only the
  top of the file.
- **FR-005**: Each topic file MUST stay within **150 lines and ~8 KB**. When a file
  would exceed this, it MUST be split into narrower topic files, each added to the
  index.
- **FR-006**: Each fact MUST keep its confidence label (Verified / Reported / Unknown)
  with "how + date" for Verified and a source for Reported, as today.
- **FR-007**: Each fact MUST live in exactly one owning file; other files link to it
  instead of repeating it.
- **FR-008**: The "Unknowns" list MUST contain only open items; resolved items MUST be
  removed and their answer moved into current state.
- **FR-009**: The log section MUST keep at most the **10 most recent entries**, each one
  line (`YYYY-MM-DD — what changed / how verified`). Older entries MUST be deleted at
  the next edit.
- **FR-010**: Lessons that prevent repeated mistakes ("tried X, failed because Y")
  MUST be kept in a short decisions/don't-retry list, exempt from log expiry, and
  removed only when no longer relevant to the current setup.

**Update discipline**

- **FR-011**: Whenever the agent changes the EFI, config, kexts, SSDTs, BIOS guidance,
  or completes a troubleshooting step, it MUST update the owning topic file(s) — and
  the entry index if a pointer changed — before the task is reported done.
- **FR-012**: On every edit of a topic file, the agent MUST remove information that no
  longer matches the current state (superseded values, resolved Unknowns, expired log
  entries). Version control is the archive; the old "never rewrite history" rule MUST
  be replaced by this rule.
- **FR-013**: Troubleshooting results MUST be recorded as symptom → cause → fix (with
  status: fixed / workaround / open) in a dedicated troubleshooting topic, created on
  first use.
- **FR-014**: When knowledge and on-disk artifacts disagree, the agent MUST treat the
  on-disk artifact as truth and correct the knowledge file.

**Reading discipline**

- **FR-015**: The agent MUST NOT read the whole knowledge directory or the whole
  reference manual to answer a question; it MUST open only the file(s) the index
  points to, and only the needed manual section.
- **FR-016**: The agent MUST NOT re-research a fact already recorded as Verified unless
  the user asks, the on-disk state changed, or the fact is contradicted.

**Preserved rules**

- **FR-017**: The existing secrets rule (no SMBIOS serial/MLB/ROM/UUID, recovery keys,
  passwords, machine serials) MUST be kept verbatim in meaning.
- **FR-018**: The existing structure rules (one topic = one flat kebab-case file, find
  before write, note template for new topics) MUST be kept, with the template updated
  to the new section layout and size budget.
- **FR-019**: The existing exclusion (user's automation-built EFI outputs are never
  used as reference) MUST remain discoverable from the ruleset or the compatibility
  topic.

**Session handoff**

- **FR-022**: `HANDOFF.md` MUST be kept as the user's session-to-session continuation
  file. It MUST hold only session state (goal, where work stopped, last boot result,
  next steps, open decisions, local-only assets), MUST link to topic files for facts
  instead of copying them, MUST stay within 60 lines / ~3 KB, and MUST be rewritten (not
  appended) when the user asks for a handoff (typically before switching sessions),
  after the topic files are up to date.
- **FR-023**: When the user continues a session, the agent MUST be able to resume from
  `AGENTS.md` + `HANDOFF.md` (+ linked topics as needed) without searching the repo.

**Migration**

- **FR-020**: The existing entry file and all 7 topic files MUST be migrated once to
  the new layout and budgets, without losing any currently-true verified or reported
  fact.
- **FR-021**: The generated OpenCore reference manual MUST be exempt from size budgets
  (it is read per section) but MUST be marked in the index as "read one section only".

### Key Entities

- **Entry file**: The always-loaded map. Attributes: machine identity, ruleset,
  pointer index. Budget: ≤ 60 lines / ~2 KB.
- **Topic file**: One subject (e.g. BIOS, kexts, ACPI, USB, EFI config,
  troubleshooting). Sections: current state, details, decisions/don't-retry, Unknowns
  (open only), log (≤ 10 lines). Budget: ≤ 150 lines / ~8 KB.
- **Index pointer**: One line in the entry file: file + the questions it answers.
  No dates or status history.
- **Log entry**: One dated line of what changed and how verified; expires after 10
  newer entries.
- **Troubleshooting record**: symptom → cause → fix + status, linked from affected
  topics.
- **Session handoff (`HANDOFF.md`)**: The user's continuation file between sessions.
  Session state + links only; ≤ 60 lines; rewritten when the user asks for a handoff.
- **Reference section**: A generated per-section manual file, read individually,
  never summarized wholesale into topic files.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The always-loaded entry file shrinks by **at least 50%** (from ~4.3 KB to
  ≤ 2 KB) and stays under budget after 10 later knowledge updates.
- **SC-002**: Total size of the topic files (excluding the reference manual) drops by
  **at least 40%** after migration (from ~96 KB), with no topic file over 150 lines.
- **SC-003**: In a fresh session, **9 of 10** questions whose answers are recorded are
  answered after opening at most two knowledge files (entry + one topic).
- **SC-004**: **100%** of EFI/config changes and troubleshooting sessions done with the
  agent result in a knowledge update in the same session (checked over the next 10
  change sessions).
- **SC-005**: After migration and after any later edit, **0** resolved items remain in
  any Unknowns list and **0** log sections exceed 10 entries.
- **SC-006**: A spot-check of 20 currently-true facts from the pre-migration files finds
  **all 20** still present (in the owning file) after migration.

## Assumptions

- "Too big" means token cost per session; the target is the always-loaded entry file
  plus the topic files an agent typically opens, not the on-demand reference manual.
- Size budgets (60 lines entry / 150 lines topic / 10 log entries / 25-line current
  state) are reasonable defaults chosen for this project's size; they can be tuned
  later in the ruleset.
- Version control history is an acceptable archive for deleted/old information, so
  deleting from the knowledge files does not lose anything permanently.
- The ruleset is for any coding agent used on this repo (the project is set up for
  more than one); the entry file remains `AGENTS.md`, and no agent-specific duplicate
  entry file is required unless an agent cannot read `AGENTS.md`.
- "Every time I change/update/troubleshoot" applies to work done with the agent; changes
  the user makes alone are picked up when the agent next sees a disagreement between
  knowledge and on-disk state (FR-014) or when the user reports them.
- The planned `install-log.md` topic is folded into troubleshooting/EFI topics unless it
  is needed separately; a new topic file is created only when work starts on it.
- The existing project constitution is an unfilled template and imposes no additional
  constraints.
