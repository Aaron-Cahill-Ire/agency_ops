#!/usr/bin/env bash
set -euo pipefail

# agency-ops setup script
# Clones vendored MCP servers, installs the community skill,
# sets up the gws CLI, and configures Claude Code.

echo "================================================"
echo "  agency-ops setup"
echo "================================================"
echo ""

# Check prerequisites
check_command() {
    if ! command -v "$1" &> /dev/null; then
        echo "ERROR: $1 is required but not installed."
        echo "  $2"
        exit 1
    fi
}

check_command "git" "Install from https://git-scm.com/"
check_command "node" "Install Node.js 18+ from https://nodejs.org/"
check_command "python3" "Install Python 3.10+ from https://python.org/ (or use 'python' on Windows)"
check_command "go" "Install Go 1.21+ from https://go.dev/"

echo "Prerequisites OK."
echo ""

# Create vendor directory
mkdir -p vendor

# Clone vendored MCP servers
echo "Cloning MCP servers into vendor/..."
echo ""

repos=(
    "googleads/google-ads-mcp"
    "gomarble-ai/facebook-ads-mcp-server"
    "danielpopamd/linkedin-ads-mcp"
    "stape-io/google-tag-manager-mcp-server"
    "stape-io/stape-mcp-server"
    "stape-io/google-analytics-mcp-server"
)

for repo in "${repos[@]}"; do
    name=$(basename "$repo")
    if [ -d "vendor/$name" ]; then
        echo "  $name already exists, pulling latest..."
        (cd "vendor/$name" && git pull --quiet)
    else
        echo "  Cloning $repo..."
        git clone --quiet "https://github.com/$repo.git" "vendor/$name"
    fi
done

echo ""
echo "MCP servers cloned."

# Install community skill
echo ""
echo "Installing community skill (claude-ads)..."
if [ -d "skills/claude-ads" ]; then
    echo "  claude-ads already exists, pulling latest..."
    (cd "skills/claude-ads" && git pull --quiet)
else
    git clone --quiet "https://github.com/AgriciDaniel/claude-ads.git" "skills/claude-ads"
fi
echo "Community skill installed."

# Install gws CLI
echo ""
echo "Installing gws CLI..."
if command -v gws &> /dev/null; then
    echo "  gws already installed: $(gws --version 2>/dev/null || echo 'version unknown')"
    echo "  To update: go install github.com/googleworkspace/cli/cmd/gws@latest"
else
    go install github.com/googleworkspace/cli/cmd/gws@latest
    echo "  gws installed."
fi

# Install MCP server dependencies
echo ""
echo "Installing MCP server dependencies..."

# Meta Ads MCP (Python)
if [ -d "vendor/facebook-ads-mcp-server" ]; then
    echo "  Meta Ads MCP (Python)..."
    if command -v uv &> /dev/null; then
        (cd vendor/facebook-ads-mcp-server && uv pip install -r requirements.txt --quiet 2>/dev/null || pip install -r requirements.txt --quiet 2>/dev/null || echo "    WARNING: Could not install Python deps. Install manually: cd vendor/facebook-ads-mcp-server && pip install -r requirements.txt")
    else
        (cd vendor/facebook-ads-mcp-server && pip install -r requirements.txt --quiet 2>/dev/null || echo "    WARNING: Could not install Python deps. Install manually.")
    fi
fi

# Google Ads MCP (Node)
if [ -d "vendor/google-ads-mcp" ]; then
    echo "  Google Ads MCP (Node)..."
    (cd vendor/google-ads-mcp && npm install --quiet 2>/dev/null || echo "    WARNING: Could not install Node deps. Install manually: cd vendor/google-ads-mcp && npm install")
fi

# LinkedIn Ads MCP (Node)
if [ -d "vendor/linkedin-ads-mcp" ]; then
    echo "  LinkedIn Ads MCP (Node)..."
    (cd vendor/linkedin-ads-mcp && npm install --quiet 2>/dev/null || echo "    WARNING: Could not install Node deps. Install manually: cd vendor/linkedin-ads-mcp && npm install")
fi

# Stape MCPs (Node)
for stape_server in google-tag-manager-mcp-server stape-mcp-server google-analytics-mcp-server; do
    if [ -d "vendor/$stape_server" ]; then
        echo "  $stape_server (Node)..."
        (cd "vendor/$stape_server" && npm install --quiet 2>/dev/null || echo "    WARNING: Could not install Node deps. Install manually: cd vendor/$stape_server && npm install")
    fi
done

echo ""
echo "Dependencies installed (check warnings above if any)."

# Collect API credentials
echo ""
echo "================================================"
echo "  API Credential Setup"
echo "================================================"
echo ""
echo "You'll need credentials for each platform you use."
echo "Press Enter to skip any platform you don't need."
echo ""

read -rp "Meta Ads long-lived access token: " META_TOKEN
read -rp "Google Ads developer token: " GOOGLE_ADS_DEV_TOKEN
read -rp "Google OAuth client ID: " GOOGLE_CLIENT_ID
read -rp "Google OAuth client secret: " GOOGLE_CLIENT_SECRET
read -rp "Google Ads customer ID (format: 123-456-7890): " GOOGLE_ADS_CUSTOMER_ID
read -rp "Google Ads refresh token: " GOOGLE_ADS_REFRESH_TOKEN
read -rp "LinkedIn OAuth client ID: " LINKEDIN_CLIENT_ID
read -rp "LinkedIn OAuth client secret: " LINKEDIN_CLIENT_SECRET

# Write Claude Code MCP configuration
echo ""
echo "Writing Claude Code MCP configuration..."

CONFIG_DIR=".claude"
mkdir -p "$CONFIG_DIR"

cat > "$CONFIG_DIR/settings.json" << SETTINGS_EOF
{
  "mcpServers": {
    "google-ads": {
      "command": "node",
      "args": ["vendor/google-ads-mcp/index.js"],
      "env": {
        "GOOGLE_ADS_DEVELOPER_TOKEN": "${GOOGLE_ADS_DEV_TOKEN}",
        "GOOGLE_ADS_CLIENT_ID": "${GOOGLE_CLIENT_ID}",
        "GOOGLE_ADS_CLIENT_SECRET": "${GOOGLE_CLIENT_SECRET}",
        "GOOGLE_ADS_REFRESH_TOKEN": "${GOOGLE_ADS_REFRESH_TOKEN}",
        "GOOGLE_ADS_CUSTOMER_ID": "${GOOGLE_ADS_CUSTOMER_ID}"
      }
    },
    "meta-ads": {
      "command": "python3",
      "args": ["vendor/facebook-ads-mcp-server/main.py"],
      "env": {
        "META_ACCESS_TOKEN": "${META_TOKEN}"
      }
    },
    "linkedin-ads": {
      "command": "node",
      "args": ["vendor/linkedin-ads-mcp/index.js"],
      "env": {
        "LINKEDIN_CLIENT_ID": "${LINKEDIN_CLIENT_ID}",
        "LINKEDIN_CLIENT_SECRET": "${LINKEDIN_CLIENT_SECRET}"
      }
    },
    "gtm": {
      "command": "node",
      "args": ["vendor/google-tag-manager-mcp-server/index.js"],
      "env": {
        "GOOGLE_CLIENT_ID": "${GOOGLE_CLIENT_ID}",
        "GOOGLE_CLIENT_SECRET": "${GOOGLE_CLIENT_SECRET}"
      }
    },
    "stape": {
      "command": "node",
      "args": ["vendor/stape-mcp-server/index.js"]
    },
    "ga4": {
      "command": "node",
      "args": ["vendor/google-analytics-mcp-server/index.js"],
      "env": {
        "GOOGLE_CLIENT_ID": "${GOOGLE_CLIENT_ID}",
        "GOOGLE_CLIENT_SECRET": "${GOOGLE_CLIENT_SECRET}"
      }
    }
  }
}
SETTINGS_EOF

echo "Configuration written to $CONFIG_DIR/settings.json"

# Authenticate gws
echo ""
echo "================================================"
echo "  Google Workspace CLI Authentication"
echo "================================================"
echo ""
echo "Run the following command to authenticate gws:"
echo ""
echo "  gws auth login"
echo ""
echo "This will open a browser window for Google OAuth."
echo "Authenticate with the Google account that has access to your agency's Drive, Sheets, and Docs."
echo ""

# Final summary
echo "================================================"
echo "  Setup Complete"
echo "================================================"
echo ""
echo "Next steps:"
echo "  1. Run 'gws auth login' to authenticate Google Workspace"
echo "  2. Open Claude Code in this directory"
echo "  3. Type /mcp to verify MCP connections"
echo "  4. Type 'help' to see available skills"
echo ""
echo "If anything doesn't work, see docs/troubleshooting.md"
echo ""
echo "Note: Credentials are stored in .claude/settings.json."
echo "This file is gitignored and should never be committed."
