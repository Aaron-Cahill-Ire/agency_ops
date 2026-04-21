# Performance Log Schema

This is the schema used when creating a new performance-log Google Sheet for a client. The `client-weekly-brief` skill creates this Sheet automatically when a client's `CLIENT.md` has no `performance_log_sheet_id`.

## Sheet structure

The Sheet contains one tab per ad platform the client uses, plus two summary tabs.

### Platform tabs (one per platform)

Create a tab for each platform listed in the client's `CLIENT.md`. Common tabs: `Meta`, `Google`, `LinkedIn`.

**Columns (A–I):**

| Column | Header | Format | Description |
|--------|--------|--------|-------------|
| A | `week` | Text | ISO week identifier. Format: `YYYY-W##`. Retroactive corrections use suffix: `YYYY-W##-v2`. |
| B | `spend` | Currency ($) | Total spend for the week. Two decimal places. |
| C | `impressions` | Number | Total impressions. No decimals. |
| D | `clicks` | Number | Total clicks. No decimals. |
| E | `CTR` | Percentage | Click-through rate. One decimal place (e.g., `1.8%`). |
| F | `conversions` | Number | Total conversions by primary event (defined in CLIENT.md). |
| G | `CPA` | Currency ($) | Cost per acquisition. Two decimal places. |
| H | `ROAS` | Number | Return on ad spend. One decimal place, displayed as multiplier (e.g., `3.2x`). |
| I | `notes` | Text | One sentence. Same prose style as the weekly brief. Context for the numbers. |

**Example first row (Meta tab):**

| week | spend | impressions | clicks | CTR | conversions | CPA | ROAS | notes |
|------|-------|-------------|--------|-----|-------------|-----|------|-------|
| 2026-W08 | $4,231.50 | 187,420 | 3,412 | 1.8% | 82 | $51.60 | 2.8x | First week of Q1 awareness push. CPA above $45 target as campaigns exit learning phase. |

**Example retroactive correction row:**

| week | spend | impressions | clicks | CTR | conversions | CPA | ROAS | notes |
|------|-------|-------------|--------|-----|-------------|-----|------|-------|
| 2026-W08-v2 | $4,231.50 | 187,420 | 3,412 | 1.8% | 91 | $46.50 | 3.1x | Correction: Meta attribution backfill added 9 conversions to W08 after the original row was logged. Spend unchanged; CPA and ROAS updated to reflect final attribution. |

### Campaigns tab

A summary row per completed campaign. Appended by the `campaign-post-mortem` skill.

**Columns (A–G):**

| Column | Header | Format | Description |
|--------|--------|--------|-------------|
| A | `campaign` | Text | Campaign name (human-readable slug). |
| B | `platform` | Text | Which platform(s): Meta, Google, LinkedIn, or Multi-platform. |
| C | `date_range` | Text | Start–end dates. Format: `YYYY-MM-DD to YYYY-MM-DD`. |
| D | `total_spend` | Currency ($) | Total campaign spend. |
| E | `objective` | Text | What the campaign was trying to achieve (from the original brief). |
| F | `result` | Text | Actual outcome vs objective. Brief quantified statement. |
| G | `headline_learning` | Text | One sentence. The single most important thing the agency learned. |

**Example row:**

| campaign | platform | date_range | total_spend | objective | result | headline_learning |
|----------|----------|------------|-------------|-----------|--------|-------------------|
| Q4 Holiday Promo | Multi-platform | 2025-10-15 to 2025-12-20 | $38,420.00 | 500 purchases at $75 CPA | 412 purchases at $93.25 CPA (82% of volume target, 24% over CPA target) | Prospecting audiences saturated by week 6 — should have rotated creative earlier and expanded lookalikes at week 4. |

### Monthly tab

A summary row per calendar month. Appended by the `monthly-strategic-review` skill.

**Columns (A–G):**

| Column | Header | Format | Description |
|--------|--------|--------|-------------|
| A | `month` | Text | Format: `YYYY-MM`. |
| B | `spend_meta` | Currency ($) | Total Meta spend for the month. |
| C | `spend_google` | Currency ($) | Total Google spend for the month. |
| D | `spend_linkedin` | Currency ($) | Total LinkedIn spend for the month (if applicable). |
| E | `aggregate_CPA` | Currency ($) | Blended CPA across all platforms. |
| F | `aggregate_ROAS` | Number | Blended ROAS. One decimal place. |
| G | `headline` | Text | One sentence. Progress against targets and the month's key story. |

**Example row:**

| month | spend_meta | spend_google | spend_linkedin | aggregate_CPA | aggregate_ROAS | headline |
|-------|-----------|-------------|---------------|--------------|---------------|----------|
| 2026-02 | $16,840.00 | $12,310.00 | $0.00 | $48.20 | 3.1x | On track against $50 CPA target; Google Search drove the strongest ROAS at 4.2x while Meta prospecting scaled volume. |

## Creation instructions

When creating a new performance-log Sheet for a client:

1. Create the Sheet:
   ```
   gws sheets spreadsheets create --json '{"properties":{"title":"<Client Name> — Performance Log"}}'
   ```
2. Note the returned `spreadsheetId`.
3. Create platform tabs matching the platforms listed in `CLIENT.md`. Rename the default "Sheet1" to the first platform name and add additional tabs as needed.
4. Add the `Campaigns` tab.
5. Add the `Monthly` tab.
6. Add header rows (row 1) to each tab matching the column definitions above.
7. Propose updating the client's `CLIENT.md` with the new `performance_log_sheet_id`.
