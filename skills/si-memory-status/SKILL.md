---
name: "si-memory-status"
description: "Health check of agent auto-memory: line counts, topic files, capacity, stale entries and what to prune. Use whenever the user asks how full or healthy memory is, or runs si-memory-status."
---

# si-memory-status — Memory Health Dashboard

> **Install note (manual install, 2026-11-09).** Upstream ships this as
> `/si:memory-status`; here it is the `si-memory-status` skill, and every
> `/si:x` reference means the matching `si-x` skill. The memory-directory
> formula was corrected for Windows, and the stale-ref check below now resolves
> paths against the memory directory as well as the working directory —
> upstream only checked the cwd, so it reported almost everything as stale.

Quick overview of your project's memory state across all memory systems.

## Usage

```
si-memory-status                    # Full dashboard
si-memory-status --brief            # One-line summary
```

## What It Reports

### Step 1: Locate all memory files

```bash
CWD=$(pwd -W 2>/dev/null || pwd)                      # C:/Users/... on Git Bash
MEMORY_DIR="$HOME/.claude/projects/$(echo "$CWD" | sed 's|[:/\\]|-|g')/memory"

# Count lines in MEMORY.md
wc -l "$MEMORY_DIR/MEMORY.md" 2>/dev/null || echo "0"

# List topic files
ls "$MEMORY_DIR/"*.md 2>/dev/null | grep -v MEMORY.md

# CLAUDE.md
wc -l ./CLAUDE.md 2>/dev/null || echo "0"
wc -l ~/.claude/CLAUDE.md 2>/dev/null || echo "0"

# Rules directory
ls .claude/rules/*.md 2>/dev/null | wc -l
```

### Step 2: Analyze capacity

| Metric | Healthy | Warning | Critical |
|--------|---------|---------|----------|
| MEMORY.md lines | < 120 | 120-180 | > 180 |
| CLAUDE.md lines | < 150 | 150-200 | > 200 |
| Topic files | 0-3 | 4-6 | > 6 |
| Stale entries | 0 | 1-3 | > 3 |

Note: this project's index lines carry a link target (`[Title](file.md)`), so
the count that matters is index lines **versus** topic files — a one-line index
is healthy even at low absolute line counts, and an index line whose file is
missing is a broken pointer, not a space saving.

### Step 3: Quick stale check

For each MEMORY.md entry that references a file path, check both spellings — a
memory's link target is relative to the memory directory, while a path in prose
is usually relative to the working directory:

```bash
grep -ohE '[A-Za-z0-9_./-]+\.(ts|js|py|md|json|yaml|yml)' "$MEMORY_DIR/MEMORY.md" | while read -r f; do
  if [ -f "$f" ] || [ -f "$MEMORY_DIR/$f" ]; then :; else echo "CHECK: $f"; fi
done
```

Treat "CHECK" as a hint to look, not proof of staleness: the file may live in
another project's directory, or the memory may name an absolute path this check
cannot see.

### Step 4: Output

```
📊 Memory Status

  Auto-Memory (MEMORY.md):
    Lines:        {{n}}/200 ({{bar}}) {{emoji}}
    Topic files:  {{count}} ({{names}})
    Last updated: {{date}}

  Project Rules:
    CLAUDE.md:    {{n}} lines
    Rules:        {{count}} files in .claude/rules/
    User global:  {{n}} lines (~/.claude/CLAUDE.md)

  Health:
    Capacity:     {{healthy/warning/critical}}
    Stale refs:   {{count}} (files no longer exist)
    Duplicates:   {{count}} (entries repeated across files)

  {{if recommendations}}
  💡 Recommendations:
    - {{recommendation}}
  {{endif}}
```

### Brief mode

```
si-memory-status --brief
```

Output: `📊 Memory: {{n}}/200 lines | {{count}} rules | {{status_emoji}} {{status_word}}`

## Interpretation

- **Green (< 60%)**: Plenty of room. Auto-memory is working well.
- **Yellow (60-90%)**: Getting full. Consider running `si-memory-review` to promote or clean up.
- **Red (> 90%)**: Near capacity. Auto-memory may start dropping older entries. Run `si-memory-review` now.

## Tips

- Run `si-memory-status --brief` as a quick check anytime
- If capacity is yellow+, run `si-memory-review` to identify promotion candidates
- Stale entries waste space — delete references to files that no longer exist
- Topic files are fine — Claude creates them to keep MEMORY.md under 200 lines
