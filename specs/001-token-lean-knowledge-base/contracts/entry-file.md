# Contract: `AGENTS.md` (always loaded)

Budget: ≤ 60 lines, ≤ 2048 bytes. Checked by `scripts/kb_lint.py`.

## Required parts, in order

1. `# AGENTS.md` + 1–2 lines machine identity and goal.
2. `## Rules` — short imperative lines covering:
   - **Handoff**: "continue from HANDOFF.md" → read it first. "Write a handoff" →
     update topic files, then rewrite `HANDOFF.md` per [handoff.md](handoff.md).
   - **Lookup**: index → topic `## Now` → topic `## Details` → one `opencore-reference`
     section → outside sources. Don't re-research facts tagged `[V]`.
   - **Update**: after any EFI/config/kext/SSDT/BIOS change or troubleshooting step,
     update the owning topic (+ index line if needed) before reporting done; run
     `python scripts/kb_lint.py`.
   - **Prune on every edit**: delete superseded values, resolved `## Open` items, log
     entries past 10. Git is the archive.
   - **Disk wins**: if knowledge disagrees with files in `EFI/`, fix the knowledge.
   - **Budgets**: entry 60 lines; topic 150 lines / 8 KB, `## Now` ≤ 25; split when over.
   - **One owner per fact**; link instead of copying. New topic → copy `templates/note.md`.
   - **Labels**: `[V date how]`, `[R source]`, `[?]`.
   - **Secrets**: never write SMBIOS serial/MLB/ROM/UUID, recovery keys, passwords,
     machine serials.
   - **Never use as reference**: `baobaoit` repo, `USB.OC.EFI-BACKUP` (user's automation output).
3. `## Index` — one line per topic file: `[file](knowledge/file.md) — what it answers`.
   The `opencore-reference/README.md` line says "read one section only".

## Forbidden

Dates per change, status history, values or details that belong in a topic file,
duplicated rules from `templates/note.md`.
