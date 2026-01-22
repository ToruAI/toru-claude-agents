# Claude Code Documentation - AI Summary

**Source:** https://code.claude.com/docs/en
**Scraped:** January 12, 2026
**Total Pages:** 48

## Overview

Claude Code is Anthropic's official agentic coding tool that lives in your terminal, IDE, or browser. It understands your codebase, can execute commands, edit files, and help with complex software engineering tasks through natural language interaction.

## Documentation Structure

### Getting Started (3 pages)
- **Overview** - Introduction to Claude Code and its capabilities
- **Quickstart** - Getting up and running quickly
- **Common Workflows** - Typical use cases and patterns

### Outside of the Terminal (8 pages)
- **Claude Code on the Web** - Using Claude Code via claude.ai
- **Claude Code on Desktop** - Native desktop application
- **Chrome Extension** - Browser extension (beta)
- **Visual Studio Code** - VS Code integration
- **JetBrains IDEs** - IntelliJ, PyCharm, etc. integration
- **GitHub Actions** - CI/CD integration with GitHub
- **GitLab CI/CD** - CI/CD integration with GitLab
- **Claude Code in Slack** - Slack integration

### Build with Claude Code (9 pages)
- **Create Custom Subagents** - Building specialized agents
- **Create Plugins** - Plugin development guide
- **Discover Plugins** - Finding and using plugins
- **Agent Skills** - Skill system documentation
- **Output Styles** - Customizing output formatting
- **Hooks Guide** - Hook system overview
- **Programmatic Usage** - Headless/API usage
- **Model Context Protocol (MCP)** - MCP integration
- **Troubleshooting** - Common issues and solutions

### Deployment (8 pages)
- **Third-Party Integrations Overview** - Integration options
- **Amazon Bedrock** - AWS Bedrock deployment
- **Google Vertex AI** - GCP Vertex deployment
- **Microsoft Foundry** - Azure deployment
- **Network Configuration** - Network setup and proxies
- **LLM Gateway** - Gateway configuration
- **Development Containers** - Devcontainer setup
- **Sandboxing** - Security sandboxing options

### Administration (8 pages)
- **Advanced Installation** - Installation options and setup
- **Identity and Access Management** - IAM configuration
- **Security** - Security best practices
- **Data Usage** - Data handling and privacy
- **Monitoring** - Usage monitoring and logging
- **Costs** - Cost management and optimization
- **Analytics** - Analytics and reporting
- **Plugin Marketplaces** - Managing plugin sources

### Configuration (5 pages)
- **Settings** - Configuration options
- **Terminal Configuration** - Terminal customization
- **Model Configuration** - Model selection and settings
- **Memory Management** - Context and memory settings
- **Status Line Configuration** - Status bar customization

### Reference (6 pages)
- **CLI Reference** - Complete CLI documentation
- **Interactive Mode** - REPL and interactive features
- **Slash Commands** - Available slash commands
- **Checkpointing** - Checkpoint and restore features
- **Hooks Reference** - Complete hooks API reference
- **Plugins Reference** - Complete plugins API reference

### Resources (1 page)
- **Legal and Compliance** - Legal information

## Key Features

1. **Multi-Platform Support**
   - Terminal (native CLI)
   - Web interface (claude.ai)
   - Desktop application
   - IDE extensions (VS Code, JetBrains)
   - Browser extension (Chrome)
   - CI/CD (GitHub Actions, GitLab)
   - Chat platforms (Slack)

2. **Agentic Capabilities**
   - Code understanding and navigation
   - File editing and creation
   - Command execution
   - Git operations
   - Multi-step task execution
   - Custom subagent creation

3. **Extensibility**
   - Plugin system
   - Custom hooks
   - MCP server integration
   - Agent skills

4. **Enterprise Features**
   - Multiple cloud provider support (AWS, GCP, Azure)
   - IAM and security configuration
   - Monitoring and analytics
   - Cost management
   - Sandboxing options

## File Organization

All documentation is stored in `/claude-code/docs/` with the following structure:

```
claude-code/
├── docs/
│   ├── getting-started/
│   │   ├── overview.md
│   │   ├── quickstart.md
│   │   └── common-workflows.md
│   ├── outside-terminal/
│   │   ├── claude-code-on-the-web.md
│   │   ├── desktop.md
│   │   ├── chrome.md
│   │   ├── vs-code.md
│   │   ├── jetbrains.md
│   │   ├── github-actions.md
│   │   ├── gitlab-ci-cd.md
│   │   └── slack.md
│   ├── build/
│   │   ├── sub-agents.md
│   │   ├── plugins.md
│   │   ├── discover-plugins.md
│   │   ├── skills.md
│   │   ├── output-styles.md
│   │   ├── hooks-guide.md
│   │   ├── headless.md
│   │   ├── mcp.md
│   │   └── troubleshooting.md
│   ├── deployment/
│   │   ├── third-party-integrations.md
│   │   ├── amazon-bedrock.md
│   │   ├── google-vertex-ai.md
│   │   ├── microsoft-foundry.md
│   │   ├── network-config.md
│   │   ├── llm-gateway.md
│   │   ├── devcontainer.md
│   │   └── sandboxing.md
│   ├── administration/
│   │   ├── setup.md
│   │   ├── iam.md
│   │   ├── security.md
│   │   ├── data-usage.md
│   │   ├── monitoring-usage.md
│   │   ├── costs.md
│   │   ├── analytics.md
│   │   └── plugin-marketplaces.md
│   ├── configuration/
│   │   ├── settings.md
│   │   ├── terminal-config.md
│   │   ├── model-config.md
│   │   ├── memory.md
│   │   └── statusline.md
│   ├── reference/
│   │   ├── cli-reference.md
│   │   ├── interactive-mode.md
│   │   ├── slash-commands.md
│   │   ├── checkpointing.md
│   │   ├── hooks.md
│   │   └── plugins-reference.md
│   └── resources/
│       └── legal-and-compliance.md
├── claude-code-ai-docs.md (this file)
└── README.md
```

## Use Cases for AI Agents

This documentation is ideal for AI agents to:
- Understand Claude Code features and capabilities
- Help users install and configure Claude Code
- Assist with plugin and hook development
- Guide users through IDE and CI/CD integration
- Troubleshoot Claude Code issues
- Explain deployment options and enterprise features
- Reference CLI commands and slash commands
- Help with MCP server configuration

## Scraping Method

The documentation was scraped using a custom Python script (`scrape_claude_code_docs.py`) that:
1. Iterates through the documented site structure
2. Fetches each page with proper headers
3. Extracts main content from the `<article>` or `<main>` tags
4. Converts HTML to clean Markdown
5. Preserves structure with source URLs and titles
6. Implements rate limiting and retry logic

## Updates

To refresh this documentation:
```bash
cd /path/to/ai-docs
uv venv && uv pip install requests beautifulsoup4 html2text
.venv/bin/python3 scripts/scrape_claude_code_docs.py
```

The script will overwrite existing files with updated content while preserving the directory structure.
