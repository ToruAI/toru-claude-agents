# Troubleshooting

Common issues and how to fix them.

## Installation Issues

### "megg: command not found"

megg didn't install globally.

```bash
npm install -g megg
```

If you get permission errors:
```bash
sudo npm install -g megg
# or use a node version manager (nvm, fnm)
```

### "claude: command not found"

Claude Code isn't installed or not in PATH.

1. Install Claude Code: https://docs.anthropic.com/en/docs/claude-code
2. Restart your terminal
3. Verify: `which claude`

### MCP server fails to configure

The installer tries to run `claude mcp add` but it might fail silently.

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
node --version  # Should be 18+
```

## Runtime Issues

### Skills don't appear when typing "/"

Skills load on Claude Code startup.

**Fix:** Restart Claude Code.

**Verify skills are installed:**
```bash
ls ~/.claude/skills/
# Should show: dev-cycle, scout, dev-qa, etc.
```

### "Agent not found" or "Unknown agent"

Agent files missing or not symlinked.

**Check:**
```bash
ls -la ~/.claude/agents/
# Should show symlinks pointing to toru-claude-settings/agents/
```

**Reinstall:**
```bash
cd /path/to/toru-claude-settings
./install.sh
```

### megg tools not working (mcp__megg__* errors)

The megg MCP server isn't connected.

**Check status:**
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

This is intentional behavior, not a bug.

The `PreToolUse` hook blocks Claude from running `git push`. This is a safety feature - Claude commits locally, you push when ready.

**To push manually:**
```bash
git push origin your-branch
```

**To disable (not recommended):**
Edit `~/.claude/settings.json` and remove the PreToolUse hook.

## Session Issues

### /dev-cycle doesn't remember previous work

Session state might not be persisting.

**Check for active session:**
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

### Claude seems to have forgotten project context

megg context might not be loading.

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

Check which model the agent uses:
- **Opus** agents (Garry, Sentinel) are slower but smarter
- **Haiku** agents (Scout) are fast

For faster responses, use Scout for exploration:
```
/scout find the auth code
```

Instead of asking Garry to explore.

### megg context is huge

Large `.megg/knowledge.md` files slow down context loading.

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

### update.sh says "already up to date" but I don't have new skills

The symlinks might be stale.

**Force reinstall:**
```bash
cd /path/to/toru-claude-settings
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
https://github.com/toruai/toru-claude-settings/issues

Include:
- Your OS and Node.js version
- Output of `claude mcp list`
- Output of `ls ~/.claude/`
- The error message
