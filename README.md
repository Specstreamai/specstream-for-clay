# SpecStream: The live web data engine.

One platform to build, search, extract, enrich, map, and monitor data across the entire web.

This repository contains copy-paste Clay HTTP API column templates, quickstart scripts, and live signal feed endpoints for running SpecStream inside Clay at 50x lower cost than Claygent.

## Pricing Comparison

| Provider / Endpoint | Cost per 1,000 Calls / Rows | Notes |
|---|---|---|
| **SpecStream `/v1/web-search` (fast)** | **$1.00** | 50x cheaper than Claygent, up to 10 results, source URL and read time on every value |
| **SpecStream `/v1/extract`** | **$0.80** | Clean markdown and targeted passages; empty pages are not charged |
| **SpecStream `/v1/web-search` (default)** | **$5.00** | Direct synthesized `data.answer.value` and `data.answer.page` |
| **Claygent (typical Clay run)** | ~$50.00 | ~$0.05 per row across search and scrape steps |
| **Exa / Firecrawl / BuiltWith** | $5.00 to $499+/mo | Developer primitives or static databases without live trust center and permit diffs |

## Benchmarks

SpecStream ranks **#1 across 15 public web-search and extraction benchmarks** ([specstream.ai/benchmarks](https://specstream.ai/benchmarks)):

* **TRACE Extract v6:** 88.51% across 2,527 URLs
* **WideSearch:** 64.0 single-trial item F1 across all 200 tasks
* **SimpleQA Verified:** 99
* **Seal-0:** 66.7%
* **scrapingbench:** 40/40

## How to Use in Clay (4 Steps)

1. Open your Clay table and click **Add Enrichment** then **HTTP API**.
2. Open any JSON file in [`templates/`](./templates/) and copy its **Method**, **Endpoint**, **Headers**, and **Body** into the Clay HTTP API drawer.
3. Replace `{{YOUR_SPECSTREAM_API_KEY}}` with your key from [specstream.ai/workspace/signup](https://specstream.ai/workspace/signup) ($2 free credit on sign-up, no card required).
4. Map your Clay column variables (such as `{{Company Name}}` and `{{Company Domain}}`), run the column, and extract the listed response paths (such as `data.sources[0].url` or `data.results[0].text`) into new columns.

## Templates Included

| File | Use Case | Endpoint |
|---|---|---|
| [`templates/01-live-web-search-fast.json`](./templates/01-live-web-search-fast.json) | Live web search and company research ($1/1K fast, $5/1K default with direct answer) | `POST /v1/web-search` |
| [`templates/02-structured-page-extract.json`](./templates/02-structured-page-extract.json) | Clean markdown and targeted passage extraction ($0.80/1K pages) | `POST /v1/extract` |
| [`templates/03-subprocessor-ai-stack-enrichment.json`](./templates/03-subprocessor-ai-stack-enrichment.json) | Live SaaS AI and subprocessor stack enrichment from the [live directory of SaaS trust centers](https://specstream.ai/subprocessors) | `POST /v1/web-search`, `POST /v1/extract`, `GET /v1/data/lists/rows` |
| [`templates/04-batch-search-and-cse-dropin.json`](./templates/04-batch-search-and-cse-dropin.json) | Multi-query batch enrichment and drop-in endpoints for Google CSE, Exa, Tavily, Firecrawl, Serper, and Apify | `POST /v1/web-search/batch`, `GET /customsearch/v1` |
| [`templates/05-exclusive-signal-feeds.json`](./templates/05-exclusive-signal-feeds.json) | Exclusive live datasets Clay and BuiltWith lack (Subprocessor diffs, SEC Form D, Building Permits, Ecommerce Stores, H-1B, OSHA) | `GET /v1/data/lists/rows` and weekly CSV/JSON feeds |

Quickstart bash examples are in [`examples/clay-http-api-quickstart.sh`](./examples/clay-http-api-quickstart.sh).

## Plans and Direct Links

* **Free Trial ($2 credit on sign-up, no card):** [specstream.ai/workspace/signup](https://specstream.ai/workspace/signup)
* **Starter / Pro Pass ($49/mo or $490/yr with 2 months free):** 49,000 fast searches or 61,250 extracted pages, 5,000 ready-list rows/mo, 1,000 RPM. [Monthly Checkout](https://specstream.ai/v1/billing/credit-plans/checkout?plan=starter) | [Annual Checkout](https://specstream.ai/v1/billing/credit-plans/checkout?plan=starter&interval=year)
* **Growth ($199/mo or $1,990/yr):** 199,000 fast searches, 25,000 ready-list rows/mo, 2,000 RPM. [Monthly Checkout](https://specstream.ai/v1/billing/credit-plans/checkout?plan=growth)
* **Scale / Agency Pack ($499/mo or $4,990/yr with 2 months free):** 499,000 fast searches or 623,750 extracted pages, 100,000 ready-list rows/mo, 5,000 RPM, 50 members. [Monthly Checkout](https://specstream.ai/v1/billing/credit-plans/checkout?plan=scale) | [Annual Checkout](https://specstream.ai/v1/billing/credit-plans/checkout?plan=scale&interval=year)
* **Agency Partner Referral Program (30% recurring share for 12 months):** [specstream.ai/pricing](https://specstream.ai/pricing)

## More live tools and data

* **Google Custom Search migrator:** [specstream.ai/tools/google-cse-migrator](https://specstream.ai/tools/google-cse-migrator), with 15 stack guides at [specstream.ai/migrate/google-cse](https://specstream.ai/migrate/google-cse)
* **Comparison pages:** [specstream.ai/vs](https://specstream.ai/vs)
* **Subprocessor directory:** [specstream.ai/subprocessors](https://specstream.ai/subprocessors)
* **Benchmarks:** [specstream.ai/benchmarks](https://specstream.ai/benchmarks)

## License

MIT License. Copyright (c) 2026 SpecStream SAS. See [`LICENSE`](./LICENSE).
