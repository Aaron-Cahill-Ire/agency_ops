---
name: new-skill
description: Meta-skill that helps the agency extend the toolkit when they hit a workflow the current skills don't cover. Guides the user through defining purpose, triggers, inputs, outputs, and tools, then produces a properly formatted SKILL.md. Triggered when the user asks to "create a new skill for [X]", "I keep doing [X] manually, can we make a skill?", "extend the toolkit with [X]", or similar.
---

# New Skill

## What this skill does

Guides the creation of a new skill for this toolkit when the existing skills don't cover a workflow the agency needs. Asks clarifying questions, checks for overlap with existing skills, and produces a properly formatted SKILL.md file following the same five-section structure as every other skill in the toolkit. Operates entirely on the local filesystem — no external tools.

## Before you start

**Prerequisites:**
- The user has a workflow they want to automate or standardize
- The `skills/` directory exists with at least one existing skill for format reference

**What this will produce:**
- A new skill folder at `skills/<skill-name>/SKILL.md`
- Optionally, template files in the skill's folder
- A proposed update to `SKILLS.md` at the repo root (for user approval)

**What this will NOT do:**
- Never commits files to git — writes the file and defers commit to the user
- Never modifies existing skills
- Never installs new MCP servers or dependencies

## If anything is unclear, ask first

- **Description too vague** (e.g., "make something for reporting") — Ask for a concrete example: "Describe one specific task you're doing manually today that this skill would automate. Walk me through what you do step by step."
- **Trigger phrases not specified** — Ask: "What would you naturally type to invoke this skill? For example, our weekly brief skill is triggered by 'weekly brief for [client]'. Give me 2–3 phrases you'd use."
- **Output target not specified** — Ask: "Where should the output go? A markdown file in the client folder? A Google Doc? A Sheet row? Something else?"
- **Overlap with an existing skill** — If the proposed skill substantially overlaps with one that already exists, flag it: "This sounds like it overlaps with [existing skill], which already [does X]. Would you rather extend that skill or create a separate one?" List the specific overlap.
- **Proposed skill would mutate external state** (write to live campaigns, send emails, modify GTM) — Confirm the user understands the implications. Apply the same safety pattern as `tracking-setup`: propose-first, explicit confirmation per operation. Flag the MCP/OAuth scopes the new skill would need.

## Instructions

### 1. Understand the workflow

Ask the user to describe:
1. **What they do today** — the manual workflow, step by step
2. **When they do it** — frequency, trigger condition
3. **What inputs they need** — files, data sources, client context
4. **What output looks like** — format, destination, who reads it
5. **What tools are involved** — which MCPs, CLIs, or external services

If the user gives a brief answer, ask follow-up questions until you have enough to write concrete instructions.

### 2. Check for overlap

Read the `description` field in each existing `skills/*/SKILL.md` frontmatter. If any existing skill covers more than 50% of the proposed workflow:
- Name the overlapping skill
- Explain the specific overlap
- Ask: extend the existing skill, or create a new one?

### 3. Choose a name

Propose a lowercase-hyphenated name (e.g., `budget-pacing-check`, `competitor-audit`). The name should:
- Describe the action, not the output
- Be 2–4 words
- Not duplicate an existing skill name

### 4. Determine tool requirements

Based on the workflow, suggest which tools the skill should use:
- **MCPs** — for long-running sessions with structured data (ad platforms, GTM, GA4)
- **gws CLI** — for Google Workspace operations (Sheets, Docs, Drive)
- **No external tools** — for skills that operate on local files only

Reference the decision framework in `docs/working-with-claude.md` if the user is unsure.

### 5. Write the SKILL.md

Create `skills/<skill-name>/SKILL.md` following the exact structure of existing skills:

```yaml
---
name: <skill-name>
description: <1-2 sentence description including trigger phrases>
---
```

Then the five required sections:

1. **`## What this skill does`** — One paragraph, plain English
2. **`## Before you start`** — Prerequisites, what this will produce, what this will NOT do
3. **`## If anything is unclear, ask first`** — Specific missing-context triggers with exact questions
4. **`## Instructions`** — Step-by-step, concrete, referencing specific tools and file paths
5. **`## Failure modes`** — What can go wrong and what the skill should do about it

### 6. Create supporting files

If the skill needs templates (schemas, reference material):
- Create them in `skills/<skill-name>/templates/`
- Reference them from the SKILL.md instructions

### 7. Propose SKILLS.md update

Draft a new row for `SKILLS.md`:

```
| [<skill-name>](skills/<skill-name>/SKILL.md) | <one-line purpose> | "<trigger phrase>" |
```

Present it for the user's approval before writing.

### 8. Present for review

Show the user:
- The proposed skill name
- The SKILL.md content (or a summary if long)
- Any template files created
- The proposed SKILLS.md update
- Any MCP/OAuth requirements the new skill introduces

## Failure modes

- **User's described workflow is too complex for a single skill** — Suggest splitting into two skills or a workflow (in `workflows/`). Skills should do one thing well; workflows chain multiple skills.
- **Proposed skill requires an MCP that isn't installed** — Note this as a prerequisite in the SKILL.md's "Before you start" section. Point to `install.md` and `setup.sh` for adding new MCP servers.
- **User wants the skill to do something unsafe** (delete campaigns, send emails automatically) — Explain the toolkit's safety model. If they still want it, add aggressive guardrails: propose-first, per-operation confirmation, and prominent warnings in the "What this will NOT do" and "Failure modes" sections.
- **Existing skill could be extended instead** — If the user confirms they want a new skill despite overlap, proceed but note the overlap in the new skill's "What this skill does" section to help future users understand the distinction.
