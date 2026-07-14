# /mcp-setup — Configure MCP Servers
# Connects Claude Code to external services: GitHub, Postgres, Slack, etc.

---

## What are MCP Servers?

MCP (Model Context Protocol) servers give Claude Code real-time access to external tools:
- Query your database directly
- Read/create GitHub issues and PRs
- Search the web
- Control a browser
- Send Slack messages

---

## Available Pre-Configured Servers

```
.claude/mcp-configs/mcp-servers.json contains:

1. filesystem   → read/write local files
2. github       → repos, issues, PRs (needs GITHUB_PERSONAL_ACCESS_TOKEN)
3. postgres     → direct DB queries (needs DATABASE_URL)
4. brave-search → web search (needs BRAVE_API_KEY — free tier: 2k/month)
5. sqlite       → local SQLite database
6. slack        → channels, messages, search (needs SLACK_BOT_TOKEN)
7. google-maps  → geocoding, places (needs GOOGLE_MAPS_API_KEY)
8. puppeteer    → browser automation (no API key)
9. memory       → persistent memory across sessions (no API key)
10. context7    → up-to-date library docs (no API key)
```

---

## STEP 1 — Choose which servers to install

```bash
cat .claude/mcp-configs/mcp-servers.json
```

Read the `_description` and `_setup` fields for each server.

---

## STEP 2 — Install selected servers

```bash
# Check current MCP config
cat ~/.claude.json 2>/dev/null || echo "No config yet"
```

For each server you want to install, add it to `~/.claude.json`:

```json
{
  "mcpServers": {
    "github": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": { "GITHUB_PERSONAL_ACCESS_TOKEN": "your-token-here" }
    },
    "context7": {
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp"]
    }
  }
}
```

---

## STEP 3 — Verify installation

```bash
# Restart Claude Code, then check:
/mcp    # should list installed servers
```

---

## Quick Install — No API key needed (start here)

These work immediately with zero configuration:

```bash
node -e "
const fs = require('fs');
const home = require('os').homedir();
const cfgPath = home + '/.claude.json';
let cfg = {};
try { cfg = JSON.parse(fs.readFileSync(cfgPath, 'utf8')); } catch(e) {}
cfg.mcpServers = cfg.mcpServers || {};
cfg.mcpServers.puppeteer = { command: 'npx', args: ['-y', '@modelcontextprotocol/server-puppeteer'] };
cfg.mcpServers.memory = { command: 'npx', args: ['-y', '@modelcontextprotocol/server-memory'] };
cfg.mcpServers['context7'] = { command: 'npx', args: ['-y', '@upstash/context7-mcp'] };
fs.writeFileSync(cfgPath, JSON.stringify(cfg, null, 2));
console.log('Installed: puppeteer, memory, context7');
console.log('Restart Claude Code to activate.');
"
```
