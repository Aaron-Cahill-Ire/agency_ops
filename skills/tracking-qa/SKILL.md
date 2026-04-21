---
name: tracking-qa
description: Read-only audit of a client's tracking setup against their declared spec in CLIENT.md. Checks GTM tags, Stape server-side routing, and GA4 event flow. Never modifies any tracking configuration. Triggered when the user asks to "QA the tracking for [client]", "audit [client]'s pixels", "check [client]'s GTM setup", or similar.
---

# Tracking QA

## What this skill does

Performs a read-only audit of a client's tracking infrastructure — GTM web container, Stape server-side container, and GA4 event flow — against the tracking spec declared in their `CLIENT.md`. Produces a categorised findings report with specific, actionable fixes. Never modifies any tracking configuration.

## Before you start

**Prerequisites:**
- `clients/<client-name>/CLIENT.md` exists with a tracking section (GTM container ID, Stape container URL, GA4 property ID, declared conversion events)
- GTM MCP is connected and the user has read access to the client's GTM container
- Stape MCP is connected (where the client uses server-side tagging)
- GA4 MCP is connected and the user has read access to the client's GA4 property

**What this will produce:**
- A markdown file at `clients/<client-name>/tracking/gtm-audit-<YYYY-MM>.md`
- Findings categorised as `🔴 URGENT`, `🟡 WARNING`, or `🟢 HEALTHY`
- For each finding: what it is, why it matters, and a specific fix

**What this will NOT do:**
- Never modifies GTM containers, Stape configuration, or GA4 settings
- Never creates or edits tags, triggers, or variables
- If a fix requires a mutation, the finding proposes it as text and defers to the `tracking-setup` skill

## If anything is unclear, ask first

- **No client named** — List client folders under `clients/` and ask which client to audit.
- **Client runs multiple GTM containers** — Ask which container to audit. Do not merge findings across containers without explicit instruction.
- **`CLIENT.md` has no declared tracking spec** — Explain that this skill needs to know what tracking *should* look like to audit it. Offer two paths: (a) the user fills in `CLIENT.md`'s tracking section, or (b) infer a spec from currently-active tags and flag this as a less rigorous audit.
- **GTM MCP connected but user lacks read permission on the container** — Stop and show the exact permission needed: the user's Google account needs "Read" access to the GTM container (Container > Users > Add user with "Read" permission). Provide the GTM account and container IDs so the user knows exactly what to request.

## Instructions

### 1. Read context

1. `clients/<client-name>/CLIENT.md` — tracking stack section: GTM container ID, Stape container URL, GA4 property ID, Meta Pixel ID, Google Ads conversion tag, declared conversion events
2. `CLAUDE.md` — for any agency-wide tracking conventions

### 2. Pull live state

Query each MCP for the current configuration:

**GTM MCP:**
- List all tags in the container
- List all triggers
- List all variables
- Note the container's published version vs any active workspace drafts

**Stape MCP (where applicable):**
- List all server-side tags
- List event routing rules
- Check which events are being forwarded from the web container

**GA4 MCP:**
- Pull the last 7 days of event data for all declared conversion events
- Check which events have non-zero volume
- Check for unexpected events (events firing that aren't declared in `CLIENT.md`)

### 3. Run checks

Perform each check below. For each, record a finding as URGENT, WARNING, or HEALTHY.

**Tag coverage:**
- Every declared conversion event in `CLIENT.md` has a corresponding GTM tag → 🔴 if missing
- Every tag references the correct pixel/conversion ID from `CLIENT.md` → 🔴 if mismatched

**Trigger correctness:**
- Every tag fires on the correct trigger (e.g., purchase tag fires on order confirmation page, not all pages) → 🔴 if wrong trigger
- No tags fire on overly broad triggers (e.g., "All Pages" for a conversion tag) → 🟡 if found

**Duplicate detection:**
- No duplicate pixels (e.g., Meta Pixel loaded twice, GA4 config tag duplicated) → 🟡 if found
- No duplicate conversion tags for the same event → 🔴 if found (causes double-counting)

**Consent mode:**
- If the client's market requires consent (EU, UK, California), check that consent mode is configured on relevant tags → 🟡 if missing
- Check for a consent management platform tag (e.g., CookieBot, OneTrust) → 🟡 if client is in a consent-required market and no CMP is found

**Server-side consistency (where Stape is declared):**
- Events that should route through Stape are actually routing through it → 🔴 if client declared server-side and events are only firing browser-side
- Stape container is receiving events (non-zero volume in last 7 days) → 🔴 if zero

**GA4 event flow:**
- Every declared conversion event has non-zero volume in the last 7 days → 🟡 if zero (could be low traffic, could be broken)
- No unexpected high-volume events that aren't declared → 🟡 if found (not necessarily wrong, but worth surfacing)

**Deprecated elements:**
- No tags referencing deprecated dataLayer variables → 🟡 if found
- No tags using deprecated tag templates → 🟡 if found

### 4. Write the audit report

Create `clients/<client-name>/tracking/gtm-audit-<YYYY-MM>.md` with this structure:

```markdown
# Tracking Audit — <Client Name> (<Month Year>)

**Container:** GTM-XXXXXXX
**Audit date:** <YYYY-MM-DD>
**Audited against:** CLIENT.md tracking spec (last updated <date if known>)

## Summary

[One paragraph: overall health, count of findings by severity, most important issue.]

🔴 URGENT: X findings
🟡 WARNING: X findings
🟢 HEALTHY: X checks passed

## Findings

### 🔴 URGENT

#### [Finding title]
**What:** [Specific description of the issue]
**Why it matters:** [Business impact — e.g., "conversions are being double-counted, inflating ROAS"]
**Fix:** [Specific remediation — e.g., "Remove tag GTM-ABC123 which duplicates the Meta Pixel. Keep tag GTM-DEF456 which fires on the correct trigger."]

### 🟡 WARNING

[Same format per finding]

### 🟢 HEALTHY

[Brief list of checks that passed]
```

### 5. Present for review

After writing the report, summarize:
- Number of findings by severity
- The single most important issue (if any)
- Whether any checks could not be completed (MCP access issues, missing data)

## Failure modes

- **GTM MCP returns no data** — Report that the container could not be read. List possible causes: wrong container ID in `CLIENT.md`, insufficient permissions, MCP auth expired. Do not produce a partial audit from assumptions.
- **GA4 shows zero events for a declared conversion** — Flag as 🟡 WARNING, not 🔴 URGENT. Zero events could mean the tracking is broken, or it could mean there were genuinely no conversions in the last 7 days (low-traffic client). State both possibilities and recommend the user check manually.
- **Client uses a tracking tool not covered by the MCPs** (e.g., Segment, Tealium) — Note it in the report header as a gap. Audit what's accessible via GTM/Stape/GA4 and flag the uncovered tool for manual review.
- **CLIENT.md tracking spec is incomplete** — If the user opted for an inferred spec, include a prominent header: "This audit inferred the tracking spec from live container state. It can verify internal consistency but not whether the setup matches business intent. For a full audit, complete the tracking section of CLIENT.md."
