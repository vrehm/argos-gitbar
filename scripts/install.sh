#!/bin/bash
set -e

echo "=================================================="
echo "  Argos GitBar - Installation Script"
echo "  GitHub PR monitor for Linux GNOME Shell"
echo "=================================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo "Checking prerequisites..."

# Check Ruby
if ! command -v ruby &> /dev/null; then
    echo -e "${RED}✗ Ruby is not installed${NC}"
    echo "  Install with: sudo apt install ruby-full ruby-dev build-essential"
    exit 1
fi
echo -e "${GREEN}✓ Ruby found:${NC} $(ruby --version)"

# Check GitHub CLI
if ! command -v gh &> /dev/null; then
    echo -e "${RED}✗ GitHub CLI (gh) is not installed${NC}"
    echo "  Install with:"
    echo "    Ubuntu/Debian: sudo apt install gh"
    echo "    Fedora: sudo dnf install gh"
    echo "    Arch: sudo pacman -S github-cli"
    exit 1
fi
echo -e "${GREEN}✓ GitHub CLI found:${NC} $(gh --version | head -n 1)"

# Check GitHub authentication
if ! gh auth status &> /dev/null; then
    echo -e "${YELLOW}⚠ GitHub CLI not authenticated${NC}"
    echo "  Please run: gh auth login"
    read -p "Do you want to authenticate now? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        gh auth login
    else
        echo "Please authenticate later with: gh auth login"
    fi
else
    echo -e "${GREEN}✓ GitHub CLI authenticated${NC}"
fi

# Check Argos
if ! gnome-extensions list 2>/dev/null | grep -q "argos"; then
    echo -e "${YELLOW}⚠ Argos extension not found${NC}"
    echo "  Install from: https://extensions.gnome.org/extension/1176/argos/"
    echo "  Or run: sudo apt install gnome-browser-connector"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo -e "${GREEN}✓ Argos extension installed${NC}"
fi

echo ""
echo "Installing Ruby dependencies..."

# Check if bundler is installed
if ! command -v bundle &> /dev/null; then
    echo "Installing bundler..."
    gem install bundler --user-install
fi

# Install dependencies
cd "$(dirname "$0")/.."
bundle install --path vendor/bundle

echo ""
echo "Creating configuration directory..."

CONFIG_DIR="$HOME/.config/argos-gitbar"
ARGOS_DIR="$HOME/.config/argos"
mkdir -p "$CONFIG_DIR"
mkdir -p "$ARGOS_DIR"

# Copy default settings if not exist
if [ ! -f "$CONFIG_DIR/settings.json" ]; then
    echo "Creating default configuration..."
    if [ -f "config/settings.json.example" ]; then
        cp config/settings.json.example "$CONFIG_DIR/settings.json"
        echo -e "${GREEN}✓ Default settings created at:${NC} $CONFIG_DIR/settings.json"
    else
        echo '{"repositories":[]}' > "$CONFIG_DIR/settings.json"
        echo -e "${GREEN}✓ Empty settings created at:${NC} $CONFIG_DIR/settings.json"
    fi
    echo -e "${YELLOW}⚠ Please edit this file to add your repositories${NC}"
else
    echo -e "${GREEN}✓ Settings already exist at:${NC} $CONFIG_DIR/settings.json"
fi

# Install plugin to Argos
SCRIPT_PATH="$(pwd)/gitbar.1c.1m+.rb"
ARGOS_LINK="$ARGOS_DIR/gitbar.1c.1m+.rb"

echo ""
echo "Installing plugin to Argos..."

# Remove old link if exists
if [ -L "$ARGOS_LINK" ] || [ -f "$ARGOS_LINK" ]; then
    rm "$ARGOS_LINK"
fi

# Create symlink
ln -s "$SCRIPT_PATH" "$ARGOS_LINK"
echo -e "${GREEN}✓ Plugin installed:${NC} $ARGOS_LINK -> $SCRIPT_PATH"

# Ensure executable
chmod +x "$SCRIPT_PATH"

echo ""
echo "=================================================="
echo -e "${GREEN}Installation complete!${NC}"
echo "=================================================="
echo ""
echo "Next steps:"
echo "  1. Edit configuration: nano $CONFIG_DIR/settings.json"
echo "  2. Add your repositories (see example below)"
echo "  3. Plugin should appear in GNOME panel within 1 minute"
echo ""
echo "Example settings.json:"
echo '{'
echo '  "repositories": ['
echo '    {'
echo '      "name": "owner/repo",'
echo '      "local_path": "/home/user/code/repo"'
echo '    }'
echo '  ]'
echo '}'
echo ""
echo "Troubleshooting:"
echo "  - Test manually: $SCRIPT_PATH"
echo "  - View logs: journalctl -f | grep argos"
echo "  - Restart Argos: gnome-extensions disable argos@pew.worldwidemann.com && gnome-extensions enable argos@pew.worldwidemann.com"
echo ""
