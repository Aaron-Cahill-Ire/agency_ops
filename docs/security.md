# Security

How this toolkit handles credentials, data access, and permissions. Read this before connecting production ad accounts.

---

## The lethal trifecta to watch for

Any tool that has (1) write access to ad platforms, (2) stored credentials, and (3) automated execution can cause real damage. This toolkit is designed to avoid that combination:

1. **Ad platform access is read-only by default.** Meta Ads, Google Ads, and LinkedIn Ads MCPs are configured for read-only operations. No skill in v1 writes to ad platforms.
2. **Credentials are stored locally, not in the repo.** API keys and tokens live in `.claude/settings.json`, which is gitignored. They never enter version control.
3. **No automated execution.** Every skill runs when a human invokes it and reviews the output. There are no cron jobs, no scheduled runs, no triggers.

The one exception: GTM write access via the `tracking-setup` skill. This is gated behind:
- Explicit opt-in (write scopes must be configured in the MCP)
- Per-operation human confirmation (the skill asks before every mutation)
- Workspace isolation (changes go to a draft GTM workspace, not the live container)

---

## What never leaves your machine

- **Credentials.** API tokens, OAuth secrets, and refresh tokens stay in `.claude/settings.json` on your local filesystem.
- **Client data.** Weekly reports, post-mortems, performance logs, and briefs are markdown files in your local repo. They are not uploaded anywhere unless you explicitly invoke a Drive publish operation.
- **Skill instructions.** SKILL.md files are local text. Claude Code reads them at runtime; they are not sent to any service beyond the Claude API context window.

## What does leave your machine

- **API calls to ad platforms.** When you run a skill that pulls data, your machine makes direct API calls to Meta, Google, or LinkedIn using your credentials. The data returns to your machine.
- **API calls to Google Workspace.** When a skill reads or writes Sheets, Docs, or Drive, your machine calls Google's APIs via the `gws` CLI.
- **Context sent to Claude.** The Claude API receives the conversation context, which includes skill instructions and whatever data the skill pulls. This is the standard Claude Code model — see [Anthropic's data policy](https://www.anthropic.com/policies) for how conversation data is handled.

---

## OAuth scopes required

### Google Cloud project scopes

These are the minimum OAuth scopes your Google Cloud project needs:

| Scope | Required by | Purpose |
|-------|------------|---------|
| `https://www.googleapis.com/auth/adwords` | Google Ads MCP | Read campaign data |
| `https://www.googleapis.com/auth/tagmanager.readonly` | GTM MCP (default) | Read GTM containers |
| `https://www.googleapis.com/auth/tagmanager.edit.containers` | GTM MCP (write mode) | Create/edit tags in GTM workspaces |
| `https://www.googleapis.com/auth/analytics.readonly` | GA4 MCP | Read GA4 event data |
| `https://www.googleapis.com/auth/spreadsheets` | gws CLI | Read and write Google Sheets |
| `https://www.googleapis.com/auth/documents` | gws CLI | Create and write Google Docs |
| `https://www.googleapis.com/auth/drive` | gws CLI | List and manage Drive files |

### Meta API permissions

| Permission | Required by | Purpose |
|-----------|------------|---------|
| `ads_read` | Meta Ads MCP | Read ad account data |

The `ads_management` permission is NOT required and should NOT be granted — the toolkit doesn't write to Meta.

### LinkedIn API permissions

| Permission | Required by | Purpose |
|-----------|------------|---------|
| `r_ads` | LinkedIn Ads MCP | Read ad account data |
| `r_ads_reporting` | LinkedIn Ads MCP | Read ad reporting data |

---

## Credential rotation

| Credential | Typical lifetime | How to refresh |
|-----------|-----------------|---------------|
| Meta long-lived token | 60 days | Regenerate in Meta Developer portal, update `.claude/settings.json` |
| Google OAuth refresh token | Indefinite (unless revoked) | Re-run `gws auth login` or re-authorize the OAuth flow |
| LinkedIn OAuth token | 60 days (access token), 365 days (refresh token) | Re-run the OAuth flow in the LinkedIn MCP |

See [MAINTENANCE.md](../MAINTENANCE.md) for the maintenance calendar.

---

## What to do if credentials are exposed

If `.claude/settings.json` or any credential file is accidentally committed to git or shared:

1. **Immediately revoke the exposed tokens.** Do this before anything else.
   - Meta: App Dashboard → Settings → Reset secret / regenerate token
   - Google: Cloud Console → Credentials → Delete and recreate
   - LinkedIn: Developer Portal → App → Reset client secret
2. **Remove the commit from git history** using `git filter-branch` or BFG Repo Cleaner.
3. **Regenerate all credentials** and update `.claude/settings.json`.
4. **Review access logs** in each platform for unauthorized activity during the exposure window.

---

## Principle: minimal permission, local storage, human gating

Every design decision in this toolkit follows three rules:

1. **Request the minimum permissions needed.** Read-only for ad platforms. Write only for GTM, and only when explicitly opted in.
2. **Store credentials locally.** No cloud credential stores, no shared secrets, no environment variable services.
3. **Gate mutations behind human approval.** No skill writes anything without the user confirming. No skill sends anything externally without the user invoking a publish step.

If a future skill needs broader permissions, it should be documented here with the same specificity — what scope, why, and what guardrails.
