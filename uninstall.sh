#!/bin/bash
set -e

# toru-claude-agents uninstaller
# Removes installation and optionally restores from backup

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="1.1.0"

# Defaults
TARGET_DIR=""
RESTORE_BACKUP=false
LIST_BACKUPS=false

# Colors
if [ -t 1 ]; then
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    RED='\033[0;31m'
    BOLD='\033[1m'
    NC='\033[0m'
else
    GREEN=''
    YELLOW=''
    RED=''
    BOLD=''
    NC=''
fi

usage() {
    cat << EOF
toru-claude-agents uninstaller v${VERSION}

Usage: ./uninstall.sh [OPTIONS]

Options:
  --global          Uninstall from ~/.claude/ (default)
  --local           Uninstall from ./.claude/ (current directory)
  --restore         Restore from most recent backup
  --list-backups    List available backups
  -h, --help        Show this help message

Examples:
  ./uninstall.sh                # Remove from ~/.claude/
  ./uninstall.sh --local        # Remove from ./.claude/
  ./uninstall.sh --restore      # Remove and restore previous state
  ./uninstall.sh --list-backups # See available backups
EOF
    exit 0
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --local)
            TARGET_DIR="$(pwd)/.claude"
            shift
            ;;
        --global)
            TARGET_DIR="$HOME/.claude"
            shift
            ;;
        --restore)
            RESTORE_BACKUP=true
            shift
            ;;
        --list-backups)
            LIST_BACKUPS=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Default to global if not specified
if [ -z "$TARGET_DIR" ]; then
    TARGET_DIR="$HOME/.claude"
fi

BACKUP_BASE="$TARGET_DIR/.backups"

ok() {
    echo -e "  ${GREEN}✓${NC} $1"
}

warn() {
    echo -e "  ${YELLOW}⚠${NC} $1"
}

info() {
    echo -e "  $1"
}

# List available backups
list_backups() {
    echo ""
    echo -e "${BOLD}Available backups in $BACKUP_BASE:${NC}"
    echo ""

    if [ ! -d "$BACKUP_BASE" ]; then
        echo "  No backups found."
        return 1
    fi

    local count=0
    for backup in "$BACKUP_BASE"/*/; do
        if [ -d "$backup" ]; then
            local name=$(basename "$backup")
            local info_file="$backup/.backup-info"

            echo -e "  ${BOLD}$name${NC}"

            if [ -f "$info_file" ]; then
                local date=$(grep "backup_date" "$info_file" | cut -d= -f2)
                echo "    Date: $date"
            fi

            # Show contents
            local contents=""
            [ -d "$backup/agents" ] && contents+="agents "
            [ -d "$backup/skills" ] && contents+="skills "
            [ -d "$backup/docs" ] && contents+="docs "
            [ -f "$backup/CLAUDE.md" ] && contents+="CLAUDE.md "
            [ -f "$backup/settings.json" ] && contents+="settings.json "
            echo "    Contains: $contents"
            echo ""

            count=$((count + 1))
        fi
    done

    if [ $count -eq 0 ]; then
        echo "  No backups found."
        return 1
    fi

    return 0
}

# Get most recent backup
get_latest_backup() {
    if [ ! -d "$BACKUP_BASE" ]; then
        return 1
    fi

    # Get most recent backup directory
    local latest=$(ls -td "$BACKUP_BASE"/*/ 2>/dev/null | head -1)

    if [ -z "$latest" ] || [ ! -d "$latest" ]; then
        return 1
    fi

    echo "$latest"
}

# Remove symlinks that point to our repo
remove_our_symlinks() {
    local dir="$1"
    local name="$2"

    if [ ! -d "$dir" ]; then
        return
    fi

    local removed=0
    for item in "$dir"/*; do
        if [ -L "$item" ]; then
            local target=$(readlink "$item")
            if [[ "$target" == "$SCRIPT_DIR"* ]]; then
                rm "$item"
                removed=$((removed + 1))
            fi
        fi
    done

    if [ $removed -gt 0 ]; then
        ok "Removed $removed $name symlinks"
    fi
}

# Remove directory symlink if it points to us
remove_our_dir_symlink() {
    local path="$1"
    local name="$2"

    if [ -L "$path" ]; then
        local target=$(readlink "$path")
        if [[ "$target" == "$SCRIPT_DIR"* ]]; then
            rm "$path"
            ok "Removed $name symlink"
        fi
    fi
}

# Restore from backup
restore_backup() {
    local backup_dir="$1"

    echo ""
    echo -e "${BOLD}Restoring from backup...${NC}"
    echo "  Source: $backup_dir"
    echo ""

    for item in agents skills docs scripts CLAUDE.md settings.json; do
        if [ -e "$backup_dir/$item" ]; then
            # Remove current
            rm -rf "$TARGET_DIR/$item" 2>/dev/null || true
            # Restore from backup
            cp -R "$backup_dir/$item" "$TARGET_DIR/$item"
            ok "Restored $item"
        fi
    done

    echo ""
    ok "Restore complete!"
}

# Main uninstall
uninstall() {
    echo ""
    echo -e "${BOLD}toru-claude-agents${NC} - Uninstaller"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Target: $TARGET_DIR"
    echo ""

    if [ ! -d "$TARGET_DIR" ]; then
        echo "Nothing to uninstall - $TARGET_DIR does not exist."
        exit 0
    fi

    # Show what will be removed
    echo -e "${BOLD}Will remove symlinks pointing to:${NC}"
    echo "  $SCRIPT_DIR"
    echo ""

    # Count what we'll remove
    local agent_count=0
    local skill_count=0

    if [ -d "$TARGET_DIR/agents" ]; then
        for item in "$TARGET_DIR/agents"/*; do
            if [ -L "$item" ]; then
                local target=$(readlink "$item")
                [[ "$target" == "$SCRIPT_DIR"* ]] && agent_count=$((agent_count + 1))
            fi
        done
    fi

    if [ -d "$TARGET_DIR/skills" ]; then
        for item in "$TARGET_DIR/skills"/*; do
            if [ -L "$item" ]; then
                local target=$(readlink "$item")
                [[ "$target" == "$SCRIPT_DIR"* ]] && skill_count=$((skill_count + 1))
            fi
        done
    fi

    echo "  - $agent_count agent symlinks"
    echo "  - $skill_count skill symlinks"
    [ -L "$TARGET_DIR/docs" ] && echo "  - docs symlink"
    [ -L "$TARGET_DIR/scripts" ] && echo "  - scripts symlink"
    echo ""

    # Check for backups
    local latest_backup=$(get_latest_backup)
    if [ -n "$latest_backup" ]; then
        echo -e "${BOLD}Backup available:${NC}"
        echo "  $(basename "$latest_backup")"
        echo ""
        if [ "$RESTORE_BACKUP" = false ]; then
            echo "  Use --restore to restore previous state after uninstall"
            echo ""
        fi
    fi

    # Confirm
    read -r -p "Proceed with uninstall? [y/N] " response
    if [[ ! "$response" =~ ^[Yy] ]]; then
        echo "Cancelled."
        exit 0
    fi

    echo ""
    echo -e "${BOLD}Uninstalling...${NC}"

    # Remove symlinks
    remove_our_symlinks "$TARGET_DIR/agents" "agent"
    remove_our_symlinks "$TARGET_DIR/skills" "skill"
    remove_our_dir_symlink "$TARGET_DIR/docs" "docs"
    remove_our_dir_symlink "$TARGET_DIR/scripts" "scripts"

    # Note: We don't remove CLAUDE.md or settings.json as they may have user modifications
    # The backup can restore them if needed

    echo ""
    ok "Uninstall complete!"

    # Restore if requested
    if [ "$RESTORE_BACKUP" = true ] && [ -n "$latest_backup" ]; then
        restore_backup "$latest_backup"
    fi

    echo ""
    echo "Note: CLAUDE.md and settings.json were not removed (may contain your changes)."
    echo "Backups are preserved in: $BACKUP_BASE"
    echo ""
}

# Main
if [ "$LIST_BACKUPS" = true ]; then
    list_backups
else
    uninstall
fi
