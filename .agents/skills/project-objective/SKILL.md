---
name: project-objective
description: |-
  Create and manage objectives — the never-ending goals that drive a project — and the milestones that mark progress toward them. Use when defining what a project is aiming at, setting or advancing a milestone, recording a metric reading, or completing/pausing an objective. Triggers: "set an objective", "what are we aiming for", "advance the milestone", "this objective is done", "new goal for <project>".
---

# Project Objective

## The model: Objective → Milestone → Task

Three tiers, each a different altitude:

| Tier | What it is | Lifecycle | Owned by |
|---|---|---|---|
| **Objective** | The never-ending aim of a project, anchored on a North Star metric. | Never closes on its own — completed explicitly. | this skill |
| **Milestone** | The current measurable, time-boxed target on the North Star. | Completes, then resets higher. | this skill (a section of the objective file) |
| **Task** | A discrete move toward the current milestone. | Completes. | `project-task` |

You never "finish" *be healthy* — but you do finish *run 20km/week this quarter*, then raise the bar. The objective is the standing aim; the milestone is the rotating target; tasks are the moves. The `daily` skill schedules cycles; `project-cycle` runs each one and keeps the objective moving.

## Where objectives live

```
projects/<project>/objectives/<slug>.md
```

One file per objective. A project can hold several (e.g. `health` → `fitness.md`, `sleep.md`, `diet.md`). Every objective belongs to a project — if the project doesn't exist, scaffold it with `/project` first. Nothing in this system happens outside a project and an objective.

## Objective file format

```markdown
# <Objective Title>

**Project:** <project-name>
**Slug:** <kebab-case-id>
**Status:** 🟢 on-track
**Cadence:** everytime | Nx-daily | HH:MM | weekly
**Created:** YYYY-MM-DD
**Last cycle:** —

## Aim
The never-ending goal in 1–2 sentences — what "good" looks like and why it matters.
This rarely changes.

## North Star
The lagging metric that ultimately measures the aim.
- **Metric:** <name, e.g. MRR>
- **Current:** <value> · as of YYYY-MM-DD
- **Direction:** higher is better | lower is better

## Leading indicators
The drivers the loop acts on each cycle — they move before the North Star does.
- <metric> — current: <value>
- <metric> — current: <value>

## Current milestone
The concrete, time-boxed target on the way. Completes, then resets higher.
- **Target:** <North Star metric> reaches <value>
- **Baseline:** <North Star value when this milestone was set>
- **Deadline:** YYYY-MM-DD
- **Set:** YYYY-MM-DD
- **Progress:** <current> / <target>  (NN%)

## Plan
The current working hypothesis for hitting the milestone. Revised when the loop learns.
- <strategy point>
- <strategy point>

## Stall tracker
- **Stage:** 0 execute
- **Flat since:** —

## Learnings
Distilled playbook — what moves the metric and what doesn't. Append-only; the loop
consults this before every decision so it never repeats a dead approach.
- (none yet)

## Milestone history
- (none yet)

## Cycle log
One entry per loop cycle. Append-only — never edit or reorder past entries.

### YYYY-MM-DD HH:MM — cycle 1 (created)
- Baseline recorded. First milestone set.
```

### Status values

- 🟢 **on-track** — progressing toward the milestone
- 🟡 **watch** — slowing; stall stage 1
- 🔴 **stalled** — stall stage 2–3
- ⚪ **paused** — temporarily out of the loop
- ✅ **completed** — the aim is achieved; no further milestones (add `**Completed:** YYYY-MM-DD`)
- ⬛ **dropped** — abandoned (note why in a final Cycle log entry)

The `daily` loop skips ⚪, ✅, and ⬛ objectives.

### Cadence

How often the `daily` loop runs a cycle. Values: `everytime`, `Nx-daily` (e.g. `2x-daily`), `HH:MM` (24h), `weekly`. Semantics are defined and enforced by the `daily` skill — this is just where the value is stored. Default to `everytime` unless the objective genuinely moves slowly (then `weekly`).

### Progress

`Progress` = `(current − baseline) / (target − baseline)`, clamped to 0–100%. The `Baseline` field exists so progress is measured from where the milestone *started*, not from zero.

## Actions

**Read project memory first.** Before any of these actions, read the last 7 days of *both* `projects/<project>/memory/YYYY-MM-DD.md` (project-level) and `projects/<project>/memory/YYYY-MM-DD-<objective-slug>.md` (this objective's history) — newest first, stop early. See `project-memory` § *When to read*.

### Create an objective

1. Run `date '+%Y-%m-%d'`.
2. Gather (ask or infer):
   - **Project** — must exist (`/project` to scaffold if not).
   - **Title** and **Slug** (kebab-case, stable).
   - **Aim** — the never-ending goal.
   - **North Star** — a *lagging* metric (an outcome: MRR, weight, VO2 max — not an activity count), its current value, and direction.
   - **Leading indicators** — the drivers you can act on (outreach/week, workouts/week).
   - **First milestone** — target value + deadline. Set `Baseline` to the current North Star value.
   - **Plan** — the initial approach.
   - **Cadence**.
3. `mkdir -p projects/<project>/objectives` if needed.
4. Write the file from the template. Cycle log gets a `cycle 1 (created)` entry.
5. Confirm. Suggest `/project-task` to seed the first tasks; note the `daily` loop will pick the objective up on its cadence.
6. Log a `[objective]` entry via `project-memory`.

### Advance the milestone (milestone reached)

When `Progress` hits 100% (the North Star reached the target):

1. Move the milestone into `## Milestone history` as `✓ <target> — reached YYYY-MM-DD (N days)`.
2. Decide **with the user** — raising the bar is judgment, not automatic:
   - **Set the next milestone** — write a new `## Current milestone` (new `Baseline` = current value, new target, new deadline). Reset `Stall tracker` to Stage 0, Status 🟢.
   - **Or complete the objective** — see *Complete an objective*.
3. Append a Cycle log entry; log a `[milestone]` entry via `project-memory`.

### Reshape the milestone (Stage 3 stall)

When the loop escalates to Stage 3, the milestone may be unrealistic. With the user, rewrite the target and/or deadline. Move the old one to history noting `reshaped — original was <X>`. Reset the `Stall tracker`. Append a Cycle log entry.

### Log a metric reading

Update `North Star → Current` and leading-indicator values with a fresh as-of date. The loop does this each cycle; do it standalone when the user reports a number outside a cycle.

### Complete an objective

Trigger: a milestone is reached and the user judges the aim fully achieved, or the user retires the objective as done.

1. Status → ✅ **completed**; add `**Completed:** YYYY-MM-DD` to the header.
2. Final Cycle log entry summarizing the journey — milestones hit, time taken.
3. Log an `[objective-complete]` entry via `project-memory`.
4. Keep the file — it's history. The loop skips it automatically.
5. If every objective in the project is now ✅/⬛, suggest archiving the project (`/project`).

### Pause / Drop

- **Pause** — Status → ⚪, note why. The loop skips it until resumed.
- **Drop** — Status → ⬛, final Cycle log entry + `project-memory` entry explaining why. Keep the file.

## The Cycle log & Learnings contract

The `daily` skill writes `## Cycle log` and `## Learnings` during loop cycles — this skill owns their **format**. Both are **append-only**: never edit or reorder past Cycle log entries; a correction goes in a new entry as `Correction to cycle N: ...`. The Cycle log is the objective's attempt memory (so failed moves are never retried); Learnings is the distilled playbook.

## Rules

- **One concern per objective.** If it needs two unrelated North Stars, split it into two objectives.
- **Every objective belongs to a project.** No project → `/project` first.
- **North Star is a lagging metric** — an outcome, not an activity. Activity counts are leading indicators.
- **The Aim is durable; the Milestone rotates.** Never silently "finish" an Aim — complete it explicitly.
- **Append-only** Cycle log and Learnings.
