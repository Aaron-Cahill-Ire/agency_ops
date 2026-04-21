# Tool Landscape

What we evaluated for each capability, what we chose, and why. Updated when new options emerge or existing ones change materially.

---

## Reporting and data aggregation

### What we evaluated

| Tool | Cost | What it does | Why we rejected it |
|------|------|-------------|-------------------|
| **Supermetrics** | $69–$699/month | Pulls ad data into Sheets, Looker, BigQuery | Recurring cost adds up fast for a small agency. The free tier is too limited. We only need weekly pulls for a handful of clients — the MCP servers do this without a subscription. |
| **Funnel.io** | $500+/month | ETL for marketing data, normalises across platforms | Designed for enterprise data warehousing. Massive overkill for an agency running 5–15 client accounts. |
| **Whatagraph** | $200+/month | Automated client reporting dashboards | Pretty dashboards, but locks you into their template system. We want narrative reports in our own voice, not widget grids. |
| **AgencyAnalytics** | $79–$479/month | White-label reporting for agencies | Per-client pricing gets expensive. The dashboards are generic. Our weekly briefs are more useful than another dashboard login for clients. |

### What we chose

**Meta Ads MCP** ([gomarble-ai/facebook-ads-mcp-server](https://github.com/gomarble-ai/facebook-ads-mcp-server)) + **Google Ads MCP** ([googleads/google-ads-mcp](https://github.com/googleads/google-ads-mcp)) + **LinkedIn Ads MCP** ([danielpopamd/linkedin-ads-mcp](https://github.com/danielpopamd/linkedin-ads-mcp)).

All open-source, self-hosted, read-only by default. Zero monthly cost. The trade-off: you run the servers yourself and maintain auth tokens (see [MAINTENANCE.md](../MAINTENANCE.md)). For a small agency pulling data weekly for a handful of clients, this is the right trade-off.

---

## Ad auditing

### What we evaluated

| Tool | Cost | What it does | Why we rejected it |
|------|------|-------------|-------------------|
| **TrueClicks** | $150+/month | Automated Google Ads auditing | Google-only. Good product, but the per-account pricing doesn't scale for agencies managing multiple clients. Our tracking-qa skill covers the structural checks we care about across platforms. |
| **Optmyzr** | $208+/month | Google Ads optimisation and auditing suite | Powerful but expensive. Optimisation features overlap with platform-native tools. We need auditing, not auto-optimization. |

### What we chose

**claude-ads** ([AgriciDaniel/claude-ads](https://github.com/AgriciDaniel/claude-ads)) — a community Claude Code skill that runs 250+ checks across platforms. Complements our custom tracking-qa skill which focuses specifically on GTM/Stape/GA4 infrastructure rather than campaign structure.

---

## Tracking and tag management

### What we evaluated

| Tool | Cost | What it does | Why we rejected it |
|------|------|-------------|-------------------|
| **Synter** (now Tag Inspector) | $200+/month | Tag auditing and monitoring | Expensive recurring cost for something we need periodically, not continuously. Our tracking-qa skill covers the checks that matter on-demand. |
| **ObservePoint** | Custom pricing | Enterprise tag auditing | Enterprise pricing, enterprise complexity. Not our scale. |

### What we chose

**GTM MCP** ([stape-io/google-tag-manager-mcp-server](https://github.com/stape-io/google-tag-manager-mcp-server)) + **Stape MCP** ([stape-io/stape-mcp-server](https://github.com/stape-io/stape-mcp-server)) + **GA4 MCP** ([stape-io/google-analytics-mcp-server](https://github.com/stape-io/google-analytics-mcp-server)).

All from Stape's team, Apache 2.0 licensed. Gives us read (and optional write) access to GTM containers, Stape server-side containers, and GA4 event data. The tracking-qa skill reads; the tracking-setup skill proposes writes with human gating.

---

## Google Workspace integration

### What we evaluated

| Tool | Cost | What it does | Why we rejected it |
|------|------|-------------|-------------------|
| **Zapier/Make** | $20–$200+/month | Connects Workspace to other apps | Another subscription. For our use case (read/write Sheets and Docs from Claude Code), a direct CLI is simpler and more reliable. |
| **Google Workspace MCP servers** (various community) | Free | MCP-based Workspace access | Fragmented ecosystem. Multiple repos, inconsistent quality, incomplete coverage. The official `gws` CLI covers every Workspace API from a single tool. |

### What we chose

**gws CLI** ([googleworkspace/cli](https://github.com/googleworkspace/cli)) — Google's official, Apache 2.0 CLI for every Workspace API. One binary, auto-generated from Google's API specs, authenticated via encrypted local keyring. Handles Sheets reads, appends, Docs creation, Drive file management — everything the skills need.

We use the CLI instead of MCPs for Workspace because: (a) Google ships it themselves, (b) it covers every API endpoint, and (c) the MCP ecosystem for Workspace is fragmented. See [working-with-claude.md](working-with-claude.md) for the full CLI-vs-MCP decision framework.

---

## Creative generation

### What we evaluated

We do not use paid creative generation tools. The creative-brief-to-assets skill produces copy variants and image generation prompts using Claude's own capabilities. Image prompts are written for Midjourney, DALL-E, or Google's Imagen — the user chooses their own image generation tool.

---

## The self-hosted trade-off

Every tool above was rejected in favour of a free, self-hosted alternative. The honest trade-off:

**What you gain:**
- Zero monthly cost beyond Claude Code itself
- Full control over your data — nothing leaves your machine except API calls to ad platforms and Google Workspace
- No vendor lock-in — swap any component by changing a SKILL.md file
- Skills encode your agency's specific conventions, not a generic template

**What you give up:**
- Setup time (1–2 hours initial, 30–60 minutes/month maintenance)
- No pre-built dashboards — output is markdown and Google Docs
- You own the maintenance when upstream repos change
- No dedicated support team — you troubleshoot yourself (with Claude Code's help)

For a small agency spending $500–2,000/month on SaaS reporting tools, the math is clear. For a large agency with a dedicated ops team and enterprise contracts, the calculus is different — and this toolkit isn't for them.
