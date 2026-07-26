# Toru Claude Agents

[![Claude Code Plugin](https://img.shields.io/badge/Claude%20Code-Plugin-blue)](#quick-start)
[![Agents](https://img.shields.io/badge/Agents-7-green)](#the-team)
[![Skills](https://img.shields.io/badge/Skills-14-orange)](#all-skills)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> A team of AI specialists for [Claude Code](https://docs.anthropic.com/en/docs/claude-code)

**What is this?** A configuration package that gives Claude Code a team of specialized agents, development workflows, and a memory system.

**Who made this?** [ToruAI](https://toruai.com). This is how we work with Claude Code internally, now open source.

## The Vision

Most AI tools give you one generic assistant. We give you a **team**.

Each agent has a role, a personality, and expertise. They collaborate. They challenge each other. They challenge *you*. Growth comes from people who push you to be better, not yes-machines.

- **Strategy** - Garry prioritizes, delegates, sees the big picture
- **Development** - Bob builds, tests, ships quality code
- **Security** - Sentinel audits before it becomes tomorrow's headline
- **Sales** - Maya transforms how you pitch and communicate
- **Design** - Luna makes complexity invisible
- **Data** - Arlo finds patterns, validates assumptions
- **Research** - Scout explores, brings back what matters

## Quick Start

Install as a Claude Code plugin - two commands, inside Claude Code:

```
/plugin marketplace add ToruAI/toru-claude-agents
/plugin install toru-claude-agents@toru-claude-agents
```

That's it. The agents, skills and session hooks come along; your own `settings.json` is left alone.

Cost of having it installed: **~1.2k tokens of always-on context** (the 14 skill and 7 agent descriptions). Everything else loads only when you actually invoke it. Check for yourself any time with `claude plugin details toru-claude-agents`.

**Try it now** - in any project, type:
```
/scout what does this codebase do?
```

**Start a dev session:**
```
/dev-cycle implement user authentication
```

Garry plans, Bob builds, Sentinel audits security. The workflow handles iteration until tests pass.

<details>
<summary><b>Prefer symlinks into <code>~/.claude/</code>? Use the installer instead.</b></summary>

```bash
git clone https://github.com/ToruAI/toru-claude-agents.git
cd toru-claude-agents
./install.sh              # Global install to ~/.claude/
./install.sh --local      # Local install to ./.claude/ (current project only)
./install.sh --dry-run    # Preview what will happen
```

The installer route is for people who want to read and edit the agents in place, or install into a single project. Use one route or the other, not both - see [How It Works](#how-it-works).

</details>

## The Team

Seven agents, each with a role. Claude Code spawns them as subagents when needed.

| Agent | Role | What They Do | Model |
|-------|------|--------------|-------|
| **Garry** | Chief of Staff | Plans, delegates, sees the big picture | `opus` |
| **Bob** | Technical Builder | Writes code, fixes bugs, ships quality | `sonnet` |
| **Sentinel** | Security Specialist | Audits for vulnerabilities, zero BS | `opus` |
| **Scout** | Codebase Explorer | Fast reconnaissance, answers questions | `haiku` |
| **Arlo** | Pattern Whisperer | Finds patterns in data, validates assumptions | `inherit` |
| **Luna** | Design Architect | Makes complexity invisible | `inherit` |
| **Maya** | Challenger Salesperson | Client communication, transforms thinking | `inherit` |

Agents use model *aliases*, so each one picks up the current generation of that tier as new models ship. `opus` for judgement, `sonnet` for building, `haiku` for fast reconnaissance, `inherit` to match whatever your main conversation is on. Change any of them in the agent's frontmatter.

**How to use agents:**
- **Automatic**: Skills like `/dev-cycle` delegate to agents internally
- **Direct**: Ask Claude "have Bob review this code" or "let Sentinel audit security"
- **Explicit**: Use the Task tool with `subagent_type: "bob"` (for advanced users)

## The Dev Workflow

```
/dev-full-auto  →  Fully autonomous: spec in, working software out
/dev-cycle      →  Start or resume development session (interactive)
/dev-qa         →  Run tests, lint, types, build
/dev-security   →  Sentinel security audit
/dev-rc         →  Release candidate - final gate before merge
/dev-finish     →  Commit, PR, capture learnings
```

**Full auto vs dev-cycle:**
- `/dev-full-auto` - Give me a spec, walk away. I build, test, secure, document. You review working code.
- `/dev-cycle` - Interactive. I plan, you approve. Good for learning or sensitive work.

**The loop**: Build → Check → Pass? → Done. If not, fix and repeat. Exit conditions are objective (tests pass, lint clean, security audit green) - not "feels done."

## All Skills

| Skill | What It Does |
|-------|--------------|
| `/dev-full-auto` | Autonomous mode: spec in, production-ready software out |
| `/dev-cycle` | Interactive dev sessions with planning and iteration |
| `/dev-qa` | Run tests, lint, type checks, build verification |
| `/dev-security` | Security audit with Sentinel |
| `/dev-rc` | Release candidate checks before merge |
| `/dev-finish` | Close session: commit, PR, capture learnings |
| `/scout` | Quick codebase exploration and research |
| `/branch-workflow` | Git branch conventions for autonomous work |
| `/megg-learn` | Capture learnings to knowledge base |
| `/megg-state` | Session state for cross-session handoff |
| `/openspec-workflow` | Specification-driven development |
| `/cc-docs` | Access Claude Code documentation |
| `/claude-code-mastery` | Learn to build agents, skills, hooks |
| `/self-improvement` | Reflect and improve workflows |

## Requirements

- **Claude Code** - [Install first](https://docs.anthropic.com/en/docs/claude-code)
- **Node.js 20+** - for the megg memory system
- **jq** - for the git push guard (`brew install jq`)

## Two Session Hooks

Both install routes bring two hooks. They are the opinionated part of this package, so here is exactly what they do:

| Hook | What it does | Why |
|------|--------------|-----|
| `SessionStart` | Runs `npx megg context` and loads your project memory | Agents start each session knowing the project, not blank |
| `PreToolUse` | **Blocks `git push`** and asks you to push manually | Agents commit freely; publishing stays a human decision |

The push guard is deliberate - it is the one thing an agent cannot take back. If you don't want it, remove the `PreToolUse` block from `.claude-plugin/plugin.json` (plugin route) or from `~/.claude/settings.json` (installer route).

## Memory: megg

`/dev-cycle` and the `/megg-*` skills use [megg](https://github.com/toruai/megg) as their memory layer. The installer wires it up for you; on the plugin route, add it once:

```bash
claude mcp add --transport stdio --scope user megg -- npx megg mcp
```

## How It Works

**Plugin route** - Claude Code reads `agents/`, `skills/` and the hooks straight from the plugin. Nothing is written into `~/.claude/`, so your own settings and skills are untouched. Update with `/plugin update`.

**Installer route** - symlinks into `~/.claude/` (or `./.claude/` with `--local`) and copies `config/settings.json`. A timestamped backup is taken before any change, and an existing `settings.json` is never overwritten. Your clone stays editable - update with:

```bash
./update.sh  # pulls changes, cleans stale symlinks, adds new items
```

Pick one route. Running both means the same agents are registered twice.

## The Philosophy

**Ralph Loop**: Continuous iteration until machine-verifiable completion. Tests pass? Lint clean? Security green? Then you're done. The filesystem is AI memory - git commits, test results, build logs persist across sessions.

**Why agents?** One generic assistant optimizes for "helpful." Specialists optimize for their domain. Sentinel doesn't care about your feelings - he cares about your attack surface. Bob doesn't over-engineer - he ships. Garry delegates because he sees the whole board.

## Uninstall

Plugin route:
```
/plugin uninstall toru-claude-agents
```

Installer route:
```bash
./uninstall.sh              # Remove symlinks, keep your modifications
./uninstall.sh --restore    # Remove and restore previous state from backup
./uninstall.sh --list-backups  # See available backups
```

## Documentation

- **[Getting Started](docs/guides/GETTING-STARTED.md)** - First 15 minutes walkthrough
- **[Concepts](docs/guides/CONCEPTS.md)** - Agents, skills, megg, MCP explained
- **[Troubleshooting](docs/guides/TROUBLESHOOTING.md)** - Common issues and fixes

## License

[MIT](LICENSE)

---

Built by [ToruAI](https://toruai.com) | [Report issues](https://github.com/ToruAI/toru-claude-agents/issues) | [Changelog](CHANGELOG.md)
