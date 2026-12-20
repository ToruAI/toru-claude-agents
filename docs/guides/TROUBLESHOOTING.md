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

1. Install Claude Code: https://code.claude.com/docs/en/overview
2. Restart terminal
3. Verify: `which claude`

### MCP server fails to configure

**Check if configured:**
```bash
claude mcp list | grep megg
```

**Add manually:**
```bash
claude mcp add --transport stdio --scope user megg -- npx -y -p megg@1.2.0 megg-mcp
```

**Still failing?** Check Node.js version:
```bash
node --version  # Should be 20+
```

## Runtime Issues

### Skills don't appear when typing "/"

Restart Claude Code — newly installed components only load on start.

**Plugin route:**
```bash
claude plugin list      # is it there, and does Status say enabled?
claude plugin details toru-claude-agents    # should list Skills (14), Agents (7)
```
If `plugin list` shows `✘ disabled`, run `/plugin enable toru-claude-agents`. Note that
`plugin details` reports a *disabled* plugin as "not found" — that is not a broken install.
Plugin skills appear in the `/` menu namespaced, as `toru-claude-agents:dev-cycle`.

**Installer route:**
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
megg: npx -y -p megg@1.2.0 megg-mcp - ✓ Connected
```

If it shows ✗ or doesn't appear:
```bash
claude mcp add --transport stdio --scope user megg -- npx -y -p megg@1.2.0 megg-mcp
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
On the installer route, remove the `PreToolUse` block from `~/.claude/settings.json`. On the
plugin route a single hook can't be removed from an installed plugin — either
`/plugin disable toru-claude-agents`, or switch to the installer route where the hook is in
your own settings.

**If it blocks every Bash command** with "jq is not installed": that's deliberate — the guard
fails closed rather than pretending to protect you. `brew install jq` (or `apt install jq`).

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

**Start fresh:** run `/dev-cycle` and answer "start new" when it asks, or delete the active
session file from `~/.claude/dev-cycles/active/`.

### Claude forgot project context

**Verify the SessionStart hook is there:**
```bash
# plugin route
claude plugin details toru-claude-agents   # should list Hooks (2)
# installer route
grep -A5 SessionStart ~/.claude/settings.json
```
If megg can't run, the hook now says so on stderr instead of failing silently — look for
"project memory unavailable" at session start.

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

**Cleanup:** edit `.megg/knowledge.md` and remove stale entries — it is a plain markdown
file, and shrinking it is the whole fix.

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
https://github.com/ToruAI/toru-claude-agents/issues

Include:
- Your OS and Node.js version
- Output of `claude mcp list`
- Output of `claude plugin list` (plugin route) or `ls ~/.claude/` (installer route)
- The error message
