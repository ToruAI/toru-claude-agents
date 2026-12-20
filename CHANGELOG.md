# Changelog

All notable changes to this project. Format: [Keep a Changelog](https://keepachangelog.com); scheme: [SemVer](https://semver.org).

The version number lives in `.claude-plugin/plugin.json` and is stamped on `main` at merge — pull requests add entries under `[Unreleased]` and leave the number alone.

## [Unreleased]

## [1.3.0] - 2026-12-21

### Added
- `/define-n-solve`: take over a problem rather than a task list — define who waits and what "solved" means in one message, solve it without returning for every obstacle, and have a fresh agent check the result.
- README points to [find-session](https://github.com/ToruGuy/find-session) for searching past conversations.

### Fixed
- **The megg memory server never started.** Both routes ran `megg mcp`, which is not a megg command, so `mcp__megg__*` tools were missing and `/megg-learn` and `/megg-state` failed (#3). The plugin's `.mcp.json`, the installer and the guides now run the `megg-mcp` server from `megg@1.2.0`.
- The installer skipped registering megg when run from inside the cloned repo: `claude mcp list` there also lists the repo's own `.mcp.json`, so megg looked configured. It now checks from your home directory.
- `/megg-learn` and `/dev-finish` save entries with megg 1.2's types (`rule`, `fact`, `decision`, `process`); megg 1.2 rejects the old `pattern`, `gotcha` and `context`.

### Changed
- README no longer says this is packaged exactly as we use it today; it is the dev workflow we ran on our own projects.

## [1.2.0] - 2026-07-26

### Changed
- **`/dev-finish` now runs the QA gate before review**: the project's own tests, linter and build must exit 0 (via dev-qa) before Bob and Garry even look at the diff, and the skill no longer offers to commit while the gate is red — "ship anyway" is gone; a red build can only be committed by hand, deliberately. This makes the README's headline literally true on the interactive path, not just in `dev-full-auto`.
- README headline now states precisely which gate runs where: tests/lint/build at `/dev-finish`, security audit at `/dev-rc` before merge.
- Sentinel and Arlo lost their scripted catchphrases and theatrical self-descriptions; the review behavior stays, the cosplay goes.

### Removed
- The one-time star request at the end of `/dev-finish`. A growth ask has no place inside someone's work session, however politely worded.

### Fixed
- Three references to `/finish-dev`, a command that doesn't exist (the skill is `/dev-finish`).
- Example dates said 2024.

## [1.1.0] - 2026-07-26

### Added
- **Install as a Claude Code plugin.** `/plugin marketplace add ToruAI/toru-claude-agents` then `/plugin install` — no clone, no shell script, nothing written into your `~/.claude/` config. The repo now ships `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`, so agents, skills, hooks and the memory server are discovered directly.
- **megg is declared as an MCP server in the manifest**, so `/megg-learn`, `/megg-state` and `/dev-cycle`'s memory work on install instead of failing on a missing tool. It stays optional — without it every skill still works, you just lose memory between sessions.
- **The push guard is now a tested script** (`hooks/push-guard.sh` + `hooks/push-guard.test.sh`, 22 cases). It catches the invocations the old one-line regex missed — `git -C /elsewhere push`, `git -c x=y push` — and stops blocking commands that merely mention pushing, like `git commit -m "fix the push hook"`. `git push --dry-run` is allowed.
- Push-back instructions for Bob, Sentinel, Scout and Luna: the specific cases where each one is expected to say no, and what to say. Previously only two agents had any.
- `LICENSE` — the README advertised MIT since January but the file was missing, which legally left the code all-rights-reserved and pointed a badge at a 404.
- `CHANGELOG.md`, following the ToruAI versioning standard.
- `./update.sh --local` / `--global`, so a project-local install can be updated in place instead of silently creating a global one.

### Changed
- **`/cc-docs` reads the official documentation over the network** instead of a vendored copy under `~/.claude/docs/`. The old path only existed if you used `install.sh`, so on the plugin route the skill was silently broken. The mirror of Anthropic's docs is no longer committed or shipped — it is their content, and a stale local copy is how confidently wrong answers happen.
- **README leads with what the workflow does** — objective exit conditions and the measured context cost — instead of the roster. Adds an explicit note that the gates are Claude running your test and lint commands and reading exit codes, not CI.
- Bob and Luna adapt to the project's existing stack. Both previously hard-coded "always use shadcn/ui", which is a blocker for anyone not on React; the commit-attribution and Python-tooling rules were one team's house policy presented as best practice.
- Maya keeps the Challenger Sale substance without the gendered persona framing, and is now told never to invent the statistic behind a reframe.
- Agent and skill descriptions rewritten to say what they do for the reader — third-party registries index those descriptions per skill, so they are the shop window.
- `CONCEPTS.md`, `GETTING-STARTED.md` and `TROUBLESHOOTING.md` cover both install routes; previously every path assumed the installer.
- The README states plainly what `install.sh` replaces, and that if you already have a `settings.json` the installer leaves it alone — which means you get no hooks until you merge them yourself.

### Fixed
- **`install.sh` no longer replaces your global `~/.claude/CLAUDE.md`.** Our conventions install alongside it as `toru-claude-agents.md`, and you opt in with an `@import`.
- **`install.sh` no longer `rm -rf`s `~/.claude/docs/` and `~/.claude/scripts/`.** Nothing needed them once `/cc-docs` fetches live, and anything you kept there was being moved to a backup you were never told about.
- A failed backup now aborts the install instead of being ignored while the overwrite proceeds.
- The push guard fails closed: with `jq` missing it blocks and says so, rather than silently allowing every push while the README promised protection.
- The session-start hook no longer swallows its own errors — if megg cannot run you get one line saying memory is unavailable, instead of silence.
- `README.md` gave `subagent_type: "bob"`; plugin components are namespaced, so it is `toru-claude-agents:bob`.
- Arlo, Luna and Maya were documented as `inherit` but had no `model:` field, which defaults to `sonnet`. They now declare `inherit`.
- Removed two documented commands that never existed: `/megg-maintain` and `/dev-cycle --new`.
- `claude plugin details` reports a *disabled* plugin as "not found"; troubleshooting said to reinstall, and now says to `/plugin enable`.
- `megg` is pinned to the version published on npm, so what you install is what was tested.
- Both install routes now tell you to restart Claude Code, which is required for new components to load.

## [1.0.0] - 2026-01-25

### Added
- Seven agents: Garry (strategy), Bob (development), Sentinel (security), Scout (research), Arlo (data), Luna (design), Maya (client-facing).
- Fourteen skills, including the `/dev-cycle` → `/dev-qa` → `/dev-security` → `/dev-rc` → `/dev-finish` workflow and `/dev-full-auto` for autonomous runs.
- `install.sh` / `update.sh` / `uninstall.sh` with consent prompts, timestamped backups and restore.
- Onboarding docs: getting started, concepts, troubleshooting.
