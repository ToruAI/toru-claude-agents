#!/bin/bash
set -e

# toru-claude-settings uninstaller
# Removes symlinks created by install.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Uninstalling toru-claude-settings..."
echo ""

# Remove symlinks that point to our repo
remove_if_our_symlink() {
    local path="$1"
    if [ -L "$path" ]; then
        local target=$(readlink "$path")
        if [[ "$target" == "$SCRIPT_DIR"* ]]; then
            rm "$path"
            echo "  ✓ Removed: $path"
        else
            echo "  ⚠ Skipped (not ours): $path"
        fi
    fi
}

echo "Removing agent symlinks..."
for agent in "$CLAUDE_DIR/agents"/*.md; do
    if [ -e "$agent" ]; then
        remove_if_our_symlink "$agent"
    fi
done

echo "Removing skill symlinks..."
for skill in "$CLAUDE_DIR/skills"/*; do
    if [ -e "$skill" ]; then
        remove_if_our_symlink "$skill"
    fi
done

echo "Removing docs symlink..."
remove_if_our_symlink "$CLAUDE_DIR/docs"

echo "Removing scripts symlink..."
remove_if_our_symlink "$CLAUDE_DIR/scripts"

echo ""
echo "Uninstall complete!"
echo ""
echo "Note: CLAUDE.md and settings.json were copied (not symlinked) and are left in place."
echo "      Restore from .backup files if needed."
echo ""
