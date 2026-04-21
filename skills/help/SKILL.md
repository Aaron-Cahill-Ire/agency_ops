---
name: help
description: Discovery skill for new users. Lists available skills, matches the user's task to the right skill, and shows how to invoke it. Triggered when the user says "help", "what can this toolkit do", "what skills are available", "how do I [X]", "what should I type to [X]", "I don't know where to start", or similar.
---

# Help

## What this skill does

Helps users discover what the toolkit can do and find the right skill for their task. Reads all installed skills' metadata, matches the user's described task to relevant skills, and provides the minimum phrasing to invoke each one. Points to workflows for multi-step processes. Never invents capabilities that don't exist.

## Before you start

**Prerequisites:**
- The `skills/` directory exists with at least one skill installed
- Each skill has a `SKILL.md` with YAML frontmatter (`name`, `description`) and a `## What this skill does` section

**What this will produce:**
- A conversational response (not a file) listing relevant skills, their purposes, and how to invoke them
- A specific follow-up suggestion tailored to the user's task

**What this will NOT do:**
- Never creates files
- Never modifies configuration
- Never invokes other skills directly — it tells the user what to type

## If anything is unclear, ask first

- **User asked "help" with no task description** — List all installed skills in a concise table (name, one-line purpose, trigger phrase). Then ask: "What are you trying to do? I can point you to the right skill."
- **User described a task that matches multiple skills** — List the candidates with a brief explanation of how each one applies. Ask which use case fits. Do not pick for them.
- **User described a task that matches no existing skill** — Say so honestly. Show the 2–3 closest skills and explain how they differ from what was asked. Offer: "You could use the `new-skill` skill to create one that fits, or do this manually for now."

## Instructions

### 1. Read installed skills

Read the YAML frontmatter and `## What this skill does` section from every `skills/*/SKILL.md` file. Extract:
- `name` — the skill identifier
- `description` — what it does and when to use it (from frontmatter)
- First paragraph of `## What this skill does` — the plain-English explanation

Also check `workflows/*.md` — read the first paragraph of each for multi-step process descriptions.

### 2. Match the user's task

If the user described a task:
- Compare their description against each skill's `description` field and `## What this skill does` content
- Rank skills by relevance
- Consider partial matches — the user's described task might be one step of a multi-step workflow

### 3. Respond

**If the user asked a general "help" or "what can this do?":**

List all skills in a table:

```
Here's what this toolkit can do:

| Skill | Purpose | Say this |
|-------|---------|---------|
| client-weekly-brief | Monday performance report per client | "weekly brief for [client]" |
| creative-brief-to-assets | Brief → ad copy + image prompts | "write copy variants from this brief" |
| ... | ... | ... |

There are also multi-step workflows:
- Onboard a new client → see workflows/onboard-new-client.md
- Weekly reporting cadence → see workflows/weekly-reporting.md
- Pre-pitch research → see workflows/pre-pitch-research.md

What are you trying to do?
```

**If the user described a specific task:**

Name the matching skill, explain why it fits, and give the exact invocation:

```
That sounds like the `client-weekly-brief` skill — it pulls data from Meta and Google Ads, reads prior briefs for continuity, and produces a performance report in agency voice.

To run it: "weekly brief for acme-corp"

Before you start, make sure:
- [List the relevant prerequisites from the skill's "Before you start" section]
```

**If the user asked about a specific skill by name:**

Read that skill's `## What this skill does` and `## Before you start` sections and present them. Then ask: "Want to run it?"

### 4. Handle edge cases

- **User asks about a skill that doesn't exist** — Say it doesn't exist. Don't approximate. Suggest `new-skill` if their need is legitimate.
- **User seems confused about the toolkit in general** — Point to `README.md` for the overview and `docs/working-with-claude.md` for tips on getting good output from Claude Code.
- **User is looking for a workflow, not a single skill** — Point to the relevant file in `workflows/`.

## Failure modes

- **No skills installed** (empty `skills/` directory) — Say "No skills are installed yet. Check the README for setup instructions."
- **A skill's SKILL.md is malformed** (missing frontmatter or sections) — Skip it in the listing and note: "One skill ([name]) has a formatting issue — check its SKILL.md."
- **User describes a task that's explicitly out of scope** (e.g., "modify my Meta campaigns") — Explain the toolkit's read-only constraint (per `CLAUDE.md`) and suggest the manual approach.
