# SpecStream for Clay

[![SpecStream Authority](https://api.specstream.ai/v1/badge/authority?domain=specstream.ai)](https://specstream.ai/tools/backlink-checker?domain=specstream.ai)

Five HTTP API columns that put SpecStream, the live web data engine, inside any Clay table: live web search, clean page text, domain authority and referring domains, SaaS sub-processors with GLEIF LEI, and a cited research brief per account. Every value comes back with the page it was read from.

Copy a template, paste your key, run the column.

## What it costs

| Clay column | SpecStream route | SpecStream price | Same job elsewhere |
|---|---|---|---|
| Live web search | `GET /v1/web-search?speed=fast` | **$1 per 1,000 searches** | Exa $4 (`lite`) to $7 (`auto`), Tavily $8 per 1,000 basic searches |
| Page text as Markdown | `POST /v1/extract` | **$0.80 per 1,000 pages** | Exa contents and Parallel extract $1 per 1,000 |
| Domain authority | `GET /v1/authority` | **$0.50 per 1,000 calls** of up to 10 domains | SEO suite subscriptions |
| Referring domains | `GET /v1/backlinks` | **$4 per 1,000 calls** | SEO suite subscriptions |
| Sub-processors with LEI | `GET /v1/data/dora/subprocessors` | **$0.05 per lookup** | Manual trust center reading |
| Cited account brief | `POST /v1/research` | **$0.10 per quick report** | A Claygent prompt chain per row |

Rival prices are from their public pricing pages as listed on [specstream.ai/vs](https://specstream.ai/vs). A search returns up to 10 results. A page that gives no text and a domain with no tracked sub-processor list are not charged.

New accounts get **$2 of credit on sign-up, no card**: [specstream.ai/signup](https://specstream.ai/signup?utm_source=github&utm_campaign=specstream-for-clay). That is 2,000 fast searches, 2,500 pages or 4,000 authority calls.

## Set up once (two minutes)

1. Sign up and create an API key in [Agents & API](https://specstream.ai/workspace/keys). Give it **Authorize paid work** and a spending limit.
2. In Clay, open a table, click **Add enrichment**, search **HTTP API**, then **Select header account** and **+ Add account**.
3. Add the header `Authorization` with the value `Bearer YOUR_SPECSTREAM_API_KEY` and `Content-Type` with `application/json`. Name the account SpecStream and save. Every HTTP API column can now use it.

## The five columns

Each file in [`templates/`](./templates/) gives the Method, Endpoint, Headers, Query string or Body, and the field paths to return. `{{Company Domain}}` means insert that Clay column: type `/` in the field and pick it.

### 1. Live web search per row: [`01-live-web-search-fast.json`](./templates/01-live-web-search-fast.json)

```
Method:        GET
Endpoint:      https://api.specstream.ai/v1/web-search
Query string:  q = {{Company Name}} {{Company Domain}} latest funding round
               speed = fast
               num = 5
Field paths:   data.sources[0].url, data.sources[0].title, data.sources[0].snippet, data.sources[0].published
```

The search engine first on WideSearch and at 99 on SimpleQA Verified ([benchmarks](https://specstream.ai/benchmarks)), with a median of 937 ms on the fast tier. Add `include_domains=linkedin.com,crunchbase.com` to keep results to those sites. Drop `speed=fast` for the default tier ($5 per 1,000), which adds `data.answer.value` and `data.answer.page`: one direct answer and the page behind it.

### 2. Pricing, careers or home page as clean Markdown: [`02-website-page-extract.json`](./templates/02-website-page-extract.json)

```
Method:    POST
Endpoint:  https://api.specstream.ai/v1/extract
Body:      {"urls": ["https://{{Company Domain}}/pricing"], "format": "markdown",
            "query": "plans, prices per seat, enterprise tier", "max_chars": 4000}
Field paths: data.results[0].status, data.results[0].text, data.results[0].title, data.results[0].emails
```

Up to 20 URLs per call. `query` keeps only the passages that answer it, ready for a Clay AI column. A page that is slow or refuses a plain read comes from SpecStream's own dated copy or a real browser read.

### 3. Authority and referring domains: [`03-domain-authority-and-referring-domains.json`](./templates/03-domain-authority-and-referring-domains.json)

```
Method:    GET
Endpoint:  https://api.specstream.ai/v1/authority?domains={{Company Domain}}
Field paths: data.results[0].domain_authority, data.results[0].global_rank, data.results[0].referring_domains

Method:    GET
Endpoint:  https://api.specstream.ai/v1/backlinks?target={{Company Domain}}&mode=domains&limit=10
Field paths: data.counts.referring_domains, data.referring_domains[0].domain, data.top_anchors[0].text
```

Read from SpecStream's own link graph of 223.9 million scored domains, so it answers in well under a second. Tier accounts by real web presence before a rep spends a minute on them.

### 4. SaaS sub-processors with GLEIF LEI: [`04-dora-subprocessors-lei.json`](./templates/04-dora-subprocessors-lei.json)

```
Method:    GET
Endpoint:  https://api.specstream.ai/v1/data/dora/subprocessors?domain={{Company Domain}}&format=json
Field paths: subprocessors_count, provider.provider_lei, provider.ultimate_parent_lei,
             rows[0].subprocessor_name, rows[0].subprocessor_lei, rows[0].source_url
```

Rows follow the EU DORA Register of Information templates B_05.01 and B_05.02, with Level 1 LEI and ultimate parent LEI. This route answers at the top level, not under `data`. Schedule the column weekly and compare `subprocessors_count` with last week: a vendor that adds or drops a sub-processor is a reason to write that week. Try one domain free at [specstream.ai/tools/subprocessor-lookup](https://specstream.ai/tools/subprocessor-lookup).

### 5. A cited brief per account: [`05-cited-account-brief.json`](./templates/05-cited-account-brief.json)

```
Column "Start brief"
Method:    POST
Endpoint:  https://api.specstream.ai/v1/research
Body:      {"input": "Account brief for {{Company Name}} ({{Company Domain}}): what they sell, to whom,
            pricing, recent funding, leadership changes, hiring, and tools they use. Cite every fact.",
            "depth": "quick"}
Field paths: data.id, data.status

Column "Read brief" (run when Brief ID is filled)
Method:    GET
Endpoint:  https://api.specstream.ai/v1/research/{{Brief ID}}
Field paths: data.status, data.report.content, data.report.citations, data.report.sources
```

A written brief from the live web with the page behind each cited sentence. If `data.status` is not `completed` yet, rerun the second column a minute later.

## Try it from a terminal

```bash
export SPECSTREAM_API_KEY=your_key
bash examples/clay-http-api-quickstart.sh acme.com "Acme"
```

## More

* Clay guide, step by step: [specstream.ai/docs/integrations/clay](https://specstream.ai/docs/integrations/clay)
* Full API reference for agents: [specstream.ai/agents.md](https://specstream.ai/agents.md)
* Drop in routes for Exa, Tavily, Serper, SerpApi, Firecrawl and Google Custom Search: change the base address and the key, keep your code.

## Free tools and the MCP server

In the browser, no signup:

* [Token tax calculator](https://specstream.ai/tools/token-tax-calculator): how many tokens a search reply puts in front of your model, and what that costs. Measured script and results: [web-search-api-benchmarks/token-tax](https://github.com/Specstreamai/web-search-api-benchmarks/tree/main/token-tax).
* [Backlink checker](https://specstream.ai/tools/backlink-checker): authority, rank, referring domains and anchors for any domain.
* [Domain profile, stripe.com](https://specstream.ai/data/domain/stripe.com): the public page for one domain, with its authority, referring domains, rank and top backlinks.
* [DORA subprocessor check](https://specstream.ai/tools/dora-subprocessor-check): a SaaS vendor's subprocessors with their LEIs, as Register of Information rows.
* [Google CSE migrator](https://specstream.ai/tools/google-cse-migrator): run a Custom Search query on the drop in endpoint in the browser.

For agents:

* MCP server: `https://api.specstream.ai/mcp` (Streamable HTTP, Bearer key or OAuth) gives an agent the same calls. Setup for each client: [specstream.ai/docs/mcp](https://specstream.ai/docs/mcp).

## License

MIT. Copyright (c) 2026 SpecStream SAS. See [`LICENSE`](./LICENSE).
