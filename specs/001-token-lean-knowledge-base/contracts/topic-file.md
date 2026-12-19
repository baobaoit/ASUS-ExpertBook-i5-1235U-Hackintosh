# Contract: topic file `knowledge/<kebab-name>.md`

Budget: ≤ 150 lines, ≤ 8192 bytes. Exempt: `knowledge/opencore-reference/**`.
This layout becomes the new `templates/note.md`.

```markdown
# <Topic>

Updated: YYYY-MM-DD · Status: <one short phrase>

## Now
<≤ 25 lines: what is true now. Every fact tagged [V date how] | [R source] | [?]>

## Details
<tables / values / procedures needed beyond "Now". Link other topics instead of copying.>

## Decisions
- X → Y because Z (date)
- Don't retry: X — failed because Y (date)

## Open
- [ ] <open unknown only — delete when resolved, put the answer in Now/Details>

## Log
- YYYY-MM-DD — what changed / how verified   <!-- newest first, max 10 -->
```

## Rules checked by the linter

- Headings `## Now`, `## Details`, `## Decisions`, `## Open`, `## Log` present, in order.
  (`## Details` / `## Decisions` may be empty but present.)
- `## Now` body ≤ 25 non-blank lines.
- `## Open` contains no `- [x]` lines.
- `## Log` ≤ 10 lines starting with `- YYYY-MM-DD`.
- File linked from the `AGENTS.md` index.

## Rules the agent applies (not machine-checked)

- Prune on every edit (superseded values, stale details).
- One owner per fact.
- On-disk `EFI/` state wins over the file.
- No secrets.
