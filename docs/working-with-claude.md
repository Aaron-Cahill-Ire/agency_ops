# Working with Claude Code

How to get good output from this toolkit. Covers the CLI-vs-MCP decision framework, task decomposition, and common patterns.

---

## CLI vs MCP: when to use which

This toolkit uses two kinds of external tools: MCP servers and the `gws` CLI. Here's the decision framework for when each is appropriate:

### Use MCP servers when:

- **The interaction is conversational.** You'll ask multiple questions, drill into data, and iterate. MCPs maintain a session with structured schemas — Claude can make many calls without re-authenticating.
- **The data is structured and queryable.** Ad platform data, GTM container state, GA4 events — these are naturally suited to structured queries.
- **The tool ecosystem has consolidated.** Meta Ads, Google Ads, GTM, GA4, and Stape all have maintained MCP servers with active communities.

**In this toolkit:** Ad platforms (Meta, Google, LinkedIn) and tracking tools (GTM, Stape, GA4) use MCPs.

### Use CLI tools when:

- **One tool covers everything.** The `gws` CLI handles every Google Workspace API from a single binary — Sheets, Docs, Drive, Calendar, Gmail. Using six different Workspace MCPs would be fragmented and inconsistent.
- **The tool is officially maintained.** `gws` is built by Google's Workspace team and auto-generated from Google's API specs. It tracks API changes automatically.
- **Commands are self-documenting.** `gws sheets --help` shows every available operation with examples.

**In this toolkit:** Google Workspace uses the `gws` CLI.

### The grey area

If you're adding a new skill and need to decide between MCP and CLI for a capability:

1. Is there a well-maintained MCP server? → Use it
2. Is there an official CLI from the vendor? → Use it
3. Neither? → Write a skill that asks the user to provide data inline (paste CSV, upload file) rather than building a fragile integration

---

## Task decomposition: getting better output

Claude Code works best when tasks are specific, scoped, and provide enough context. Here's how to frame requests:

### Good: specific, scoped

> "Write the weekly brief for acme-corp"

Claude knows: which client, which skill, what to do.

> "QA the tracking for acme-corp — focus on whether the purchase event is firing correctly on Stape"

Claude knows: which client, which skill, and what to prioritize.

### Less good: vague, broad

> "How are things going with our clients?"

Claude doesn't know which client, which time period, or what "things" means.

### Fix for vague requests: name the client, name the time period, name the metric

> "How did acme-corp do last week on Meta — was CPA under target?"

Now Claude can pull the right data and give a specific answer.

---

## Common patterns

### Pattern: start with context, then ask

If you're about to do a series of tasks for one client, start the session by establishing context:

> "I'm working on acme-corp today. Read their CLIENT.md and the last two weekly briefs so you have context."

Then subsequent requests can be shorter:

> "Write this week's brief"
> "The Meta CPA looks high — why?"
> "Draft a creative brief for the next round of prospecting ads"

### Pattern: review before publish

Every skill that produces output saves it as a local markdown file before publishing anywhere. The workflow is:

1. Run the skill → output saved locally
2. Read and review the output → edit the markdown if needed
3. Explicitly ask to publish → "publish the brief to Drive"

This gives you a review step before anything reaches a client folder.

### Pattern: chain skills for complex work

Some tasks require multiple skills in sequence. The workflows in `workflows/` document common chains:

- **Onboard a new client:** tracking-qa → client-weekly-brief (to establish baseline)
- **End of campaign:** campaign-post-mortem → monthly-strategic-review (if it's also month-end)
- **Creative production:** Start with a brief (manual or from client) → creative-brief-to-assets → review variants → publish

### Pattern: use "help" when stuck

If you're not sure which skill to use or how to phrase a request:

> "help"

The help skill reads all installed skills and matches your task to the right one.

---

## What Claude Code is good at in this context

- **Pulling and synthesizing data** from multiple platforms into a single narrative
- **Maintaining consistency** across weekly reports (voice, format, continuity)
- **Doing the mechanical work** of formatting, character counting, Sheet appending
- **Remembering what happened last week** by reading prior briefs and performance logs

## What Claude Code is not good at (and what to watch for)

- **Strategic judgment.** Claude can present data and surface patterns, but the strategic call ("should we double Meta budget?") is yours. Review recommendations critically.
- **Creative taste.** Copy variants follow the rules but won't surprise you. Use them as starting material, not final creative.
- **Attribution certainty.** Claude reports what the platforms report. It flags discrepancies but can't resolve whether Meta or GA4 is "right."
- **Real-time platform knowledge.** If Meta changes their ad format specs next week, Claude won't know until the SKILL.md is updated. Check platform docs for the latest constraints.

---

## Troubleshooting output quality

If a skill produces poor output:

1. **Check CLIENT.md.** Most output quality issues trace back to thin or outdated client context. If `CLIENT.md` doesn't have KPI targets, the brief can't reference them.
2. **Check CLAUDE.md.** Voice issues usually mean the house rules aren't specific enough. Add examples of good and bad phrasing.
3. **Check prior briefs.** If continuity is wrong, the prior briefs may have inconsistencies that Claude is faithfully reproducing.
4. **Edit and re-run.** If one section is off, you can edit the markdown and ask Claude to regenerate just that section rather than re-running the entire skill.
