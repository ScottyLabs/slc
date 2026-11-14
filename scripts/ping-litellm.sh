#!/usr/bin/env bash
# Checks that the ScottyLabs AI gateway is reachable and that this repository's LiteLLM key works. Run it with the key injected:
#
#   secretspec run -P dev -- ./scripts/ping-litellm.sh [model]
set -euo pipefail

: "${LITELLM_API_KEY:?LITELLM_API_KEY is not set. Run this script through secretspec run.}"
base="${LITELLM_BASE_URL:-https://litellm.scottylabs.org}"
base="${base%/}"

echo "Gateway: $base"
echo -n "Health:  "
curl -fsS "$base/health/liveliness"
echo

models="$(curl -fsS -H "Authorization: Bearer $LITELLM_API_KEY" "$base/v1/models")"
echo "Models available to this key:"
echo "$models" | jq -r '.data[].id' | sed 's/^/  /'

model="${1:-claude-haiku-5-5}"
echo "Sending a test message to $model..."
curl -sS --fail-with-body "$base/v1/chat/completions" \
  -H "Authorization: Bearer $LITELLM_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$(jq -n --arg model "$model" \
    '{model: $model, max_tokens: 20, messages: [{role: "user", content: "Reply with the word pong."}]}')" |
  jq -r '.choices[0].message.content // .error.message'
