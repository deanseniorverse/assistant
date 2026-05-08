---
name: daily
description: Manage tracked items in DAILY.md — research topics with watch metrics, ongoing project tasks, or any other recurring work. Add, remove, refresh, or status-check items. Research-type items append dated findings only when signals change; task-type items link to project work and surface what's next. Use when the user wants to start tracking something over time, add to or remove from DAILY.md, run a refresh, or check current state. Triggers: "track this", "add to DAILY", "refresh tracked topics", "run my daily", "what are we watching", "remove from DAILY".
---

# Daily Tracking

`DAILY.md` is the index of items under active observation across the repo. Items are not all the same shape:

- **research** — periodic checks against external information (e.g., AI capex bubble watch). Refresh delegates to the `research` skill and appends to a dated tracking file only when the signal changes.
- **task** — recurring or in-progress project work (e.g., "ship the investments rebalance plan", "run weekly check on portfolio drift"). Refresh means looking at the linked task file and reporting what moved or what's next. No external research needed.
- **check** — lightweight observation with a defined cadence (e.g., "review pre-market", "scan inbox for billing alerts"). Refresh is a brief status update, no append unless something noteworthy.

**This skill is orchestration only.** Research is delegated to the `research` skill. Task work uses whatever is in the linked task file. The skill's job is to keep `DAILY.md` accurate and route refreshes to the right downstream action.

## Always start a refresh by pulling

Before doing any work — research or task — run:

```bash
git pull --rebase
```

This avoids working on stale state when the cron fires from one machine but other changes have landed from another. If pull surfaces conflicts or unexpected diffs, stop and surface them rather than overwriting.

## DAILY.md format

```markdown
# DAILY — Tracked Items

Items under active observation. The agent runs `git pull --rebase` before any refresh.

**Status legend:** 🟢 stable · 🟡 watch · 🔴 threshold breached · ⚪ paused

---

## <Project Name>  (or "General" for unscoped)

### <emoji> <Item Title>
- **Type:** research | task | check
- **Slug:** kebab-case-id (stable across renames; used in memory refresh log)
- **File:** [path/to/file.md](path/to/file.md)
- **Started:** YYYY-MM-DD
- **Frequency:** `everytime` | `Nx-daily` (e.g. `2x-daily`) | `HH:MM` (24h, e.g. `09:30`)
- (research only) **Question:** one-line hypothesis or question
- (research only) **Watch:**
  - Metric 1 with threshold
  - Metric 2 with threshold
- (task only) **Goal:** what done looks like
- (task only) **Next step:** the immediate action
- (check only) **Goal:** what to look at
- (check only) **Cadence:** daily / weekly / etc.
- **Last update:** YYYY-MM-DD · short summary
```

### Frequency semantics

- **`everytime`** — refresh on every `/daily refresh` invocation. Use for items where every signal matters or the cost of a refresh is trivial.
- **`Nx-daily`** — refresh up to N times per calendar day, evenly paced. Enforce a minimum gap of `24h ÷ N` hours since the last refresh today. Once N refreshes are logged in today's memory, skip until tomorrow.
- **`HH:MM`** — refresh once per day, when `/daily refresh` is invoked within ±30 minutes of `HH:MM`. After it fires today, skip until tomorrow.

The frequency field is what lets any scheduler — cron, remote routine, manual — call `/daily refresh` repeatedly and have the skill itself decide which items are actually due.

## Actions

### Add an item

1. Ask the user (or infer from context):
   - **Type** — research, task, or check
   - **Title** — short, descriptive
   - **Slug** — kebab-case stable id (default: derive from title)
   - **Project** — which project this belongs to, or "general" for root
   - **Frequency** — `everytime`, `Nx-daily` (e.g. `2x-daily`), or `HH:MM`. If unsure, default to `everytime` for research and `1x-daily` for task/check.
   - For **research**: question/hypothesis + watch metrics with thresholds
   - For **task**: goal + immediate next step (link to a task file under `projects/<name>/tasks/` if substantial)
   - For **check**: goal + cadence
2. Determine file path:
   - Research, project-scoped: `projects/<name>/research/YYYY-MM-DD-<concise-name>.md`
   - Research, general: `research/YYYY-MM-DD-<concise-name>.md`
   - Task: link to `projects/<name>/tasks/YYYY-MM-DD-<name>.md` (use `/project` and `/tasks` skills if no file exists)
   - Check: usually no separate file; description in DAILY.md is enough
3. For research items, create the research file with the template below. For tasks/checks, only create a file if the work warrants one.
4. Add an entry to `DAILY.md` under the appropriate project section.
5. Confirm with the user.

**Research file template:**

```markdown
# <Topic Title>

**Started:** YYYY-MM-DD
**Project:** <name or general>
**Status:** 🟡 watch

## Question
<hypothesis or question>

## Watch metrics
- Metric 1 — threshold/target
- Metric 2 — threshold/target

## Observations

### YYYY-MM-DD — initial
<baseline state when tracking started>
```

### Refresh

The user (or a scheduler) can refresh: items that are due now (default), all items regardless of frequency (`refresh all`), all items in a project, or a specific item by slug.

**Step 0 — always:** run `git pull --rebase` first. Stop and report if pull is unclean.

**Step 1 — get current time:** run `date '+%H:%M'`. This is the gate for `HH:MM` items.

**Step 2 — read today's refresh log.** Open `memory/YYYY-MM-DD.md` and parse the `## Daily refreshes` section (see "Refresh log" below). If the file or section doesn't exist, today's refresh count for every item is zero.

**Step 3 — filter by frequency.** For each item in DAILY.md, decide if it's due:

- `everytime` — always due.
- `Nx-daily` — count today's refreshes for this slug. Due if `count < N` **and** at least `floor(24/N)` hours have passed since the last refresh today (no last refresh ⇒ due).
- `HH:MM` — due if `|now − HH:MM| ≤ 30 minutes` **and** today's refresh count for this slug is zero.

Skip items not due. After filtering, report the skipped list compactly: `Skipped (not due): foo (2x-daily, 1/2 done @ 11:14), bar (14:00, fires later)`. This makes scheduler behavior auditable.

**Override:** if the caller said `refresh all`, named a specific slug, or named a project, ignore the due filter for that scope. Manual user invocations override; scheduler invocations should not pass overrides unless the scheduler intent is explicit.

**Step 4 — refresh each due item.** Follow the path for its **type**:

#### Research items

1. Read the tracking file to recall question + watch metrics.
2. **Delegate to the `research` skill** — pass the question and watch metrics; hint the project so the research skill knows the context. The daily skill handles the append (research skill should not create a new file for refreshes).
3. Compare findings against the most recent dated observation in the file.
4. **Append a new dated section only if the signal changed** (any watch metric moved meaningfully, new evidence on the question, narrative shift). If nothing changed, skip the append and report "no signal change since YYYY-MM-DD."
5. Update the `Last update:` line in `DAILY.md` regardless.
6. **If a watch metric crossed a defined threshold:**
   - Update the topic's status emoji in `DAILY.md` (🟡 → 🔴).
   - Append a TODO to `TODOS.md` under a "From DAILY tracking" section, describing the breach and the suggested action.

#### Task items

1. Read the linked task file (if any) and recent activity in the project.
2. Report current state: what's done, what's next, blockers.
3. If the user wants to do the work in this session, proceed with it directly. Otherwise, just update DAILY.md.
4. Update the `Last update:` line with progress (e.g., "drafted RFC, blocked on review" or "complete, archive").
5. If the task is finished, ask whether to archive (⚪) or remove the entry.

#### Check items

1. Do the lightweight observation (or remind the user to do it if it's a human check).
2. Update the `Last update:` line with the result.
3. No append unless something is genuinely noteworthy.

#### Step 5 — log every refresh to memory

After each item refreshes (success **or** skipped-with-no-signal-change), append one line to today's `memory/YYYY-MM-DD.md` under a `## Daily refreshes` section. Create the section if it isn't there yet. Format:

```
## Daily refreshes
- HH:MM · <slug> · <one-line outcome>
```

Outcomes are short and stable so the next run can parse them: `no signal change`, `signal change appended`, `threshold breach: <metric>`, `task: <progress>`, `check: <result>`.

This log is the source of truth for "what's been refreshed today" — the next `/daily refresh` reads it in Step 2 to decide what's due. Day rolls when the dated memory filename changes; no manual reset needed.

### Refresh log

The `## Daily refreshes` section in `memory/YYYY-MM-DD.md` is consumed by the daily skill's due-filter and is therefore part of its contract. Treat it like structured state:

- One line per refresh, sorted chronologically.
- Slug must match the item's slug in `DAILY.md` exactly.
- Don't rewrite or reorder past entries — append only.
- Manual edits are fine but keep the format identical.

Schedulers (cron, remote routines, etc.) don't need to know which items are due — they just call `/daily refresh` and the skill figures it out from this log + the frequency field.

### Remove an item

1. Ask whether to **archive** (mark ⚪ paused, keep file) or **delete** (remove from DAILY.md, keep file as historical record).
2. Default is archive — never delete the underlying research/task file.
3. Update `DAILY.md` accordingly.

### Status

Show a compact summary:
- Count of items by status (🟢/🟡/🔴/⚪) and by type (research/task/check)
- Items flagged 🔴 with the breach reason
- Items not refreshed in >7 days

## Append-only rule (research items)

**Never edit prior dated observations in a research tracking file.** They are an audit trail. New information always goes in a new dated section at the bottom. Corrections go in the new section as `Correction to YYYY-MM-DD: ...`

(Task and check items don't have this rule — their linked files follow the project's normal task workflow.)

## Linking back to source research

If a research topic was created from existing notes (e.g., a findings doc), link those at the top of the tracking file under `## Related notes` so the context isn't lost.

## What this skill does NOT do

- **Does not schedule cron jobs.** That's the user's call (use the built-in `/schedule` skill if needed).
- **Does not run Perplexity directly.** Always delegate to `research`.
- **Does not create new research files for refreshes.** Refreshes append to the existing tracking file.
- **Does not invent task content.** Task-type items link to existing project work; this skill surfaces and updates status, it doesn't define the work.
- **Does not write to memory beyond the refresh log.** Decisions, preferences, and broader session memory are still the `/memory` skill's job. The `## Daily refreshes` section is structured state for this skill's due-filter, not narrative memory.
