---
name: project-task
description: |-
  Create and update tasks — the discrete moves that advance an objective's current milestone. Tasks live in projects/<project>/tasks/ and link to their objective + milestone. Use when adding a task or changing a task's status. Triggers: "add a task", "mark this done", "drop this task", "block this task".
---

# Project Task

A **task** is a discrete, completable move toward an objective's **current milestone**. Tasks are the bottom tier of the model — see `project-objective` for Objective → Milestone → Task.

Every task lives in a project (`projects/<project>/tasks/`) and almost always serves an objective. Each task names the objective it advances so the `daily` / `project-cycle` loop knows which objective it serves.

**Tasks don't always close cleanly — that's fine.** What matters is that every task names its objective and its status is kept honest.

## Task file format

`projects/<project>/tasks/YYYY-MM-DD-<concise-name>.md`:

```markdown
# <Task Title>

**Status:** active
**Project:** <project-name>
**Objective:** <objective-slug>
**Milestone:** <current milestone target, short>
**Created:** YYYY-MM-DD
**Last touched:** YYYY-MM-DD

## Goal
What success looks like — 1–3 sentences. Say how it moves the objective.

## Steps
- [ ] step 1
- [ ] step 2
- [x] step 3 (done)

## Notes
Context, decisions, links, blockers.
```

- **Objective** — the slug of the objective in `projects/<project>/objectives/`. Use `project-level` only for genuine project-wide chores that serve no single objective (these should be rare).
- **Milestone** — the objective's current milestone target, so the task's relevance is obvious. Omit for `project-level` tasks.

### Status values

- `active` — currently being worked on
- `done` — completed; keep the file for history
- `blocked` — waiting on something external; note what
- `dropped` — abandoned; note why

## Creating a task

**Read project memory first.** Before creating or updating a task, read the last 7 days of *both* `projects/<project>/memory/YYYY-MM-DD.md` (project-level) and `projects/<project>/memory/YYYY-MM-DD-<task-objective-slug>.md` (the task's objective) — newest first, stop early. See `project-memory` § *When to read*.

1. Confirm the **project** exists (`/project` to scaffold if not).
2. Confirm the **objective** it serves — read `projects/<project>/objectives/` and pick the slug. If nothing fits, ask whether this should be a new objective (`/project-objective`) rather than a loose task. A `project-level` task is the rare exception, not the default.
3. Filename: `YYYY-MM-DD-<one-or-two-word>.md` using today's date (`date '+%Y-%m-%d'`).
4. Write the file from the template with `Status: active`, linked to the objective + its current milestone.

Tasks are often created *by `project-cycle`* when a cycle decides on a multi-step move — same format, linked to the objective and milestone the cycle is working.

## Updating a task

- **Mark done** — `Status: done`, check off remaining steps, update `Last touched`. If it delivered something notable, log a `[task]` entry via `project-memory`.
- **Mark blocked** — `Status: blocked`, note the blocker under Notes. Consider a `[blocker]` entry via `project-memory`.
- **Drop** — `Status: dropped`, note why. Don't delete the file.

## Seeing what's in motion

There is no static dashboard. The live view of active work is the **`daily` Telegram digest** — run `/daily` (or ask "what's moving") and the loop surfaces what each objective is doing, what's stalled, and what needs your decision.

For a per-project glance: `ls projects/<project>/tasks/` and read what's `Status: active`. For a per-objective view: open the objective file and inspect its current milestone + linked tasks.

## Rules

- **Every task names its objective** so the loop knows which objective it serves.
- **Every objective deserves a task** — if an active objective has zero open tasks, the cycle should generate the next move.
- **Active means active** — a task untouched 2+ weeks is probably `blocked` or `dropped`; ask before leaving it `active`.
- **Don't delete task files** — `done` / `dropped` files are the history.
