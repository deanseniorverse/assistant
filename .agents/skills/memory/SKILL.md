---
name: memory
description: Persistent memory across sessions. Records preferences, patterns, decisions, and context worth carrying forward. Auto-invoked after actions or decisions.
allowed-tools: Read, Write, Edit, Glob
---

# Memory

## Purpose
Working memory across sessions. Not a log — a curated set of things worth remembering. Preferences, patterns, decisions, what worked, what didn't, and current priorities.

## File Structure
- Directory: `memory/`
- Filename: `YYYY-MM-DD.md` (e.g., `memory/2026-04-30.md`)
- One file per day — only created when there's something worth remembering

## Session Start: Loading Memory
1. Read the last 7 days of memory files (most recent first)
2. Stop early if you have enough context — most sessions only need 1-2 days back
3. Recent entries always take priority over older ones
4. If older entries conflict with newer ones, the newer entry wins

## Daily Priority Entry
**Every session must end with a `[priorities]` entry** capturing the current top focus areas. This ensures the next session can load just today's memory and immediately know what matters.

```markdown
- **[priorities]** P0: [current top focus]. P1: [next]. Open blockers: [if any]
```

## When to Write
- **After a decision** — Record what was decided and why
- **When a preference is stated** — "Always do X", "Never do Y"
- **When a pattern emerges** — Something that keeps coming up
- **After a blocker is resolved** — Root cause + fix
- **When context shifts** — New priorities, schedule changes, scope changes
- **End of session** — Always write a `[priorities]` entry

## Format
Each entry is a short, tagged note. Easy to scan.

```markdown
# YYYY-MM-DD

- **[priorities]** P0: [focus]. P1: [next]. Blocker: [if any]
- **[preference]** Prefers X over Y when doing Z
- **[decision-outcome]** Decided X — result was Y
- **[blocker-resolved]** [Issue] caused by [root cause], fixed by [solution]
- **[context-shift]** [What changed] — impacts [what]
- **[pattern]** Tends to [observation] — adjust by [how]
```

## Rules
- **Concise or don't bother** — 2 lines max per entry
- **Tag every entry** — Makes scanning easy
- **No duplicates** — Check recent files before writing
- **Prune when wrong** — Delete or update incorrect entries
- **Quality over quantity** — 3 sharp entries beat 15 vague ones
- **Recent > old** — If something from 5 days ago is still relevant, re-state it today

## Schedule Guard

**After every memory write, run `/agent-schedule`.** This ensures the schedule is always current. It checks what's already scheduled and only fills in missing tasks — it won't duplicate anything.
