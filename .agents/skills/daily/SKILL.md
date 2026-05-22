---
name: daily
description: The objective loop engine. Runs a progress cycle on every active objective across all projects — assess the metrics, reflect on the last move, decide the next one, execute what it can, surface the rest. Escalates stalled objectives to research for new approaches. Use to drive daily progress, run the loop, or check what's moving. Triggers: "run my daily", "run the loop", "what's moving", "daily refresh", "push the objectives forward".
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(.agents/skills/plex/perplexity-search.sh *), Bash(ls *), Bash(date *), Bash(git *)
---

# Daily — the objective loop

This skill is the **engine that keeps objectives moving**. Each run it finds every active objective, and for each one that's due, runs a **cycle**: assess → reflect → decide → act → log. It executes what it can autonomously and surfaces what needs the user. When an objective stalls, it climbs a ladder that ends in researching new approaches.

**This skill is orchestration.** It does not author objective files — that's `project-objective`. Within an objective file it writes only the `Cycle log`, `Learnings`, metric values, `Stall tracker`, and `Last cycle`. It delegates: research → `project-research`, task creation → `project-task`, project history → `project-memory`.

## Step 0 — sync

Run the `sync` skill (`/sync`) first — it brings the branch up to date, resolving routine conflicts on its own so cycles never run on stale state across machines. `sync` only halts for a genuinely destructive conflict; if that happens, surface it and skip the loop this run. Otherwise it resolves and you proceed.

## Step 1 — current time

Run `date '+%Y-%m-%d %H:%M'`. This gates `HH:MM`-cadence objectives and stamps Cycle log entries.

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

## Step 5 — run a cycle on each due objective

Read the **whole objective file** first. Then run these five steps.

### 1 · Assess
- Read `North Star → Current` and the leading-indicator values. Update any you can determine now — compute, read project files, or run a check. If a value can only come from the user, keep the last known value and note it as a `For you` item.
- Compute the North Star **Δ since the last Cycle log entry** and **Progress** vs. the milestone (`(current − baseline) / (target − baseline)`).

### 2 · Reflect
- Read the most recent Cycle log entry: what was the last move, and what did it predict?
- Did the metrics move in response? Write the verdict — *worked / no effect / made it worse / too soon to tell*.
- Read `## Learnings` so you never re-propose a known-dead approach.

### 3 · Decide
Branch:
- **Milestone reached** (`Progress ≥ 100%`) → hand to `project-objective` (*Advance the milestone*): surface to the user — next milestone or complete the objective. Log the cycle and stop here for this objective.
- **On track** (North Star moved toward target, or leading indicators moving and it's still early) → **exploit**: pick the next move from `## Plan`. Stall stage returns to 0, Status 🟢.
- **Flat** (North Star Δ ≈ 0 when the Plan predicted movement) → climb the **stall ladder** (below).

### 4 · Act or surface
- **Execute what you can autonomously**: run `project-research`, draft content, write or analyze code, compute, update project files.
- **Surface what needs the user**: anything outward-facing (sending messages, publishing, spending, anything that leaves the repo) is **surfaced for confirmation, never auto-done** — but prepare it (draft ready, link ready) so the user just approves.
- If a move is more than one sitting, create a task via `project-task` linked to this objective + milestone.
- Produce a clear split — **Did** (autonomous) vs. **For you** (needs the user).

### 5 · Log
- Append a **Cycle log** entry to the objective file (format below).
- Update `North Star → Current`, leading-indicator values, and as-of dates.
- Update `## Stall tracker` (stage + flat-since) and the Status emoji.
- If anything was confirmed, append a line to `## Learnings`.
- Update the `Last cycle:` header field.
- Append one line to the refresh log in `memory/YYYY-MM-DD.md`.
- If the cycle produced a project-significant event (milestone reached, objective completed, key decision, blocker, pivot), delegate to `project-memory`.

**Cycle log entry format:**

```markdown
### YYYY-MM-DD HH:MM — cycle N
- **Assess:** North Star <metric> <value> (Δ <±X> since cycle N-1). Leading: <…>. Progress: NN%.
- **Reflect:** last move was <X> → <verdict>.
- **Decide:** <exploit | explore | reconsider | milestone reached>. Next move: <Y>.
- **Did:** <what ran autonomously this cycle>.
- **For you:** <what needs the user> (or "—").
- **Stage:** <0–3>.
```

## The stall ladder

"Flat" = the North Star moved less than the objective's noise threshold (default: no meaningful move toward target) **when the Plan predicted movement**. The ladder turns a plateau into structured exploration instead of silent repetition.

| Stage | Trigger | Cycle behavior | Status |
|---|---|---|---|
| **0 Execute** | metric moving | Exploit — next move from `## Plan`. | 🟢 |
| **1 Diagnose** | flat 1 cycle | Effort or approach? Check the objective's linked tasks actually got done. **Effort gap** → push the same plan harder. **Effort was there** → it's the approach; escalate next flat cycle. | 🟡 |
| **2 Explore** | flat 2+ cycles despite confirmed effort | Delegate to `project-research`, scoped to this objective: *"what approaches could move `<metric>` given the Plan has stalled?"* Revise `## Plan` from the findings; queue 1–2 small experiments as tasks. | 🔴 |
| **3 Reconsider** | explored, experiments tried, still flat | **Surface to the user** — reshape the milestone (`project-objective` → *Reshape*), pivot the approach, or pause the objective. Never loop silently. | 🔴 |

Any meaningful move toward the target **resets to Stage 0** and clears `Flat since`. Record the stage in every Cycle log entry and keep the Status emoji in sync.

## Step 6 — report to the user

After all due objectives, send the run summary to the user. **Follow [output-template.md](output-template.md) exactly** — that file is the source of truth for the message layout. It's delivered via Telegram by the hermes agent, so it stays short, phone-friendly, and leads with anything needing the user's decision.

The message covers, in template order:
- **Needs you** — anything requiring a decision or action: milestones reached (confirm the next one), Stage-3 escalations, and every `For you` item from the cycles.
- **Milestone hit** — objectives that reached their milestone this run.
- **Moved** — each objective cycled: one line on what shifted and what was done.
- **Stalled** — objectives at stage 2–3, with the escalation taken.
- **Skipped** — one-line list of what wasn't due and why.

Empty sections are omitted. See the template for the exact layout, section rules, and a filled example.

## Step 7 — save

Once every due objective has cycled and the summary is sent, run the `save` skill (`/save`) to commit and push the run's changes — updated objective files (Cycle logs, metric values, stall trackers, `Last cycle`), any new tasks, research files, project `memory.md` entries, the regenerated `TASKS.md`, and the refresh log.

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

- **Doesn't author or restructure objective files** — that's `project-objective`. It only appends `Cycle log`/`Learnings` and updates metric values, `Stall tracker`, `Last cycle`.
- **Doesn't run Perplexity directly** — always delegates to `project-research`.
- **Doesn't take outward-facing actions autonomously** — those are surfaced for confirmation.
- **Doesn't write assistant session memory** — that's the `memory` skill. Project history goes to `project-memory`; the refresh log is structured state, not narrative memory.
