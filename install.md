# Install Guide

This guide walks you through setting up the agency-ops toolkit from scratch. It's honest about what's involved — read the prerequisites before starting.

**Time estimate:** 1–2 hours if your ad platform credentials are already in hand. Longer if you need to create developer accounts or request API access.

---

## Prerequisites

Before you start, you need:

1. **Claude Code** — installed and working. You should be able to open a terminal, type `claude`, and get a response.
2. **Node.js 18+** — required by several MCP servers. Check with `node --version`.
3. **Python 3.10+** — required by the Meta Ads MCP server. Check with `python --version`.
4. **Go 1.21+** — required to build the `gws` CLI. Check with `go version`.
5. **Git** — for cloning vendored repos. Check with `git --version`.

### Ad platform credentials

Each platform requires its own credentials. These are the accounts and access tokens you'll need:

| Platform | What you need | Where to get it |
|----------|--------------|----------------|
| **Meta Ads** | A Meta Developer App with Marketing API access and a long-lived user access token | [Meta for Developers](https://developers.facebook.com/) — create an app, add Marketing API, generate a token with `ads_read` permission |
| **Google Ads** | A Google Ads developer token, OAuth credentials, and a customer ID | [Google Ads API](https://developers.google.com/google-ads/api/docs/get-started/introduction) — apply for developer access, create OAuth credentials in Google Cloud Console |
| **LinkedIn Ads** | LinkedIn Marketing API OAuth credentials | [LinkedIn Marketing API](https://learn.microsoft.com/en-us/linkedin/marketing/) — create an app in LinkedIn Developer Portal, request Marketing API access |
| **GTM** | Google OAuth credentials with GTM read access | Same Google Cloud project as Google Ads — add GTM API scope |
| **Stape** | Stape server container URL and API access | Your Stape dashboard — copy the server container URL |
| **GA4** | Google OAuth credentials with GA4 read access | Same Google Cloud project — add Analytics Data API scope |
| **Google Workspace** | Google OAuth credentials for Drive, Sheets, Docs | Same Google Cloud project — add Workspace API scopes |

### Google Cloud setup (covers Google Ads, GTM, GA4, Workspace)

If you don't already have a Google Cloud project for API access:

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project (e.g., "agency-ops")
3. Enable these APIs: Google Ads API, Tag Manager API, Analytics Data API, Google Sheets API, Google Docs API, Google Drive API
4. Create OAuth 2.0 credentials (Desktop application type)
5. Download the client secret JSON file — you'll need it for setup

---

## Installation

### Option 1: Run setup.sh (recommended)

```bash
chmod +x setup.sh
./setup.sh
```

The script will:
1. Clone all six vendored MCP servers into `vendor/`
2. Install the `claude-ads` community skill
3. Install dependencies for each MCP server
4. Install or update the `gws` CLI
5. Prompt you for API keys and credentials
6. Write the Claude Code MCP configuration

### Option 2: Manual setup

If `setup.sh` doesn't work on your system, or you prefer to do it step by step:

#### 1. Clone vendored repos

```bash
cd vendor/

# Google Ads MCP
git clone https://github.com/googleads/google-ads-mcp.git

# Meta Ads MCP
git clone https://github.com/gomarble-ai/facebook-ads-mcp-server.git

# LinkedIn Ads MCP
git clone https://github.com/danielpopamd/linkedin-ads-mcp.git

# GTM MCP
git clone https://github.com/stape-io/google-tag-manager-mcp-server.git

# Stape MCP
git clone https://github.com/stape-io/stape-mcp-server.git

# GA4 MCP
git clone https://github.com/stape-io/google-analytics-mcp-server.git

cd ..
```

#### 2. Install the gws CLI

```bash
go install github.com/googleworkspace/cli/cmd/gws@latest
```

Then authenticate:
```bash
gws auth login
```

#### 3. Install the community skill

```bash
git clone https://github.com/AgriciDaniel/claude-ads.git skills/claude-ads
```

#### 4. Install MCP server dependencies

Follow the README in each `vendor/` subdirectory. Typically:

```bash
# Meta Ads MCP (Python)
cd vendor/facebook-ads-mcp-server
pip install -r requirements.txt  # or: uv pip install -r requirements.txt
cd ../..

# Google Ads MCP (Node)
cd vendor/google-ads-mcp
npm install
cd ../..

# Continue for each server...
```

#### 5. Configure Claude Code MCP servers

Add each MCP server to your Claude Code configuration. The location depends on your setup:
- Global: `~/.claude/settings.json`
- Project: `.claude/settings.json` in this repo

Example MCP configuration entry:
```json
{
  "mcpServers": {
    "google-ads": {
      "command": "node",
      "args": ["vendor/google-ads-mcp/index.js"],
      "env": {
        "GOOGLE_ADS_DEVELOPER_TOKEN": "your-token",
        "GOOGLE_ADS_CLIENT_ID": "your-client-id",
        "GOOGLE_ADS_CLIENT_SECRET": "your-client-secret",
        "GOOGLE_ADS_REFRESH_TOKEN": "your-refresh-token"
      }
    }
  }
}
```

Repeat for each MCP server — check each server's README for the exact environment variables it expects.

---

## Verify the setup

After installation, open Claude Code in this directory and run these checks:

1. **Type "help"** — the help skill should list all available skills
2. **Check MCP connections** — type `/mcp` in Claude Code to see connected servers
3. **Test a read operation** — ask Claude Code to pull last 7 days of data from one of your ad accounts
4. **Test gws** — ask Claude Code to list files in your Google Drive

If anything fails, see [docs/troubleshooting.md](docs/troubleshooting.md).

---

## Enabling write access (optional, per-client)

By default, all ad platform MCPs are read-only. The only MCP with write capability in v1 is GTM (used by the `tracking-setup` skill).

To enable GTM write access for a specific client:

1. Ensure your Google OAuth credentials have the `tagmanager.edit.containers` scope
2. Confirm the MCP server supports write operations (check its README)
3. The `tracking-setup` skill gates every write behind explicit confirmation — it will never modify a container without you saying "proceed"

Write access to Meta Ads and Google Ads APIs is intentionally out of scope for v1.
