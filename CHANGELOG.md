# Changelog

All notable changes to this project. Format: [Keep a Changelog](https://keepachangelog.com); scheme: [SemVer](https://semver.org).

The version number lives in `.claude-plugin/plugin.json` and is stamped on `main` at merge — pull requests add entries under `[Unreleased]` and leave the number alone.

## [Unreleased]

### Added
- **Install as a Claude Code plugin.** `/plugin marketplace add ToruAI/toru-claude-agents` then `/plugin install` — no clone, no symlinks, no shell script. The repo now ships `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`, so agents, skills and hooks are discovered by Claude Code directly.
- Session hooks travel with the plugin instead of being written into your `settings.json`: project memory loads at session start, and an accidental `git push` is still blocked.
- `LICENSE` file — the README has advertised MIT since January, but the license text was missing, which legally left the code all-rights-reserved.
- `CHANGELOG.md`, following the ToruAI versioning standard.

### Changed
- README leads with the plugin install path; the `install.sh` route is kept and documented for anyone who wants symlinks into `~/.claude/` or a local-only install.
- Agent and skill docs no longer refer to a specific person, so the team reads as yours once installed.
- The model column in the README names model aliases (`opus`, `sonnet`, `haiku`, `inherit`) rather than model generations, so it stays correct as new models ship.

## [1.0.0] - 2026-01-25

### Added
- Seven agents: Garry (strategy), Bob (development), Sentinel (security), Scout (research), Arlo (data), Luna (design), Maya (sales).
- Fourteen skills, including the `/dev-cycle` → `/dev-qa` → `/dev-security` → `/dev-rc` → `/dev-finish` workflow and `/dev-full-auto` for autonomous runs.
- `install.sh` / `update.sh` / `uninstall.sh` with consent prompts, timestamped backups and restore.
- Onboarding docs: getting started, concepts, troubleshooting.
