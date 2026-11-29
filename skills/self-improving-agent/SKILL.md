---
name: "self-improving-agent"
description: "Curate what the agent has learned into durable project knowledge. Reviews Claude Code auto-memory (MEMORY.md and its topic files) for learnings worth keeping, promotes proven ones into CLAUDE.md or .claude/rules/, records a correction as a lesson that persists across sessions, prunes stale or duplicate entries, and turns a recurring fix into a reusable skill. Use whenever the user asks what you have learned or saved about the project, which memories should become permanent rules, to remember a lesson or stop repeating a mistake, or to clean up, audit or check memory health."
disable-model-invocation: true
---

# Self-Improving Agent

> Auto-memory captures. This skill curates.

> **Install note (manual install, 2026-11-09).** Installed from
> `alirezarezvani/claude-skills@self-improving-agent` (v2.14.9) as plain user
> skills under `~/.claude/skills/`, **not** as the `si` plugin — this machine's
> network blocks `git clone` and `raw.githubusercontent.com`, so the plugin
> marketplace path could not be used. Three consequences, all applied here:
>
> 1. The `/si:x` slash commands are the skills `si-remember`, `si-promote`,
>    `si-extract`, `si-memory-review`, `si-memory-status` (namespaced to keep
>    the generic upstream names out of the global skill list). Invoke them by
>    those names; every `/si:x` mention below means the matching `si-x` skill.
> 2. The `error-capture` hook lives at
>    `~/.claude/hooks/self-improving-agent/error-capture.sh`, registered by
>    absolute path in `~/.claude/settings.json` (there is no
>    `${CLAUDE_PLUGIN_ROOT}` outside a plugin).
> 3. Upstream's hook parses its payload with `python3`, which on this box is
>    the Microsoft Store alias that prints nothing and exits 49 — it would have
>    been a permanent silent no-op. It was patched to use `node`, with a
>    `python3` / `py -3` fallback.
>
> The memory-path formula inside each `si-x` skill was also corrected: upstream
> derives the project slug with a POSIX-only `sed` and points at a directory
> that does not exist on Windows.

Claude Code's auto-memory automatically records project patterns, debugging insights, and your preferences in `MEMORY.md`. This skill adds the intelligence layer: it analyzes what Claude has learned, promotes proven patterns into project rules, and extracts recurring solutions into reusable skills.

## Quick Reference

| Command | What it does |
|---------|-------------|
| `si-memory-review` | Analyze MEMORY.md — find promotion candidates, stale entries, consolidation opportunities |
| `si-promote` | Graduate a pattern from MEMORY.md → CLAUDE.md or `.claude/rules/` |
| `si-extract` | Turn a proven pattern into a standalone skill |
| `si-memory-status` | Memory health dashboard — line counts, topic files, recommendations |
| `si-remember` | Explicitly save important knowledge to auto-memory |

## How It Fits Together

```
┌─────────────────────────────────────────────────────────┐
│                  Claude Code Memory Stack                │
├─────────────┬──────────────────┬────────────────────────┤
│  CLAUDE.md  │   Auto Memory    │   Session Memory       │
│  (you write)│   (Claude writes)│   (Claude writes)      │
│  Rules &    │   MEMORY.md      │   Conversation logs    │
│  standards  │   + topic files  │   + continuity         │
│  Full load  │   First 200 lines│   Contextual load      │
├─────────────┴──────────────────┴────────────────────────┤
│              ↑ si-promote      ↑ si-memory-review        │
│         Self-Improving Agent (this skill)                │
│              ↓ si-extract     ↓ si-remember              │
├─────────────────────────────────────────────────────────┤
│  .claude/rules/    │    New Skills    │   Error Logs     │
│  (scoped rules)    │    (extracted)   │   (auto-captured)│
└────────────────────────────────────────────────────────┘
```

## Installation

This install is already complete. For reference, the upstream plugin route is:
```
/plugin marketplace add alirezarezvani/claude-skills
/plugin install self-improving-agent@claude-code-skills
```
On this machine that route fails at `git clone` (connection reset to
github.com over the git protocol); the codeload tarball used for the manual
install is the workaround. Re-running it means re-downloading and re-copying —
there is no update channel, so `npx skills update` does not track this install.

## Memory Architecture

### Where things live

| File | Who writes | Scope | Loaded |
|------|-----------|-------|--------|
| `./CLAUDE.md` | You (+ `si-promote`) | Project rules | Full file, every session |
| `~/.claude/CLAUDE.md` | You | Global preferences | Full file, every session |
| `~/.claude/projects/<path>/memory/MEMORY.md` | Claude (auto) | Project learnings | First 200 lines |
| `~/.claude/projects/<path>/memory/*.md` | Claude (overflow) | Topic-specific notes | On demand |
| `.claude/rules/*.md` | You (+ `si-promote`) | Scoped rules | When matching files open |

`<path>` is the working directory with each `:`, `\` and `/` replaced by `-`.
For this directory that is `C--Users-Administrator`.

### The promotion lifecycle

```
1. Claude discovers pattern → auto-memory (MEMORY.md)
2. Pattern recurs 2-3x → si-memory-review flags it as promotion candidate
3. You approve → si-promote graduates it to CLAUDE.md or rules/
4. Pattern becomes an enforced rule, not just a note
5. MEMORY.md entry removed → frees space for new learnings
```

## Core Concepts

### Auto-memory is capture, not curation

Auto-memory is excellent at recording what Claude learns. But it has no judgment about:
- Which learnings are temporary vs. permanent
- Which patterns should become enforced rules
- When the 200-line limit is wasting space on stale entries
- Which solutions are good enough to become reusable skills

That's what this skill does.

### Promotion = graduation

When you promote a learning, it moves from Claude's scratchpad (MEMORY.md) to your project's rule system (CLAUDE.md or `.claude/rules/`). The difference matters:

- **MEMORY.md**: "I noticed this project uses pnpm" (background context)
- **CLAUDE.md**: "Use pnpm, not npm" (enforced instruction)

Promoted rules have higher priority and load in full (not truncated at 200 lines).

### Rules directory for scoped knowledge

Not everything belongs in CLAUDE.md. Use `.claude/rules/` for patterns that only apply to specific file types:

```yaml
# .claude/rules/api-testing.md
---
paths:
  - "src/api/**/*.test.ts"
  - "tests/api/**/*"
---
- Use supertest for API endpoint testing
- Mock external services with msw
- Always test error responses, not just happy paths
```

This loads only when Claude works with API test files — zero overhead otherwise.

## Agents

### memory-analyst
Analyzes MEMORY.md and topic files to identify:
- Entries that recur across sessions (promotion candidates)
- Stale entries referencing deleted files or old patterns
- Related entries that should be consolidated
- Gaps between what MEMORY.md knows and what CLAUDE.md enforces

Installed at `~/.claude/agents/memory-analyst.md` (read-only: `Read, Glob, Grep`).

### skill-extractor
Takes a proven pattern and generates a complete skill:
- SKILL.md with proper frontmatter
- Reference documentation
- Examples and edge cases
- Ready to copy into `~/.claude/skills/`

Installed at `~/.claude/agents/skill-extractor.md` (`Read, Write, Edit, Glob,
Grep`; no Bash, and `rm`/`rmdir`/`curl`/`wget` are denied outright).

## Hooks

### error-capture (PostToolUse → Bash)
Watches command output for errors. When one is detected it injects a short
reminder next to the tool result, pointing at `si-remember` and
`si-memory-review`.

**What it does not do:** the plugin README claims this hook "appends a
structured entry to auto-memory". It does not — the upstream script never
writes any file, it only prints `hookSpecificOutput.additionalContext`. The
reminder is a nudge; the capture is still a deliberate act.

**Token overhead:** Zero on success. ~40 tokens only when an error is detected.

Supporting docs shipped alongside this skill: `reference/` (memory
architecture, promotion rules, rules-directory patterns) and `templates/`
(rule and skill skeletons).

## Related

- [Claude Code Memory Docs](https://code.claude.com/docs/en/memory)
- `pskoett/self-improving-agent` — upstream inspiration (OpenClaw-flavoured)
