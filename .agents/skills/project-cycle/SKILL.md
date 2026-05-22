---
name: project-cycle
description: |-
  Run one progress cycle on a single objective — assess the metrics, reflect on the last move, decide and execute the next, log the outcome, and climb the stall ladder when flat. The execution unit the daily loop calls; also invokable on demand to push one objective forward outside the loop. Triggers: "cycle <objective>", "advance <slug> now", "run a cycle on <objective>".
---

# Project Cycle

The execution unit: **one progress cycle on one objective**. The `daily` skill calls this for every due objective; you can also invoke it on demand (`/project-cycle <slug>`) to push a single objective forward outside the loop.

A cycle moves the objective one step closer to its current milestone, or — when stalled — escalates toward research and reconsideration. It writes to the objective file (Cycle log, Learnings, metrics, Stall tracker) and to `project-memory` when something project-significant happens. It does not author or restructure objective files (that's `project-objective`), run Perplexity directly (`project-research`), or take outward-facing actions autonomously (those are surfaced).

## Inputs

Either:
- An **objective slug** (and its project), or
- A path to the objective file `projects/<project>/objectives/<slug>.md`.

The caller (usually `daily`) supplies these. On demand, the user names the objective.

## Step 1 — load context

1. Read the **whole objective file**.
2. Load project memory — last 7 days, newest first, stop early:
   - **Project-level**: `projects/<project>/memory/YYYY-MM-DD.md` files.
   - **Objective-scoped**: `projects/<project>/memory/YYYY-MM-DD-<slug>.md` files.

When called by `daily`, the project-level memory was already loaded once for the project — use what the caller passes in and just load the objective-scoped files here. See `project-memory` § *When to read*.

## Step 2 — assess

- Read `North Star → Current` and the leading-indicator values. Update any you can determine now — compute, read project files, or run a check. If a value can only come from the user, keep the last known value and note it as a `For you` item.
- Compute the North Star **Δ since the last Cycle log entry** and **Progress** vs. the current milestone: `(current − baseline) / (target − baseline)`.

## Step 3 — reflect

- Read the most recent Cycle log entry: what was the last move, and what did it predict?
- Did the metrics move in response? Write the verdict — *worked / no effect / made it worse / too soon to tell*.
- Scan `## Learnings` and the loaded project memory so you never re-propose a known-dead approach.

## Step 4 — decide

Branch:
- **Milestone reached** (`Progress ≥ 100%`) → hand to `project-objective` (*Advance the milestone*): surface to the user — next milestone or complete the objective. Log this cycle and stop here.
- **On track** (North Star moved toward target, or leading indicators moving and it's still early) → **exploit**: pick the next move from `## Plan`. Stall stage returns to 0, Status 🟢.
- **Flat** (North Star Δ ≈ 0 when the Plan predicted movement) → climb the **stall ladder** (below).

## Step 5 — act or surface

- **Execute what you can autonomously**: run `project-research`, draft content, write or analyze code, compute, update project files.
- **Surface what needs the user**: anything outward-facing (sending messages, publishing, spending, anything that leaves the repo) is **surfaced for confirmation, never auto-done** — but prepare it (draft ready, link ready) so the user just approves.
- If a move is more than one sitting, create a task via `project-task` linked to this objective + milestone.
- Produce a clear split — **Did** (autonomous) vs. **For you** (needs the user).

## Step 6 — log

- Append a **Cycle log** entry to the objective file (format below).
- Update `North Star → Current`, leading-indicator values, and as-of dates.
- Update `## Stall tracker` (stage + flat-since) and the Status emoji.
- If anything was confirmed, append a line to `## Learnings`.
- Update the `Last cycle:` header field.
- If the cycle produced a project-significant event (milestone reached, objective completed, key decision, blocker, pivot), delegate to `project-memory` — write to the **objective-scoped** file `YYYY-MM-DD-<slug>.md` for single-objective events, or the **project-level** file `YYYY-MM-DD.md` for cross-cutting ones.

The caller (e.g. `daily`) is responsible for the per-cycle refresh log line in root `memory/YYYY-MM-DD.md`.

### Cycle log entry format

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

## Return value

Return a structured summary so the caller (`daily`) can assemble the digest per `daily/output-template.md`:

- `objective`: title and slug
- `status`: emoji + name
- `metric`: name, current value, Δ
- `progress`: percent
- `did`: one line — what ran autonomously
- `for_you`: list of items needing the user (or empty)
- `milestone_reached`: bool — if true, the proposed-next or completion ask
- `stage`: 0–3
- `escalation`: text if stage 2–3, else null

On demand (no `daily` caller), print the same fields directly to the user.

## What this skill does NOT do

- **Doesn't author or restructure objective files** — that's `project-objective`. It only appends `Cycle log` / `Learnings` and updates metric values, `Stall tracker`, `Last cycle`.
- **Doesn't run Perplexity directly** — always delegates to `project-research`.
- **Doesn't take outward-facing actions autonomously** — those are surfaced.
- **Doesn't manage scheduling** — that's `daily`. This skill runs one cycle when invoked.
- **Doesn't write the run summary** — the caller assembles the digest from cycle return values.
