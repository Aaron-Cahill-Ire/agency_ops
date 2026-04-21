---
name: creative-brief-to-assets
description: Takes a creative brief and produces platform-spec-compliant copy variants plus image generation prompts for Meta, Google RSA, and LinkedIn. Triggered when the user asks to "write copy variants from this brief", "generate Meta ads from [brief]", "turn this brief into RSA assets", or similar.
---

# Creative Brief to Assets

## What this skill does

Takes a creative brief (provided as a local file, inline text, or Google Drive URL) and produces platform-specification-compliant ad copy variants plus descriptive image generation prompts. Output covers Meta Ads, Google Responsive Search Ads, and LinkedIn Sponsored Content — scoped to whichever platforms the client actually runs. Every variant respects platform character limits precisely.

## Before you start

**Prerequisites:**
- A creative brief exists (file path, inline text, or Drive URL)
- `clients/<client-name>/CLIENT.md` exists for brand voice calibration (or the user has said "generic / no client yet")
- `CLAUDE.md` exists at the repo root for agency voice rules
- If the brief is a Drive URL: `gws` CLI is authenticated

**What this will produce:**
- A markdown file at `clients/<client-name>/creative/<YYYY-MM>-<platform>-<description>.md`
- 5 Meta ad variants (primary text, headline, description, image prompt)
- 5 Google RSA variant sets (up to 15 headlines at max 30 chars, 4 descriptions at max 90 chars)
- 3 LinkedIn Sponsored Content variants (where client runs LinkedIn)

**What this will NOT do:**
- Never uploads ads to any platform
- Never modifies existing campaigns
- Never generates actual images — produces descriptive prompts for Midjourney, DALL-E, or similar

## If anything is unclear, ask first

- **No brief provided** — Ask the user to paste the brief inline, give a file path, or provide a Drive URL.
- **Drive URL provided but `gws` not authenticated** — Stop and point to `gws auth login`. Do not proceed with a partial brief.
- **No client context** — Ask which client the brief is for so `CLIENT.md` can be used for voice calibration. If the user says "generic" or "no client yet," fall back to `CLAUDE.md` voice rules only and state this in the output header.
- **Brief is vague** (no clear audience, product, or angle) — Before producing variants, ask the user to confirm a one-line version of the angle. Do not invent a product positioning the brief doesn't support.
- **Platforms not specified in the user's request** — Default to all platforms the client runs (per `CLIENT.md`). If no client context, ask which platforms to produce for.

## Instructions

### 1. Read context

1. Read `CLAUDE.md` for agency voice rules
2. Read `clients/<client-name>/CLIENT.md` for brand voice notes, target audience, platform list
3. Read the creative brief (file, inline, or via `gws drive files export` for Drive URLs)

### 2. Extract brief essentials

Before writing variants, identify and confirm internally:
- **Product/service:** What specifically is being advertised
- **Target audience:** Who the ads are for
- **Angle/hook:** The single creative angle this brief is built on
- **Offer:** Any specific offer, discount, or CTA
- **Tone:** Derived from `CLIENT.md` brand voice notes + `CLAUDE.md` house rules

### 3. Produce Meta Ad variants (5 sets)

For each variant, produce:

- **Primary text:** Max 125 characters visible before "See more." Write for the truncation point — the first 125 chars must work standalone. Full text can extend to 250 chars.
- **Headline:** Max 40 characters.
- **Description:** Max 30 characters.
- **Image prompt:** 2–3 sentences of descriptive natural language. Describe the scene, composition, lighting, and mood. Do not reference brand logos or text overlays (those are added in design). Prompt should work in Midjourney, DALL-E, or Google Imagen.

Vary the angle across the five variants:
1. Direct benefit / value proposition
2. Social proof / authority
3. Problem–solution
4. Urgency / scarcity (only if the brief supports it — do not fabricate urgency)
5. Lifestyle / aspiration

### 4. Produce Google RSA variant sets (5 sets)

Each set contains:
- **Headlines:** Up to 15 headlines, each max 30 characters. Include the brand name in at least 2 headlines.
- **Descriptions:** 4 descriptions, each max 90 characters.
- **Pinning recommendations:** Suggest which headlines to pin to position 1 (typically brand name) and any descriptions to pin.

RSA guidelines:
- Headlines must be independently meaningful — Google may combine any of them
- Avoid redundancy: no two headlines should say the same thing differently
- Include at least 2 keyword-relevant headlines, 2 benefit-focused, 2 CTA-focused
- Descriptions should expand on headlines, not repeat them

### 5. Produce LinkedIn Sponsored Content variants (3 sets, where applicable)

Skip this section if the client does not run LinkedIn (per `CLIENT.md`).

For each variant:
- **Intro text:** Max 150 characters for mobile preview. Full text can extend to 600 chars.
- **Headline:** Max 70 characters.
- **Image prompt:** Same format as Meta image prompts but tailored for a professional-context feed.

LinkedIn tone: slightly more formal than Meta. Emphasise expertise and results over urgency.

### 6. Write the output file

Save to `clients/<client-name>/creative/<YYYY-MM>-<platform>-<description>.md` where:
- `<YYYY-MM>` is the current year-month
- `<platform>` is the primary platform or `multi-platform` if covering more than one
- `<description>` is a 2–4 word slug from the brief (e.g., `meta-prospecting-variants`, `q1-awareness-launch`)

Structure the file with clear section headers per platform. Include character counts in parentheses next to each line so the user can verify compliance at a glance.

### 7. Present for review

After writing the file, summarize:
- How many variants per platform
- Any brief ambiguities you resolved with assumptions (state the assumption)
- Any platform you skipped and why

## Failure modes

- **Brief too vague to produce specific variants** — After asking the clarifying question about the angle, if the user's response is still vague, produce 2 variants (not 5) and flag them as "draft — needs a sharper brief to produce production-ready variants."
- **Character limit exceeded** — If a variant exceeds the platform limit, shorten it before including it. Never present over-limit copy. Show the character count.
- **Brand voice conflict** — If the brief's requested tone conflicts with `CLIENT.md` brand voice notes, follow `CLIENT.md`. Note the conflict in the output header so the user can decide.
- **No CLIENT.md and user said "generic"** — Produce variants using `CLAUDE.md` house voice only. State "No client-specific voice calibration applied" at the top of the output file.
