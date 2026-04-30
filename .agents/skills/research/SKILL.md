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

1. **Clarify** — Restate the question. Confirm scope.
2. **Search** — Run Perplexity queries (parallel when possible)
3. **Synthesize** — Structure findings per output format below
4. **Save** — Always save to `research/YYYY-MM-DD-Topic-Name.md`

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
- Always save to: `research/YYYY-MM-DD-Topic-Name.md`
- If research updates ongoing context, offer to update the relevant file under `context/`

## Research Categories

For category-specific checklists, see [categories.md](categories.md).
