# Objective File Template

Use this template for `projects/<project>/objectives/<slug>.md`.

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
