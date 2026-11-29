---
name: "si-memory-review"
description: "Review what the agent has learned in auto-memory: what to promote to permanent rules, stale entries to prune, duplicates to merge. Use whenever the user runs si-memory-review or asks what you learned or what to keep."
---

# si-memory-review — Analyze Auto-Memory

> **Install note (manual install, 2026-11-09).** Upstream ships this as the
> `/si:memory-review` slash command of the `si` plugin; here it is the
> `si-memory-review` skill, and every `/si:x` reference means the matching
> `si-x` skill. The memory-directory formula in Step 1 was corrected for
> Windows. This review is **read-only**: it reports, and only `si-promote` or
> `si-remember` change files, each with the user's confirmation.

Performs a comprehensive audit of Claude Code's auto-memory and produces actionable recommendations.

## Usage

```
si-memory-review                    # Full review
si-memory-review --quick            # Summary only (counts + top 3 candidates)
si-memory-review --stale            # Focus on stale/outdated entries
si-memory-review --candidates       # Show only promotion candidates
```

## What It Does

### Step 1: Locate memory directory

Claude Code sanitizes the working directory into the project slug by replacing
each `:`, `\` and `/` with `-` (so `C:\Users\Administrator` →
`C--Users-Administrator`, and `/home/me/proj` → `-home-me-proj`):

```bash
CWD=$(pwd -W 2>/dev/null || pwd)                      # C:/Users/... on Git Bash
MEMORY_DIR="$HOME/.claude/projects/$(echo "$CWD" | sed 's|[:/\\]|-|g')/memory"
ls -la "$MEMORY_DIR"/
```

If that misses, list the candidates and pick the one whose path segments match
the current directory rather than guessing:

```bash
ls -d "$HOME/.claude/projects/"*memory 2>/dev/null
```

If memory directory doesn't exist, report that auto-memory may be disabled. Suggest checking with `/memory`.

### Step 2: Read and analyze MEMORY.md

Read the full `MEMORY.md` file. Count lines and check against the 200-line startup limit.

Analyze each entry for:

1. **Recurrence indicators**
   - Same concept appears multiple times (different wording)
   - References to "again" or "still" or "keeps happening"
   - Similar entries across topic files

2. **Staleness indicators**
   - References files that no longer exist (`find` to verify)
   - Mentions outdated tools, versions, or commands
   - Contradicts current CLAUDE.md rules

3. **Consolidation opportunities**
   - Multiple entries about the same topic (e.g., three lines about testing)
   - Entries that could merge into one concise rule

4. **Promotion candidates** — entries that meet ALL criteria:
   - Appeared in 2+ sessions (check wording patterns)
   - Not project-specific trivia (broadly useful)
   - Actionable (can be written as a concrete rule)
   - Not already in CLAUDE.md or `.claude/rules/`

**Index-vs-content integrity.** In this layout `MEMORY.md` is a one-line index
and each memory is a separate file. So the most valuable checks here are
structural: an index line whose file is gone (broken recall), a topic file no
index line points at (invisible knowledge), and a memory whose frontmatter
`description` no longer matches its body (wrong recall next session). Verify
each named file/function still exists before recommending it.

### Step 3: Read topic files

If `MEMORY.md` references or the directory contains additional files (`debugging.md`, `patterns.md`, etc.):
- Read each one
- Cross-reference with MEMORY.md for duplicates
- Check for entries that belong in the main file (high value) vs. topic files (details)

### Step 4: Cross-reference with CLAUDE.md

Read the project's `CLAUDE.md` (if it exists) and compare:
- Are there MEMORY.md entries that duplicate CLAUDE.md rules? (→ remove from memory)
- Are there MEMORY.md entries that contradict CLAUDE.md? (→ flag conflict)
- Are there MEMORY.md patterns not yet in CLAUDE.md that should be? (→ promotion candidate)

Also check `.claude/rules/` directory for existing scoped rules.

### Step 5: Generate report

Output format:

```
📊 Auto-Memory Review

Memory Health:
  MEMORY.md:        {{lines}}/200 lines ({{percent}}%)
  Topic files:      {{count}} ({{names}})
  CLAUDE.md:        {{lines}} lines
  Rules:            {{count}} files in .claude/rules/

🎯 Promotion Candidates ({{count}}):
  1. "{{pattern}}" — seen {{n}}x, applies broadly
     → Suggest: {{target}} (CLAUDE.md / .claude/rules/{{name}}.md)
  2. ...

🗑️ Stale Entries ({{count}}):
  1. Line {{n}}: "{{entry}}" — {{reason}}
  2. ...

🔄 Consolidation ({{count}} groups):
  1. Lines {{a}}, {{b}}, {{c}} all about {{topic}} → merge into 1 entry
  2. ...

⚠️ Conflicts ({{count}}):
  1. MEMORY.md line {{n}} contradicts CLAUDE.md: {{detail}}

💡 Recommendations:
  - {{actionable suggestion}}
  - {{actionable suggestion}}
```

## When to Use

- After completing a major feature or debugging session
- When `si-memory-status` shows MEMORY.md is over 150 lines
- Weekly during active development
- Before starting a new project phase
- After onboarding a new team member (review what Claude learned)

## Tips

- Run `si-memory-review --quick` frequently (low overhead)
- Full review is most valuable when MEMORY.md is getting crowded
- Act on promotion candidates promptly — they're proven patterns
- Don't hesitate to delete stale entries — auto-memory will re-learn if needed,
  but confirm each deletion with the user first
