#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  perplexity-search.sh --question "..." [options]

Options:
  -q, --question TEXT        User question to send to Perplexity. Required.
  -m, --model NAME           Model to use. Default: sonar
  -s, --system TEXT          System prompt. Default asks for concise answers with citations.
  -r, --recency VALUE        search_recency_filter: day, week, or month
      --related              Set return_related_questions=true
      --json                 Print the raw JSON response
      --citations-only       Print citations only
  -h, --help                 Show this help text

Environment:
  PERPLEXITY_API_KEY must be set.
EOF
}

question=""
model="sonar"
system_prompt="Be precise and concise. Cite sources."
recency=""
return_related="false"
output_mode="pretty"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -q|--question)
      question="${2:-}"
      shift 2
      ;;
    -m|--model)
      model="${2:-}"
      shift 2
      ;;
    -s|--system)
      system_prompt="${2:-}"
      shift 2
      ;;
    -r|--recency)
      recency="${2:-}"
      shift 2
      ;;
    --related)
      return_related="true"
      shift
      ;;
    --json)
      output_mode="json"
      shift
      ;;
    --citations-only)
      output_mode="citations"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "${PERPLEXITY_API_KEY:-}" ]]; then
  env_file="${HERMES_HOME:-$HOME/.hermes}/.env"
  if [[ -f "$env_file" ]]; then
    PERPLEXITY_API_KEY="$(python3 - "$env_file" <<'PY'
import re
import sys
path = sys.argv[1]
for line in open(path, errors="ignore"):
    match = re.match(r"^PERPLEXITY_API_KEY=(.*)$", line.strip())
    if match:
        value = match.group(1).strip().strip('"').strip("'")
        if value:
            print(value)
            break
PY
)"
    export PERPLEXITY_API_KEY
  fi
fi

if [[ -z "${PERPLEXITY_API_KEY:-}" ]]; then
  echo "PERPLEXITY_API_KEY is not set." >&2
  exit 1
fi

if [[ -z "$question" ]]; then
  echo "--question is required." >&2
  usage >&2
  exit 1
fi

if [[ -n "$recency" ]]; then
  case "$recency" in
    day|week|month) ;;
    *)
      echo "--recency must be one of: day, week, month" >&2
      exit 1
      ;;
  esac
fi

payload="$(jq -n \
  --arg model "$model" \
  --arg system_prompt "$system_prompt" \
  --arg question "$question" \
  --arg recency "$recency" \
  --argjson return_related "$return_related" \
  '{
    model: $model,
    messages: [
      {role: "system", content: $system_prompt},
      {role: "user", content: $question}
    ]
  }
  + (if $recency != "" then {search_recency_filter: $recency} else {} end)
  + (if $return_related then {return_related_questions: true} else {} end)')"

response_file="$(mktemp)"
trap 'rm -f "$response_file"' EXIT

http_code="$(
  curl -sS \
    -o "$response_file" \
    -w "%{http_code}" \
    https://api.perplexity.ai/chat/completions \
    -H "Authorization: Bearer $PERPLEXITY_API_KEY" \
    -H "Content-Type: application/json" \
    -d "$payload"
)"

if [[ ! "$http_code" =~ ^2 ]]; then
  echo "Perplexity API request failed with HTTP $http_code" >&2
  cat "$response_file" >&2
  exit 1
fi

case "$output_mode" in
  json)
    cat "$response_file"
    ;;
  citations)
    jq -r '.citations[]? // empty' "$response_file"
    ;;
  pretty)
    jq -r '
      .choices[0].message.content,
      (if (.citations | length) > 0 then
        "\nSources:",
        (.citations[] | "- " + .)
      else empty end)
    ' "$response_file"
    ;;
esac
