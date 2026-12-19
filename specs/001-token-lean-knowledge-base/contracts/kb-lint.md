# Contract: `scripts/kb_lint.py`

Read-only checker for the knowledge base budgets. Python 3 stdlib only.

## Invocation

```text
python scripts/kb_lint.py [--root <repo root>]   # default: repo root = script's parent dir
```

## Checks

| Id | Target | Rule |
|---|---|---|
| E1 | `AGENTS.md` | ≤ 60 lines and ≤ 2048 bytes |
| E2 | `AGENTS.md` | every `knowledge/*.md` link resolves to an existing file |
| T1 | each `knowledge/*.md` (top level only) | ≤ 150 lines and ≤ 8192 bytes |
| T2 | each topic | headings Now, Details, Decisions, Open, Log present in order |
| T3 | each topic | `## Now` ≤ 25 non-blank lines |
| T4 | each topic | no `- [x]` under `## Open` |
| T5 | each topic | `## Log` ≤ 10 dated entries |
| T6 | each topic | linked from `AGENTS.md` index |
| H1 | `HANDOFF.md` | ≤ 60 lines and ≤ 3072 bytes (skipped with a note if the file is absent) |
| H2 | `HANDOFF.md` | headings Goal, Where we stopped, Next steps, Open decisions present |

`knowledge/opencore-reference/` is skipped.

## Output

One line per violation: `<file>: <id> <message>` (e.g. `knowledge/kexts.md: T1 212 lines > 150`),
then a summary line `kb_lint: N files, M problems`. Plus a size table
(`file  lines  bytes`) when run with `--sizes`.

## Exit codes

`0` no problems · `1` one or more problems · `2` usage error / missing `AGENTS.md`.
