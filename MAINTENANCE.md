# Maintenance

This toolkit depends on six open-source MCP servers, one CLI tool, and one community skill. Things break. This document describes what breaks, when, and what to do about it.

Plan to spend 30–60 minutes per month on maintenance. Most months it will be zero. Some months an upstream repo will push a breaking change and you will need that hour.

---

## What breaks and when

### MCP server authentication tokens expire

**Frequency:** Every 30–90 days depending on the platform.

**Symptoms:** A skill that was working last week returns auth errors. Claude Code will surface this as "MCP server returned an authentication error" or similar.

**Fix:**
1. Check which MCP server failed (the error message will name it).
2. Re-authenticate following the MCP server's own docs in `vendor/<server-name>/README.md`.
3. For Meta Ads: regenerate your long-lived token in the Meta Developer portal. Update the token in your Claude Code MCP config.
4. For Google Ads: run `gcloud auth application-default login` again.
5. For LinkedIn Ads: re-run the OAuth flow described in `vendor/linkedin-ads-mcp/README.md`.
6. For GTM/Stape/GA4: these use Google OAuth — same refresh as Google Ads.

### Upstream MCP repos push breaking changes

**Frequency:** 1–2 times per year per server, based on current release cadence.

**Symptoms:** A skill fails with an unexpected error after you run `git pull` inside a `vendor/` folder, or after a long period without updating.

**Fix:**
1. Check the upstream repo's changelog or recent commits.
2. If the breaking change is a renamed tool or changed parameter, update the affected SKILL.md instructions to match.
3. If the breaking change is structural (new auth flow, new config format), update `setup.sh` and `install.md` accordingly.
4. Pin to a known-good commit if you need stability: `cd vendor/<name> && git checkout <commit-hash>`.

### The `gws` CLI updates its command syntax

**Frequency:** Rare. The `gws` CLI auto-generates commands from Google's API specs, so changes are driven by Google deprecating or restructuring APIs.

**Symptoms:** `gws sheets` or `gws docs` commands return "unknown command" or "invalid flag" errors.

**Fix:**
1. Run `gws --version` to check your version.
2. Update: `go install github.com/googleworkspace/cli/cmd/gws@latest` or re-clone into `vendor/`.
3. Run `gws sheets --help` and `gws docs --help` to check current syntax.
4. Update SKILL.md files if command syntax has changed.

### Google API scopes change

**Frequency:** Very rare. Google occasionally tightens OAuth scope requirements.

**Symptoms:** `gws` commands that worked before return 403 errors.

**Fix:**
1. Run `gws auth login` to re-authenticate with updated scopes.
2. Check `docs/security.md` for the scopes this toolkit requires.

### Platform API deprecations

**Frequency:** Meta and Google each deprecate API versions roughly annually.

**Symptoms:** MCP servers return "API version deprecated" or return empty results where data exists.

**Fix:**
1. Pull the latest version of the affected MCP server: `cd vendor/<name> && git pull`.
2. If the MCP server hasn't been updated yet, check its GitHub issues for a timeline.
3. As a temporary workaround, export data manually from the platform UI and paste it inline when running skills.

---

## Maintenance calendar

| Frequency | Task | Time estimate |
|-----------|------|--------------|
| Monthly | Check MCP auth tokens still work (run a simple read query per platform) | 10 min |
| Quarterly | Pull latest versions of vendored repos (`git pull` in each `vendor/` folder) | 15 min |
| Quarterly | Re-read upstream READMEs for breaking changes or new features | 20 min |
| Annually | Review `docs/landscape.md` — have better alternatives emerged? | 30 min |
| As needed | Update SKILL.md files when upstream tool syntax changes | Varies |

---

## When to ask for help

If a fix requires editing SKILL.md instructions and you are unsure of the correct new syntax, run the affected MCP server's own example commands first to confirm what works. Then update the skill to match.

If an upstream repo has been abandoned (no commits in 6+ months, open issues ignored), check `docs/landscape.md` for the alternatives we evaluated. One of them may have matured since we last looked.

If you hit something not covered here, open an issue on this repo with the error output and which skill triggered it.
