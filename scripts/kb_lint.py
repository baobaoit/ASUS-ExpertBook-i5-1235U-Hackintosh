#!/usr/bin/env python3
"""Read-only budget/layout checker for the agent knowledge base.

Contract: specs/001-token-lean-knowledge-base/contracts/kb-lint.md
Usage:    python scripts/kb_lint.py [--root DIR] [--sizes]
Exit:     0 = no problems, 1 = problems found, 2 = usage error / AGENTS.md missing
"""
import argparse
import re
import sys
from pathlib import Path

ENTRY_MAX_LINES, ENTRY_MAX_BYTES = 60, 2048
TOPIC_MAX_LINES, TOPIC_MAX_BYTES = 150, 8192
NOW_MAX_LINES, LOG_MAX_ENTRIES = 25, 10
HANDOFF_MAX_LINES, HANDOFF_MAX_BYTES = 60, 3072
TOPIC_SECTIONS = ["Now", "Details", "Decisions", "Open", "Log"]
HANDOFF_SECTIONS = ["Goal", "Where we stopped", "Next steps", "Open decisions"]
DATED = re.compile(r"^- \d{4}-\d{2}-\d{2}\b")
DONE = re.compile(r"^\s*- \[[xX]\]")


def sections(text):
    """Map each level-2 heading to its body lines, ignoring fenced code."""
    out, order, cur, fenced = {}, [], None, False
    for line in text.splitlines():
        if line.lstrip().startswith("```"):
            fenced = not fenced
        if not fenced and line.startswith("## "):
            cur = line[3:].strip()
            order.append(cur)
            out[cur] = []
        elif cur is not None:
            out[cur].append(line)
    return order, out


def size(path):
    data = path.read_bytes()
    return data.decode("utf-8", "replace").count("\n") + (0 if data.endswith(b"\n") or not data else 1), len(data)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    ap.add_argument("--sizes", action="store_true", help="print a size table")
    args = ap.parse_args()

    root = args.root
    entry = root / "AGENTS.md"
    if not entry.is_file():
        print(f"kb_lint: {entry} not found", file=sys.stderr)
        return 2

    problems, rows = [], []

    def bad(rel, check, msg):
        problems.append(f"{rel}: {check} {msg}")

    # Entry file
    lines, nbytes = size(entry)
    rows.append(("AGENTS.md", lines, nbytes))
    if lines > ENTRY_MAX_LINES:
        bad("AGENTS.md", "E1", f"{lines} lines > {ENTRY_MAX_LINES}")
    if nbytes > ENTRY_MAX_BYTES:
        bad("AGENTS.md", "E1", f"{nbytes} bytes > {ENTRY_MAX_BYTES}")
    entry_text = entry.read_text(encoding="utf-8")
    for link in re.findall(r"\]\((knowledge/[^)#\s]+)", entry_text):
        if not (root / link).is_file():
            bad("AGENTS.md", "E2", f"broken link {link}")

    # Topic files (top level only; knowledge/opencore-reference/ is exempt)
    for path in sorted((root / "knowledge").glob("*.md")):
        rel = f"knowledge/{path.name}"
        lines, nbytes = size(path)
        rows.append((rel, lines, nbytes))
        if lines > TOPIC_MAX_LINES:
            bad(rel, "T1", f"{lines} lines > {TOPIC_MAX_LINES}")
        if nbytes > TOPIC_MAX_BYTES:
            bad(rel, "T1", f"{nbytes} bytes > {TOPIC_MAX_BYTES}")
        order, body = sections(path.read_text(encoding="utf-8"))
        if order != TOPIC_SECTIONS:
            bad(rel, "T2", f"sections {order} != {TOPIC_SECTIONS}")
        now = [l for l in body.get("Now", []) if l.strip()]
        if len(now) > NOW_MAX_LINES:
            bad(rel, "T3", f"## Now has {len(now)} lines > {NOW_MAX_LINES}")
        done = [l for l in body.get("Open", []) if DONE.match(l)]
        if done:
            bad(rel, "T4", f"{len(done)} resolved [x] item(s) under ## Open")
        logs = [l for l in body.get("Log", []) if DATED.match(l)]
        if len(logs) > LOG_MAX_ENTRIES:
            bad(rel, "T5", f"## Log has {len(logs)} entries > {LOG_MAX_ENTRIES}")
        if f"(knowledge/{path.name}" not in entry_text:
            bad(rel, "T6", "not linked from the AGENTS.md index")

    # Session handoff
    handoff = root / "HANDOFF.md"
    if handoff.is_file():
        lines, nbytes = size(handoff)
        rows.append(("HANDOFF.md", lines, nbytes))
        if lines > HANDOFF_MAX_LINES:
            bad("HANDOFF.md", "H1", f"{lines} lines > {HANDOFF_MAX_LINES}")
        if nbytes > HANDOFF_MAX_BYTES:
            bad("HANDOFF.md", "H1", f"{nbytes} bytes > {HANDOFF_MAX_BYTES}")
        order, _ = sections(handoff.read_text(encoding="utf-8"))
        missing = [s for s in HANDOFF_SECTIONS if s not in order]
        if missing:
            bad("HANDOFF.md", "H2", f"missing sections {missing}")
    else:
        print("kb_lint: note: HANDOFF.md absent, H1/H2 skipped")

    if args.sizes:
        width = max(len(r[0]) for r in rows)
        print(f"{'file':<{width}}  lines  bytes")
        for name, l, b in rows:
            print(f"{name:<{width}}  {l:>5}  {b:>5}")
        topic = [r for r in rows if r[0].startswith("knowledge/")]
        print(f"{'topic total':<{width}}  {sum(r[1] for r in topic):>5}  {sum(r[2] for r in topic):>5}")

    for p in problems:
        print(p)
    print(f"kb_lint: {len(rows)} files, {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
