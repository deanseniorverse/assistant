---
name: project
description: Scaffold and manage projects under projects/<name>/ with the standard structure (objectives, tasks, research, docs, memory, README). Use when starting a new project, restructuring an existing one, or whenever the standard project layout is needed.
---

# Project

Every project lives under `projects/<Name>/` with a consistent structure. This skill creates and maintains that structure.

## Standard Project Layout

```
projects/<Name>/
├── README.md          # what this project is, why it exists, how it works
├── objectives/        # one file per objective — the goals that drive the project
├── tasks/             # work items, one file per task
├── research/          # research notes specific to this project
├── docs/              # concise artifacts (specs, decisions, references)
├── memory/            # project log — dated files (YYYY-MM-DD.md) of what's been done over time
└── apps/              # only if there's code; one subdir per app
    └── <app-name>/
```

**Always populate `README.md` and define at least one objective — a project with no objective has nothing to drive it.** Other directories can be empty until needed, but they should exist on day one so we never have to think about where things go.

A project's reason for existing is its **objectives**. The `daily` loop runs progress cycles on every objective; `tasks/` holds the moves toward them; `memory/` records what happened over time, one dated file per day. See `project-objective`, `project-task`, and `project-memory`.

## File Naming

Inside `tasks/` and `research/`:

```
YYYY-MM-DD-<concise-name>.md
```

- One word if possible, two with a dash if needed (`2026-04-30-launch.md`, `2026-04-30-pricing-review.md`)
- Date is when the file was created, not when work starts/ends
- No vague names — `notes.md` and `misc.md` are banned

`docs/` files don't need a date prefix — they're durable artifacts (`pricing.md`, `vendor-list.md`, `decision-log.md`).

## Project Names

- Use kebab-case for the directory: `personal-website`, `book-notes`, `home-server`
- Keep it short and specific. If you'd struggle to type it, rename it.

## When to Create a New Project

- A topic has more than 2 task files worth tracking
- It has its own decisions, research, or artifacts to keep separate
- You'd want to point someone (or a future session) at one folder for full context

If a topic doesn't meet that bar, leave it as a single task in an existing project or in root memory.

## Creating a Project

When asked to "create a project for X" or "set up X":

1. **Confirm the name** — propose kebab-case version, get a yes
2. **Create the directories**:
   ```bash
   mkdir -p projects/<name>/objectives projects/<name>/tasks projects/<name>/research projects/<name>/docs projects/<name>/memory
   ```
   (Skip `apps/` until there's actual code.)
3. **Write `README.md`** using the template below
4. **Define the first objective** — a project exists for its objectives. Use `/project-objective` to create at least one before the project counts as set up. (`memory/` stays empty until `project-memory` writes the first dated entry.)
5. **Optionally seed** the first task or doc if the request implies one
6. **Run `/save`** to commit

## README Template

```markdown
# <Project Name>

## What this is
[1-3 sentences — what the project is and why it exists]

## Objectives
[The never-ending goals driving this project — one line each. Full detail in objectives/<slug>.md.]
- <Objective title> — North Star: <metric>

## How it works
[How decisions get made, who's involved, where the source-of-truth lives, key constraints]

## Status
[Active / paused / archived. One line on current focus if active.]

## Structure
- `objectives/` — the goals that drive the project
- `tasks/` — work items (moves toward objectives)
- `research/` — research notes
- `docs/` — durable artifacts (specs, decision logs, references)
- `memory/` — project log: dated files (`YYYY-MM-DD.md`) of what's been done, decided, learned
- `apps/` — code, if any

## Key Links
- [if relevant: external doc URLs, account references, related projects]
```

## Managing Existing Projects

**Read project memory first.** Before restructuring, renaming, or archiving an existing project, read the last 7 days of `projects/<project>/memory/` — **all files** (`YYYY-MM-DD*.md`), newest first, stop early — for context on recent decisions across every objective. See `project-memory` § *When to read*.


- **Add a missing directory**: just `mkdir` it. No ceremony.
- **Rename a project**: rename the directory, update its `README.md`, search for stale references in other projects' docs.
- **Archive a project**: update `Status:` in README to `archived` with a date. Don't delete — keep the history.

## Apps Directory

If the project includes code:
- Code goes in `projects/<name>/apps/<app-name>/`
- The app gets its own `README.md` describing how to run it
- Keep app-level concerns inside the app — top-level `tasks/`, `research/`, `docs/` are for the project as a whole, not the app

## Rules

- **README first** — every project has one before anything else
- **Empty dirs are fine** — having the structure ready beats putting things in the wrong place later
- **Never invent a parallel structure** — if it doesn't fit `tasks/research/docs/apps`, ask before creating something new
