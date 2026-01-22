# toru-claude-settings

Portable Claude Code configuration with agents, skills, and documentation.

## Quick Install

```bash
git clone https://github.com/toruai/toru-claude-settings.git
cd toru-claude-settings
./install.sh
```

## What's Included

### Agents (6)

| Agent | Role | Model |
|-------|------|-------|
| **garry** | Chief of Staff & Strategic Director | opus |
| **bob** | Technical Builder | sonnet |
| **scout** | Codebase Explorer & Research Synthesizer | haiku |
| **arlo** | Pattern Whisperer - data analysis | inherit |
| **luna** | Interaction Craftsperson & Design | inherit |
| **maya** | Challenger Salesperson & Client Bridge | inherit |

### Skills (10)

| Skill | Purpose |
|-------|---------|
| **branch-workflow** | Git branch conventions for autonomous work |
| **cc-docs** | Access Claude Code documentation |
| **claude-code-mastery** | Build agents, skills, hooks, MCP servers |
| **dev-cycle** | Development session workflow (discovery → plan → build) |
| **finish-dev** | Close dev-cycle with review and commit |
| **megg-learn** | Capture learnings to megg knowledge |
| **megg-state** | Manage session state for cross-session handoff |
| **openspec-workflow** | Specification-driven development |
| **scout** | `/scout` - Quick codebase exploration via Scout agent |
| **self-improvement** | Continuous workflow improvement |

### Documentation

Full Claude Code documentation scraped from https://code.claude.com/docs/en

### Hooks

- **SessionStart**: Auto-load megg context on every session
- **PreToolUse**: Block accidental `git push` (must be done manually)

## Dependencies

- **megg** - Memory system for AI agents (`npm i -g megg`)
- **jq** - JSON processor for hooks (`brew install jq`)

The installer will install megg automatically if not present.

## Structure

```
toru-claude-settings/
├── agents/           # 5 AI agents
├── skills/           # 8 skills
├── docs/             # Claude Code documentation
│   ├── claude-code/  # Full docs by section
│   └── claude-code-ai-docs.md  # AI-readable summary
├── scripts/
│   └── scrape_claude_code_docs.py  # Update docs
├── config/
│   ├── CLAUDE.md     # Global instructions
│   └── settings.json # Hooks configuration
├── templates/
│   └── my-projects/  # Template for personal project map
├── install.sh
├── uninstall.sh
└── README.md
```

## Post-Install

### Customize my-projects (optional)

```bash
cp -r templates/my-projects ~/.claude/skills/my-projects
# Edit ~/.claude/skills/my-projects/SKILL.md with your paths
```

### Update Documentation

```bash
cd ~/.claude
uv venv && uv pip install requests beautifulsoup4 html2text
python3 scripts/scrape_claude_code_docs.py
```

## Uninstall

```bash
./uninstall.sh
```

This removes symlinks but leaves CLAUDE.md and settings.json (restore from .backup files if needed).

## How It Works

The installer symlinks agents, skills, docs, and scripts into `~/.claude/`. Config files (CLAUDE.md, settings.json) are copied to allow local modifications.

Updates to this repo are reflected immediately for symlinked content. Just `git pull` and you're updated.

## License

MIT
