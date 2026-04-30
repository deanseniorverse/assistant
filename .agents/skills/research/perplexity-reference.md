# Perplexity API Reference

## How to Call

Use the local wrapper script to call the Perplexity API. The API key is available as `$PERPLEXITY_API_KEY`.

```bash
.agents/skills/perplexity/perplexity-search.sh \
  --question "YOUR QUESTION HERE"
```

## Models

| Model | Use Case |
|-------|----------|
| `sonar` | Default. Fast, good for most questions. |
| `sonar-pro` | Deeper research, complex multi-step questions. |
| `sonar-reasoning` | Questions requiring analysis or reasoning, not just retrieval. |

## Parameters

- `search_recency_filter`: `"day"`, `"week"`, or `"month"` — for news, funding rounds, recent hires
- `return_related_questions`: `true` — get follow-up question suggestions

Example with recency filter:
```bash
.agents/skills/perplexity/perplexity-search.sh \
  --model sonar \
  --recency week \
  --question "YOUR QUESTION HERE"
```

## Response Parsing

Default output prints the answer followed by citations.
Use `--json` for full response JSON.
Use `--citations-only` for only the source URLs.

## Tips
- Keep questions specific and well-scoped
- For investor/company research, include the full company name and context
- For market sizing, ask for the data sources explicitly
- Chain queries: broad `sonar` first, then `sonar-pro` on the most promising thread
