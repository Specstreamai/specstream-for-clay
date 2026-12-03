#!/usr/bin/env bash
# Runs the five SpecStream for Clay columns for one account from a terminal.
# Usage: bash examples/clay-http-api-quickstart.sh <domain> "<company name>"
set -euo pipefail
: "${SPECSTREAM_API_KEY:?Set SPECSTREAM_API_KEY first}"
DOMAIN="${1:-stripe.com}"
NAME="${2:-Stripe}"
API="https://api.specstream.ai"
AUTH=(-H "Authorization: Bearer ${SPECSTREAM_API_KEY}")

echo "1. Live web search, fast tier (\$1 per 1,000)"
curl -sS -G "$API/v1/web-search" "${AUTH[@]}" \
  --data-urlencode "q=${NAME} ${DOMAIN} latest funding round" \
  --data-urlencode "speed=fast" --data-urlencode "num=5" | python3 -m json.tool

echo "2. Pricing page as Markdown (\$0.80 per 1,000 pages)"
curl -sS -X POST "$API/v1/extract" "${AUTH[@]}" -H "Content-Type: application/json" \
  -d "{\"urls\": [\"https://${DOMAIN}/pricing\"], \"format\": \"markdown\", \"query\": \"plans and prices\", \"max_chars\": 4000}" \
  | python3 -m json.tool

echo "3a. Domain authority (\$0.50 per 1,000 calls)"
curl -sS -G "$API/v1/authority" "${AUTH[@]}" --data-urlencode "domains=${DOMAIN}" | python3 -m json.tool

echo "3b. Top referring domains (\$4 per 1,000 calls)"
curl -sS -G "$API/v1/backlinks" "${AUTH[@]}" --data-urlencode "target=${DOMAIN}" \
  --data-urlencode "mode=domains" --data-urlencode "limit=10" | python3 -m json.tool

echo "4. Sub-processors with LEI (\$0.05 per lookup)"
curl -sS -G "$API/v1/data/dora/subprocessors" "${AUTH[@]}" \
  --data-urlencode "domain=${DOMAIN}" --data-urlencode "format=json" | python3 -m json.tool

echo "5. Cited account brief (\$0.10 quick)"
ID=$(curl -sS -X POST "$API/v1/research" "${AUTH[@]}" -H "Content-Type: application/json" \
  -d "{\"input\": \"Account brief for ${NAME} (${DOMAIN}): what they sell, to whom, pricing, recent funding, leadership changes, hiring. Cite every fact.\", \"depth\": \"quick\"}" \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["data"]["id"])')
echo "Brief ${ID} started; reading until completed"
for _ in $(seq 1 30); do
  OUT=$(curl -sS "$API/v1/research/${ID}" "${AUTH[@]}")
  STATUS=$(printf '%s' "$OUT" | python3 -c 'import json,sys; print(json.load(sys.stdin)["data"]["status"])')
  if [ "$STATUS" = "completed" ] || [ "$STATUS" = "failed" ] || [ "$STATUS" = "cancelled" ]; then
    printf '%s' "$OUT" | python3 -c 'import json,sys; d=json.load(sys.stdin)["data"]; print(d["status"]); print((d.get("report") or {}).get("content",""))'
    break
  fi
  sleep 10
done
