# Advanced Installation

Source: https://code.claude.com/docs/en/setup

---

[Claude Code Docs home page](/docs)

![US](https://d3gk2c5xim1je2.cloudfront.net/flags/US.svg)

English

Search...

⌘KAsk AI

Search...

Navigation

Administration

Set up Claude Code

## 

​

System requirements

  * **Operating Systems** : macOS 10.15+, Ubuntu 20.04+/Debian 10+, or Windows 10+ (with WSL 1, WSL 2, or Git for Windows)
  * **Hardware** : 4 GB+ RAM
  * **Software** : [Node.js 18+](https://nodejs.org/en/download) (only required for npm installation)
  * **Network** : Internet connection required for authentication and AI processing
  * **Shell** : Works best in Bash, Zsh or Fish
  * **Location** : [Anthropic supported countries](https://www.anthropic.com/supported-countries)

### 

​

Additional dependencies

  * **ripgrep** : Usually included with Claude Code. If search fails, see [search troubleshooting](/docs/en/troubleshooting#search-and-discovery-issues).

## 

​

Standard installation

To install Claude Code, use one of the following methods:

  * Native Install (Recommended)

  * Homebrew

  * NPM

**macOS, Linux, WSL:**

Ask AI
    
    
    curl -fsSL https://claude.ai/install.sh | bash
    

**Windows PowerShell:**

Ask AI
    
    
    irm https://claude.ai/install.ps1 | iex
    

**Windows CMD:**

Ask AI
    
    
    curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd
    

Ask AI
    
    
    brew install --cask claude-code
    

If you have [Node.js 18 or newer installed](https://nodejs.org/en/download/):

Ask AI
    
    
    npm install -g @anthropic-ai/claude-code
    

Some users may be automatically migrated to an improved installation method.

After the installation process completes, navigate to your project and start Claude Code:

Ask AI
    
    
    cd your-awesome-project
    claude
    

## 

​

Windows setup

**Option 1: Claude Code within WSL**

  * Both WSL 1 and WSL 2 are supported

**Option 2: Claude Code on native Windows with Git Bash**

  * Requires [Git for Windows](https://git-scm.com/downloads/win)
  * For portable Git installations, specify the path to your `bash.exe`:

Ask AI
        
        $env:CLAUDE_CODE_GIT_BASH_PATH="C:\Program Files\Git\bin\bash.exe"
        

## 

​

Alternative installation methods

Claude Code offers multiple installation methods to suit different environments. If you encounter any issues during installation, consult the [troubleshooting guide](/docs/en/troubleshooting#linux-permission-issues).

Run `claude doctor` after installation to check your installation type and version.

### 

​

Native installation options

The native installation is the recommended method and offers several benefits:

  * One self-contained executable
  * No Node.js dependency
  * Improved auto-updater stability

If you have an existing installation of Claude Code, use `claude install` to migrate to the native binary installation. For advanced installation options with the native installer: **macOS, Linux, WSL:**

Ask AI
    
    
    # Install stable version (default)
    curl -fsSL https://claude.ai/install.sh | bash
    
    # Install latest version
    curl -fsSL https://claude.ai/install.sh | bash -s latest
    
    # Install specific version number
    curl -fsSL https://claude.ai/install.sh | bash -s 1.0.58
    

**Alpine Linux and other musl/uClibc-based distributions** : The native build requires `libgcc`, `libstdc++`, and `ripgrep`. For Alpine: `apk add libgcc libstdc++ ripgrep`. Set `USE_BUILTIN_RIPGREP=0`.

**Windows PowerShell:**

Ask AI
    
    
    # Install stable version (default)
    irm https://claude.ai/install.ps1 | iex
    
    # Install latest version
    & ([scriptblock]::Create((irm https://claude.ai/install.ps1))) latest
    
    # Install specific version number
    & ([scriptblock]::Create((irm https://claude.ai/install.ps1))) 1.0.58
    

**Windows CMD:**

Ask AI
    
    
    REM Install stable version (default)
    curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd
    
    REM Install latest version
    curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd latest && del install.cmd
    
    REM Install specific version number
    curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd 1.0.58 && del install.cmd
    

Make sure that you remove any outdated aliases or symlinks before installing.

**Binary integrity and code signing**

  * SHA256 checksums for all platforms are published in the release manifests, currently located at `https://storage.googleapis.com/claude-code-dist-86c565f3-f756-42ad-8dfa-d59b1c096819/claude-code-releases/{VERSION}/manifest.json` (example: replace `{VERSION}` with `2.0.30`)
  * Signed binaries are distributed for the following platforms:
    * macOS: Signed by “Anthropic PBC” and notarized by Apple
    * Windows: Signed by “Anthropic, PBC”

### 

​

NPM installation

For environments where NPM is preferred or required:

Ask AI
    
    
    npm install -g @anthropic-ai/claude-code
    

Do NOT use `sudo npm install -g` as this can lead to permission issues and security risks. If you encounter permission errors, see [configure Claude Code](/docs/en/troubleshooting#linux-permission-issues) for recommended solutions.

## 

​

Authentication options

### 

​

For individuals

  1. **Claude Pro or Max plan** (recommended): Subscribe to Claude’s [Pro or Max plan](https://claude.ai/pricing) for a unified subscription that includes both Claude Code and Claude on the web. Manage your account in one place and log in with your Claude.ai account.
  2. **Claude Console** : Connect through the [Claude Console](https://console.anthropic.com) and complete the OAuth process. Requires active billing in the Anthropic Console. A “Claude Code” workspace is automatically created for usage tracking and cost management. You can’t create API keys for the Claude Code workspace; it’s dedicated exclusively for Claude Code usage.

### 

​

For teams and organizations

  1. **Claude for Teams or Enterprise** (recommended): Subscribe to [Claude for Teams](https://claude.com/pricing#team-&-enterprise) or [Claude for Enterprise](https://anthropic.com/contact-sales) for centralized billing, team management, and access to both Claude Code and Claude on the web. Team members log in with their Claude.ai accounts.
  2. **Claude Console with team billing** : Set up a shared [Claude Console](https://console.anthropic.com) organization with team billing. Invite team members and assign roles for usage tracking.
  3. **Cloud providers** : Configure Claude Code to use [Amazon Bedrock, Google Vertex AI, or Microsoft Foundry](/docs/en/third-party-integrations) for deployments with your existing cloud infrastructure.

Claude Code securely stores your credentials. See [Credential Management](/docs/en/iam#credential-management) for details.

## 

​

Running on AWS or GCP

By default, Claude Code uses the Claude API. For details on running Claude Code on AWS or GCP, see [third-party integrations](/docs/en/third-party-integrations).

## 

​

Update Claude Code

### 

​

Auto updates

Claude Code automatically keeps itself up to date to ensure you have the latest features and security fixes.

  * **Update checks** : Performed on startup and periodically while running
  * **Update process** : Downloads and installs automatically in the background
  * **Notifications** : You’ll see a notification when updates are installed
  * **Applying updates** : Updates take effect the next time you start Claude Code

**Disable auto-updates:** Set the `DISABLE_AUTOUPDATER` environment variable in your shell or [settings.json file](/docs/en/settings):

Ask AI
    
    
    export DISABLE_AUTOUPDATER=1
    

### 

​

Update manually

Ask AI
    
    
    claude update
    

## 

​

Uninstall Claude Code

If you need to uninstall Claude Code, follow the instructions for your installation method.

### 

​

Native installation

Remove the Claude Code binary and version files: **macOS, Linux, WSL:**

Ask AI
    
    
    rm -f ~/.local/bin/claude
    rm -rf ~/.local/share/claude
    

**Windows PowerShell:**

Ask AI
    
    
    Remove-Item -Path "$env:USERPROFILE\.local\bin\claude.exe" -Force
    Remove-Item -Path "$env:USERPROFILE\.local\share\claude" -Recurse -Force
    

**Windows CMD:**

Ask AI
    
    
    del "%USERPROFILE%\.local\bin\claude.exe"
    rmdir /s /q "%USERPROFILE%\.local\share\claude"
    

### 

​

Homebrew installation

Ask AI
    
    
    brew uninstall --cask claude-code
    

### 

​

NPM installation

Ask AI
    
    
    npm uninstall -g @anthropic-ai/claude-code
    

### 

​

Clean up configuration files (optional)

Removing configuration files will delete all your settings, allowed tools, MCP server configurations, and session history.

To remove Claude Code settings and cached data: **macOS, Linux, WSL:**

Ask AI
    
    
    # Remove user settings and state
    rm -rf ~/.claude
    rm ~/.claude.json
    
    # Remove project-specific settings (run from your project directory)
    rm -rf .claude
    rm -f .mcp.json
    

**Windows PowerShell:**

Ask AI
    
    
    # Remove user settings and state
    Remove-Item -Path "$env:USERPROFILE\.claude" -Recurse -Force
    Remove-Item -Path "$env:USERPROFILE\.claude.json" -Force
    
    # Remove project-specific settings (run from your project directory)
    Remove-Item -Path ".claude" -Recurse -Force
    Remove-Item -Path ".mcp.json" -Force
    

**Windows CMD:**

Ask AI
    
    
    REM Remove user settings and state
    rmdir /s /q "%USERPROFILE%\.claude"
    del "%USERPROFILE%\.claude.json"
    
    REM Remove project-specific settings (run from your project directory)
    rmdir /s /q ".claude"
    del ".mcp.json"
    

[Identity and Access Management](/docs/en/iam)

⌘I