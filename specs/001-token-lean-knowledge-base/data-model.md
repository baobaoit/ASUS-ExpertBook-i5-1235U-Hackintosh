# Data Model: Token-Lean Agent Knowledge Base

The "data" is markdown files. Formats are fixed in [contracts/](contracts/).

## Entry file — `AGENTS.md`

| Field | Rule |
|---|---|
| Machine line | 1–2 lines: model, CPU, goal |
| Rules | ≤ ~15 short lines (lookup order, update, prune, budgets, labels, secrets, exclusions) |
| Index | one line per topic: `file — questions it answers`; no dates, no status history |
| Budget | ≤ 60 lines, ≤ 2048 bytes |

Relationships: points to every topic file; every topic file must be pointed to once.

## Topic file — `knowledge/<kebab-name>.md`

| Section | Content | Limit |
|---|---|---|
| `# Title` + meta line | `Updated: YYYY-MM-DD · Status: …` | 2 lines |
| `## Now` | current true state, labelled facts | ≤ 25 lines |
| `## Details` | tables, values, reasons, procedures | rest of budget |
| `## Decisions` | `X → Y because Z`; `Don't retry: X — failed because Y` | kept while relevant |
| `## Open` | open unknowns only, `- [ ] …` | no `[x]` items |
| `## Log` | `- YYYY-MM-DD — what changed / how verified` | ≤ 10 entries, newest first |
| Whole file | | ≤ 150 lines, ≤ 8192 bytes |

Validation: confidence tag on every fact in `## Now`/`## Details` (`[V date how]`,
`[R source]`, `[?]`); each fact owned by exactly one file (others link).

### State transitions of a fact

```text
[?] (in ## Open) ──verify──▶ [V date how] in ## Now/Details  (Open item deleted)
[R source] ──test on machine──▶ [V date how]
[V] value X ──changed to Y──▶ [V] Y; optional "X → Y because Z" in ## Decisions
Decision no longer relevant to current setup ──▶ deleted (git keeps it)
```

### Log entry lifecycle

`added on change (newest first)` → `deleted when it becomes the 11th entry`.

## Troubleshooting record — `knowledge/troubleshooting.md`

One row/bullet per issue: `symptom → cause → fix · status (fixed|workaround|open) · date`.
Fixed issues older than the 10 most recent may be deleted unless they are a
don't-retry lesson. Affected topic files link to the record instead of copying it.

## Session handoff — `HANDOFF.md` (repo root, user's continuation file)

Read when the user says "continue from HANDOFF.md"; rewritten (not appended) when
the user asks for a handoff. ≤ 60 lines / ~3 KB. Sections: Goal,
Where we stopped, Next steps, Open decisions, Local-only assets. Facts are links to
their owning topic file, never copies. Format: [contracts/handoff.md](contracts/handoff.md).

## Reference section — `knowledge/opencore-reference/*.md`

Generated, read one section at a time, exempt from budgets and from the topic layout.
Never copied wholesale into topic files.

## Target file set after migration

| File | Source |
|---|---|
| `AGENTS.md` | rewritten |
| `HANDOFF.md` | kept, rewritten lean (session state + links) |
| `knowledge/hardware.md`, `bios.md`, `compatibility.md`, `acpi-ssdts.md`, `usb-mapping.md` | pruned |
| `knowledge/kexts.md` (+ `kexts-patched.md` only if needed) | pruned |
| `knowledge/opencore-efi.md` | pruned (layout, build/validate, logging, secrets) |
| `knowledge/config-plist.md` | new, split from `opencore-efi.md` |
| `knowledge/troubleshooting.md` | new, from boot-log findings + don't-retry items |
| `templates/note.md` | rewritten to the new layout |
| `scripts/kb_lint.py` | new checker |
