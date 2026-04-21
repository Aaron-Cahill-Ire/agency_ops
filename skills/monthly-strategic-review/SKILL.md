---
name: monthly-strategic-review
description: Drafts the monthly strategic review document for a client — a narrative, paragraph-form review that anchors longer-form client conversations. Reads from the performance-log Sheet, weekly briefs, media plan, and meeting notes. Publishes to Drive. Triggered when the user asks for "monthly review for [client]", "strategic review prep for [client]", "draft the monthly for [client]", or similar.
---

# Monthly Strategic Review

## What this skill does

Drafts the monthly strategic review for a single client — a narrative document written in complete paragraphs (not bullets) that synthesizes four weeks of performance data, weekly brief insights, budget pacing, and strategic recommendations. This is the most considered, long-form skill in the toolkit. Output is 800–1,500 words, published as a Google Doc to the client's Drive folder with a local markdown copy.

## Before you start

**Prerequisites:**
- `clients/<client-name>/CLIENT.md` with KPI targets and `performance_log_sheet_id`
- At least 2 weekly briefs in `clients/<client-name>/weekly-reports/` for the month being reviewed
- Performance-log Sheet with rows for the month (via `gws sheets`)
- `gws` CLI authenticated for Sheets, Docs, and Drive access
- MCP servers connected for the client's platforms

**What this will produce:**
- A Google Doc published to the client's Drive folder
- A local copy at `clients/<client-name>/monthly-reviews/<YYYY-MM>.md`
- An append-only summary row to the performance-log Sheet's `Monthly` tab

**What this will NOT do:**
- Never modifies live campaigns
- Never edits prior Sheet rows
- Never sends the review to anyone — it's published to Drive for the user to share

## If anything is unclear, ask first

- **No client named** — List client folders under `clients/` and ask.
- **Month not specified** — Default to the most recently completed calendar month. State the assumption at the top of the review: "This review covers March 2026."
- **Fewer than 4 weekly briefs in the folder for the month** — Flag in the review header ("this review covers only partial weekly coverage — 2 of 4 weeks on file") and proceed with what's available. Do not pad with fabricated context.
- **Media plan Sheet ID missing from `CLIENT.md`** — Produce the review without budget-vs-pacing analysis. Note the gap at the top: "Budget pacing analysis not included — no media plan Sheet ID in CLIENT.md." Offer to add the Sheet ID for next month.
- **Client has no prior monthly review** — Use a slightly longer introduction that establishes baseline context, and note it's the first monthly on file.

## Instructions

### 1. Read context

1. `CLAUDE.md` — house voice rules (this skill follows them with additional emphasis on narrative quality)
2. `clients/<client-name>/CLIENT.md` — KPI targets, platforms, `performance_log_sheet_id`, media plan Sheet ID
3. Last 4 weekly briefs from `clients/<client-name>/weekly-reports/`
4. Performance-log Sheet — last 4 weeks per platform tab:
   ```
   gws sheets spreadsheets values get --params '{"spreadsheetId":"<SHEET_ID>","range":"Meta!A:I"}'
   ```
5. Media plan Sheet (if available):
   ```
   gws sheets spreadsheets values get --params '{"spreadsheetId":"<MEDIA_PLAN_ID>","range":"Sheet1!A:Z"}'
   ```
6. Last meeting notes Doc (if referenced in `CLIENT.md` or the client's Drive folder):
   ```
   gws drive files list --params '{"q":"name contains '\''meeting notes'\'' and '\''<folder_id>'\'' in parents","orderBy":"modifiedTime desc","pageSize":1}'
   ```
7. Any post-mortem files for campaigns completed this month

### 2. Synthesize

Before writing, identify:
- **The month's narrative arc** — what's the story of this month? Did things improve, decline, plateau?
- **Progress against KPI targets** — are we on track? Ahead? Behind?
- **Decisions made and their results** — what did we change in the weekly briefs and how did those changes play out?
- **Budget pacing** — are we on track to spend the monthly budget? Over? Under?
- **Strategic questions** — what should the next month focus on?

### 3. Write the review

Create `clients/<client-name>/monthly-reviews/<YYYY-MM>.md`:

```markdown
# <Client Name> — Monthly Strategic Review, <Month Year>

## Month in summary

[A single narrative paragraph — 150–250 words. Tells the story of the month. Not a list of numbers but a synthesis: what happened, why it happened, and what it means. Written in complete sentences. This is the paragraph someone would read aloud at the start of a client meeting.]

## Progress against KPI targets

| Metric | Target | Actual | Trajectory |
|--------|--------|--------|------------|
| CPA | $X | $Y | ↑ Improving / → Stable / ↓ Declining |
| ROAS | X.Xx | Y.Yx | ... |
| Conversions | X/mo | Y | ... |

[One paragraph interpreting the table. Not restating the numbers — explaining what they mean for the business.]

## What we tested, what we learned

[Two to three paragraphs covering the experiments and optimisations attempted this month. Reference specific weekly briefs by week number. Include the results with numbers. Be honest about what didn't work.]

## Strategic recommendations for next month

[Two to three paragraphs. Forward-looking. Specific actions, not vague aspirations. If recommending a budget shift, quantify it. If recommending a creative direction, describe it concretely.]

## Decisions we need from the client

[Numbered list. Each item is a specific decision with enough context that the client can make it. Not "should we change our approach?" but "Should we shift 20% of Meta prospecting budget to Google Shopping? Shopping has delivered 4.2x ROAS this month vs Meta's 2.8x, though Meta drives more top-of-funnel volume that Shopping may depend on."]
```

**Voice requirements for this skill:**
- Complete paragraphs throughout — no bullet lists in the body sections
- Allowed to be longer than other skills: 800–1,500 words total
- Narrative, not transactional — this document anchors a conversation, not a status check
- Still follows all `CLAUDE.md` house voice rules (no exclamation marks, numbers with context, honest about uncertainty)

### 4. Append to performance-log Sheet

Add a summary row to the `Monthly` tab:

```
gws sheets +append --spreadsheet <SHEET_ID> --range "Monthly!A:G" --values "<month>,<spend_meta>,<spend_google>,<spend_linkedin>,<aggregate_CPA>,<aggregate_ROAS>,<headline>"
```

### 5. Publish to Drive

Create a Google Doc:

```
gws docs documents create --json '{"title":"<Client> — Monthly Review <Month Year>"}'
```

Write the content to the Doc and move it to the client's Drive folder. If the folder isn't specified in `CLIENT.md`, ask the user for the folder ID or name.

### 6. Present for review

Summarize:
- Month's headline (one sentence)
- KPI trajectory (on track / off track / mixed)
- Number of strategic recommendations
- Any data gaps or caveats

## Failure modes

- **Fewer than 2 weekly briefs on file** — Produce a shorter review flagged as "limited data." Focus on what performance-log Sheet rows show and note that narrative context is thin. Recommend the user run weekly briefs consistently going forward.
- **Performance-log Sheet missing or empty** — Pull data directly from MCPs for the month. Flag the review: "Numbers sourced from platform APIs, not the performance log. Some weekly context may be missing."
- **Media plan not available** — Omit the budget pacing section. Note the gap. The review is still valuable without it.
- **Client has no prior monthly review** — Write a longer introduction that establishes the client's baseline clearly. Future reviews will reference this one for trajectory.
- **gws Doc creation fails** — The local markdown copy is still saved. Report the error, suggest the user check `gws` auth, and note the review is available at the local file path.
