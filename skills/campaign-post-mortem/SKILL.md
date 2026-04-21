---
name: campaign-post-mortem
description: Produces a structured end-of-campaign writeup and compounds the learning into agency institutional knowledge. Reads from performance-log Sheet and ad platform MCPs. Appends to agency-learnings.md. Triggered when the user asks for "post-mortem for [campaign]", "write up [campaign] retrospective", "close out [campaign]", or similar.
---

# Campaign Post-Mortem

## What this skill does

Produces a structured post-mortem for a completed campaign, covering objective vs result, what worked, what didn't, surprises, learnings, and open questions. Draws numbers from the client's performance-log Sheet and verifies against live MCP data. Appends a summary row to the performance-log Sheet's `Campaigns` tab and adds a condensed institutional learning to `agency-learnings.md` at the repo root.

## Before you start

**Prerequisites:**
- `clients/<client-name>/CLIENT.md` exists with `performance_log_sheet_id`
- The performance-log Sheet has rows covering the campaign date range
- The original campaign brief exists in `clients/<client-name>/briefs/`
- MCP servers are connected for the campaign's platforms
- `gws` CLI is authenticated

**What this will produce:**
- A post-mortem at `clients/<client-name>/post-mortems/<YYYY-QQ>-<campaign-slug>.md`
- An append-only summary row to the performance-log Sheet's `Campaigns` tab
- An appended entry to `agency-learnings.md` at the repo root

**What this will NOT do:**
- Never modifies live campaigns
- Never edits existing rows in the performance-log Sheet
- Never produces a post-mortem with fabricated objectives (if the original brief is missing, it says so)

## If anything is unclear, ask first

- **No campaign named** — List campaigns by reading `clients/*/briefs/` filenames and cross-referencing the performance-log Sheet's `Campaigns` tab. Ask which campaign to close out.
- **Campaign date range unclear** — Ask for start and end dates. Do not assume from brief metadata alone.
- **Campaign brief not found** — Note this in the post-mortem header ("no original brief on file") and proceed with what's available from the performance log and weekly reports. Do not fabricate an objective.
- **Performance-log rows for the date range don't exist** — Stop. Either the campaign pre-dates the toolkit, or weekly briefs weren't run during the campaign. Ask the user: pull live data directly from MCPs (slower, less precise attribution) or abort.

## Instructions

### 1. Read context

1. `clients/<client-name>/CLIENT.md` — KPI targets, `performance_log_sheet_id`
2. The original campaign brief from `clients/<client-name>/briefs/`
3. Performance-log Sheet rows covering the campaign date range:
   ```
   gws sheets spreadsheets values get --params '{"spreadsheetId":"<SHEET_ID>","range":"Meta!A:I"}'
   gws sheets spreadsheets values get --params '{"spreadsheetId":"<SHEET_ID>","range":"Google!A:I"}'
   ```
4. Weekly reports from the campaign period (`clients/<client-name>/weekly-reports/`)
5. Live data from MCPs for the campaign date range (to verify Sheet rows and fill gaps)

### 2. Reconcile numbers

The performance-log Sheet is the authoritative source. Use MCP data to:
- Verify Sheet totals are within 5% of live platform data
- Fill gaps if some weeks are missing from the Sheet
- Flag discrepancies greater than 5% in the post-mortem

### 3. Write the post-mortem

Create `clients/<client-name>/post-mortems/<YYYY-QQ>-<campaign-slug>.md`:

```markdown
# Post-Mortem: <Campaign Name>

**Client:** <Client Name>
**Platforms:** <Meta, Google, LinkedIn>
**Date range:** <start> to <end>
**Total spend:** $<amount>
**Brief on file:** Yes / No (if no, state this prominently)

## Objective vs result

**Stated objective:** [From the original brief — exact quote if available]
**Actual result:** [Quantified outcome]
**Achievement rate:** [X% of volume target, Y% over/under CPA target]

[One paragraph of honest analysis. Not spin — if the campaign underperformed, say so and say why.]

## What worked and why

[Specific, evidence-based. Reference actual ad sets, creatives, audiences that drove results. Include numbers.]

## What didn't and why

[Same specificity. What underperformed, when did we know, what did we try to fix it.]

## Surprises

[Things that weren't predicted either way — positive or negative. These are often the most valuable learnings.]

## Learnings

[Things the agency should do differently next time. Specific enough to be actionable. Not "test more creative" — instead "rotate prospecting creative at week 4 when frequency exceeds 3.5x".]

## Open questions

[Things that need further testing before we can draw a conclusion. Frame as hypotheses: "We suspect X because Y — test by Z."]
```

### 4. Append to performance-log Sheet

Add a summary row to the `Campaigns` tab:

```
gws sheets +append --spreadsheet <SHEET_ID> --range "Campaigns!A:G" --values "<campaign>,<platform>,<date_range>,<total_spend>,<objective>,<result>,<headline_learning>"
```

### 5. Append to agency-learnings.md

Add 2–4 sentences to `agency-learnings.md` at the repo root. The learning must be:
- **Specific** — references the client segment, platform, creative type, or audience
- **Actionable** — another team member could apply it to a future campaign
- **Not generic** — "creative matters" is useless; "face-on-product imagery outperformed lifestyle by 35% ROAS for kitchen accessories prospecting on Meta" is useful

Format:
```markdown
### <Campaign name> — <Client> (<date>)

[2–4 sentences. The learning, the evidence, and the recommendation.]
```

### 6. Present for review

Summarize:
- Headline result (objective vs actual)
- The single most important learning
- Whether any data gaps exist

## Failure modes

- **Performance-log Sheet has no rows for the date range** — After asking the user whether to pull from MCPs or abort: if pulling from MCPs, add a prominent header to the post-mortem: "Numbers sourced directly from platform APIs, not the performance log. Attribution may differ from weekly briefs written at the time."
- **MCP data doesn't match Sheet data by more than 5%** — Flag the discrepancy in the post-mortem. Use Sheet numbers as primary (they reflect what was reported at the time) and note the MCP numbers as a secondary reference.
- **Brief missing — no stated objective** — The post-mortem can still analyze performance but frames the analysis as "performance summary" rather than "objective vs result." State prominently that no original objective was on file.
- **`agency-learnings.md` doesn't exist** — Create it with a header and the first entry.
