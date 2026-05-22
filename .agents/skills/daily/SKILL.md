---
name: daily
description: |-
  The objective loop scheduler. Discovers every active objective across all projects, picks the ones due now based on each objective's cadence, runs a cycle on each via project-cycle, assembles the run summary for Telegram, and saves. Use to drive daily progress, run the loop, or check what's moving. Triggers: "run my daily", "run the loop", "what's moving", "daily refresh", "push the objectives forward".
---

# Daily — the objective loop

The **scheduler that keeps objectives moving**. Each run, it finds every active objective, picks the ones due now (based on each objective's cadence), and delegates the actual execution of each cycle to `project-cycle`. After all due cycles, it assembles the run summary using [references/output-template.md](references/output-template.md), sends it via the hermes agent to Telegram, and runs `/save`.

**This skill is orchestration. Execution lives in `project-cycle`** — the five cycle steps, the stall ladder, and the Cycle log writes all happen there.

## Step 0 — sync

Run the `sync` skill (`/sync`) first — it brings the branch up to date, resolving routine conflicts on its own so cycles never run on stale state across machines. `sync` only halts for a genuinely destructive conflict; if that happens, surface it and skip the loop this run. Otherwise it resolves and you proceed.

## Step 1 — current time

Run `date '+%Y-%m-%d %H:%M'`. This gates `HH:MM`-cadence objectives and stamps Cycle log entries (handled by `project-cycle`).

## Step 2 — discover objectives

Glob `projects/*/objectives/*.md`. Read each one's header. **Skip** any with Status ⚪ paused, ✅ completed, or ⬛ dropped. The rest are candidates.

## Step 3 — read today's refresh log

Open `memory/YYYY-MM-DD.md` and parse the `## Daily refreshes` section (see *Refresh log* below). If the file or section is absent, today's cycle count for every objective is zero.

## Step 4 — filter by cadence

Each objective has a `Cadence:` field. Decide if it's due:

- **`everytime`** — always due.
- **`Nx-daily`** — due if today's cycle count for this slug `< N` **and** at least `floor(24/N)` hours have passed since the last cycle today (no last cycle ⇒ due).
- **`HH:MM`** (24h) — due if `|now − HH:MM| ≤ 30 min` **and** today's cycle count is zero.
- **`weekly`** — due if ≥ 7 days since the last cycle (from the `Last cycle` header field).

Skip objectives not due. Report skipped ones compactly: `Skipped (not due): fitness (weekly, ran 3d ago), mrr (2x-daily, 1/2 done @ 09:12)`.

**Override:** if the caller said `run all`, named a specific objective slug, or named a project, ignore the due filter for that scope. Manual invocations may override; schedulers should not unless intent is explicit.

## Step 5 — run cycles

**Group due objectives by project.** For each project with due objectives:

1. Read the last 7 days of **project-level** memory once — `projects/<project>/memory/YYYY-MM-DD.md` files (no slug suffix), newest first, stop early. This shared context covers cross-cutting decisions and pivots, and is reused across every cycle in this project on this run.
2. For each due objective in the project, invoke **`project-cycle`** with the objective's slug, passing in the project-level context loaded above. `project-cycle` reads the objective file + the objective-scoped memory, runs the assess→reflect→decide→act→log cycle, climbs the stall ladder, and returns a structured summary.
3. After each cycle returns, append one line to today's refresh log in `memory/YYYY-MM-DD.md` (format below).

Collect the return values from every cycle for the summary step.

## Step 6 — report to the user

Send the run summary to the user. **Follow [references/output-template.md](references/output-template.md) exactly** — that file is the source of truth for the message layout. It's delivered via Telegram by the hermes agent, so it stays short, phone-friendly, and leads with anything needing the user's decision.

Assemble from the cycle return values:
- **Needs you** — anything requiring a decision or action: milestones reached (confirm the next one), Stage-3 escalations, every `For you` item from the cycles.
- **Milestone hit** — objectives whose cycles reached their milestone this run.
- **Moved** — each objective cycled: one line on what shifted and what was done.
- **Stalled** — objectives at stage 2–3, with the escalation taken.
- **Skipped** — one-line list of what wasn't due and why.

Empty sections are omitted. See the template for the exact layout, section rules, and a filled example.

## Step 7 — save

Once every due objective has cycled and the summary is sent, run the `save` skill (`/save`) to commit and push the run's changes — updated objective files (Cycle logs, metric values, stall trackers, `Last cycle`), any new tasks, research files, project `memory/YYYY-MM-DD[-<slug>].md` entries, and the refresh log.

A daily run that isn't saved is lost the moment another machine syncs. `save` runs its own `sync` first, so concurrent changes from other machines are folded in safely. This step is not optional — always end a run with it.

## Refresh log

The `## Daily refreshes` section in `memory/YYYY-MM-DD.md` is the due-filter's source of truth. Treat it as structured state:

```
## Daily refreshes
- HH:MM · <objective-slug> · <outcome>
```

Outcomes are short and stable so the next run can parse them: `progressing`, `flat — stage N`, `explore — research delegated`, `milestone reached`, `reconsider — surfaced`, `objective complete`.

- One line per cycle, chronological, append-only — never rewrite past entries.
- Slug must match the objective's `Slug` exactly.
- The day rolls when the dated filename changes; no manual reset.

A scheduler (cron, remote routine) just calls `/daily` — this skill decides what's due from this log plus each objective's `Cadence`.

## What this skill does NOT do

- **Doesn't execute a cycle** — that's `project-cycle`. This skill orchestrates: discovers, filters, invokes, aggregates.
- **Doesn't author or restructure objective files** — that's `project-objective`.
- **Doesn't run Perplexity directly** — `project-cycle` delegates to `project-research`.
- **Doesn't take outward-facing actions autonomously** — `project-cycle` surfaces them.
- **Doesn't write assistant session memory** — that's the `memory` skill. Project history goes to `project-memory`; the refresh log is structured state, not narrative memory.
