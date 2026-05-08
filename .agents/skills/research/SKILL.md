---
name: research
description: Research any topic — schools, services, products, providers, market data, technical approaches, trends. Use when external information is needed.
allowed-tools: Bash(.agents/skills/plex/perplexity-search.sh *), WebFetch, Read, Write, Glob, Grep
---

# Research

## Tool Priority

**Always use Perplexity first.** WebFetch is supplementary.

1. **Perplexity API** — Primary tool for all research. Call via `.agents/skills/plex/perplexity-search.sh` (see [perplexity-reference.md](perplexity-reference.md) for API details).
   - Start with `sonar` for most questions, escalate to `sonar-pro` for deep dives
   - Use `search_recency_filter` for time-sensitive topics
   - Run 2-3 parallel queries with different angles for thorough coverage

2. **WebFetch** — Pull specific pages for deeper detail after finding URLs

## Process

1. **Clarify** — Restate the question. Confirm scope. **Identify the project** if applicable so output routes to the right directory (see Save Rules).
2. **Search** — Run Perplexity queries (parallel when possible)
3. **Synthesize** — Structure findings per output format below
4. **Save** — Route to the right directory based on project scope (see Save Rules below)

## Output Format

```
## [Topic]

### Key Findings
- Bullet point summary (3-5 points)

### Details
[Deeper context organized by subtopic]

### Sources
- [Source 1](url)
- [Source 2](url)

### Recommended Next Steps
- What to do with this information
```

## Save Rules

**Always save** as `YYYY-MM-DD-<concise-name>.md` (kebab-case, one or two words).

Choose the directory based on scope:

- **Project-scoped** — `projects/<project-name>/research/YYYY-MM-DD-<name>.md`
  - Use when the research belongs to a specific project (e.g., investments, personal-website).
  - If the user invokes this skill from a clear project context, use that project's directory automatically.
  - If ambiguous, ask: "Should this go under a project, or root research?"
- **Cross-cutting / no project** — `research/YYYY-MM-DD-<name>.md`
  - Use for general research that doesn't belong to one project.

**Append vs new file:**
- For one-off research → new dated file as above.
- For ongoing tracking of a topic listed in `DAILY.md` → append a new dated section to the topic's existing tracking file (the `daily` skill handles this routing). Don't create a new file per refresh.

If research updates ongoing context, offer to update the relevant file under `context/`.

## Research Categories

For category-specific checklists, see [categories.md](categories.md).
