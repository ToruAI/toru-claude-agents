# Concepts

Understanding how the pieces fit together.

## Agents

**What are they?**
Agents are specialized AI personas with defined roles, personalities, and capabilities. They're implemented as Claude Code subagents - separate Claude instances spawned for specific tasks.

**How do they work?**
When you ask Claude to "have Bob review this code", Claude Code:
1. Reads `~/.claude/agents/bob.md`
2. Spawns a subagent with Bob's instructions
3. Bob works on the task
4. Returns results to the main conversation

**Why different models?**
Each agent uses a model suited to their job:

| Model | Speed | Cost | Best For |
|-------|-------|------|----------|
| **Opus** | Slow | High | Complex reasoning, planning, security analysis |
| **Sonnet** | Medium | Medium | General coding, balanced tasks |
| **Haiku** | Fast | Low | Quick searches, simple operations |
| **Inherit** | - | - | Uses whatever model the main conversation uses |

Garry (planning) and Sentinel (security) use Opus because they need deep reasoning.
Scout uses Haiku because speed matters more than depth for exploration.
Bob uses Sonnet - balanced for iterative coding work.

## Skills

**What are they?**
Skills are predefined workflows invoked with `/command`. They're markdown files with instructions that Claude follows.

**Where do they live?**
```
~/.claude/skills/
├── dev-cycle/
│   └── SKILL.md
├── scout/
│   └── SKILL.md
└── ...
```

**How are they different from agents?**
- **Agents** = WHO does the work (Bob, Sentinel, Scout)
- **Skills** = WHAT workflow to follow (/dev-cycle, /dev-security)

Skills often orchestrate multiple agents:
```
/dev-cycle → Scout (explore) → Garry (plan) → Bob (build) → Sentinel (audit)
```

## megg (Memory System)

**What is it?**
megg is a memory system that gives Claude persistent knowledge across sessions. Without it, Claude forgets everything when you close the terminal.

**How does it work?**
megg stores knowledge in `.megg/` directories:
```
your-project/
├── .megg/
│   ├── info.md        # Project overview (loads every session)
│   └── knowledge.md   # Learned facts, decisions, patterns
└── src/
```

**What's in info.md?**
High-level project context:
- What the project does
- Tech stack
- Key conventions
- Who works on it

**What's in knowledge.md?**
Accumulated learnings:
- Decisions made ("we chose JWT over sessions because...")
- Patterns ("always use absolute paths in hooks")
- Gotchas ("the staging DB has a 60/min rate limit")
- Context ("client prefers minimal dependencies")

**How does it load?**
The `SessionStart` hook runs `megg context` automatically. Claude sees all relevant `.megg/` files in the directory hierarchy.

**How do I add knowledge?**
```
/megg-learn we use Stripe for payments, webhooks go to /api/stripe
```

## MCP (Model Context Protocol)

**What is it?**
MCP is a protocol that lets Claude Code talk to external tools. megg exposes its functions through an MCP server.

**Why do I need it?**
Without the MCP server, Claude can't call megg tools:
- `mcp__megg__context` - load project context
- `mcp__megg__learn` - save new knowledge
- `mcp__megg__state` - session state for handoff

**How do I check it's working?**
```bash
claude mcp list
# Should show: megg: ... ✓ Connected
```

Inside Claude Code:
```
/mcp
# Shows all connected MCP servers
```

## Hooks

**What are they?**
Hooks are shell commands that run automatically at certain points:

| Hook | When It Runs | What It Does |
|------|--------------|--------------|
| `SessionStart` | Claude Code starts | Loads megg context |
| `PreToolUse` | Before any Bash command | Blocks `git push` |

**Where are they configured?**
`~/.claude/settings.json`

**Why block git push?**
Safety. Claude commits locally but YOU decide when to push. Prevents accidental pushes to main, force pushes, or pushing broken code.

## The Ralph Loop

**What is it?**
A development philosophy: iterate until **machine-verifiable** completion.

```
┌──────────────────────────────┐
│  Build → Check → Pass? ──────┼──→ Done
│    ↑              │ No       │
│    └──────────────┘          │
└──────────────────────────────┘
```

**Why "machine-verifiable"?**
"Feels done" is subjective. These are objective:
- Tests pass (exit code 0)
- Lint clean (exit code 0)
- Build works (exit code 0)
- Security audit clean (0 critical/high issues)

**How does it work in practice?**
1. Bob writes code
2. Bob runs tests
3. Tests fail? Bob reads errors, fixes, runs again
4. Tests pass? Move to lint
5. Lint fails? Fix, run again
6. All green? Done.

No human needed in the loop until review.

## Filesystem as Memory

**The principle:**
Git commits, test results, build logs - they persist on disk. Claude reads them. This means:
- Unlimited context (not limited to conversation window)
- Resumable sessions (close terminal, come back, continue)
- Auditable work (git log shows what happened)

**In practice:**
```
/dev-cycle add feature X
# ... Claude works, commits locally ...
# ... You close the terminal ...

# Next day:
/dev-cycle
# Claude reads git log, sees where it left off, continues
```

## Directory Structure

After install:
```
~/.claude/
├── agents/           # Symlinks to agent definitions
│   ├── bob.md
│   ├── garry.md
│   └── ...
├── skills/           # Symlinks to skill definitions
│   ├── dev-cycle/
│   ├── scout/
│   └── ...
├── docs/             # Claude Code reference docs
├── settings.json     # Hooks configuration
└── CLAUDE.md         # Global instructions
```

Your project:
```
your-project/
├── .megg/            # Project memory (you create this)
│   ├── info.md
│   └── knowledge.md
├── src/
└── ...
```

## Summary

| Concept | One-liner |
|---------|-----------|
| **Agents** | Specialized AI personas (Bob builds, Sentinel audits) |
| **Skills** | Workflow commands (/dev-cycle, /scout) |
| **megg** | Persistent memory across sessions |
| **MCP** | Protocol connecting Claude to megg tools |
| **Hooks** | Auto-run commands (load context, block push) |
| **Ralph Loop** | Iterate until tests pass, not until "feels done" |
