# Troubleshooting

The five most common setup and runtime failures, what causes them, and how to fix them.

---

## 1. MCP server won't connect

**Symptoms:** Claude Code shows the MCP server as disconnected in `/mcp`, or skills that need it return "MCP server not available."

**Common causes:**

**Wrong path in settings.json.** The `command` and `args` fields in `.claude/settings.json` must point to the actual executable and entry point.

Check:
```bash
# Does the file exist?
ls vendor/google-ads-mcp/index.js

# Can it run?
node vendor/google-ads-mcp/index.js --help
```

Fix: Update the path in `.claude/settings.json` to match where the file actually is. Use relative paths from the repo root, or absolute paths.

**Dependencies not installed.** The MCP server cloned but its packages weren't installed.

Fix:
```bash
cd vendor/<server-name>
npm install    # for Node servers
pip install -r requirements.txt    # for Python servers
```

**Port conflict.** Some MCP servers listen on a specific port. If another process is using it, the server can't start.

Fix: Check the server's README for port configuration. Kill the conflicting process or change the port.

---

## 2. Authentication errors from ad platforms

**Symptoms:** A skill runs but the MCP returns "auth error," "invalid token," or "permission denied."

**Common causes:**

**Token expired.** Meta long-lived tokens expire after 60 days. LinkedIn access tokens expire after 60 days. Google refresh tokens are typically indefinite but can be revoked.

Fix:
- Meta: Regenerate the token in [Meta Developer portal](https://developers.facebook.com/), update `META_ACCESS_TOKEN` in `.claude/settings.json`
- Google: Run the OAuth flow again — the MCP server's README will have instructions
- LinkedIn: Re-run the OAuth flow in `vendor/linkedin-ads-mcp/`

**Wrong account or insufficient permissions.** The token is valid but doesn't have access to the specific ad account.

Fix:
- Meta: Ensure your user has `ads_read` permission on the specific ad account
- Google: Ensure the OAuth credentials have the Google Ads API scope and the customer ID in settings matches a real account
- LinkedIn: Ensure the app has `r_ads` and `r_ads_reporting` permissions

**Google Cloud project APIs not enabled.** The OAuth credentials exist but the API hasn't been enabled in the Google Cloud project.

Fix: Go to [Google Cloud Console](https://console.cloud.google.com/) → APIs & Services → Library → search for and enable the required API.

---

## 3. gws CLI commands fail

**Symptoms:** Skills that use `gws` (weekly brief's Sheet append, monthly review's Doc publish) return errors like "unknown command," "authentication required," or "permission denied."

**Common causes:**

**Not authenticated.** `gws` stores credentials in the OS keyring. If you haven't run `gws auth login` or the keyring was cleared, commands will fail.

Fix:
```bash
gws auth login
```

**Wrong Google account.** `gws` is authenticated with a Google account that doesn't have access to the specific Sheet or Drive folder.

Fix: Run `gws auth login` again with the correct Google account, or share the Sheet/folder with the authenticated account.

**Outdated gws version.** The `gws` CLI auto-generates commands from Google's API specs. A very old version might not support current API endpoints.

Fix:
```bash
go install github.com/googleworkspace/cli/cmd/gws@latest
```

**Sheet ID is wrong.** The `performance_log_sheet_id` in `CLIENT.md` doesn't match a real Google Sheet.

Fix: Open the Sheet in a browser. The ID is in the URL: `https://docs.google.com/spreadsheets/d/<THIS_PART>/edit`. Update `CLIENT.md`.

---

## 4. Skill produces wrong or empty output

**Symptoms:** The skill runs without errors but the output is missing data, has wrong numbers, or doesn't match expectations.

**Common causes:**

**CLIENT.md is incomplete.** The skill reads `CLIENT.md` for platforms, KPI targets, and configuration. If fields are missing, the skill either skips them or makes incorrect assumptions.

Fix: Review `CLIENT.md` against the example at `examples/acme-corp/CLIENT.md`. Fill in every field the skill needs (check the skill's "Before you start" section for the list).

**No prior briefs for continuity.** The weekly brief skill reads prior briefs for narrative continuity. If there are none (new client, first brief), it produces a simpler output. This is expected behavior, not an error.

**Date range mismatch.** If you ask for "last week's brief" and the MCP returns data for a different date range, the numbers won't match what you see in the platform UI.

Fix: Be explicit about the date range: "weekly brief for acme-corp for W10 (3–9 March 2026)."

**Stale MCP data.** Some MCPs cache data. If you just made changes in the ad platform, the MCP might return pre-change numbers.

Fix: Wait a few minutes and try again, or check the MCP server's documentation for cache behavior.

---

## 5. setup.sh fails partway through

**Symptoms:** The setup script stops with an error after cloning some repos but not others, or fails during dependency installation.

**Common causes:**

**Network issues.** GitHub clone failed for one repo.

Fix: Run `setup.sh` again — it skips repos that already exist and pulls updates for ones that do.

**Python/Node version too old.** Some MCP servers require specific minimum versions.

Fix: Check the error message for version requirements. Update the relevant runtime.

**Permission errors.** On some systems, `npm install` or `pip install` may need different permissions.

Fix: Do not use `sudo`. Instead, ensure your Node and Python installations are user-owned (e.g., installed via `nvm` or `pyenv`).

**setup.sh not executable.** On Unix systems, you need to mark it executable first.

Fix:
```bash
chmod +x setup.sh
./setup.sh
```

On Windows with Git Bash or WSL, the same applies. If using PowerShell, run: `bash setup.sh`.

---

## Still stuck?

1. Check the specific MCP server's README in `vendor/<server-name>/` — most have their own troubleshooting sections.
2. Check the MCP server's GitHub issues — someone may have hit the same problem.
3. Open an issue on this repo with: the error output, which skill triggered it, and your OS/Node/Python versions.
