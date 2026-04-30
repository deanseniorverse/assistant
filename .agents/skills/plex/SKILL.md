---
name: plex
description: Perplexity API helper for making search queries through a stable local script.
user-invocable: true
---

# Perplexity API

Call Perplexity through the local wrapper script. API key: `$PERPLEXITY_API_KEY`.

```bash
.agents/skills/perplexity/perplexity-search.sh \
  --question "YOUR QUESTION HERE"
```

For deeper research:

```bash
.agents/skills/perplexity/perplexity-search.sh \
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
