# Getting Started

Your first 15 minutes with toru-claude-settings.

## Prerequisites

Before you start:
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed and working
- Node.js 18+ (`node --version`)
- A project to work in (any codebase)

## Install

```bash
git clone https://github.com/toruai/toru-claude-settings.git
cd toru-claude-settings
./install.sh
```

You should see:
```
✓ Linked agents
✓ Linked skills
✓ megg is installed
✓ megg MCP server configured
Installation complete!
```

If megg MCP fails, run manually:
```bash
claude mcp add --transport stdio --scope user megg -- npx megg mcp
```

## Verify It Works

Open Claude Code in any project:

```bash
cd ~/your-project
claude
```

Type `/` and you should see new skills appear:
- `/dev-cycle`
- `/scout`
- `/dev-qa`
- etc.

If you don't see them, restart Claude Code.

## Your First Agent: Scout

Scout is the fastest way to understand any codebase. Try:

```
/scout what does this codebase do?
```

Scout will:
1. Explore the file structure
2. Read key files (README, package.json, main entry points)
3. Report back with a summary

This is a **read-only** operation. Scout never modifies files.

**Other things to ask Scout:**
```
/scout where is authentication handled?
/scout how does the API routing work?
/scout find all TODO comments
```

## Your First Dev Session

Now let's use the full team. Pick a small task:

```
/dev-cycle add a health check endpoint to the API
```

What happens:
1. **Discovery** - Scout explores relevant code
2. **Planning** - Garry creates a plan, asks for your approval
3. **Building** - Bob implements, writes tests
4. **QA** - Tests run, lint checks
5. **Security** - Sentinel audits (if enabled)
6. **Done** - Ready for your review

The session persists. If you close Claude Code and come back:
```
/dev-cycle
```
It resumes where you left off.

## Understanding the Agents

You don't invoke agents directly most of the time. Skills do it for you:

| When you run... | These agents work |
|-----------------|-------------------|
| `/scout` | Scout |
| `/dev-cycle` | Scout → Garry → Bob → Sentinel |
| `/dev-security` | Sentinel |
| `/dev-qa` | Bob (runs tests/lint) |

But you CAN talk to agents directly:
```
Have Bob review this function for edge cases
Ask Sentinel to audit the auth middleware
Let Garry prioritize these 5 tasks
```

Claude will spawn the right agent.

## The Memory System (megg)

megg gives Claude persistent memory across sessions.

**It loads automatically** on every session start (via the SessionStart hook).

**To save something important:**
```
/megg-learn we use JWT tokens with 24h expiry for auth
```

This gets saved to `.megg/knowledge.md` in your project. Next session, Claude remembers.

**To check what Claude knows:**
```
What do you know about this project from megg?
```

## Common Workflows

### Full Autonomous Mode
When you have a clear spec and want to walk away:
```
/dev-full-auto implement user authentication with JWT
```
Claude builds, tests, secures, documents. You come back to working software.

### Interactive Dev Session
When you want to stay involved:
```
/dev-cycle add dark mode support to the settings page
```

### Bug Fix
```
/dev-cycle fix the login timeout issue reported in #123
```

### Code Review
```
Have Bob review the changes in this PR
```

### Security Audit
```
/dev-security
```

### Before Merging
```
/dev-rc
```
Runs QA + security + final review.

## Troubleshooting

### Skills don't appear
Restart Claude Code. Skills load on startup.

### megg tools not found
```bash
# Check if MCP server is configured
claude mcp list

# Should show: megg: npx megg mcp - ✓ Connected

# If not, add it:
claude mcp add --transport stdio --scope user megg -- npx megg mcp
```

### "Agent not found" errors
Make sure install completed. Check:
```bash
ls ~/.claude/agents/
# Should show: arlo.md bob.md garry.md luna.md maya.md scout.md sentinel.md
```

### Git push is blocked
This is intentional. The hook prevents accidental pushes. You push manually:
```bash
git push origin your-branch
```

## Next Steps

- Read about each agent in `agents/*.md`
- Explore skills in `skills/*/SKILL.md`
- Set up project memory: `cd your-project && npx megg init`
- Check [CONCEPTS.md](./CONCEPTS.md) for deeper understanding

## Getting Help

- [Report issues](https://github.com/toruai/toru-claude-settings/issues)
- Ask Claude: "How do I use /dev-cycle?"
- Run `/cc-docs` to search Claude Code documentation
