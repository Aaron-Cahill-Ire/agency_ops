---
name: client-weekly-brief
description: Produces a Monday-morning performance report for a single client, in agency house voice, using data pulled via Meta Ads, Google Ads, and LinkedIn Ads MCPs and prior briefs read from the client folder. Logs structured numbers to the client's performance-log Sheet via gws CLI. Triggered when the user asks for "the weekly brief for [client]", "Monday report", "how did [client] do last week", or similar.
---

# Client Weekly Brief

## What this skill does

Produces a weekly performance report for a single client covering the most recently completed ISO week (Monday–Sunday). Pulls live data from Meta Ads, Google Ads, and/or LinkedIn Ads MCPs (whichever platforms the client runs), reads prior briefs and performance-log history for continuity, writes the report as a markdown file in the client's `weekly-reports/` folder, and appends structured rows to the client's performance-log Google Sheet. Optionally publishes the brief as a Google Doc to the client's Drive folder.

## Before you start

**Prerequisites:**
- The client folder exists at `clients/<client-name>/` with a `CLIENT.md` file
- `CLIENT.md` contains: platforms used, KPI targets, and `performance_log_sheet_id`
- MCP servers are connected for every platform the client uses (Meta Ads MCP, Google Ads MCP, LinkedIn Ads MCP as applicable)
- `gws` CLI is authenticated (`gws auth login` completed)
- `CLAUDE.md` exists at the repo root with house voice rules

**What this will produce:**
- A new file at `clients/<client-name>/weekly-reports/<YYYY>-W<WW>.md`
- One new append-only row per platform in the client's performance-log Sheet (via `gws sheets +append`)
- Optionally, a Google Doc in the client's Drive folder (via `gws docs documents create`)

**What this will NOT do:**
- Never modifies live campaigns on any ad platform
- Never edits prior rows in the performance-log Sheet — append-only
- Never sends emails or Slack messages
- Never publishes to Drive without being explicitly asked

## If anything is unclear, ask first

- **No client named** — List the folders under `clients/` and ask which client the brief is for. If no `clients/` folder exists, explain the toolkit expects one and point to `workflows/onboard-new-client.md`.
- **Client named but folder doesn't exist** — Say so, list close matches by name, and offer to run the onboarding workflow at `workflows/onboard-new-client.md`.
- **`CLIENT.md` missing `performance_log_sheet_id`** — Propose creating a new performance-log Sheet in the client's Drive folder using the schema in `templates/performance-log-schema.md`. Ask for yes/no confirmation before creating. If yes, create the Sheet via `gws sheets spreadsheets create`, patch `CLIENT.md` with the new ID, and proceed.
- **ISO week not specified** — Default to the most recently completed ISO week (Monday–Sunday, already finished). State the assumption in the first line of the brief: "Brief for W10, 4–10 March 2026." Do not ask.
- **MCP servers not connected** — If a required MCP for this client's platforms returns an auth error, stop. Point the user to `/mcp` in Claude Code and `docs/troubleshooting.md`. Do not attempt to produce a brief from partial data.
- **Client runs a platform not yet supported** (e.g., TikTok without MCP access) — Produce the brief covering supported platforms, flag the unsupported platform, and suggest the user paste in a CSV export if they want it included.

## Instructions

### 1. Read context

Read these files in order:

1. `CLAUDE.md` — agency voice rules, KPI taxonomy
2. `clients/<client-name>/CLIENT.md` — platforms, KPI targets, tracking stack, `performance_log_sheet_id`
3. The last 2–4 files in `clients/<client-name>/weekly-reports/` sorted by filename (for narrative continuity)
4. The client's performance-log Sheet — read the last 4–8 rows per platform tab:
   ```
   gws sheets spreadsheets values get --params '{"spreadsheetId":"<SHEET_ID>","range":"Meta!A1:Z"}'
   gws sheets spreadsheets values get --params '{"spreadsheetId":"<SHEET_ID>","range":"Google!A1:Z"}'
   ```
   Adjust tab names and ranges based on which platforms the client uses.

### 2. Pull this week's data

For each platform the client uses, query the relevant MCP for the prior ISO week's data:

- **Meta Ads MCP:** Campaign-level spend, impressions, clicks, CTR, conversions (by event type from `CLIENT.md`), CPA, ROAS for the date range
- **Google Ads MCP:** Same metrics at campaign level
- **LinkedIn Ads MCP:** Same metrics at campaign level (where applicable)

### 3. Write the brief

Create a new file at `clients/<client-name>/weekly-reports/<YYYY>-W<WW>.md`.

Structure:

```markdown
# <Client Name> — Weekly Brief W<WW> (<date range>)

## TL;DR

[One paragraph the client lead can paste into Slack. Lead with the most important change this week. Include one specific number with context.]

## What moved and why

[Performance changes with context, not metrics in isolation. Compare to last week and to targets from CLIENT.md. If the prior week said "we're trying X this week," address whether X happened and what the result was.]

### Meta Ads
[Platform-specific detail]

### Google Ads
[Platform-specific detail]

## What we're changing this week

[Specific, action-oriented. Not "we'll monitor performance" — what exactly is being adjusted and why.]

## Flags

[Things that need client decision or further investigation. Each flag gets its own bullet with a clear ask.]
```

Follow house voice rules from `CLAUDE.md` strictly:
- No exclamation marks
- Numbers always with baseline context ("CPA $42, up from $35 last week, still below $55 target")
- Honest about attribution uncertainty
- ROAS to one decimal place maximum

**Continuity requirements:**
- If the prior week's brief said "we're trying X this week," this brief must address whether X happened and the result
- Do not repeat stock phrases from prior briefs
- Reference trends from the performance-log Sheet ("CPA has trended down for three consecutive weeks")

### 4. Append to performance-log Sheet

For each platform, append one row to the corresponding tab:

```
gws sheets +append --spreadsheet <SHEET_ID> --range "Meta!A:J" --values "<week>,<spend>,<impressions>,<clicks>,<CTR>,<conversions>,<CPA>,<ROAS>,<notes>"
```

Row fields:
- **week:** ISO week (e.g., `2026-W10`)
- **spend:** Total spend in dollars, two decimal places
- **impressions:** Integer
- **clicks:** Integer
- **CTR:** Percentage, one decimal place (e.g., `1.8%`)
- **conversions:** Integer
- **CPA:** Dollar amount, two decimal places
- **ROAS:** One decimal place (e.g., `3.2x`)
- **notes:** One sentence, same prose style as the brief

**Append-only rule:** Never update a prior week's row. If platform numbers have changed retroactively since last week (Meta attribution backfill, Google conversion modelling), append a new row with the suffix `-v2` (e.g., `2026-W08-v2`) and a note explaining why. Do not edit the original row.

One row per platform per week. If the client runs Meta and Google, append two rows (one to the `Meta` tab, one to the `Google` tab).

### 5. Optionally publish to Drive

If the user asks to publish the brief to Drive, create a Google Doc:

```
gws docs documents create --json '{"title":"<Client> Weekly Brief W<WW>"}'
```

Then write the content and move it to the client's Drive folder. Confirm the folder path with the user if not specified in `CLIENT.md`.

## Failure modes

- **MCP returns no data for a platform** — Flag the affected platform section with `⚠️ NEEDS HUMAN REVIEW — no data returned from [platform] MCP`. Do not estimate or fabricate numbers. Produce the rest of the brief with available data.
- **Platform attribution mismatch** — If Meta-reported ROAS differs from GA4/server-side data by more than 20%, flag it in the brief: "Meta reports ROAS 3.2x; server-side shows 2.4x. Discrepancy likely due to [attribution window / view-through / modelled conversions]. We're reporting Meta's number with this caveat."
- **Client has no prior briefs** — Use a simpler structure and note it's the first brief on file. Skip the "what we said we'd do last week" element. Establish the baseline clearly so next week's brief can reference it.
- **Performance-log Sheet doesn't exist** — Follow the auto-create path: propose creating the Sheet using the schema in `templates/performance-log-schema.md`, ask for confirmation, create, record the `performance_log_sheet_id` in a proposed `CLIENT.md` patch.
- **gws CLI returns an error on append** — Report the exact error to the user. The brief is still saved locally in the weekly-reports folder. The user can manually append the row or troubleshoot `gws` auth.
- **Required file missing (CLIENT.md, CLAUDE.md)** — Stop and explain what's missing. Do not produce a brief without client context.
