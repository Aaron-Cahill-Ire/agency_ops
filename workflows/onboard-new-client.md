# Workflow: Onboard a New Client

A step-by-step process for setting up a new client in the toolkit. Run this once per new client engagement.

**Time estimate:** 30–60 minutes, assuming ad platform credentials are already in hand.

---

## Step 1: Create the client folder

Create the folder structure:

```
clients/<client-name>/
├── CLIENT.md
├── weekly-reports/
├── monthly-reviews/
├── briefs/
├── creative/
├── post-mortems/
└── tracking/
```

Use a lowercase, hyphenated slug for the client name (e.g., `acme-corp`, `bright-health`).

## Step 2: Fill in CLIENT.md

Copy the structure from `examples/acme-corp/CLIENT.md` and fill in every section:

**Required fields:**
- Client name and industry
- Market (country/region)
- Website
- Primary objective
- Monthly ad budget range
- Platforms used (Meta, Google, LinkedIn) with account IDs
- KPI targets (CPA, ROAS, conversion volume)
- Primary conversion event name and how it's tracked
- Tracking stack (GTM container ID, Stape URL if applicable, GA4 property, pixel/tag IDs)

**Important fields (populate when available):**
- `performance_log_sheet_id` — leave blank for now; the first weekly brief will offer to create the Sheet
- Media plan Sheet ID — if the client has a media plan in Google Sheets
- Brand voice notes — how the client talks about themselves, tone preferences
- Current campaign structure — how campaigns are organized per platform

## Step 3: Verify MCP access

For each platform the client uses, confirm you can pull data:

**Meta Ads:** Ask Claude Code to pull last 7 days of campaign data for the client's account ID. If it fails, check Meta Ads MCP auth (see `docs/troubleshooting.md`).

**Google Ads:** Same check — pull last 7 days. If it fails, check Google Ads MCP auth.

**LinkedIn Ads:** Same check where applicable.

## Step 4: Verify gws access

Confirm `gws` can reach the client's Drive folder (or create one):

```
gws drive files list --params '{"q":"name = '\''<Client Name> — Agency'\'' and mimeType = '\''application/vnd.google-apps.folder'\''","pageSize":1}'
```

If no shared folder exists, create one or ask the client to share their existing folder.

## Step 5: Run an initial tracking QA

Run the `tracking-qa` skill to baseline the client's tracking setup:

> "QA the tracking for [client-name]"

Review the output. Fix any urgent findings before proceeding.

## Step 6: Run the first weekly brief

Run the `client-weekly-brief` skill:

> "weekly brief for [client-name]"

Since this is the first brief, it will:
- Offer to create a performance-log Sheet (say yes)
- Produce a baseline report without prior-week comparisons
- Establish the narrative foundation for future briefs

Review the brief and the performance-log Sheet. Confirm the numbers match what you see in the platform UIs.

## Step 7: Save the brief and update CLIENT.md

After the first brief:
- Confirm the `performance_log_sheet_id` has been added to `CLIENT.md`
- Review the brief in `weekly-reports/` — does it match your expectations?
- If publishing to Drive, confirm the Doc landed in the right folder

## Done

The client is now set up. Going forward:
- Run `client-weekly-brief` every Monday (see `workflows/weekly-reporting.md`)
- Run `tracking-qa` monthly or when tracking changes are made
- Use `creative-brief-to-assets` when new campaigns launch
- Run `campaign-post-mortem` when campaigns end
- Run `monthly-strategic-review` at the end of each month
