#!/bin/bash
set -e

# toru-claude-settings installer
# Symlinks agents, skills, docs to ~/.claude/

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Installing toru-claude-settings..."
echo "Source: $SCRIPT_DIR"
echo "Target: $CLAUDE_DIR"
echo ""

# Create ~/.claude if it doesn't exist
mkdir -p "$CLAUDE_DIR"

# Backup function
backup_if_exists() {
    local path="$1"
    if [ -e "$path" ] && [ ! -L "$path" ]; then
        local backup="${path}.backup.$(date +%Y%m%d-%H%M%S)"
        echo "  Backing up existing: $path -> $backup"
        mv "$path" "$backup"
    elif [ -L "$path" ]; then
        echo "  Removing existing symlink: $path"
        rm "$path"
    fi
}

# Symlink a directory
symlink_dir() {
    local src="$1"
    local dst="$2"
    local name="$3"

    if [ -d "$src" ]; then
        backup_if_exists "$dst"
        ln -s "$src" "$dst"
        echo "  ✓ Linked $name"
    else
        echo "  ⚠ Source not found: $src"
    fi
}

# Symlink individual files in a directory (for agents/skills that should merge)
symlink_contents() {
    local src_dir="$1"
    local dst_dir="$2"
    local name="$3"

    mkdir -p "$dst_dir"

    for item in "$src_dir"/*; do
        if [ -e "$item" ]; then
            local basename=$(basename "$item")
            local dst_path="$dst_dir/$basename"
            backup_if_exists "$dst_path"
            ln -s "$item" "$dst_path"
        fi
    done
    echo "  ✓ Linked $name contents"
}

echo "Linking agents..."
symlink_contents "$SCRIPT_DIR/agents" "$CLAUDE_DIR/agents" "agents"

echo "Linking skills..."
symlink_contents "$SCRIPT_DIR/skills" "$CLAUDE_DIR/skills" "skills"

echo "Linking docs..."
symlink_dir "$SCRIPT_DIR/docs" "$CLAUDE_DIR/docs" "docs"

echo "Linking scripts..."
symlink_dir "$SCRIPT_DIR/scripts" "$CLAUDE_DIR/scripts" "scripts"

echo "Setting up CLAUDE.md..."
if [ -f "$CLAUDE_DIR/CLAUDE.md" ] && [ ! -L "$CLAUDE_DIR/CLAUDE.md" ]; then
    # Check if it's different from ours
    if ! diff -q "$SCRIPT_DIR/config/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md" > /dev/null 2>&1; then
        backup_if_exists "$CLAUDE_DIR/CLAUDE.md"
        cp "$SCRIPT_DIR/config/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
        echo "  ✓ Copied CLAUDE.md (backed up existing)"
    else
        echo "  ✓ CLAUDE.md already matches"
    fi
else
    backup_if_exists "$CLAUDE_DIR/CLAUDE.md"
    cp "$SCRIPT_DIR/config/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
    echo "  ✓ Copied CLAUDE.md"
fi

echo "Setting up settings.json..."
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    echo "  ⚠ Existing settings.json found"
    echo "    Our settings.json is at: $SCRIPT_DIR/config/settings.json"
    echo "    Please merge manually if needed (hooks for megg and git push protection)"
else
    cp "$SCRIPT_DIR/config/settings.json" "$CLAUDE_DIR/settings.json"
    echo "  ✓ Copied settings.json"
fi

echo ""
echo "Checking dependencies..."

# Check for megg
if command -v megg &> /dev/null || npm list -g megg &> /dev/null; then
    echo "  ✓ megg is installed"
else
    echo "  Installing megg globally..."
    npm install -g megg
    echo "  ✓ megg installed"
fi

# Check for jq (needed for git push hook)
if command -v jq &> /dev/null; then
    echo "  ✓ jq is installed"
else
    echo "  ⚠ jq is not installed (needed for git push protection hook)"
    echo "    Install with: brew install jq"
fi

# Configure megg MCP server
echo ""
echo "Configuring MCP servers..."
if command -v claude &> /dev/null; then
    # Check if megg MCP is already configured
    if claude mcp list 2>/dev/null | grep -q "^megg:"; then
        echo "  ✓ megg MCP server already configured"
    else
        echo "  Adding megg MCP server..."
        claude mcp add --transport stdio --scope user megg -- npx megg mcp
        echo "  ✓ megg MCP server configured"
    fi
else
    echo "  ⚠ claude CLI not found - run this after installing Claude Code:"
    echo "    claude mcp add --transport stdio --scope user megg -- npx megg mcp"
fi

# Count what was installed
agent_count=$(ls -1 "$SCRIPT_DIR/agents" 2>/dev/null | wc -l | tr -d ' ')
skill_count=$(ls -1 "$SCRIPT_DIR/skills" 2>/dev/null | wc -l | tr -d ' ')

echo ""
echo "Installation complete!"
echo ""
echo "Installed:"
echo "  - $agent_count agents"
echo "  - $skill_count skills"
echo "  - Claude Code documentation"
echo "  - Session hooks (megg context loading, git push protection)"
echo ""
echo "Optional next steps:"
echo "  - Copy templates/my-projects/ to ~/.claude/skills/my-projects/ and customize"
echo "  - Run: python3 $SCRIPT_DIR/scripts/scrape_claude_code_docs.py to update docs"
echo ""
