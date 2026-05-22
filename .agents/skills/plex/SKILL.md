---
name: plex
description: Perplexity API helper for making search queries through a stable local script. The single way anything in this repo calls Perplexity.
user-invocable: true
allowed-tools: Bash(.agents/skills/plex/perplexity-search.sh *)
---

# Perplexity API

Call Perplexity through the local wrapper script. API key: `$PERPLEXITY_API_KEY`.

**This skill is the single source of truth for Perplexity calls in this repo.** Every skill that needs a search routes through here — none call the script directly.

```bash
.agents/skills/plex/perplexity-search.sh \
  --question "YOUR QUESTION HERE"
```

For deeper research:

```bash
.agents/skills/plex/perplexity-search.sh \
  --model sonar-pro \
  --recency week \
  --question "YOUR QUESTION HERE"
```

## Models

| Model             | Use Case                           |
| ----------------- | ---------------------------------- |
| `sonar`           | Default. Fast, most questions.     |
| `sonar-pro`       | Deep research, complex multi-step. |
| `sonar-reasoning` | Analysis or reasoning tasks.       |

## Key Parameters

- `search_recency_filter`: `"day"`, `"week"`, `"month"`
- `return_related_questions`: `true` for follow-ups

## Response

- Default output: answer text followed by a `Sources:` list
- Raw JSON: `--json`
- Citations only: `--citations-only`
