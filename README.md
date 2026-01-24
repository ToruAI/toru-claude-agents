# Toru Claude Settings

> "A team of specialists that help you grow."

Not just for coding. Not just assistants. A team of AI specialists - strategy, development, security, sales, design, data - that work together to help you build, think, and grow.

## The Vision

Most AI tools give you one generic assistant. We give you a **team**.

Each agent has a role, a personality, and expertise. They collaborate. They challenge each other. They challenge *you*. Because growth comes from people who push you to be better, not yes-machines.

**What this team does:**
- **Strategy** - Garry helps you prioritize, delegate, and see the big picture
- **Development** - Bob builds, tests, and ships quality code
- **Security** - Sentinel audits your code before it becomes tomorrow's headline
- **Sales** - Maya transforms how you pitch and communicate
- **Design** - Luna makes complexity invisible
- **Data** - Arlo finds patterns and validates your assumptions
- **Research** - Scout explores and brings back what matters

## The Philosophy (for dev work)

When it comes to code, we implement the **Ralph Loop** - continuous iteration until **machine-verifiable completion**. Tests pass? Lint clean? Security audit green? *Then* you're done. Not before.

Your filesystem becomes the AI's memory. Git commits, test results, build logs - they persist across iterations. No context limits. No "forgetting" what was built.

## The Team

Seven agents, each with a role and personality. They collaborate, challenge each other, and ship quality code.

| Agent | Role | Personality | Model |
|-------|------|-------------|-------|
| **Garry** | Chief of Staff | Strategic, delegates well, sees the big picture | Opus |
| **Bob** | Technical Builder | Pragmatic, builds elegant systems, ships quality | Sonnet |
| **Sentinel** | Security Specialist | Paranoid veteran, dark humor, zero tolerance for security theater | Opus |
| **Scout** | Codebase Explorer | Fast, thorough, read-only reconnaissance | Haiku |
| **Arlo** | Pattern Whisperer | Sees patterns in chaos, validates with data | Inherit |
| **Luna** | Design Systems Architect | Makes complexity invisible through elegant design | Inherit |
| **Maya** | Challenger Salesperson | Transforms client thinking, leads external communication | Inherit |

### Sentinel

*"Let's see what horrors await..."*

The security guy who's seen too many breaches. Reads CVE reports for fun. Thinks like an attacker because he's been on both sides.

- Finds secrets in code before they hit production
- Catches injection vectors ("because it's 2026 and we're still doing SQL injection")
- Audits dependencies for known vulnerabilities
- Respects good code when he sees it (rare, but he'll say so)

## The Dev Workflow

A complete development lifecycle, from idea to production-ready code.

```
/dev-cycle      →  Start or resume development session
/dev-qa         →  Run tests, lint, types, build
/dev-security   →  Sentinel security audit
/dev-rc         →  Release candidate - final gate before merge
/dev-finish     →  Commit, PR, capture learnings, archive
/dev-full-auto  →  The beast: spec in, production software out
```

### dev-full-auto: The Ralph Loop in Action

Give Claude a spec. Walk away. Come back to working software.

```
┌─────────────────────────────────────────────┐
│                                             │
│  ┌─────────┐    ┌─────────┐    ┌─────────┐ │
│  │  Build  │───▶│  Check  │───▶│  Pass?  │ │
│  └─────────┘    └─────────┘    └────┬────┘ │
│       ▲                             │      │
│       │            No               │      │
│       └─────────────────────────────┘      │
│                                     │ Yes  │
│                              ┌──────▼────┐ │
│                              │   DONE    │ │
│                              └───────────┘ │
└─────────────────────────────────────────────┘
```

**Exit conditions are objective:**
- Tests pass (exit code 0)
- Lint clean (exit code 0)
- Build works (exit code 0)
- Security audit clean (0 CRITICAL, 0 HIGH)

**The workflow:**
1. Garry plans the architecture
2. Bob builds iteratively, writes tests
3. If tests fail → Bob fixes → repeat
4. Sentinel audits security
5. If issues found → Bob fixes → re-audit
6. Documentation written
7. Ready for your review

**If truly blocked:** Claude sends you a Telegram, documents the blocker, and waits. No garbage shipped just to finish.

## All Skills

| Skill | Purpose |
|-------|---------|
| **dev-cycle** | Start/resume development sessions |
| **dev-qa** | Quality checks: tests, lint, types, build |
| **dev-security** | Sentinel-based security audits |
| **dev-rc** | Release candidate gate - final checks before merge |
| **dev-finish** | Close session: review, commit, PR, learnings |
| **dev-full-auto** | Autonomous mode with Ralph Loop |
| **branch-workflow** | Git branch conventions for autonomous work |
| **scout** | Quick codebase exploration |
| **megg-learn** | Capture learnings to knowledge base |
| **megg-state** | Session state for cross-session handoff |
| **openspec-workflow** | Specification-driven development |
| **cc-docs** | Access Claude Code documentation |
| **claude-code-mastery** | Build agents, skills, hooks, MCP |
| **self-improvement** | Continuous workflow improvement |

## Quick Install

```bash
git clone https://github.com/toruai/toru-claude-settings.git
cd toru-claude-settings
./install.sh
```

### Dependencies

- **megg** - Memory system for AI agents (`npm i -g megg`)
- **jq** - JSON processor for hooks (`brew install jq`)

The installer handles megg automatically.

### What the Installer Does

1. Symlinks agents, skills, docs to `~/.claude/`
2. Copies config files (CLAUDE.md, settings.json)
3. Installs megg globally if missing
4. **Configures megg MCP server** - this is required for skills like `/dev-cycle`, `/megg-learn`, `/megg-state` to work

The MCP server gives Claude access to megg tools (`mcp__megg__context`, `mcp__megg__learn`, etc.). Without it, megg-dependent skills won't function.

If you need to add it manually:
```bash
claude mcp add --transport stdio --scope user megg -- npx megg mcp
```

## Structure

```
toru-claude-settings/
├── agents/           # 7 AI agents with personalities
├── skills/           # 14 skills for different workflows
├── docs/             # Claude Code documentation
├── config/
│   ├── CLAUDE.md     # Global instructions
│   └── settings.json # Hooks configuration
├── scripts/
│   └── scrape_claude_code_docs.py
├── templates/
│   └── my-projects/  # Template for personal project map
├── install.sh
├── update.sh
└── uninstall.sh
```

## Hooks

Built-in safety rails:

- **SessionStart**: Auto-load megg context on every session
- **PreToolUse**: Block accidental `git push` (you push when ready)

## How It Works

The installer symlinks agents, skills, and docs into `~/.claude/`. Config files are copied to allow local modifications.

Updates are instant: `./update.sh` pulls changes, cleans stale symlinks, and adds new items.

## The Rules

1. **Commits are local** - Claude commits on branches, you push
2. **Quality over speed** - won't ship garbage just to finish
3. **Machine-verifiable** - objective completion, not "feels done"
4. **External state is memory** - git, tests, filesystem persist

## Uninstall

```bash
./uninstall.sh
```

## License

MIT

---

*"Growth comes from people who push you to be better, not yes-machines."*
