#!/usr/bin/env python3
"""
Scrape Claude Code documentation and save as markdown files.
Preserves the original documentation structure with hierarchical directories.
"""

import os
import re
import requests
from bs4 import BeautifulSoup
from urllib.parse import urljoin, urlparse
import html2text
import time
from datetime import datetime

BASE_URL = "https://code.claude.com/docs/en"
# Output relative to script location (../docs/)
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_DIR = os.path.join(SCRIPT_DIR, "..", "docs")

# Configure html2text
h2t = html2text.HTML2Text()
h2t.ignore_links = False
h2t.ignore_images = False
h2t.body_width = 0  # Don't wrap lines
h2t.ignore_emphasis = False
h2t.single_line_break = False

# Documentation structure mirroring the site navigation
DOC_STRUCTURE = {
    "getting-started": [
        ("overview", "Overview"),
        ("quickstart", "Quickstart"),
        ("common-workflows", "Common Workflows"),
    ],
    "outside-terminal": [
        ("claude-code-on-the-web", "Claude Code on the Web"),
        ("desktop", "Claude Code on Desktop"),
        ("chrome", "Chrome Extension (Beta)"),
        ("vs-code", "Visual Studio Code"),
        ("jetbrains", "JetBrains IDEs"),
        ("github-actions", "GitHub Actions"),
        ("gitlab-ci-cd", "GitLab CI/CD"),
        ("slack", "Claude Code in Slack"),
    ],
    "build": [
        ("sub-agents", "Create Custom Subagents"),
        ("plugins", "Create Plugins"),
        ("discover-plugins", "Discover Plugins"),
        ("skills", "Agent Skills"),
        ("output-styles", "Output Styles"),
        ("hooks-guide", "Hooks Guide"),
        ("headless", "Programmatic Usage"),
        ("mcp", "Model Context Protocol (MCP)"),
        ("troubleshooting", "Troubleshooting"),
    ],
    "deployment": [
        ("third-party-integrations", "Third-Party Integrations Overview"),
        ("amazon-bedrock", "Amazon Bedrock"),
        ("google-vertex-ai", "Google Vertex AI"),
        ("microsoft-foundry", "Microsoft Foundry"),
        ("network-config", "Network Configuration"),
        ("llm-gateway", "LLM Gateway"),
        ("devcontainer", "Development Containers"),
        ("sandboxing", "Sandboxing"),
    ],
    "administration": [
        ("setup", "Advanced Installation"),
        ("iam", "Identity and Access Management"),
        ("security", "Security"),
        ("data-usage", "Data Usage"),
        ("monitoring-usage", "Monitoring"),
        ("costs", "Costs"),
        ("analytics", "Analytics"),
        ("plugin-marketplaces", "Plugin Marketplaces"),
    ],
    "configuration": [
        ("settings", "Settings"),
        ("terminal-config", "Terminal Configuration"),
        ("model-config", "Model Configuration"),
        ("memory", "Memory Management"),
        ("statusline", "Status Line Configuration"),
    ],
    "reference": [
        ("cli-reference", "CLI Reference"),
        ("interactive-mode", "Interactive Mode"),
        ("slash-commands", "Slash Commands"),
        ("checkpointing", "Checkpointing"),
        ("hooks", "Hooks Reference"),
        ("plugins-reference", "Plugins Reference"),
    ],
    "resources": [
        ("legal-and-compliance", "Legal and Compliance"),
    ],
}


def get_page_content(url):
    """Fetch page content with retry logic."""
    headers = {
        'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    }

    for attempt in range(3):
        try:
            response = requests.get(url, headers=headers, timeout=30)
            response.raise_for_status()
            return response.text
        except requests.RequestException as e:
            print(f"  Attempt {attempt + 1} failed for {url}: {e}")
            if attempt < 2:
                time.sleep(2)
    return None


def extract_main_content(html_content):
    """Extract the main documentation content from the page."""
    soup = BeautifulSoup(html_content, 'html.parser')

    # Claude Code docs use article or main content areas
    content = soup.find('article') or \
              soup.find('main') or \
              soup.find('div', class_=lambda x: x and 'content' in str(x).lower()) or \
              soup.find('div', class_='prose')

    if content:
        # Remove navigation elements, scripts, styles, footer
        for element in content.find_all(['nav', 'script', 'style', 'footer', 'header']):
            element.decompose()

        # Remove common UI elements
        for element in content.find_all(class_=lambda x: x and any(
            cls in str(x).lower() for cls in ['nav', 'sidebar', 'toc', 'breadcrumb', 'pagination', 'feedback']
        )):
            element.decompose()

        # Remove "on this page" sections
        for element in content.find_all(['aside', 'div'], class_=lambda x: x and 'on-this-page' in str(x).lower()):
            element.decompose()

        return str(content)

    return None


def html_to_markdown(html_content):
    """Convert HTML content to Markdown."""
    if not html_content:
        return ""

    markdown = h2t.handle(html_content)

    # Clean up excessive newlines
    markdown = re.sub(r'\n{3,}', '\n\n', markdown)

    # Clean up empty anchor links
    markdown = re.sub(r'\[([^\]]+)\]\(#[^\)]*\)', r'\1', markdown)

    # Clean up standalone hash links
    markdown = re.sub(r'\n#\s*\n', '\n', markdown)

    # Clean up "Copy" button artifacts
    markdown = re.sub(r'Copy\s*\n', '', markdown)

    return markdown.strip()


def ensure_dir(filepath):
    """Ensure the directory for a file exists."""
    directory = os.path.dirname(filepath)
    if directory:
        os.makedirs(directory, exist_ok=True)


def scrape_docs():
    """Main function to scrape all documentation."""
    print(f"Starting scrape of {BASE_URL}")
    print(f"Output directory: {OUTPUT_DIR}")
    print("-" * 50)

    # Create output directory
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    os.makedirs(os.path.join(OUTPUT_DIR, "claude-code"), exist_ok=True)

    total_pages = sum(len(pages) for pages in DOC_STRUCTURE.values())
    print(f"Found {total_pages} documentation pages to scrape")
    print("-" * 50)

    scraped_count = 0
    failed_count = 0

    for section, pages in DOC_STRUCTURE.items():
        # Create section directory
        section_dir = os.path.join(OUTPUT_DIR, "claude-code", section)
        os.makedirs(section_dir, exist_ok=True)

        for slug, title in pages:
            url = f"https://code.claude.com/docs/en/{slug}"
            print(f"Scraping: {title}")
            print(f"  URL: {url}")

            html_content = get_page_content(url)
            if not html_content:
                print(f"  FAILED to fetch page")
                failed_count += 1
                continue

            # Extract main content
            main_content = extract_main_content(html_content)
            if not main_content:
                print(f"  WARNING: Could not extract main content")
                failed_count += 1
                continue

            # Convert to markdown
            markdown = html_to_markdown(main_content)

            if not markdown or len(markdown.strip()) < 50:
                print(f"  WARNING: Content too short or empty")
                failed_count += 1
                continue

            # Determine output file path
            full_path = os.path.join(section_dir, f"{slug}.md")

            # Write markdown file
            with open(full_path, 'w', encoding='utf-8') as f:
                f.write(f"# {title}\n\n")
                f.write(f"Source: {url}\n\n")
                f.write(f"---\n\n")
                f.write(markdown)

            print(f"  Saved: {full_path}")
            scraped_count += 1

            # Be nice to the server
            time.sleep(0.5)

    print("-" * 50)
    print(f"Scraping complete!")
    print(f"  Successfully scraped: {scraped_count} pages")
    print(f"  Failed: {failed_count} pages")
    print(f"  Output directory: {OUTPUT_DIR}/")

    # Generate AI summary file
    generate_ai_summary(scraped_count)

    return scraped_count


def generate_ai_summary(scraped_count):
    """Generate the AI summary markdown file."""
    print("\nGenerating AI summary file...")

    summary_path = os.path.join(OUTPUT_DIR, "claude-code-ai-docs.md")
    today = datetime.now().strftime("%B %d, %Y")

    content = f"""# Claude Code Documentation - AI Summary

**Source:** https://code.claude.com/docs/en
**Scraped:** {today}
**Total Pages:** {scraped_count}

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
"""

    with open(summary_path, 'w', encoding='utf-8') as f:
        f.write(content)

    print(f"  AI summary saved: {summary_path}")


if __name__ == "__main__":
    scrape_docs()
