# Quickstart: validate the token-lean knowledge base

Run from the repo root. Contracts: [entry-file](contracts/entry-file.md),
[topic-file](contracts/topic-file.md), [kb-lint](contracts/kb-lint.md).

## 0. Baseline (before migration)

```text
git rev-parse HEAD   > specs/001-token-lean-knowledge-base/baseline.txt
wc -c AGENTS.md HANDOFF.md knowledge/*.md
```

Expected: AGENTS.md ≈ 4.3 KB; topic files ≈ 96 KB total; HANDOFF.md ≈ 7.4 KB.

## 1. Budgets hold (SC-001, SC-002, SC-005)

```text
python scripts/kb_lint.py --sizes
```

Expected: exit 0; `AGENTS.md` ≤ 2048 bytes; no topic file > 150 lines; topic total
≤ ~58 KB (≥ 40% smaller); `HANDOFF.md` ≤ 60 lines / 3 KB.

## 1b. Handoff still works

New session; say only "continue from HANDOFF.md". Expected: the agent states where
work stopped and the next step after reading `AGENTS.md` + `HANDOFF.md` (+ at most one
linked topic), and every config value it quotes comes from a linked topic file, not
from `HANDOFF.md` itself.

## 2. No fact lost (SC-006)

Pick 20 currently-true facts from the baseline commit (e.g. CPUID data/mask, SMBIOS
model, `csr-active-config`, `HaltLevel=0`, kext count and last kext, SSDT list,
BIOS Secure Boot/VT-d/HT, panel ID, USB port plan, XOSI reason). For each:

```text
git grep -n "<fact keyword>" -- knowledge/
```

Expected: 20/20 found in the owning topic file listed in the `AGENTS.md` index.

## 3. Fast lookup (SC-003)

New agent session. Ask 10 recorded questions (e.g. "Which CPUID spoof and why?",
"What is HaltLevel and why?", "Which BIOS settings are off?", "Why is SSDT-XOSI needed?",
"What's the next step?"). Watch which files the agent opens.

Expected: ≥ 9/10 answered after opening `AGENTS.md` + ≤ 1 topic file, with the file cited.

## 4. Update + prune on change (SC-004, US2, US3)

Ask the agent to make one small config change (or record one troubleshooting result).

Expected, in the same session: owning topic `## Now` shows the new value; one new
`## Log` line; superseded value gone; `## Log` still ≤ 10; then ask "write a handoff" → `HANDOFF.md` is
rewritten (not appended) with links and the new next step; `kb_lint` exit 0.

## 5. Linter catches drift

Temporarily add 11 log lines or a `- [x]` under `## Open` in a topic; run the linter.
Expected: exit 1 with T5/T4 line. Revert.
