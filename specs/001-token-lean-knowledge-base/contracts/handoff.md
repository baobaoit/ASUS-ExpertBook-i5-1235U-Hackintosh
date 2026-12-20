# Contract: `HANDOFF.md` (session-to-session continuation)

The user's file for continuing work in a new session. Kept at the repo root.
Budget: ≤ 60 lines, ≤ 3072 bytes. Checked by `scripts/kb_lint.py` (H1, H2).

## Layout

```markdown
# Handoff — <short project name>

Date: YYYY-MM-DD · Branch: `<branch>` · Pushed: yes/no

## Goal
<1–2 lines>

## Where we stopped
<what was done this session, last real boot result, what changed since that boot;
 facts as links, e.g. "CPUID: see [config-plist](knowledge/config-plist.md#kernel)">

## Next steps
1. <ordered, concrete>

## Open decisions
- <question for the user, with link to the topic that holds the options>

## Local-only assets
- <files kept out of git, e.g. real-SMBIOS config (skip-worktree)> — no secret values
```

## Rules

- **Written on request**: when the user asks for a handoff (usually before switching
  sessions). New session: the user says "continue from HANDOFF.md".
- **Rewrite, don't append**: the agent replaces the content so it describes the
  latest state only. Older session detail lives in topic
  `## Log` sections and git.
- **Link, don't copy**: values owned by a topic file (CPUID data, kext list, SSDT list,
  BIOS settings, audit results) appear only as links.
- **Update order**: topic files first, then `HANDOFF.md`, then run `kb_lint`.
- No secrets; same rule as `AGENTS.md`.
- Not loaded automatically; `AGENTS.md` says "continuing a session? read `HANDOFF.md` first".
