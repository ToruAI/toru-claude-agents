#!/bin/bash
set -e

# toru-claude-agents installer
# Respectful installation with user consent

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="1.0.0"

# Defaults
INSTALL_MODE="global"  # global or local
DRY_RUN=false
MINIMAL=false
YES_TO_ALL=false
CLAUDE_DIR=""
BACKUP_DIR=""

# Colors (if terminal supports them)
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
toru-claude-agents installer v${VERSION}

Usage: ./install.sh [OPTIONS]

Options:
  --local         Install to ./.claude/ (current directory only)
  --global        Install to ~/.claude/ (default, all projects)
  --dry-run       Show what would be installed without making changes
  --minimal       Only install agents/skills/docs (no dependencies, no MCP)
  --yes           Skip confirmation prompts
  -h, --help      Show this help message

Examples:
  ./install.sh                  # Interactive global install
  ./install.sh --local          # Install for current project only
  ./install.sh --dry-run        # Preview what will happen
  ./install.sh --minimal --yes  # Quick install, no prompts, no deps
EOF
    exit 0
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --local)
            INSTALL_MODE="local"
            shift
            ;;
        --global)
            INSTALL_MODE="global"
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --minimal)
            MINIMAL=true
            shift
            ;;
        --yes|-y)
            YES_TO_ALL=true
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

# Set target directory based on mode
if [ "$INSTALL_MODE" = "local" ]; then
    CLAUDE_DIR="$(pwd)/.claude"
else
    CLAUDE_DIR="$HOME/.claude"
fi

BACKUP_DIR="$CLAUDE_DIR/.backups/$(date +%Y%m%d-%H%M%S)"

# Ask user a yes/no question
ask() {
    local prompt="$1"
    local default="${2:-n}"

    if [ "$YES_TO_ALL" = true ]; then
        return 0
    fi

    if [ "$default" = "y" ]; then
        read -r -p "$prompt [Y/n] " response
        [[ -z "$response" || "$response" =~ ^[Yy] ]]
    else
        read -r -p "$prompt [y/N] " response
        [[ "$response" =~ ^[Yy] ]]
    fi
}

# Print section header
section() {
    echo ""
    echo -e "${BOLD}$1${NC}"
}

# Print success
ok() {
    echo -e "  ${GREEN}✓${NC} $1"
}

# Print warning
warn() {
    echo -e "  ${YELLOW}⚠${NC} $1"
}

# Print info
info() {
    echo -e "  $1"
}

# Count items
count_items() {
    local dir="$1"
    ls -1 "$dir" 2>/dev/null | wc -l | tr -d ' '
}

# Show what will be installed
show_plan() {
    local agent_count=$(count_items "$SCRIPT_DIR/agents")
    local skill_count=$(count_items "$SCRIPT_DIR/skills")

    echo ""
    echo -e "${BOLD}toru-claude-agents${NC} - AI team for Claude Code"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo -e "${BOLD}Installation target:${NC} $CLAUDE_DIR"
    echo -e "${BOLD}Mode:${NC} $INSTALL_MODE"
    echo ""
    echo -e "${BOLD}What will be installed:${NC}"
    echo ""
    echo "  AGENTS ($agent_count):"
    for agent in "$SCRIPT_DIR/agents"/*.md; do
        [ -e "$agent" ] && echo "    - $(basename "$agent" .md)"
    done
    echo ""
    echo "  SKILLS ($skill_count):"
    for skill in "$SCRIPT_DIR/skills"/*/; do
        [ -d "$skill" ] && echo "    - $(basename "$skill")"
    done
    echo ""
    echo "  DOCS:"
    echo "    - Claude Code documentation"
    echo ""
    echo "  CONFIG:"
    echo "    - CLAUDE.md (git commit instructions)"
    echo "    - settings.json (session hooks)"

    if [ "$MINIMAL" = false ]; then
        echo ""
        echo -e "${BOLD}Optional dependencies (will ask):${NC}"
        echo "    - megg (npm package for AI memory)"
        echo "    - megg MCP server configuration"
    fi

    echo ""

    # Check what already exists
    if [ -d "$CLAUDE_DIR" ]; then
        echo -e "${BOLD}Existing files:${NC}"
        if [ -d "$CLAUDE_DIR/agents" ]; then
            local existing_agents=$(count_items "$CLAUDE_DIR/agents")
            echo "    - $existing_agents agents in $CLAUDE_DIR/agents/"
        fi
        if [ -d "$CLAUDE_DIR/skills" ]; then
            local existing_skills=$(count_items "$CLAUDE_DIR/skills")
            echo "    - $existing_skills skills in $CLAUDE_DIR/skills/"
        fi
        if [ -f "$CLAUDE_DIR/CLAUDE.md" ]; then
            echo "    - CLAUDE.md exists"
        fi
        if [ -f "$CLAUDE_DIR/settings.json" ]; then
            echo "    - settings.json exists"
        fi
        echo ""
        echo "  A full backup will be created at:"
        echo "    $BACKUP_DIR"
        echo ""
    fi
}

# Create full backup of existing installation
create_backup() {
    if [ ! -d "$CLAUDE_DIR" ]; then
        return 0
    fi

    section "Creating backup..."

    if [ "$DRY_RUN" = true ]; then
        info "Would create backup at: $BACKUP_DIR"
        return 0
    fi

    mkdir -p "$BACKUP_DIR"

    # Backup everything that exists
    for item in agents skills docs scripts CLAUDE.md settings.json; do
        if [ -e "$CLAUDE_DIR/$item" ]; then
            cp -RL "$CLAUDE_DIR/$item" "$BACKUP_DIR/$item" 2>/dev/null || true
            ok "Backed up $item"
        fi
    done

    # Save backup metadata
    cat > "$BACKUP_DIR/.backup-info" << EOF
backup_date=$(date -Iseconds)
backup_source=$CLAUDE_DIR
installer_version=$VERSION
EOF

    ok "Backup complete: $BACKUP_DIR"
}

# Symlink individual files in a directory
symlink_contents() {
    local src_dir="$1"
    local dst_dir="$2"
    local name="$3"

    if [ "$DRY_RUN" = true ]; then
        info "Would link $name from $src_dir to $dst_dir"
        return 0
    fi

    mkdir -p "$dst_dir"

    for item in "$src_dir"/*; do
        if [ -e "$item" ]; then
            local basename=$(basename "$item")
            local dst_path="$dst_dir/$basename"

            # Remove existing (backup already made)
            rm -rf "$dst_path" 2>/dev/null || true
            ln -s "$item" "$dst_path"
        fi
    done
    ok "Linked $name"
}

# Symlink a directory
symlink_dir() {
    local src="$1"
    local dst="$2"
    local name="$3"

    if [ "$DRY_RUN" = true ]; then
        info "Would link $name: $src -> $dst"
        return 0
    fi

    rm -rf "$dst" 2>/dev/null || true
    ln -s "$src" "$dst"
    ok "Linked $name"
}

# Copy config file
copy_config() {
    local src="$1"
    local dst="$2"
    local name="$3"

    if [ "$DRY_RUN" = true ]; then
        info "Would copy $name to $dst"
        return 0
    fi

    if [ -f "$dst" ] && [ ! -L "$dst" ]; then
        # Check if different
        if diff -q "$src" "$dst" > /dev/null 2>&1; then
            ok "$name already matches"
            return 0
        fi
    fi

    rm -f "$dst" 2>/dev/null || true
    cp "$src" "$dst"
    ok "Installed $name"
}

# Install core components
install_core() {
    section "Installing core components..."

    if [ "$DRY_RUN" = true ]; then
        info "Would create $CLAUDE_DIR"
    else
        mkdir -p "$CLAUDE_DIR"
    fi

    symlink_contents "$SCRIPT_DIR/agents" "$CLAUDE_DIR/agents" "agents"
    symlink_contents "$SCRIPT_DIR/skills" "$CLAUDE_DIR/skills" "skills"
    symlink_dir "$SCRIPT_DIR/docs" "$CLAUDE_DIR/docs" "docs"
    symlink_dir "$SCRIPT_DIR/scripts" "$CLAUDE_DIR/scripts" "scripts"
}

# Install config files
install_config() {
    section "Installing configuration..."

    copy_config "$SCRIPT_DIR/config/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md" "CLAUDE.md"

    if [ -f "$CLAUDE_DIR/settings.json" ] && [ ! -L "$CLAUDE_DIR/settings.json" ]; then
        warn "Existing settings.json found - not overwriting"
        info "Our hooks are in: $SCRIPT_DIR/config/settings.json"
        info "Merge manually if you want megg context loading and git push protection"
    else
        copy_config "$SCRIPT_DIR/config/settings.json" "$CLAUDE_DIR/settings.json" "settings.json"
    fi
}

# Install dependencies (optional)
install_deps() {
    if [ "$MINIMAL" = true ]; then
        return 0
    fi

    section "Dependencies..."

    # Check megg
    if command -v megg &> /dev/null || npm list -g megg &> /dev/null 2>&1; then
        ok "megg already installed"
    else
        echo ""
        echo "  megg is a memory system that gives Claude persistent knowledge."
        echo "  Required for: /dev-cycle, /megg-learn, /megg-state skills"
        echo ""
        if ask "  Install megg globally? (npm install -g megg)"; then
            if [ "$DRY_RUN" = true ]; then
                info "Would run: npm install -g megg"
            else
                npm install -g megg
                ok "megg installed"
            fi
        else
            warn "Skipped megg - some skills won't work without it"
        fi
    fi

    # Check jq
    if command -v jq &> /dev/null; then
        ok "jq already installed"
    else
        warn "jq not installed (needed for git push protection hook)"
        info "Install with: brew install jq"
    fi
}

# Configure MCP (optional)
configure_mcp() {
    if [ "$MINIMAL" = true ]; then
        return 0
    fi

    section "MCP Server..."

    if ! command -v claude &> /dev/null; then
        warn "claude CLI not found - skipping MCP configuration"
        info "Run this after installing Claude Code:"
        info "  claude mcp add --transport stdio --scope user megg -- npx megg mcp"
        return 0
    fi

    if claude mcp list 2>/dev/null | grep -q "^megg:"; then
        ok "megg MCP server already configured"
    else
        echo ""
        echo "  The megg MCP server lets Claude access memory tools."
        echo "  Required for: mcp__megg__context, mcp__megg__learn, etc."
        echo ""
        if ask "  Configure megg MCP server?"; then
            if [ "$DRY_RUN" = true ]; then
                info "Would run: claude mcp add --transport stdio --scope user megg -- npx megg mcp"
            else
                claude mcp add --transport stdio --scope user megg -- npx megg mcp
                ok "megg MCP server configured"
            fi
        else
            warn "Skipped MCP - megg-dependent skills won't work"
        fi
    fi
}

# Show completion message
show_complete() {
    local agent_count=$(count_items "$SCRIPT_DIR/agents")
    local skill_count=$(count_items "$SCRIPT_DIR/skills")

    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if [ "$DRY_RUN" = true ]; then
        echo -e "${BOLD}Dry run complete${NC} - no changes made"
        echo ""
        echo "Run without --dry-run to install."
    else
        echo -e "${BOLD}Installation complete!${NC}"
        echo ""
        echo "Installed to: $CLAUDE_DIR"
        echo "  - $agent_count agents"
        echo "  - $skill_count skills"
        echo "  - Documentation and hooks"
        echo ""
        echo "Backup saved to:"
        echo "  $BACKUP_DIR"
        echo ""
        echo "To uninstall or restore previous state:"
        echo "  ./uninstall.sh"

        if [ "$INSTALL_MODE" = "local" ]; then
            echo ""
            echo -e "${YELLOW}Note:${NC} Local install only affects this directory."
            echo "Claude Code will use ./.claude/ when running here."
        fi
    fi
    echo ""
}

# Main
main() {
    show_plan

    if [ "$DRY_RUN" = true ]; then
        echo -e "${YELLOW}DRY RUN MODE${NC} - No changes will be made"
        echo ""
    fi

    if [ "$YES_TO_ALL" = false ] && [ "$DRY_RUN" = false ]; then
        if ! ask "Proceed with installation?" "y"; then
            echo "Installation cancelled."
            exit 0
        fi
    fi

    create_backup
    install_core
    install_config
    install_deps
    configure_mcp
    show_complete
}

main
