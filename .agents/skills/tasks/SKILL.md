---
name: tasks
description: Review the most recent tasks across every project and refresh root TASKS.md with a TLDR of active focus per project plus links to project task files. Use when you want a current view of what's being worked on or after task changes.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(ls *), Bash(date *)
---

# Tasks

Project tasks are scattered across `projects/*/tasks/` — one file per task. The root `TASKS.md` is the single place to glance and see what's actively in motion. This skill keeps `TASKS.md` honest.

**Project tasks don't always close cleanly. That's fine.** What matters is that `TASKS.md` reflects what we're actually working on right now — not a graveyard of half-finished items.

## Task File Format

Each file in `projects/<project>/tasks/YYYY-MM-DD-<name>.md`:

```markdown
# <Task Title>

**Status:** active | done | blocked | dropped
**Project:** <project-name>
**Created:** YYYY-MM-DD
**Last touched:** YYYY-MM-DD

## Goal
[What success looks like — 1-3 sentences.]

## Steps
- [ ] step 1
- [ ] step 2
- [x] step 3 (done)

## Notes
[Context, decisions, links, blockers.]
```

**Status values:**
- `active` — currently being worked on
- `done` — completed; keep file for history
- `blocked` — waiting on something external; note what
- `dropped` — abandoned; note why

## Refreshing TASKS.md

When `/tasks` is invoked:

### Step 1: Get the date
```bash
date '+%Y-%m-%d %H:%M'
```

### Step 2: Walk every project
For each `projects/*/`:
1. List `projects/<name>/tasks/*.md` (newest first by filename)
2. Read each task file's frontmatter / header to get **Status** and **Goal**
3. Collect all `active` and `blocked` tasks

### Step 3: Generate the TLDR per project
For each project with at least one active or blocked task, write a one-line **Focus** summary that captures what's actually moving. This is judgment, not a recap — read the active tasks and say in one sentence what the project is trying to push forward right now.

### Step 4: Write `TASKS.md`

```markdown
# Active Tasks

_Last updated: YYYY-MM-DD HH:MM_

## <Project Name>
**Focus:** [one-line TLDR]
- [<task-name>](projects/<project>/tasks/YYYY-MM-DD-name.md) — `active` — [one-line summary of the task goal]
- [<task-name>](projects/<project>/tasks/YYYY-MM-DD-name.md) — `blocked` (waiting on X) — [one-line summary]

## <Other Project>
**Focus:** [one-line TLDR]
- ...

---

## Projects with no active tasks
- <project-name> — last activity: YYYY-MM-DD
- <project-name> — archived
```

### Step 5: Save and surface
After writing `TASKS.md`:
1. Run `/save` to commit
2. Output a short summary in chat: which projects are active, biggest open thing, anything blocked

## Creating a New Task

When asked to add a task to a project:
1. Confirm the project exists (use `/project` to scaffold if not)
2. Pick a concise filename: `YYYY-MM-DD-<one-or-two-word>.md`
3. Use today's date from `date '+%Y-%m-%d'`
4. Write the file using the template above with `Status: active`
5. Refresh `TASKS.md` (`/tasks`)

## Updating a Task

- **Mark done**: change `Status:` to `done`, check off remaining steps if applicable, update **Last touched**
- **Mark blocked**: change `Status:` to `blocked`, note what's blocking under Notes
- **Drop**: change `Status:` to `dropped`, note why under Notes — don't delete the file

After any status change, refresh `TASKS.md`.

## Rules

- **TASKS.md is generated, not edited by hand** — always rebuild it from project task files
- **Active means active** — if a task hasn't moved in 2+ weeks, ask whether it's actually blocked or dropped before leaving it as `active`
- **Don't list `done` or `dropped` tasks in TASKS.md** — only `active` and `blocked`
- **Projects with zero active/blocked tasks** go in the small bottom section, not omitted entirely
- **Focus lines are one sentence** — if you need two, the project probably has too much in flight
