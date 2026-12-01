#!/usr/bin/env bash
set -euo pipefail

: "${SPECSTREAM_API_KEY:?Set SPECSTREAM_API_KEY before running this script}"

echo "1. Live Web Search (Fast Tier, \$1 per 1,000 calls)"
curl -sS -X POST "https://api.specstream.ai/v1/web-search" \
  -H "Authorization: Bearer ${SPECSTREAM_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "q": "Acme Corp acme.com pricing enterprise customers funding",
    "speed": "fast",
    "num": 5,
    "compact": true,
    "source_max_chars": 2500
  }' | python3 -m json.tool

echo ""
echo "2. Structured Page Extract (\$0.80 per 1,000 pages, empty pages not charged)"
curl -sS -X POST "https://api.specstream.ai/v1/extract" \
  -H "Authorization: Bearer ${SPECSTREAM_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "urls": ["https://specstream.ai/pricing"],
    "format": "markdown",
    "query": "pricing tiers enterprise plan",
    "max_chars": 4000
  }' | python3 -m json.tool

echo ""
echo "3. Multi-Query Batch Search"
curl -sS -X POST "https://api.specstream.ai/v1/web-search/batch" \
  -H "Authorization: Bearer ${SPECSTREAM_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "questions": [
      {"id": "row1-funding", "q": "Anthropic Series D funding", "speed": "fast", "num": 5},
      {"id": "row1-hiring", "q": "site:anthropic.com careers engineering", "speed": "fast", "num": 5}
    ]
  }' | python3 -m json.tool

echo ""
echo "4. Google Custom Search Drop-In (\$1 per 1,000 calls)"
curl -sS "https://api.specstream.ai/customsearch/v1?key=${SPECSTREAM_API_KEY}&q=specstream+live+web+data&num=5" | python3 -m json.tool

echo ""
echo "5. Subprocessor Ready-List Sample (no key required)"
curl -sS "https://specstream.ai/v1/data/lists/sample?page=/data/subprocessors/vendor/datadog&format=json" | python3 -m json.tool
