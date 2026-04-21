# Build Summary

**Built:** April 2026
**PRD:** agency-ops-PRD.md

---

## What was built

### Batch 1 — Anchors
- `README.md` — Value prop and cost comparison in the first 200 words, skill table, doc links
- `CLAUDE.md` — Template with `{{PLACEHOLDER}}` markers, generic-agency example content, opinionated voice rules, KPI taxonomy
- `MAINTENANCE.md` — Maintenance calendar, failure modes for MCP auth, upstream changes, gws updates
- `SKILLS.md` — Skill catalogue with one-line purposes and trigger phrases
- `docs/landscape.md` — Honest tool evaluations with cost comparisons (Supermetrics, TrueClicks, Funnel.io, etc.)
- `LICENSE` — MIT
- `.gitignore` — Node/Python/vendor/credentials patterns

### Batch 2 — Pattern-setter skill
- `skills/client-weekly-brief/SKILL.md` — Full five-section structure per PRD §3.0
- `skills/client-weekly-brief/templates/performance-log-schema.md` — Column definitions for all tabs (platform, Campaigns, Monthly)
- `examples/acme-corp/CLIENT.md` — US-based widget company, Meta + Google Ads
- `examples/acme-corp/weekly-reports/2026-W08.md` — Baseline weekly report

### Batch 3 — Remaining skills
- `skills/creative-brief-to-assets/SKILL.md`
- `skills/tracking-qa/SKILL.md`
- `skills/tracking-setup/SKILL.md`
- `skills/campaign-post-mortem/SKILL.md`
- `skills/monthly-strategic-review/SKILL.md`
- `skills/new-skill/SKILL.md`
- `skills/help/SKILL.md`

All follow the five-section structure: What this skill does / Before you start / If anything is unclear, ask first / Instructions / Failure modes.

### Batch 4 — Workflows
- `workflows/onboard-new-client.md`
- `workflows/weekly-reporting.md`
- `workflows/pre-pitch-research.md`

### Batch 5 — Acme Corp examples
- `examples/acme-corp/weekly-reports/2026-W09.md` through `2026-W11.md` — four weeks of continuity (W08–W11 narrative arc: Q1 launch → CPA spike → creative fix → recovery)
- `examples/acme-corp/performance-log.md` — 4 rows per platform (Meta, Google), one `2026-W08-v2` correction row, Campaigns tab entry, Monthly tab entry
- `examples/acme-corp/briefs/2026-q1-awareness-brief.md`
- `examples/acme-corp/creative/2026-03-meta-prospecting-variants.md` — 5 Meta variants + 5 Google RSA sets
- `examples/acme-corp/post-mortems/2025-q4-campaign-post-mortem.md`
- `examples/acme-corp/tracking/gtm-audit-2026-03.md` — 1 red, 2 yellow, 7 green findings

### Batch 6 — Setup and ops docs
- `install.md` — Prerequisites, step-by-step setup, credential table
- `setup.sh` — Clones 6 vendored repos, installs community skill, installs deps, prompts for API keys, writes MCP config
- `docs/security.md` — OAuth scopes, data residency, credential rotation
- `docs/working-with-claude.md` — CLI vs MCP framework, decomposition patterns
- `docs/troubleshooting.md` — Top 5 failure modes with fixes

### Batch 7 — Polish
- `agency-learnings.md` — Seeded with one entry from the Q4 post-mortem
- `vendor/.gitkeep`
- `BUILD-SUMMARY.md` (this file)
- Cross-link verification
- Voice consistency pass

---

## Decisions made during build

1. **USD throughout.** All Acme Corp examples use US dollars and US market conventions, per user direction.
2. **gws CLI syntax.** Skills reference both helper commands (`gws sheets +append`) and standard API syntax (`gws sheets spreadsheets values get --params '...'`). Helper command flags aren't fully documented upstream; skills note that users should check `gws <service> --help` locally.
3. **setup.sh is bash-first.** Works on macOS, Linux, and WSL. Windows users need Git Bash or WSL. Noted in install.md.
4. **PRD kept in repo root.** `agency-ops-PRD.md` is in the repo for reference. Remove before pushing to public GitHub if desired.
5. **LinkedIn variants omitted from creative example.** Acme Corp doesn't run LinkedIn (B2C product), so the creative example only covers Meta and Google RSA — consistent with CLIENT.md.
6. **Performance-log February monthly row.** Included a partial-month February entry (W08–W09 only) since the Q1 push launched mid-February. This demonstrates realistic usage rather than clean month boundaries.

## What was deferred (v2 candidates)

Per PRD §9, these are explicitly out of scope:
- TikTok Ads integration
- Multi-user concurrent access
- Automated Slack/Gmail integration
- Web UI
- Skill tests
- Write access to Meta Ads or Google Ads APIs
- CI/CD

---

## PRD success criteria status

1. New user can clone and set up within 2 hours — **covered** by install.md + setup.sh
2. 8 skills with §3.0 structure — **done** (7 task skills + help, all five sections)
3. Acme Corp examples with continuity — **done** (4 weekly reports, creative, tracking audit, post-mortem)
4. CLAUDE.md is a template with placeholders — **done** (`{{PLACEHOLDER}}` markers throughout)
5. MAINTENANCE.md describes ongoing upkeep — **done**
6. docs/landscape.md has honest cost comparisons — **done**
7. setup.sh clones all dependencies — **done** (6 MCPs + 1 community skill + gws)
8. README first 200 words: value prop + cost — **done**
9. "help" gives a usable answer — **done** (help skill reads all SKILL.md files)
10. SKILLS.md lists every skill — **done** (8 custom + 1 community)
