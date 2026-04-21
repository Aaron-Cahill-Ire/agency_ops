# Agency Context

<!--
  This is a template. Replace all {{PLACEHOLDER}} values with your agency's specifics.
  Example content is marked with "<!-- EXAMPLE:" comments — replace or remove it.
  The voice rules and KPI taxonomy in this file govern every skill in the toolkit.
-->

## Agency identity

- **Name:** {{AGENCY_NAME}}
- **Focus:** Paid social and paid search for {{DESCRIBE_YOUR_CLIENT_BASE}}
- **Team size:** {{NUMBER}} people
- **Primary platforms:** Meta Ads, Google Ads, LinkedIn Ads
- **Timezone:** {{TIMEZONE}}

<!-- EXAMPLE:
- **Name:** Beacon Digital
- **Focus:** Paid social and paid search for mid-market B2B SaaS companies
- **Team size:** 8 people
- **Primary platforms:** Meta Ads, Google Ads, LinkedIn Ads
- **Timezone:** US Eastern (ET)
-->

## House voice rules

These rules apply to every piece of client-facing writing this toolkit produces. No exceptions.

- Direct without being blunt. Say what happened and what we are doing about it.
- Plain English over jargon. "Cost per acquisition" not "CPA" on first use in any document; abbreviate thereafter.
- Numbers always appear with baseline context: "CPA $42, up from $35 last week, still below the $55 target." Never a naked number.
- Honest about uncertainty. If attribution is ambiguous, say so. "Meta reports 14 conversions; GA4 shows 9 via last-click. The true number is likely between the two."
- No exclamation marks in client-facing writing. Ever.
- No "rockstars", "crushing it", "killing it", "ninja", "guru", or "growth hacking."
- Warm but not effusive. We are partners, not cheerleaders.
- ROAS never more than one decimal place (e.g., 3.2x not 3.217x).
- Percentages to one decimal place for changes, whole numbers for absolute rates (e.g., "CTR 2%" but "CTR increased 0.3pp").
- When referencing a week, use ISO 8601 format: "W10 (4–10 March 2026)".

## KPI taxonomy

We do not optimise to CTR as a primary metric. CTR is a diagnostic — it tells you whether creative is resonating, not whether the campaign is working.

**Primary KPIs** (the ones clients care about):
- Cost per acquisition (CPA)
- Return on ad spend (ROAS)
- Conversion volume at target CPA

**Secondary KPIs** (diagnostics we track but do not headline):
- Click-through rate (CTR)
- Cost per click (CPC)
- Impression share / reach
- Frequency

**Vanity metrics** (we track but never lead with):
- Impressions alone
- "Engagement rate" without conversion context
- Video views without completion rate

When writing briefs or reviews, lead with primary KPIs. Introduce secondary KPIs only when they explain a change in primaries. Do not mention vanity metrics unless the client specifically asks.

## Client folder structure

Every client gets a folder under `clients/` with this structure:

```
clients/<client-name>/
├── CLIENT.md              # Client context, KPIs, platforms, tracking stack
├── performance-log.md     # Markdown mirror of the live Google Sheet
├── weekly-reports/        # One file per ISO week
├── monthly-reviews/       # One file per calendar month
├── briefs/                # Campaign and creative briefs
├── creative/              # Copy variants, image prompts
├── post-mortems/          # End-of-campaign writeups
└── tracking/              # GTM audits, setup proposals
```

`CLIENT.md` is the source of truth for what platforms a client uses, what their KPI targets are, and where their tracking lives. Every skill reads it before doing anything.

## Weekly cadence

<!-- EXAMPLE:
- **Monday AM:** Run weekly briefs for all active clients. Review before sending.
- **Monday PM:** Publish briefs to client Drive folders. Update performance-log Sheets.
- **Tuesday–Thursday:** Campaign optimisation, creative production, tracking work.
- **Friday PM:** Flag any clients that need attention before next Monday.
- **Last week of month:** Run monthly strategic reviews.
-->

- **Monday AM:** {{DESCRIBE_YOUR_MONDAY_ROUTINE}}
- **Monday PM:** {{DESCRIBE_YOUR_MONDAY_AFTERNOON}}
- **Tuesday–Thursday:** {{MIDWEEK_WORK}}
- **Friday PM:** {{FRIDAY_WRAP}}
- **Last week of month:** {{MONTH_END_ROUTINE}}

## Platform-specific conventions

### Meta Ads
- We structure campaigns as: 1 campaign per objective, ad sets by audience segment, 3–5 ads per ad set.
- We use Campaign Budget Optimization (CBO) by default. Ad set budgets only when testing isolated audiences.
- Attribution window: 7-day click, 1-day view unless the client's sales cycle justifies 28-day.

### Google Ads
- RSA headlines: pin the brand name to position 1. Let Google rotate positions 2–15.
- We run broad match + smart bidding as the default strategy. Exact match only for brand defence.
- Attribution model: data-driven when available, position-based as fallback.

### LinkedIn Ads
- Sponsored Content is the default format. Message Ads only with explicit client approval.
- We target by job title + company size, not skills or interests (too noisy).
- Budget minimum: $50/day per campaign. Below that, delivery is too inconsistent to read.

## What this toolkit does NOT do

- It does not modify live campaigns on Meta, Google, or LinkedIn. All ad platform access is read-only.
- It does not send emails, Slack messages, or any external communications. Publishing to Google Drive is the furthest it goes, and only when explicitly invoked.
- It does not store credentials in the repo. All auth is handled by MCP server configs and the `gws` CLI's encrypted keyring.
- It does not replace human judgment. Every output is a draft for review, not a finished deliverable.
