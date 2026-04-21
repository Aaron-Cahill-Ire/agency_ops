# Workflow: Weekly Reporting

The Monday reporting cadence. Run this every week for each active client.

**Time estimate:** 10–15 minutes per client (most of that is review, not execution).

---

## Monday morning

### 1. Run the weekly brief

For each active client:

> "weekly brief for [client-name]"

The skill will:
- Pull the latest week's data from Meta Ads, Google Ads, and LinkedIn Ads MCPs
- Read prior briefs for narrative continuity
- Read the performance-log Sheet for trend context
- Produce a brief in the client's `weekly-reports/` folder
- Append structured rows to the performance-log Sheet

### 2. Review the brief

Before sharing with anyone, read the brief and check:

- **Numbers sanity check.** Do the numbers look plausible compared to what you see in the platform UIs? Spot-check one or two key metrics.
- **Narrative accuracy.** Did the brief correctly follow up on last week's flags and actions?
- **Voice.** Does it sound like your agency, not like a generic AI report?
- **Flags.** Are the flags real? Is anything missing that you'd flag yourself?

Edit the markdown file directly if anything needs adjustment.

### 3. Publish to Drive (optional)

If the client expects a Google Doc:

> "publish the weekly brief for [client-name] to Drive"

Or do it manually — the brief is a markdown file you can copy-paste into any format.

### 4. Share

Send the brief to the client lead via your usual channel (email, Slack, etc.). The toolkit does not send anything externally — sharing is a human step.

---

## Handling exceptions

**A platform MCP is down or returning auth errors:**
- Run `docs/troubleshooting.md` checks for the affected MCP
- If you can't fix it quickly, run the brief for the platforms that work and note the gap
- Follow up with the missing platform's data later in the week

**You disagree with something in the brief:**
- Edit the markdown file. The brief is a draft, not a final product.
- If the issue is systemic (the skill keeps making the same mistake), consider updating the skill's SKILL.md or the agency's `CLAUDE.md` voice rules.

**A client was paused or has no spend this week:**
- Still run the brief. A "nothing happened" brief is more useful than silence — it confirms you're paying attention and documents the gap in the performance log.

**Retroactive data changes from last week:**
- The weekly brief skill handles this by appending a `-v2` correction row to the performance-log Sheet. It will not edit the original row. If you see a correction row, the brief will explain what changed and why.

---

## Weekly checklist

- [ ] Run weekly brief for each active client
- [ ] Review each brief before sharing
- [ ] Publish to Drive where applicable
- [ ] Share with client leads
- [ ] Note any flags that need follow-up this week
