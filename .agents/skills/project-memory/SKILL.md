---
name: project-memory
description: |-
  Maintain a project's running log — the durable record of what has been done, decided, and learned over time. Records milestones reached, objectives created/completed/dropped, notable task completions, key decisions, pivots, and blockers. Use when something project-significant happens, or to review a project's history. Triggers: "log this to the project", "what's happened on <project>", "project history".
---

# Project Memory

The durable history of a project — "what has this project done, decided, and learned over time." Read the dated files in `projects/<project>/memory/` and you get the whole story.

## Three memory tiers — don't confuse them

| Tier | Path | Scope | Granularity |
|---|---|---|---|
| **Objective Cycle log** | inside each `objectives/<slug>.md` | one objective | every loop cycle |
| **Project memory** *(this skill)* | `projects/<project>/memory/YYYY-MM-DD[-<slug>].md` | project or per-objective | significant events |
| **Assistant memory** | root `memory/YYYY-MM-DD.md` | the agent across everything | preferences, session priorities |

This skill owns the **middle** tier — dated files, with an optional objective-slug suffix so readers can scope the load to just the history they need.

## File naming — two kinds of file

- `projects/<project>/memory/YYYY-MM-DD.md` — **project-level** entries: decisions or events that cross multiple objectives or apply to the project as a whole.
- `projects/<project>/memory/YYYY-MM-DD-<objective-slug>.md` — **objective-scoped** entries: milestones, pivots, learnings, blockers tied to a single objective.

This split keeps reads cheap. A task or cycle working on objective X loads only the project-level + objective-X files, ignoring history from sibling objectives. A skill working on the whole project (`project`, or the user asking "what's happened on Y") loads everything.

## Why dated files (not one shared file)

These agents run on multiple machines. A single shared `memory.md` invites write conflicts — both machines append, the file's tail collides. Dated, optionally-scoped files isolate writes by day **and by objective**, so cross-day and cross-objective work never conflicts. Same-day same-scope collisions are auto-resolved by the `sync` skill's append-only union.

## When to read

Project memory only pays off when it's read on engagement. Always **last 7 days, newest first, stop early when context is enough** (matches root `memory/`).

| Caller / context | Load |
|---|---|
| `project-cycle` on objective X (called by `daily`) | `YYYY-MM-DD.md` + `YYYY-MM-DD-<X>.md`, last 7 days |
| `project-objective` acting on objective X | same |
| `project-task` for a task on objective X | same (use the task's objective slug) |
| `project-research` scoped to objective X | same |
| `project` managing the whole project | all `YYYY-MM-DD*.md`, last 7 days |
| User asks "what's happened on \<project\>" | read deeper, full directory if asked |

If an older entry references a slug or filename, verify it still exists before acting on it — files can drift.

## File format

```markdown
# YYYY-MM-DD

- **[milestone]** reached <target> (<metric> = <value>, N days). Next: <next milestone>.
- **HH:MM** **[decision]** <what was decided> — because <why>.
- **[task]** Completed <task> — <outcome>.
- **[blocker]** <what's blocking>.
- **[pivot]** approach changed from <X> to <Y> — <why>.
- **[learning]** <what was confirmed about what works>.
- **[objective-complete]** <summary of the journey>.
```

Multiple entries per file are appended chronologically. Prefix with `**HH:MM**` (24-hour) when intra-day order matters.

Inside an **objective-scoped** file the objective is implicit — don't repeat its name in every entry. Inside the **project-level** file, name the objectives an entry touches.

## Writing an entry

1. Get the date: `date '+%Y-%m-%d'`. Add `date '+%H:%M'` if intra-day order matters.
2. Pick the scope:
   - One objective involved → `projects/<project>/memory/YYYY-MM-DD-<objective-slug>.md`.
   - Multiple objectives or a project-wide decision → `projects/<project>/memory/YYYY-MM-DD.md`.
3. If the file doesn't exist, create it with a `# YYYY-MM-DD` header line, then the entry.
4. If it exists, append the new tagged bullet at the bottom.

Don't duplicate an entry across files. If a `[decision]` truly affects two objectives, write it once in the project-level file (which both scoped reads also load).

## When to write

Append an entry when something **project-significant** happens:

- An objective is created, completed, or dropped (→ objective-scoped file)
- A milestone is reached or reshaped (→ objective-scoped)
- A real deliverable task is completed (→ objective-scoped or project-level depending on scope)
- A key decision is made — always record the *why*
- A pivot or strategy shift (→ objective-scoped if for one objective)
- A blocker is hit or resolved
- A durable learning emerges (worth more than the per-cycle Learnings line)

The `daily` loop calls this skill when a cycle produces one of these events.

## When NOT to write

- **Per-cycle detail** — that's the objective's Cycle log. Project memory only gets cycle *outcomes* significant at project scope.
- **Routine task churn** — a single ordinary task moving to `done` isn't an entry unless it delivered something notable.
- **Assistant preferences / session priorities** — those belong in root `memory/` via the `memory` skill.

## Reading the history

To review a project's whole story:

```bash
ls projects/<project>/memory/
```

Sort by filename (chronological), read in order. The directory is the timeline. For an objective-only view: `ls projects/<project>/memory/*-<slug>.md`.

## Rules

- **Append-only.** Never rewrite or reorder past entries. Corrections go in a new entry as `[correction]`.
- **Tag every entry** — `[objective]`, `[milestone]`, `[decision]`, `[task]`, `[blocker]`, `[pivot]`, `[learning]`, `[objective-complete]`, `[correction]`.
- **Concise** — one or two lines per entry. The *what* and the *why*, not the play-by-play.
- **Decisions carry their reason** — a `[decision]` without a "because" is half-recorded.
- **Scope correctly** — one objective → its scoped file; cross-cutting → the project-level file. Don't duplicate.
