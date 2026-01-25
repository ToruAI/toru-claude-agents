# Concepts

## Agents

Specialized AI personas with defined roles and capabilities. Implemented as Claude Code subagents - separate Claude instances spawned for specific tasks.

When you ask Claude to "have Bob review this code":
1. Reads `~/.claude/agents/bob.md`
2. Spawns a subagent with Bob's instructions
3. Bob works on the task
4. Returns results to the main conversation

### Model Selection

| Model | Speed | Cost | Best For |
|-------|-------|------|----------|
| **Opus** | Slow | High | Complex reasoning, planning, security analysis |
| **Sonnet** | Medium | Medium | General coding, balanced tasks |
| **Haiku** | Fast | Low | Quick searches, simple operations |
| **Inherit** | - | - | Uses current conversation's model |

Garry (planning) and Sentinel (security) use Opus - deep reasoning required.
Scout uses Haiku - speed over depth for exploration.
Bob uses Sonnet - balanced for iterative coding.

## Skills

Predefined workflows invoked with `/command`. Markdown files with instructions Claude follows.

Location:
```
~/.claude/skills/
├── dev-cycle/SKILL.md
├── scout/SKILL.md
└── ...
```

### Agents vs Skills

- **Agents** = WHO (Bob, Sentinel, Scout)
- **Skills** = WHAT workflow (/dev-cycle, /dev-security)

Skills orchestrate agents:
```
/dev-cycle → Scout (explore) → Garry (plan) → Bob (build) → Sentinel (audit)
```

## megg (Memory System)

Persistent knowledge across sessions. Without it, Claude forgets when you close the terminal.

Structure:
```
your-project/
├── .megg/
│   ├── info.md        # Project overview (loads every session)
│   └── knowledge.md   # Learned facts, decisions, patterns
└── src/
```

**info.md** - High-level context: what the project does, tech stack, conventions.

**knowledge.md** - Accumulated learnings:
- Decisions ("we chose JWT over sessions because...")
- Patterns ("always use absolute paths in hooks")
- Gotchas ("staging DB has 60/min rate limit")

The `SessionStart` hook loads megg context automatically.

Add knowledge:
```
/megg-learn we use Stripe for payments, webhooks go to /api/stripe
```

## MCP (Model Context Protocol)

Protocol for Claude Code to talk to external tools. megg exposes functions through an MCP server.

Without MCP, Claude can't call:
- `mcp__megg__context` - load project context
- `mcp__megg__learn` - save knowledge
- `mcp__megg__state` - session state

Verify:
```bash
claude mcp list
# Should show: megg: ... ✓ Connected
```

## Hooks

Shell commands that run at specific points.

| Hook | Trigger | Action |
|------|---------|--------|
| `SessionStart` | Claude Code starts | Loads megg context |
| `PreToolUse` | Before Bash commands | Blocks `git push` |

Configuration: `~/.claude/settings.json`

Git push blocked for safety - Claude commits locally, you push when ready.

## The Ralph Loop

Iterate until **machine-verifiable** completion.

```
┌──────────────────────────────┐
│  Build → Check → Pass? ──────┼──→ Done
│    ↑              │ No       │
│    └──────────────┘          │
└──────────────────────────────┘
```

Exit conditions are objective:
- Tests pass (exit code 0)
- Lint clean (exit code 0)
- Build works (exit code 0)
- Security audit clean (0 critical/high)

The loop:
1. Bob writes code
2. Runs tests
3. Fail? Read errors, fix, run again
4. Pass? Move to lint
5. Repeat until all green

## Filesystem as Memory

Git commits, test results, build logs persist on disk. Claude reads them.

Benefits:
- Unlimited context (not limited to conversation window)
- Resumable sessions (close terminal, come back, continue)
- Auditable work (git log shows what happened)

```
/dev-cycle add feature X
# ... Claude works, commits locally ...
# ... close terminal ...

# Next day:
/dev-cycle
# Reads git log, resumes where it left off
```

## Directory Structure

After install:
```
~/.claude/
├── agents/           # Symlinks to agent definitions
├── skills/           # Symlinks to skill definitions
├── docs/             # Claude Code reference docs
├── settings.json     # Hooks configuration
└── CLAUDE.md         # Global instructions
```

Your project:
```
your-project/
├── .megg/            # Project memory
│   ├── info.md
│   └── knowledge.md
└── src/
```

## Summary

| Concept | One-liner |
|---------|-----------|
| **Agents** | Specialized AI personas (Bob builds, Sentinel audits) |
| **Skills** | Workflow commands (/dev-cycle, /scout) |
| **megg** | Persistent memory across sessions |
| **MCP** | Protocol connecting Claude to megg tools |
| **Hooks** | Auto-run commands (load context, block push) |
| **Ralph Loop** | Iterate until tests pass, not "feels done" |
