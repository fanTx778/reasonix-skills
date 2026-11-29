---
name: "si-remember"
description: "Save something important to auto-memory with a timestamp and context. Use whenever the user says remember this, note it for next time or don't forget, wants you to stop repeating a mistake across sessions, or a discovery is too important for auto-capture."
---

# si-remember — Save Knowledge Explicitly

> **Install note (manual install, 2026-11-09).** Upstream ships this as the
> `/si:remember` slash command of the `si` plugin. It was installed here as a
> plain user skill, so invoke it by the skill name `si-remember`; every
> `/si:x` reference in this file means the matching `si-x` skill. The
> auto-memory path formula below was also corrected — upstream's derives the
> project slug with a POSIX-only `sed`, which produced a nonexistent directory
> on this Windows box.

Writes an explicit entry to auto-memory when something is important enough that you don't want to rely on Claude noticing it automatically.

## Usage

```
si-remember <what to remember>
si-remember "This project's CI requires Node 20 LTS — v22 breaks the build"
si-remember "The /api/auth endpoint uses a custom JWT library, not passport"
si-remember "The user prefers explicit error handling over try-catch-all patterns"
```

## When to Use

| Situation | Example |
|-----------|---------|
| Hard-won debugging insight | "CORS errors on /api/upload are caused by the CDN, not the backend" |
| Project convention not in CLAUDE.md | "We use barrel exports in src/components/" |
| Tool-specific gotcha | "Jest needs `--forceExit` flag or it hangs on DB tests" |
| Architecture decision | "We chose Drizzle over Prisma for type-safe SQL" |
| Preference you want Claude to learn | "Don't add comments explaining obvious code" |

## Workflow

### Step 1: Parse the knowledge

Extract from the user's input:
- **What**: The concrete fact or pattern
- **Why it matters**: Context (if provided)
- **Scope**: Project-specific or global?

### Step 2: Check for duplicates

Resolve the auto-memory directory for the current project. Claude Code
sanitizes the working directory by replacing each `:`, `\` and `/` with `-`:

```bash
CWD=$(pwd -W 2>/dev/null || pwd)                      # C:/Users/... on Git Bash
MEMORY_DIR="$HOME/.claude/projects/$(echo "$CWD" | sed 's|[:/\\]|-|g')/memory"
grep -ni "<keywords>" "$MEMORY_DIR/MEMORY.md" 2>/dev/null
```

If a similar entry exists:
- Show it to the user
- Ask: "Update the existing entry or add a new one?"

### Step 3: Write to MEMORY.md

Append to the end of `MEMORY.md`:

```markdown
- {{concise fact or pattern}}
```

Keep entries concise — one line when possible. Auto-memory entries don't need timestamps, IDs, or metadata. They're notes, not database records.

**Keep the index in sync.** `MEMORY.md` is the one-line-per-memory index that
loads into every session; the content itself belongs in a topic file next to it
(one fact per file, with the `name` / `description` / `metadata.type`
frontmatter this project already uses). If what you are saving is a durable
fact rather than a line of index context, write the topic file first and add
its pointer to `MEMORY.md` — do not put the substance in the index.

If `MEMORY.md` is over 180 lines, warn the user:

```
⚠️ MEMORY.md is at {{n}}/200 lines. Consider running si-memory-review to free space.
```

### Step 4: Suggest promotion

If the knowledge sounds like a rule (imperative, always/never, convention):

```
💡 This sounds like it could be a CLAUDE.md rule rather than a memory entry.
   Rules are enforced with higher priority. Want to promote it instead (si-promote)?
```

### Step 5: Confirm

```
✅ Saved to auto-memory

  "{{entry}}"

  MEMORY.md: {{n}}/200 lines
  Claude will see this at the start of every session in this project.
```

## What NOT to use si-remember for

- **Temporary context**: Use session memory or just tell Claude in conversation
- **Enforced rules**: Use `si-promote` to write directly to CLAUDE.md
- **Cross-project knowledge**: Use `~/.claude/CLAUDE.md` for global rules
- **Sensitive data**: Never store credentials, tokens, or secrets in memory files

## Tips

- Be concise — one line beats a paragraph
- Include the concrete command or value, not just the concept
  - ✅ "Build with `pnpm build`, tests with `pnpm test:e2e`"
  - ❌ "The project uses pnpm for building and testing"
- If you're remembering the same thing twice, promote it to CLAUDE.md
