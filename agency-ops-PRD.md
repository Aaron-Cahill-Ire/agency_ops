# PRD: agency-ops

**Status:** Ready to build
**Owner:** Aaron Cahill
**Intended executor:** Claude Code session running locally, with full filesystem access to an empty project folder
**Estimated build time:** 2–3 days of focused work
**Primary deliverable:** A public GitHub repo that any small paid-social agency can clone and use

---

## 1. Context and goal

### What it is

A self-hosted Claude Code toolkit for small paid-social agencies. Wires Claude Code directly to the agency's own Meta Ads, Google Ads, GTM, Stape, GA4, and Google Workspace credentials — no SaaS middlemen, no per-execution billing. Agency-specific skills sit on top of curated open-source MCP servers and Google's official `gws` CLI.

### What makes it different from other paid-social Claude repos

Most public Claude-for-ads repos (AgriciDaniel/claude-ads, irinabuht12/marketing-skills, etc.) provide horizontal tools: ad audits, competitor analysis, generic reporting. This toolkit is deliberately vertical — it encodes one agency's working conventions (house voice, KPI taxonomy, client folder structure, weekly cadence) and builds the minimal set of skills needed to run that specific workflow end-to-end.

The repo is generic-agency on the surface (any small paid-social shop could adopt it) but opinionated in its shape — it assumes a particular way of working that is harder to retrofit than to start with.

### Who this is for

Small paid-social agencies (1–15 people) running Meta, Google, LinkedIn, and sometimes TikTok ads for a handful of clients. The target user is someone on the team comfortable installing Node.js and editing a JSON config file. You do not need to be a developer to use it, but one person on the team has to be willing to own the setup. Not a fit for solo operators running a single account; not a fit for large agencies with existing enterprise tooling stacks.

---

## 2. Architecture

### Repo structure

```
agency-ops/
├── README.md                      # Value prop first, tech second
├── CLAUDE.md                      # Agency-level context (template, with placeholders)
├── MAINTENANCE.md                 # What breaks, when, and how to fix
├── install.md                     # Honest setup walkthrough
├── setup.sh                       # Bootstrap script
├── LICENSE                        # MIT
├── .gitignore                     # Standard Node/Python + vendor/ contents
│
├── SKILLS.md                      # Skill catalogue — one-line purpose + invocation for each
├── skills/
│   ├── client-weekly-brief/
│   │   ├── SKILL.md
│   │   └── templates/performance-log-schema.md
│   ├── creative-brief-to-assets/SKILL.md
│   ├── tracking-qa/SKILL.md
│   ├── tracking-setup/SKILL.md
│   ├── campaign-post-mortem/SKILL.md
│   ├── monthly-strategic-review/SKILL.md
│   ├── new-skill/SKILL.md
│   └── help/SKILL.md              # Discovery skill for new users
│
├── workflows/
│   ├── onboard-new-client.md
│   ├── weekly-reporting.md
│   └── pre-pitch-research.md
│
├── examples/
│   └── acme-corp/
│       ├── CLIENT.md
│       ├── performance-log.md      # Markdown mirror of the live Google Sheet
│       ├── briefs/
│       │   └── 2026-q1-awareness-brief.md
│       ├── weekly-reports/
│       │   ├── 2026-W08.md
│       │   ├── 2026-W09.md
│       │   ├── 2026-W10.md
│       │   └── 2026-W11.md
│       ├── creative/
│       │   └── 2026-03-meta-prospecting-variants.md
│       ├── post-mortems/
│       │   └── 2025-q4-campaign-post-mortem.md
│       └── tracking/
│           └── gtm-audit-2026-03.md
│
├── docs/
│   ├── landscape.md               # What we evaluated and rejected
│   ├── security.md                # Lethal trifecta, permissions, data safety
│   ├── working-with-claude.md     # How to get good output; decomposition patterns
│   └── troubleshooting.md         # Top 5 setup failure modes
│
└── vendor/                        # Populated by setup.sh, gitignored
    └── .gitkeep
```

### Companion deliverable (NOT in the repo)

A separate 2-page document, `rollout-plan.md`, describes how an agency would introduce this toolkit across the team: week 1 / month 1 / quarter 1, risks, success metrics. It lives outside the repo because it's guidance for agency leads deciding whether to adopt the toolkit, not something a user needs after adoption. This file is outside the scope of this PRD; the Claude Code session does not need to produce it.

---

## 3. Skills specification

### Skill format (all skills)

Each skill lives at `skills/<skill-name>/SKILL.md` with YAML frontmatter followed by markdown instructions. Example:

```markdown
---
name: client-weekly-brief
description: Produces a Monday-morning performance report for a single client, in agency house voice, using data pulled via Meta Ads and Google Ads MCPs and prior briefs read from the client folder. Publishes the draft to the client's Drive folder via the gws CLI. Triggered when the user asks for "the weekly brief for [client]", "Monday report", "how did [client] do last week", or similar.
---

# Client Weekly Brief

[Body instructions]
```

Skills may include additional files in their folder (templates, reference material) which Claude reads when the skill is active.

### 3.0 Standard structure every SKILL.md follows

Every skill's body (below the YAML frontmatter) must include these sections, in this order. This is the single most important consistency rule in the repo: it's how users discover what a skill does, what it needs from them, and what it won't touch.

**1. `## What this skill does`** — One paragraph, plain English. Written so that Claude can read it back to the user if asked "what does this skill do?". Covers purpose, the kind of output produced, and where that output goes.

**2. `## Before you start`** — Three short lists:
   - **Prerequisites:** what must be true for the skill to succeed (specific MCPs connected, `CLIENT.md` exists and contains named fields, specific files present)
   - **What this will produce:** file paths and Sheet writes the skill will make
   - **What this will NOT do:** explicit non-behaviours (never modifies live campaigns, never sends anything externally, never edits prior rows in the performance log)

**3. `## If anything is unclear, ask first`** — A list of specific missing-context triggers and the exact question to ask. Claude must surface these as questions rather than guessing. The skill-by-skill specs below give the clarifying triggers for each skill. General principle (also captured in §6.7):
   - Obvious defaults → proceed, state the assumption in the output
   - Sensible auto-create paths → propose and ask once
   - Missing required context (e.g., no client named) → ask
   - Ambiguous write targets → ask

**4. `## Instructions`** — The actual how-to-execute body. Step-by-step, concrete. Reference templates in the skill's own folder (`templates/performance-log-schema.md`) and tool names precisely (e.g., `gws sheets +append`, not "write to a Sheet").

**5. `## Failure modes`** — Specific things that can go wrong and what the skill should do. At minimum: MCP returns no data, platform attribution mismatches, required file missing, write tool fails.

The Claude Code session writing each SKILL.md must produce all five sections. A skill missing any of them fails review.

### Skill-by-skill spec

For each skill below, the PRD gives: purpose, trigger phrases, inputs, outputs, tools used, clarifying-question triggers, and specific guidance. The Claude Code session writing the SKILL.md files should expand each into a full instruction document following §3.0's structure, in the house style of Anthropic's own skills (see `anthropics/skills` on GitHub for reference).

---

#### 3.1 `client-weekly-brief`

**Purpose:** Produces a Monday-morning performance report for a single client.

**Trigger phrases:** "weekly brief for [client]", "Monday report", "how did [client] do last week", "write the weekly for [client]".

**Inputs:**
- `clients/<client-name>/CLIENT.md` — client context, KPIs, platforms, stack, **`performance_log_sheet_id`**
- `clients/<client-name>/weekly-reports/` — prior weeks' briefs (for narrative continuity)
- The client's performance-log Sheet (via `gws sheets +read`) — prior 4-8 weeks of structured numbers, one row per ISO week per platform
- Live data from Meta Ads MCP, Google Ads MCP, and LinkedIn Ads MCP for the prior ISO week (platforms actually used pulled from `CLIENT.md`)
- `CLAUDE.md` — agency voice rules, KPI taxonomy

**Outputs:**
- A new file at `clients/<client-name>/weekly-reports/<YYYY>-W<WW>.md`
- A new append-only row per platform in the performance-log Sheet (via `gws sheets +append`)
- Optionally, a Google Doc published to the client's Drive folder via `gws docs +write`

**Tools used:**
- Meta Ads MCP (read-only)
- Google Ads MCP (read-only)
- LinkedIn Ads MCP (read-only, where client runs LinkedIn)
- `gws` CLI (`sheets +read` to pull history, `sheets +append` to log this week, `docs +write` for optional Drive publish)

**Structure of the produced brief:**
1. TL;DR — one paragraph the client lead can paste into Slack
2. What moved and why — performance changes with context, not metrics in isolation
3. What we're changing this week — specific, action-oriented
4. Flag list — things that need client decision or further investigation

**Voice requirements:**
- Follow `CLAUDE.md` house voice rules strictly
- No exclamation marks
- Numbers always with baseline context ("CPA £42, up from £35 last week, still below £55 target")
- Honest about attribution uncertainty
- ROAS never more than one decimal place

**Continuity requirements:**
- Read the last 2-4 weekly briefs before writing (for narrative continuity)
- Read the last 4-8 rows of the performance-log Sheet for each platform (for numerical continuity and trend language)
- If the prior week said "we're trying X this week", the new brief must address whether X happened and what the result was
- Do not repeat stock phrases from prior briefs

**Performance-log Sheet semantics (critical):**
- The skill is **append-only**. It never updates a prior week's row.
- If platform numbers change retroactively (Meta attribution backfill, Google conversion modelling), the skill appends a new row with a suffix (`2026-W08-v2`) and a note explaining why — it does NOT edit the original row.
- One row per platform per week. If the client runs Meta and Google, the skill appends two rows (one to the `Meta` tab, one to the `Google` tab).
- Each row includes: week (ISO), spend, impressions, clicks, CTR, conversions, CPA, ROAS, and a short `notes` field (1 sentence, same prose style as the brief).
- If the performance-log Sheet does not yet exist for this client, the skill creates it following the structure in `templates/performance-log-schema.md` (bundled with the skill), records the new `performance_log_sheet_id` in a proposed `CLIENT.md` patch for human review, and proceeds.

**Clarifying questions the skill must ask before proceeding:**
- **No client named** → List the folders under `clients/` and ask which one. If no `clients/` folder exists, explain the toolkit expects one and point to `workflows/onboard-new-client.md`.
- **Client named but folder doesn't exist** → Say so, list close matches by name, and offer to run `workflows/onboard-new-client.md`.
- **`CLIENT.md` missing `performance_log_sheet_id`** → Propose creating a new performance-log Sheet in the client's Drive folder using the bundled schema. Ask for yes/no confirmation before creating. If yes, create, patch `CLIENT.md`, proceed.
- **ISO week not specified by the user** → Default to the most recently completed ISO week (Monday–Sunday, already finished). State the assumption in the first line of the brief ("Brief for W10, 3–9 March"). Do not ask.
- **MCP servers not connected** → If a required MCP for this client's platforms returns an auth error, stop and point the user to `/mcp` in Claude Code and `docs/troubleshooting.md`. Do not attempt to produce a brief from partial data.
- **Client runs a platform not yet supported** (e.g., TikTok without MCP access) → Produce the brief covering supported platforms, note the unsupported platform as a flag, suggest the user paste in a CSV export if they want it included.

**Failure modes to handle:**
- Missing data from MCP → flag as `⚠️ NEEDS HUMAN REVIEW`, do not estimate
- Platform attribution mismatches (Meta-reported ROAS differs from Stape server-side by >20%) → flag in the brief
- Client has no prior briefs → use a simpler structure and note it's the first one

---

#### 3.2 `creative-brief-to-assets`

**Purpose:** Takes a creative brief and produces platform-spec-compliant copy variants plus image generation prompts.

**Trigger phrases:** "write copy variants from this brief", "generate Meta ads from [brief]", "turn this brief into RSA assets".

**Inputs:**
- A creative brief (local file path, inline text, or Drive URL if `gws` available)
- `CLIENT.md` for brand voice and target audience
- `CLAUDE.md` for agency-level voice rules

**Outputs:**
- A markdown file at `clients/<client-name>/creative/<YYYY-MM>-<platform>-<description>.md` containing:
  - 5 Meta ad variants: primary text, headline, description, image prompt
  - 5 Google RSA variants: headlines (15 max 30 chars), descriptions (4 max 90 chars)
  - 3 LinkedIn sponsored content variants (where client runs LinkedIn)
- Image prompts are descriptive natural language, ready to paste into Midjourney / DALL-E / Nano Banana

**Tools used:**
- `gws` CLI (to read Drive-hosted briefs, optional)
- Otherwise no external tools

**Platform spec compliance (critical):**
- Meta: primary text ≤125 chars visible before "See more"; headlines ≤40 chars; descriptions ≤30 chars
- Google RSA: 15 headlines max 30 chars each; 4 descriptions max 90 chars each; include headline pinning recommendations
- LinkedIn sponsored content: intro text ≤150 chars for mobile preview; headline ≤70 chars

**Clarifying questions the skill must ask before proceeding:**
- **No brief provided** → Ask the user to paste the brief inline, give a file path, or provide a Drive URL.
- **Drive URL provided but `gws` not authenticated** → Stop and point to `gws auth login`. Do not attempt to proceed with a partial brief.
- **No client context** → Ask which client the brief is for so `CLIENT.md` can be used for voice calibration. If the user says "generic" or "no client yet", fall back to `CLAUDE.md` voice rules only and state this in the output header.
- **Brief is vague** (e.g., no clear audience, product, or angle) → Before producing variants, ask the user to confirm a one-line version of the angle. Do not invent a product positioning the brief doesn't support.
- **Platforms not specified in the user's request** → Default to all platforms the client runs (per `CLIENT.md`). If no client context, ask.

---

#### 3.3 `tracking-qa`

**Purpose:** Read-only audit of a client's tracking setup against their declared spec.

**Trigger phrases:** "QA the tracking for [client]", "audit [client]'s pixels", "check [client]'s GTM setup".

**Inputs:**
- `CLIENT.md` — which platforms the client runs on, which conversion events matter, their tracking stack
- Live GTM container data via GTM MCP
- Live Stape container data via Stape MCP
- Live GA4 data via GA4 MCP (last 7 days of event flow)

**Outputs:**
- A markdown file at `clients/<client-name>/tracking/gtm-audit-<YYYY-MM>.md`
- Findings categorised: `🔴 URGENT`, `🟡 WARNING`, `🟢 HEALTHY`
- For each finding: what, why it matters, specific fix (with GTM workspace link where possible)

**Tools used:**
- GTM MCP (read-only)
- Stape MCP (read-only)
- GA4 MCP (read-only)

**Checks to perform:**
- Every declared conversion event in `CLIENT.md` has a corresponding GTM tag
- Every tag fires on the correct trigger
- No duplicate pixels (Meta pixel twice, GA4 twice, etc.)
- Consent mode configured where required (EU clients)
- Server-side tagging consistent — if client declared Stape, events should route through Stape container
- Recent event volume in GA4 is non-zero for declared events
- No tags referencing deprecated dataLayer variables

**Non-destructive guarantee:**
- This skill NEVER modifies GTM or Stape configuration
- If a fix requires mutation, the skill proposes it as text and defers to `tracking-setup`

**Clarifying questions the skill must ask before proceeding:**
- **No client named** → List client folders, ask.
- **Client runs multiple GTM containers** → Ask which container to audit. Do not attempt to merge findings across containers without explicit instruction.
- **`CLIENT.md` has no declared tracking spec** → Explain the skill needs to know what the client's tracking *should* look like in order to audit it. Ask the user to fill in `CLIENT.md`'s tracking section, or offer to infer a spec from the currently-active tags and flag this as a less rigorous audit.
- **GTM MCP connected but user lacks read permission on the container** → Stop and show the exact permission the user needs to request (specific GTM role, specific account ID).

---

#### 3.4 `tracking-setup`

**Purpose:** Propose the GTM configuration for a new client; gate mutations behind explicit human approval.

**Trigger phrases:** "set up tracking for [client]", "propose GTM config for [client]", "onboard [client]'s tracking".

**Inputs:**
- `CLIENT.md` — platforms, conversion events, KPIs, existing tracking stack
- Any existing GTM container state (read via GTM MCP)

**Outputs:**
- A proposal markdown file at `clients/<client-name>/tracking/setup-proposal-<YYYY-MM-DD>.md` containing:
  - Proposed tags, triggers, variables (human-readable)
  - Server-side routing plan via Stape if applicable
  - Consent mode configuration
  - A "what this will change" diff against the current container state
- After human approval, the skill applies changes via GTM MCP write tools (one-by-one, with confirmation)

**Tools used:**
- GTM MCP (read always; write only after explicit human confirmation)
- Stape MCP (read always; write only after explicit human confirmation)

**Safety requirements:**
- The skill must NEVER apply changes without the user explicitly saying "proceed with the proposal" or equivalent
- Each write operation is confirmed individually; no bulk apply
- If the proposal modifies any tag that is currently firing, the skill flags this prominently
- Changes are applied to a new GTM workspace, never directly to the live container

**Clarifying questions the skill must ask before proceeding:**
- **No client named** → List client folders, ask.
- **Client's `CLIENT.md` tracking section is empty or unclear** → Stop. This skill cannot propose infrastructure without a spec to work from. Ask the user to fill in the tracking section, or offer to run a guided intake.
- **Existing GTM container already has conflicting tags** → Present the conflicts, ask whether to adapt the proposal to work alongside them or replace them.
- **User says "proceed" but hasn't named a specific operation** → Ask which operation to apply first. Never batch-apply from a generic "proceed".
- **Client uses server-side Stape and the proposal needs both containers updated** → Split the proposal into the web GTM changes and the Stape changes; ask for confirmation on each separately.

---

#### 3.5 `campaign-post-mortem`

**Purpose:** Structured end-of-campaign writeup that compounds into agency institutional knowledge.

**Trigger phrases:** "post-mortem for [campaign]", "write up [campaign] retrospective", "close out [campaign]".

**Inputs:**
- `clients/<client-name>/CLIENT.md` for context (including `performance_log_sheet_id`)
- The performance-log Sheet rows covering the campaign date range (via `gws sheets +read`) — preferred source for numbers
- Final performance data via Meta Ads, Google Ads, and LinkedIn Ads MCPs (used to verify Sheet rows and fill any gaps)
- The original campaign brief (from `briefs/`)
- Relevant weekly reports from the campaign period

**Outputs:**
- A post-mortem document at `clients/<client-name>/post-mortems/<YYYY-QQ>-<campaign-slug>.md`
- An append-only summary row to the performance-log Sheet's `Campaigns` tab (via `gws sheets +append`): campaign name, date range, total spend, result vs objective, one-line headline learning
- An appended entry to `agency-learnings.md` at the repo root — a condensed lesson (2-4 sentences) that future campaigns can learn from

**Post-mortem structure:**
1. Objective vs result (stated goal, actual outcome, ratio)
2. What worked and why
3. What didn't and why
4. Surprises (things that weren't predicted either way)
5. Learnings — things the agency should do differently next time
6. Open questions — things that need further testing

**Tools used:**
- Meta Ads MCP
- Google Ads MCP
- LinkedIn Ads MCP (where applicable)
- `gws` CLI (optional, to publish to Drive)

**Institutional-memory requirement:**
- The `agency-learnings.md` entry must be written to compound — specific enough to be actionable ("prospecting creatives with face-on-product imagery outperformed lifestyle by 35% ROAS on [client segment]"), not generic ("creative matters").

**Clarifying questions the skill must ask before proceeding:**
- **No campaign named** → List campaigns by reading `clients/*/briefs/` and cross-referencing the performance-log Sheet's `Campaigns` tab. Ask which.
- **Campaign date range unclear** → Ask for start and end dates. Do not assume from brief metadata alone.
- **Campaign brief not found in the client folder** → Note this in the post-mortem header ("no original brief on file") and proceed with what's available from the performance log and weekly reports. Do not fabricate an objective.
- **Performance-log rows for the date range don't exist** → Stop. Either the campaign pre-dates the toolkit, or weekly briefs weren't run during the campaign. Ask the user whether to pull live data directly from MCPs (slower, less precise attribution) or abort.

---

#### 3.6 `monthly-strategic-review`

**Purpose:** Drafts the monthly strategic review document that anchors longer-form client conversations.

**Trigger phrases:** "monthly review for [client]", "strategic review prep for [client]", "draft the monthly for [client]".

**Inputs:**
- Last 4 weeks of rows from the client's performance-log Sheet per platform (via `gws sheets +read`) — authoritative source for numbers
- Last 4 weekly briefs from `clients/<client-name>/weekly-reports/` (for narrative continuity and decisions taken)
- The client's media plan Google Sheet (via `gws sheets +read`) — budget vs pacing
- Last meeting notes Doc (via `gws drive files list` + `gws docs` read)
- Client's post-mortem files if any completed campaigns this month
- `CLIENT.md` for KPI targets

**Outputs:**
- A narrative review document (complete paragraphs, not bullets, per agency house voice rules)
- Published to the client's Drive folder as a Google Doc
- Local copy at `clients/<client-name>/monthly-reviews/<YYYY-MM>.md`
- An append-only summary row to the performance-log Sheet's `Monthly` tab (via `gws sheets +append`): month, spend per platform, aggregate CPA, aggregate ROAS, progress-against-target rating, one-line headline

**Tools used:**
- `gws` CLI (Drive, Sheets, Docs reads and writes)
- Meta Ads MCP
- Google Ads MCP
- LinkedIn Ads MCP (where applicable)

**Structure:**
1. Month in summary — narrative paragraph, not bullets
2. Progress against KPI targets — table with trajectory
3. What we tested, what we learned
4. Strategic recommendations for next month
5. Decisions we need from the client

**Voice note:**
- This is the most considered, narrative skill in the toolkit
- Writes in complete paragraphs, not bullet lists
- Allowed to take its time — output may be 800-1500 words

**Clarifying questions the skill must ask before proceeding:**
- **No client named** → List client folders, ask.
- **Month not specified** → Default to the most recently completed calendar month. State the assumption at the top of the review.
- **Fewer than 4 weekly briefs in the folder for the month** → Flag in the review header ("this review covers only partial weekly coverage") and proceed with what's available. Do not pad with fabricated context.
- **Media plan Sheet ID missing from `CLIENT.md`** → Produce the review without budget-vs-pacing analysis; note the gap at the top; offer to add the Sheet ID to `CLIENT.md` for next month.
- **Client has no prior monthly review** → Use a slightly longer introduction that establishes baseline context, and note it's the first monthly on file.

---

#### 3.7 `new-skill`

**Purpose:** Meta-skill that helps the agency extend the toolkit when they hit a workflow the current skills don't cover.

**Trigger phrases:** "create a new skill for [X]", "I keep doing [X] manually, can we make a skill?", "extend the toolkit with [X]".

**Inputs:**
- Natural language description of the new skill's purpose
- Optional: example inputs and desired outputs

**Outputs:**
- A properly-formatted new skill folder at `skills/<skill-name>/SKILL.md`
- Updated `README.md` skills list if the user approves
- A short proposal document at the root describing the new skill before it's created, for human review

**Tools used:**
- None external; operates on the filesystem only

**Behaviour:**
- Asks clarifying questions before writing (triggers, inputs, outputs, tools)
- Drafts the SKILL.md following the format of existing skills in this toolkit (every one of §3.0's five sections)
- Suggests whether the new skill should use MCPs or CLIs based on the decision framework in `docs/working-with-claude.md`
- Defers commit to the user — writes the file, doesn't `git add`

**Clarifying questions the skill must ask before proceeding:**
- **Description too vague** (e.g., "make something for reporting") → Ask for a concrete example: one specific task the user is doing manually today that this skill would automate.
- **Trigger phrases not specified** → Ask what the user would naturally type or say to invoke this skill. Offer 2-3 examples to calibrate.
- **Output target not specified** → Ask whether the output should be a markdown file, a Google Doc, a Sheet row, or something else.
- **Overlap with an existing skill** → If the proposed skill substantially overlaps with one that already exists (e.g., "a skill that reports weekly performance"), flag this and ask whether the user wants to extend the existing skill instead of creating a new one.
- **Proposed skill would mutate external state** (write to live campaigns, send emails) → Confirm the user understands this, apply the same safety pattern as `tracking-setup` (propose-first, explicit confirmation), and flag the MCP/OAuth scopes the new skill would need.

---

#### 3.8 `help`

**Purpose:** Discovery skill for new users. Invoked when the user doesn't know what the toolkit can do, what skill is right for their task, or how to provide a skill with the right inputs.

**Trigger phrases:** "help", "what can this toolkit do", "what skills are available", "how do I [X]", "what should I type to [X]", "I don't know where to start".

**Inputs:**
- The `skills/` directory (reads each skill's YAML frontmatter and `## What this skill does` section)
- The `workflows/` directory (reads each runbook's first paragraph)
- The user's natural-language description of what they're trying to accomplish

**Outputs:**
- A conversational response listing relevant skills, one-line purposes, and the minimum phrasing that would invoke each
- A specific follow-up suggestion — "to run the weekly brief for Acme Corp, say: `run the weekly brief for acme-corp`"
- If appropriate, a pointer to `workflows/` for multi-step flows

**Tools used:**
- None external. Reads the local filesystem only.

**Behaviour:**
- Reads all `skills/*/SKILL.md` files and extracts each skill's name and purpose
- Matches the user's described task against skill purposes; ranks skills by relevance
- If no skill fits, says so honestly and suggests either (a) using `new-skill` to create one, or (b) doing the task manually for this round
- Never invents a skill that doesn't exist; never overstates what a skill can do
- If the user asks about a specific skill by name, gives them that skill's `## What this skill does` and `## Before you start` content verbatim, then asks what they'd like to do

**Clarifying questions the skill must ask before proceeding:**
- **User asked "help" with no task description** → List the seven custom skills in one-line form, ask what they're trying to do.
- **User described a task that matches multiple skills** → List the candidates and ask which use case fits. Don't pick for them.
- **User described a task that matches no existing skill** → Say so, show the closest two or three skills, offer `new-skill` as a path.

---

## 4. Community skill to install (not authored by us)

One external skill is installed alongside our custom set. The `setup.sh` script clones it into the right location; `README.md` mentions it; we do not modify it.

| Skill | Repo | License | Role |
|---|---|---|---|
| `claude-ads` | `AgriciDaniel/claude-ads` | MIT | Deep cross-platform ad audit (250+ checks). Complements our custom skills; we do not duplicate it. |

---

## 5. Upstream dependencies (vendored)

Seven open-source projects the toolkit depends on. `setup.sh` clones each into `vendor/<name>/`; the MCPs are then referenced in the user's Claude Code config. Users can update each with a simple `git pull` inside `vendor/`.

| # | Repo | License | What it provides |
|---|---|---|---|
| 1 | `googleads/google-ads-mcp` | Apache 2.0 | Google Ads MCP. Official, read-only. |
| 2 | `gomarble-ai/facebook-ads-mcp-server` | MIT | Meta Ads MCP. Python, self-hosted with user's own Meta dev app. |
| 3 | `danielpopamd/linkedin-ads-mcp` | MIT | LinkedIn Ads MCP. Uses the official LinkedIn Marketing API; OAuth flow; credentials stored locally. |
| 4 | `stape-io/google-tag-manager-mcp-server` | Apache 2.0 | GTM MCP. |
| 5 | `stape-io/stape-mcp-server` | Apache 2.0 | Stape server-side MCP. |
| 6 | `stape-io/google-analytics-mcp-server` | Apache 2.0 | GA4 MCP. |
| 7 | `googleworkspace/cli` | Apache 2.0 | The `gws` CLI. One binary for Drive/Sheets/Docs/Gmail/Calendar. |

---

## 6. Key design decisions and rationale

These are decisions already made. The Claude Code session should NOT revisit them; it should implement them.

### 6.1 Self-hosted only, no paid services

Pipeboard, Supermetrics, Synter, and TrueClicks are all rejected in favour of self-hosted open-source equivalents. The explicit constraint is zero monthly cost beyond Claude Code itself. `docs/landscape.md` explains this choice honestly — acknowledging the trade-off (more setup time, maintenance) and why it's the right call for a small agency.

### 6.2 CLI for Google Workspace, MCPs for everything else

Google Workspace uses `gws` because Google themselves ship a mature, dynamically-generated, Apache 2.0 CLI that covers every Workspace API. Ad platforms and tracking use MCPs because the ecosystem has consolidated there and the use cases (long sessions, many calls, structured schemas) favour that model. The decision framework is explained in `docs/working-with-claude.md`.

### 6.3 Read-only by default

All ad platform and tracking MCPs are configured read-only in the default `setup.sh`. Write access is a deliberate opt-in per client, documented in `install.md`. The `tracking-setup` skill is the only mutation-capable skill in v1 and gates every write behind explicit confirmation.

### 6.4 Generic agency, not one-specific

`CLAUDE.md` is a template with placeholders. Example content is generic-agency — the toolkit reads as "here's how a small paid-social shop should use Claude Code" rather than LARPing as an employee of any particular agency. Only `examples/acme-corp/` contains concrete filled-in content, and Acme Corp is a deliberately generic widget company.

### 6.5 Performance data is logged append-only to a per-client Google Sheet

Every analysis skill (`client-weekly-brief`, `campaign-post-mortem`, `monthly-strategic-review`) writes structured numbers to a per-client performance-log Sheet in Drive, never to a local file. Rows are append-only: if platform numbers change retroactively (Meta attribution backfill, Google conversion modelling), a new suffixed row is appended with an explanation — the original is never edited. This preserves an auditable trail of what each week looked like at the moment the brief was written, and gives `monthly-strategic-review` a structured source rather than forcing it to re-parse prose from prior briefs.

### 6.6 Worked example is non-negotiable

`examples/acme-corp/` is the fastest way for a new user to understand what the toolkit actually produces. It must contain realistic, filled-in content — four weekly reports that show continuity across weeks, a brief that has been turned into creative, a tracking audit with real-shaped findings, and a performance-log mirror that includes at least one retroactive-correction row. Stub content defeats the purpose: someone evaluating whether to adopt the toolkit needs to see what outputs actually look like after a month of use.

### 6.7 Skills ask when stakes are real; proceed with stated assumptions otherwise

Every skill follows this rule when deciding whether to ask a clarifying question or proceed with a default:

- **Obvious defaults** (e.g., "last completed ISO week" for the weekly brief) → proceed, state the assumption in the first line of the output.
- **Missing config with a sensible auto-create path** (e.g., no `performance_log_sheet_id` yet) → propose the auto-create, ask once for yes/no.
- **Missing required context** (no client named, client doesn't exist, no brief provided) → ask.
- **Ambiguous write targets or destructive operations** → always ask. Never batch-apply mutations from a generic "proceed".

This avoids both failure modes: skills that stall on every turn waiting for clarification, and skills that silently guess wrong and produce output that looks confident but is referencing the wrong week, client, or account.

Each SKILL.md's `## If anything is unclear, ask first` section turns this principle into specific triggers for that skill.

---

## 7. Voice and writing guidance

### Repo-wide voice

- Direct without being blunt
- Plain English over jargon
- Numbers always with baseline context
- Honest about uncertainty
- No exclamation marks in client-facing writing
- No "rockstars", "crushing it", "ninja"
- Warm but not effusive

The tone should be considered and precise — closer to internal ops documentation than a tutorial. Warm but not chatty.

### README voice

Value proposition first (cost comparison table in the first 200 words). Tech second. Warm but confident. Should read as though written by someone who has actually used this at an agency, not someone describing it from the outside.

### CLAUDE.md voice

Opinionated. This is an agency's house rules, not a neutral document. Should include strong statements like "We do not optimise to CTR as a primary metric" rather than "CTR can be useful as a secondary metric."

### MAINTENANCE.md voice

Matter-of-fact, slightly dry. Reads like an internal ops doc. Not selling anything.

### Skill SKILL.md voice

Instructive, concrete. Claude (the executor) needs to read these and know exactly what to do. No filler; no "this skill helps you with...". Jump straight to instructions.

### Example content in `examples/acme-corp/`

Realistic. Weekly reports should have specific numbers, specific creative names, specific actions taken. The files in `examples/acme-corp/` should read as believable artifacts from an agency that's been using the toolkit for a quarter.

---

## 8. Success criteria

The repo is complete when:

1. ✅ A new user can clone it, follow `install.md`, and have a working Claude Code setup against a test Meta ad account within 2 hours.
2. ✅ The 8 custom skills (7 task skills + `help`) each follow the §3.0 structure: `What this skill does`, `Before you start`, `If anything is unclear, ask first`, `Instructions`, `Failure modes`. Every skill's clarifying-question rules match the spec in §3.
3. ✅ `examples/acme-corp/` contains four weeks of believable weekly reports that show continuity, one creative brief turned into assets, one tracking audit, and one post-mortem.
4. ✅ `CLAUDE.md` is a template with placeholders but has example content clearly marked as illustrative.
5. ✅ `MAINTENANCE.md` credibly describes ongoing upkeep so an agency can decide in advance whether they're able to own it.
6. ✅ `docs/landscape.md` contains honest cost comparisons and rationale for each tool choice.
7. ✅ `setup.sh` clones all six vendored repos, installs the community skill, and writes Claude Code config with user-provided API keys.
8. ✅ The repo README's first 200 words make clear what the toolkit is, who it's for, and what it costs to run — enough for an agency lead to decide whether to read further.
9. ✅ A new user who opens Claude Code in the repo and types "help" or "what can this do?" gets a usable answer from the `help` skill alone, without needing to read documentation first.
10. ✅ `SKILLS.md` at the repo root lists every skill with a one-line purpose and the minimum phrasing that invokes it.

---

## 9. Out of scope for v1

The Claude Code session should NOT attempt any of the following in v1. If the build has extra time, flag them as v2 candidates.

- TikTok Ads beyond what Pipeboard's open-source MCP supports (LinkedIn Ads IS in scope via `danielpopamd/linkedin-ads-mcp`)
- Multi-user concurrent access (single-operator tool for v1)
- Automated Slack/Gmail integration (security risk; deferred)
- A web UI (markdown-first is deliberate)
- Tests for the skills themselves (skills are instructions, not code; testing them is a human-in-the-loop activity)
- Write access to Meta Ads or Google Ads APIs (read-only v1)
- CI / CD (this is a local toolkit, not a deployed service)

---

## 10. Build order for the Claude Code session

Recommended sequence. Each batch produces reviewable output; do not proceed to the next batch without committing and (if possible) a human review.

### Batch 1: Anchors
- `README.md`
- `CLAUDE.md` (template with generic-agency example content)
- `MAINTENANCE.md`
- `SKILLS.md` (skill catalogue — one-line per skill with invocation phrasing)
- `docs/landscape.md`
- `LICENSE` (MIT)
- `.gitignore`

### Batch 2: One skill, fully worked
- `skills/client-weekly-brief/SKILL.md`
- `skills/client-weekly-brief/templates/performance-log-schema.md` (the schema the skill uses to create a new log Sheet for a client that doesn't have one yet — column definitions, tab layout, example first row)
- One example weekly report in `examples/acme-corp/weekly-reports/2026-W08.md`
- `examples/acme-corp/CLIENT.md` (must include a `performance_log_sheet_id` field, even if the example value is a placeholder)

**Checkpoint:** human reviews the pattern. Batch 3 follows the same pattern across all skills.

### Batch 3: Remaining skills
- `skills/creative-brief-to-assets/SKILL.md`
- `skills/tracking-qa/SKILL.md`
- `skills/tracking-setup/SKILL.md`
- `skills/campaign-post-mortem/SKILL.md`
- `skills/monthly-strategic-review/SKILL.md`
- `skills/new-skill/SKILL.md`
- `skills/help/SKILL.md`

### Batch 4: Workflows
- `workflows/onboard-new-client.md`
- `workflows/weekly-reporting.md`
- `workflows/pre-pitch-research.md`

### Batch 5: Examples (worked dummy client)
- `examples/acme-corp/weekly-reports/2026-W09.md`
- `examples/acme-corp/weekly-reports/2026-W10.md`
- `examples/acme-corp/weekly-reports/2026-W11.md` (with continuity from prior weeks — references decisions made in W08/W09)
- `examples/acme-corp/performance-log.md` — markdown mirror of what the performance-log Sheet contains after four weeks of use. Must have four rows per platform (Meta, Google), a `Campaigns` tab entry for the closed Q4 campaign, and at least one `2026-W08-v2` retroactive-correction row with a note explaining why.
- `examples/acme-corp/briefs/2026-q1-awareness-brief.md`
- `examples/acme-corp/creative/2026-03-meta-prospecting-variants.md`
- `examples/acme-corp/post-mortems/2025-q4-campaign-post-mortem.md`
- `examples/acme-corp/tracking/gtm-audit-2026-03.md`

### Batch 6: Setup and operational docs
- `install.md`
- `setup.sh`
- `docs/security.md`
- `docs/working-with-claude.md`
- `docs/troubleshooting.md`

### Batch 7: Final polish
- Cross-link docs (README links to MAINTENANCE.md, landscape.md, etc.)
- Consistency pass on voice
- Confirm all file paths referenced in skills actually match the structure

---

## 11. Instructions to the Claude Code session executing this PRD

You are building a public GitHub repo. Work in an empty directory.

**Before starting:**
1. Read this PRD in full.
2. Read `README.md` of `anthropics/skills` on GitHub to confirm the current SKILL.md format.
3. Read `README.md` of `googleworkspace/cli` on GitHub to confirm `gws` command syntax for the skills that reference it.
4. Ask the human (Aaron) at most three clarifying questions before beginning. If nothing is unclear, start.

**Throughout the build:**
- Commit after each batch with a descriptive message.
- If a decision point is underspecified, use the decision framework in this PRD; do not ask for clarification unless genuinely stuck.
- If you realise a design decision in this PRD is wrong, raise it once with a proposed alternative; if the human disagrees, proceed with the PRD as written.
- Follow the voice guidance in Section 7 throughout.
- Do not write tests, CI, or deployment configuration. This is a local toolkit.
- When writing example content in `examples/acme-corp/`, use plausible made-up numbers and campaign names; do NOT use real client data.

**When writing SKILL.md files:**
- Follow the format of skills in `anthropics/skills` (YAML frontmatter with `name` and `description`, then markdown instructions).
- The `description` field must be specific enough that Claude knows when to invoke the skill — include trigger phrases.
- The body should be instructional, not explanatory. Think: what would Claude need to know to execute this correctly on a Monday morning?

**When done:**
- Produce a short `BUILD-SUMMARY.md` at the root listing what was built, what was deferred, and any decisions made during the build that went beyond this PRD.
- Make sure `setup.sh` is executable (`chmod +x`).
- Verify all internal links in markdown files resolve.

---

## 12. Appendix: references

- Anthropic skills repo: `github.com/anthropics/skills` — SKILL.md format reference
- `gws` CLI: `github.com/googleworkspace/cli` — command syntax reference
- Meta Ads MCP (vendored): `github.com/gomarble-ai/facebook-ads-mcp-server`
- Google Ads MCP (vendored): `github.com/googleads/google-ads-mcp`
- LinkedIn Ads MCP (vendored): `github.com/danielpopamd/linkedin-ads-mcp`
- Stape MCPs (vendored): `github.com/stape-io/{google-tag-manager-mcp-server,stape-mcp-server,google-analytics-mcp-server}`
- Community skill installed: `github.com/AgriciDaniel/claude-ads`
- Structural reference (what not to copy): `github.com/alejoacelas/aim-ai-workshop` — a workshop delivery repo; our toolkit optimises differently.
