# Troubleshooting

## Installation Issues

### "megg: command not found"

```bash
npm install -g megg
```

If you get permission errors:
```bash
sudo npm install -g megg
# or use a node version manager (nvm, fnm)
```

### "claude: command not found"

1. Install Claude Code: https://docs.anthropic.com/en/docs/claude-code
2. Restart terminal
3. Verify: `which claude`

### MCP server fails to configure

**Check if configured:**
```bash
claude mcp list | grep megg
```

**Add manually:**
```bash
claude mcp add --transport stdio --scope user megg -- npx megg mcp
```

**Still failing?** Check Node.js version:
```bash
node --version  # Should be 20+
```

## Runtime Issues

### Skills don't appear when typing "/"

Restart Claude Code.

**Verify:**
```bash
ls ~/.claude/skills/
# Should show: dev-cycle, scout, dev-qa, etc.
```

### "Agent not found" or "Unknown agent"

**Plugin route — check what the plugin actually registered:**
```bash
claude plugin details toru-claude-agents
# Should list Agents (7) and Skills (14)
```
If the plugin isn't listed at all, `claude plugin list` and reinstall with
`/plugin install toru-claude-agents@toru-claude-agents`. Newly installed
components need a restart of Claude Code to appear.

**Installer route — check the symlinks:**
```bash
ls -la ~/.claude/agents/
# Should show symlinks pointing to toru-claude-agents/agents/
```

**Reinstall:**
```bash
cd /path/to/toru-claude-agents
./install.sh
```

### megg tools not working (mcp__megg__* errors)

**Check:**
```bash
claude mcp list
```

Look for:
```
megg: npx megg mcp - ✓ Connected
```

If it shows ✗ or doesn't appear:
```bash
claude mcp add --transport stdio --scope user megg -- npx megg mcp
```

Then restart Claude Code.

### "Context not found" or megg returns empty

megg needs to be initialized in your project.

**Check if .megg exists:**
```bash
ls -la .megg/
```

**Initialize:**
```bash
npx megg init
# Answer the questions about your project
```

### Git push is blocked

Intentional. Claude commits locally, you push when ready.

**Push manually:**
```bash
git push origin your-branch
```

**To disable (not recommended):**
Edit `~/.claude/settings.json` and remove the PreToolUse hook.

## Session Issues

### /dev-cycle doesn't remember previous work

**Check active session:**
```bash
ls ~/.claude/dev-cycles/active/
```

**Check megg state:**
```
/megg-state
```

**Start fresh:**
```
/dev-cycle --new
```

### Claude forgot project context

**Verify SessionStart hook:**
```bash
cat ~/.claude/settings.json | grep -A5 SessionStart
```

Should show:
```json
"command": "npx megg context --json 2>/dev/null || echo '{}'"
```

**Manual load:**
```
Load the megg context for this project
```

## Performance Issues

### Agent responses are slow

Opus agents (Garry, Sentinel) are slower. Use Scout for exploration:
```
/scout find the auth code
```

### megg context is huge

Large knowledge files slow loading.

**Check size:**
```bash
wc -l .megg/knowledge.md
```

**Cleanup:**
```
/megg-maintain
```

Or manually edit `.megg/knowledge.md` to remove stale entries.

## Update Issues

### update.sh says "already up to date" but missing new skills

**Force reinstall:**
```bash
cd /path/to/toru-claude-agents
./uninstall.sh
./install.sh
```

### Conflicts with existing settings.json

The installer won't overwrite your existing `~/.claude/settings.json`.

**Merge manually:**
1. Look at `config/settings.json` in this repo
2. Copy the hooks you want into your settings.json
3. Keep your existing customizations

## Getting More Help

**Check Claude Code docs:**
```
/cc-docs hooks
/cc-docs mcp
/cc-docs skills
```

**Ask Claude:**
```
Why isn't /dev-cycle working?
Debug the megg MCP connection
```

**Report bugs:**
https://github.com/toruai/toru-claude-agents/issues

Include:
- Your OS and Node.js version
- Output of `claude mcp list`
- Output of `ls ~/.claude/`
- The error message
