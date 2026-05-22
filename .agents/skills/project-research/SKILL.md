---
name: project-research
description: |-
  Research a topic in service of a project or objective — markets, competitors, services, products, technical approaches, trends — and save the findings into that project. Perplexity-first. Use when external information is needed to move a project forward, or when the daily loop escalates a stalled objective to explore new approaches. Triggers: "research X for <project>", "find approaches to Y", "explore options".
---

# Project Research

All research is **project-scoped**. Findings always land inside a project, in service of one of its objectives. There is no unscoped research — if a question doesn't belong to a project, the project should be created first (`/project`).

## Tool priority

**Always use Perplexity first.** WebFetch is supplementary.

1. **Perplexity** — primary tool. Always go through the **`plex` skill** — it is the single source of truth for how this repo calls Perplexity (script, models, parameters). Never call the script directly.
   - Start with `sonar`; escalate to `sonar-pro` for deep dives.
   - Use the recency filter for time-sensitive topics.
   - Run 2–3 parallel queries from different angles for thorough coverage.
2. **WebFetch** — pull specific pages for detail once URLs are known.

## Process

1. **Scope** — restate the question. **Identify the project and objective** it serves. If there's no project for it, stop and have one created (`/project`) — research doesn't happen unscoped.
2. **Read project memory** — last 7 days of `projects/<project>/memory/YYYY-MM-DD.md` (project-level) and `projects/<project>/memory/YYYY-MM-DD-<objective-slug>.md` (objective-scoped), newest first, stop early. Check whether this has been investigated before or whether a related decision was already made. See `project-memory` § *When to read*.
3. **Search** — run Perplexity queries (parallel when possible).
4. **Synthesize** — structure findings per the output format below.
5. **Save** — write into the project's `research/` directory.
6. **Route back** — point the findings at the objective they serve (see *Feeding an objective*).

## Output format

```
## [Topic]

### Key findings
- 3–5 bullet summary

### Details
[Deeper context organized by subtopic]

### Sources
- [Source 1](url)
- [Source 2](url)

### Recommended next steps
- What to do with this — concretely, for the objective it serves
```

## Save rules

Always save as `projects/<project>/research/YYYY-MM-DD-<concise-name>.md` (kebab-case, one or two words; date is creation date).

**Append vs new file:**
- One-off research → new dated file as above.
- Refresh of an objective's ongoing question → the `daily` loop handles routing; append a new dated section rather than creating a fresh file each time.

## Feeding an objective

When the `daily` loop escalates a **stalled objective** to Stage 2 (Explore), it calls this skill. In that mode:

1. The question is framed around the stall: *"What approaches could move `<North Star metric>` given the current Plan has stalled?"* — scoped to that objective.
2. Save the findings to the objective's project `research/`.
3. Surface the concrete candidate approaches so the loop can **revise the objective's `## Plan`** and append a `## Learnings` note about what was ruled in or out.

Research in this mode exists to break a plateau — bias toward approaches that are genuinely different from what's already been tried (the objective's Cycle log shows that).

## Research categories

For category-specific checklists, see [references/categories.md](references/categories.md).
