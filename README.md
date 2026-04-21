# agency-ops

**Turn Claude into a junior media planner who already knows your agency's rules, has access to all your ad accounts, and writes reports in your house voice.**

You talk to it in plain English — "weekly brief for Acme Corp", "write copy variants from this brief", "QA the tracking for Acme Corp" — and it pulls real numbers from Meta Ads, Google Ads, LinkedIn Ads, and Google Analytics, then produces reports, ad copy, audits, and post-mortems formatted the way your agency formats them.

No dashboards to learn. No new software to log into. You type, it works.

---

## Is this for me?

This is built for **small paid-social agencies** (1 to 15 people) who:

- Run campaigns on Meta, Google, and/or LinkedIn for a handful of clients
- Spend time every week pulling numbers, writing reports, and formatting briefs
- Want to stop paying $200–700/month for reporting tools like Supermetrics, TrueClicks, or Funnel.io

**What it costs:** A Claude Code subscription ($100–200/month) plus the ad platform accounts you already have. Everything else is free.

**What you need to get started:** One person on your team who is comfortable following instructions in a terminal. They do not need to be a developer — they need to be able to install a few tools and paste some API keys. The [install guide](install.md) walks through every step.

**Not a fit if:** You run a single ad account for yourself (overkill), or you are a large agency with an enterprise reporting stack already in place (this is simpler than what you have).

---

## What can it do?

You type a plain-English command. It does the work.

| You say | It does |
|---------|---------|
| "weekly brief for Acme Corp" | Pulls last week's data from all platforms, writes a performance report with context and recommendations |
| "write copy variants from this brief" | Takes your creative brief and produces ad copy for each platform, plus image prompts |
| "QA the tracking for Acme Corp" | Audits the client's Google Tag Manager, GA4, and conversion tracking setup |
| "set up tracking for Acme Corp" | Proposes a tracking configuration — asks you to approve every change before touching anything |
| "post-mortem for Q4 awareness" | Writes a structured end-of-campaign review |
| "monthly review for Acme Corp" | Produces the monthly narrative review you walk clients through |
| "help" | Shows everything it can do |

Want to see what the output actually looks like? Check the [examples/acme-corp/](examples/acme-corp/) directory — four weeks of reports, a creative brief, a tracking audit, and a post-mortem for a fictional client.

---

## How do I get started?

### Step 1: Check the prerequisites

You need these installed on your computer. If you are not sure whether you have them, the install guide explains how to check.

- **Claude Code** — Anthropic's command-line tool ([get it here](https://docs.anthropic.com/en/docs/claude-code))
- **Node.js** (version 18 or newer)
- **Python** (version 3.10 or newer)
- **Git**

You also need API credentials for the ad platforms you use (Meta, Google, LinkedIn). The [install guide](install.md) tells you exactly what to get and where to get it.

### Step 2: Run the setup

```bash
git clone https://github.com/your-org/agency-ops.git
cd agency-ops
chmod +x setup.sh
./setup.sh
```

The setup script will ask you for your API keys, install everything, and configure the connections. It takes about an hour if your credentials are ready.

### Step 3: Tell it about your agency

Open the file called `CLAUDE.md` and fill in the placeholders — your agency name, timezone, what your typical week looks like, and how you talk to clients. This is how the toolkit learns your house style.

### Step 4: Add your first client

Follow the [onboard a new client](workflows/onboard-new-client.md) workflow. You will create a folder for the client, fill in their details (platforms, KPI targets, tracking setup), and run your first report.

### Step 5: Use it

Open Claude Code in this directory and start talking to it:

```
weekly brief for Acme Corp
```

That is it. No training. No onboarding videos. Type what you need.

---

## Important things to know

- **It never touches your live campaigns.** All ad platform access is read-only. It pulls data but cannot change bids, budgets, or ads.
- **It never sends anything on your behalf.** No emails, no Slack messages. The most it does is save a document to Google Drive, and only when you tell it to.
- **Your data stays on your machine.** Nothing passes through third-party services. Credentials are stored locally and never committed to the repository.
- **Every output is a draft.** It writes reports and copy for you to review, not to publish directly.

---

## Full documentation

Once you are set up, these guides go deeper:

- [install.md](install.md) — Detailed setup walkthrough
- [SKILLS.md](SKILLS.md) — Full list of skills with trigger phrases
- [CLAUDE.md](CLAUDE.md) — Agency-level context and house rules (template)
- [MAINTENANCE.md](MAINTENANCE.md) — What breaks, when, and how to fix it
- [docs/landscape.md](docs/landscape.md) — What we evaluated and rejected
- [docs/security.md](docs/security.md) — Permissions, data safety, OAuth scopes
- [docs/working-with-claude.md](docs/working-with-claude.md) — Getting good output from Claude Code
- [docs/troubleshooting.md](docs/troubleshooting.md) — Common setup problems and fixes

## Workflows

Step-by-step guides for common operations:

- [Onboard a new client](workflows/onboard-new-client.md)
- [Weekly reporting cadence](workflows/weekly-reporting.md)
- [Pre-pitch research](workflows/pre-pitch-research.md)

## License

[MIT](LICENSE)
