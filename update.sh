#!/bin/bash
set -e

# toru-claude-settings updater
# Pulls latest changes and syncs symlinks

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Updating toru-claude-settings..."
echo ""

# Pull latest changes
echo "Pulling latest changes..."
cd "$SCRIPT_DIR"
git pull
echo ""

# Clean up stale symlinks (point to our repo but target doesn't exist)
cleanup_stale_symlinks() {
    local dir="$1"
    local name="$2"
    local removed=0

    if [ -d "$dir" ]; then
        for item in "$dir"/*; do
            if [ -L "$item" ]; then
                local target=$(readlink "$item")
                # Check if it's our symlink and target doesn't exist
                if [[ "$target" == "$SCRIPT_DIR"* ]] && [ ! -e "$item" ]; then
                    rm "$item"
                    echo "  Removed stale: $(basename "$item")"
                    ((removed++)) || true
                fi
            fi
        done
    fi

    if [ $removed -eq 0 ]; then
        echo "  No stale symlinks"
    fi
}

echo "Cleaning up stale symlinks..."
echo "  Checking agents..."
cleanup_stale_symlinks "$CLAUDE_DIR/agents" "agents"
echo "  Checking skills..."
cleanup_stale_symlinks "$CLAUDE_DIR/skills" "skills"
echo ""

# Add any new items
add_new_symlinks() {
    local src_dir="$1"
    local dst_dir="$2"
    local name="$3"
    local added=0

    mkdir -p "$dst_dir"

    for item in "$src_dir"/*; do
        if [ -e "$item" ]; then
            local basename=$(basename "$item")
            local dst_path="$dst_dir/$basename"
            if [ ! -e "$dst_path" ] && [ ! -L "$dst_path" ]; then
                ln -s "$item" "$dst_path"
                echo "  Added: $basename"
                ((added++)) || true
            fi
        fi
    done

    if [ $added -eq 0 ]; then
        echo "  No new items"
    fi
}

echo "Adding new items..."
echo "  Checking agents..."
add_new_symlinks "$SCRIPT_DIR/agents" "$CLAUDE_DIR/agents" "agents"
echo "  Checking skills..."
add_new_symlinks "$SCRIPT_DIR/skills" "$CLAUDE_DIR/skills" "skills"
echo ""

# Count what's installed
count_our_symlinks() {
    local dir="$1"
    local count=0

    if [ -d "$dir" ]; then
        for item in "$dir"/*; do
            if [ -L "$item" ]; then
                local target=$(readlink "$item")
                if [[ "$target" == "$SCRIPT_DIR"* ]] && [ -e "$item" ]; then
                    ((count++)) || true
                fi
            fi
        done
    fi

    echo $count
}

agent_count=$(count_our_symlinks "$CLAUDE_DIR/agents")
skill_count=$(count_our_symlinks "$CLAUDE_DIR/skills")

echo "Update complete!"
echo ""
echo "Currently installed:"
echo "  - $agent_count agents"
echo "  - $skill_count skills"
echo ""
