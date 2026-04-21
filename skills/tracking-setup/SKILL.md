---
name: tracking-setup
description: Proposes GTM configuration for a new or existing client, then applies changes one-by-one after explicit human approval. The only skill in this toolkit that can write to GTM or Stape. Triggered when the user asks to "set up tracking for [client]", "propose GTM config for [client]", "onboard [client]'s tracking", or similar.
---

# Tracking Setup

## What this skill does

Reads a client's declared tracking spec from `CLIENT.md`, compares it against the current state of their GTM container, and produces a detailed proposal for tags, triggers, variables, server-side routing, and consent mode configuration. After the user reviews and explicitly approves the proposal, applies changes one at a time to a new GTM workspace — never directly to the live container.

## Before you start

**Prerequisites:**
- `clients/<client-name>/CLIENT.md` exists with a completed tracking section (platforms, conversion events, pixel/tag IDs, server-side setup if applicable)
- GTM MCP is connected with write access enabled for this client's container
- Stape MCP is connected with write access (where the client uses server-side tagging)
- The user understands this skill will propose mutations to their GTM container

**What this will produce:**
- A proposal file at `clients/<client-name>/tracking/setup-proposal-<YYYY-MM-DD>.md`
- After approval: new tags, triggers, and variables in a new GTM workspace (not the live container)
- After approval: server-side tag configuration in Stape (where applicable)

**What this will NOT do:**
- Never applies changes without explicit user confirmation — proposal first, always
- Never publishes the GTM workspace to the live container (the user does that manually)
- Never modifies ad platform settings (Meta, Google Ads, LinkedIn)
- Never deletes existing tags without explicit confirmation per tag

## If anything is unclear, ask first

- **No client named** — List client folders under `clients/` and ask.
- **Client's `CLIENT.md` tracking section is empty or unclear** — Stop. This skill cannot propose infrastructure without a spec. Ask the user to fill in the tracking section, or offer to run a guided intake: "What platforms does this client use? What events do you want to track? Do you want server-side tagging?"
- **Existing GTM container already has conflicting tags** — Present the conflicts clearly (e.g., "There's already a Meta Pixel tag firing on All Pages. The proposal would add a new one firing on the purchase event only."). Ask whether to adapt the proposal to work alongside existing tags or replace them.
- **User says "proceed" without naming a specific operation** — Ask which operation to apply first. Never batch-apply from a generic "proceed."
- **Client uses server-side Stape and the proposal needs both containers updated** — Split the proposal into web GTM changes and Stape changes. Ask for confirmation on each set separately.

## Instructions

### 1. Read context

1. `clients/<client-name>/CLIENT.md` — full tracking section
2. `CLAUDE.md` — any agency-wide tracking conventions
3. Current GTM container state via GTM MCP: list all existing tags, triggers, variables
4. Current Stape configuration via Stape MCP (where applicable)

### 2. Analyze the gap

Compare what `CLIENT.md` says the tracking should be against what currently exists. Categorise:
- **Missing:** Tags/triggers that should exist but don't
- **Misconfigured:** Tags/triggers that exist but are set up incorrectly
- **Redundant:** Tags/triggers that exist but shouldn't (duplicates, deprecated)
- **Correct:** Tags/triggers that match the spec — no action needed

### 3. Write the proposal

Create `clients/<client-name>/tracking/setup-proposal-<YYYY-MM-DD>.md`:

```markdown
# Tracking Setup Proposal — <Client Name>

**Date:** <YYYY-MM-DD>
**Based on:** CLIENT.md tracking spec
**Current container:** GTM-XXXXXXX (version <N>)

## Summary

[One paragraph: what the proposal does, how many operations, estimated impact.]

## What this will change

[A clear diff-style summary: what's being added, what's being modified, what's being removed.]

## Proposed operations

### 1. [Operation title]
**Type:** Create tag / Modify trigger / Create variable / etc.
**Details:** [Specific configuration — tag type, trigger conditions, variable value]
**Why:** [Brief rationale tied to CLIENT.md spec]
**Risk:** [Low/Medium/High — and what could go wrong]

### 2. [Next operation]
...

## Server-side changes (Stape)

[If applicable — same format as above, separated for independent confirmation]

## Consent mode configuration

[If applicable — what consent signals are being checked, which tags are gated]

## What this does NOT change

[Explicit list of existing tags/triggers left untouched and why]
```

### 4. Wait for approval

Present the proposal summary to the user. Do not proceed until the user explicitly approves.

Acceptable approval phrases: "proceed with the proposal," "apply operation 1," "go ahead with the GTM changes," or equivalent clear confirmation.

Not acceptable: "looks good" (ambiguous — could mean they're still reading), "ok" (too vague for mutation operations). If the user's response is ambiguous, ask: "To confirm — should I apply operation 1 ([title]) to the GTM workspace now?"

### 5. Apply changes one at a time

For each approved operation:

1. State which operation you are about to apply
2. Apply it via GTM MCP (creates in a new workspace, not the live container)
3. Report the result: success or failure, with the GTM workspace URL
4. Wait for confirmation before proceeding to the next operation

If any operation fails:
- Report the exact error
- Do not attempt the next operation
- Ask the user how to proceed

### 6. Server-side changes (separate confirmation)

If the proposal includes Stape changes, these are a separate confirmation cycle:
1. Present the Stape changes
2. Wait for explicit approval
3. Apply one at a time via Stape MCP
4. Report results

### 7. Document what was done

After all approved operations are applied, append a summary to the proposal file:

```markdown
## Applied operations log

| # | Operation | Status | Workspace | Timestamp |
|---|-----------|--------|-----------|-----------|
| 1 | [title] | ✅ Applied | GTM-XXXXXXX / Workspace "agency-ops-setup" | <timestamp> |
| 2 | [title] | ✅ Applied | ... | ... |
```

Remind the user: "Changes are in a GTM workspace, not yet live. Review the workspace in GTM and publish when ready."

## Failure modes

- **GTM MCP write access not enabled** — The skill detects this when the first write operation fails. Stop, explain that write access must be enabled in the MCP configuration, and point to `install.md` for instructions on enabling write access per client.
- **Container has been modified since the proposal was written** — If the user approves the proposal hours or days after it was written, re-read the container state before applying. If anything has changed, flag the differences and ask whether to proceed with the original proposal or regenerate it.
- **Operation partially applied** (e.g., tag created but trigger failed) — Report exactly what succeeded and what failed. Do not attempt to roll back the successful operation. Let the user decide.
- **User wants to undo an applied operation** — Explain that the operation was applied to a GTM workspace (not live). They can delete the workspace in GTM to discard all changes, or manually remove specific items. This skill does not auto-rollback.
