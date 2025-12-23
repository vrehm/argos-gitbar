# Argos GitBar

GitHub Pull Request and Branch Monitor for Linux GNOME Shell

Port of [gitbar](https://github.com/paultursuru/gitbar) from macOS to Linux using [Argos](https://github.com/p-e-w/argos).

## Features

- **Multi-Repository Monitoring**: Track multiple GitHub repositories simultaneously
- **PR Categorization**: View PRs by category:
  - 👀 Review Requested - PRs waiting for your review
  - 👍 Already Reviewed - PRs you've reviewed
  - 🤓 Owned PRs - Your open pull requests
- **Real-time CI/CD Status**: See status checks with timestamps
- **Branch Management**: Track branches without PRs
- **Offline Mode**: Cached data for when you're disconnected
- **French Timestamps**: Relative times in French ("il y a X minutes")
- **Color-Coded Status**: Visual indicators (✅ ❌ ⚠️) for quick scanning
- **Merge Conflict Detection**: Know which PRs can't be merged
- **Terminal Access**: One-click to open repositories in terminal

## Screenshots

_Coming soon_

## Requirements

- Ubuntu 24.04 LTS (or GNOME Shell 46+)
- Ruby 2.7 or later
- GitHub CLI (`gh`)
- Argos GNOME Shell Extension

## Quick Start

```bash
# Clone the repository
git clone https://github.com/vrehm/argos-gitbar.git
cd argos-gitbar

# Run installation script
./scripts/install.sh

# Edit configuration to add your repositories
nano ~/.config/argos-gitbar/settings.json
```

The plugin should appear in your GNOME panel within 1 minute.

## Detailed Installation

### Prerequisites

#### 1. Install Ruby

```bash
sudo apt update
sudo apt install ruby-full ruby-dev build-essential
ruby --version  # Should be 2.7 or later
```

#### 2. Install GitHub CLI

```bash
sudo apt install gh
gh auth login  # Follow prompts to authenticate
```

#### 3. Install Argos Extension

**Method A - GNOME Extensions Website (Recommended)**:
1. Install browser integration:
   ```bash
   sudo apt install gnome-browser-connector
   ```
2. Visit [Argos on extensions.gnome.org](https://extensions.gnome.org/extension/1176/argos/)
3. Toggle the "Install" switch

**Method B - Manual Installation**:
```bash
git clone https://github.com/p-e-w/argos.git
cd argos
cp -r argos@pew.worldwidemann.com ~/.local/share/gnome-shell/extensions/
# Restart GNOME Shell (Alt+F2, type 'r', Enter on X11; logout on Wayland)
gnome-extensions enable argos@pew.worldwidemann.com
```

### Install Argos GitBar

```bash
# Clone repository
git clone https://github.com/vrehm/argos-gitbar.git
cd argos-gitbar

# Run automated installer
./scripts/install.sh
```

The installer will:
- Check all prerequisites
- Install Ruby dependencies via bundler
- Create configuration directory (`~/.config/argos-gitbar/`)
- Copy default settings
- Symlink plugin to Argos directory

## Configuration

### Settings File

Location: `~/.config/argos-gitbar/settings.json`

Example:
```json
{
  "repositories": [
    {
      "name": "facebook/react",
      "local_path": "/home/user/code/react"
    },
    {
      "name": "torvalds/linux",
      "local_path": "/home/user/code/linux"
    }
  ]
}
```

**Fields**:
- `name`: GitHub repository in `owner/repo` format
- `local_path`: Absolute path to local repository clone (optional, for terminal access)

### Panel Position

The plugin filename determines its position:
- `gitbar.1c.1m+.rb` - **Center panel** (default)
- `gitbar.0l.1m+.rb` - Left panel
- `gitbar.2r.1m+.rb` - Right panel

To change position, rename the symlink in `~/.config/argos/`

### Refresh Interval

The `1m` in the filename means refresh every 1 minute. The `+` means also refresh when you open the menu.

To change:
- `10s+` - Every 10 seconds + menu open
- `5m+` - Every 5 minutes + menu open
- `..` - Manual refresh only

## Usage

### Panel Display

The panel button shows:
- Main status icon (😊 all good, 🔴 issues)
- PR summary: `✅1 ❌0 👀2` (ready to merge, changes requested, awaiting review)
- First repository name

### Dropdown Menu

Click the panel button to see:
- **Repository Status**: CI/CD status with timestamps
- **PRs by Category**:
  - Review requested (👀)
  - Already reviewed (👍)
  - Your PRs (🤓)
- **Branch List**: Branches without PRs
- **Terminal Access**: Click to open repo in terminal

### Actions

- **Click PR title**: Opens PR in browser
- **Click branch name**: Opens branch on GitHub
- **Open in terminal**: Launches gnome-terminal in repository directory

## Troubleshooting

### Plugin doesn't appear

1. Check Argos is enabled:
   ```bash
   gnome-extensions list | grep argos
   ```

2. Check plugin permissions:
   ```bash
   ls -l ~/.config/argos/gitbar.1c.1m+.rb
   ```
   Should be executable (symlink to the main script).

3. View GNOME Shell logs:
   ```bash
   journalctl -f | grep argos
   ```

### No data displayed

1. Check GitHub CLI authentication:
   ```bash
   gh auth status
   ```

2. Verify repositories in settings:
   ```bash
   cat ~/.config/argos-gitbar/settings.json
   ```

3. Test plugin manually:
   ```bash
   ~/.config/argos/gitbar.1c.1m+.rb
   ```
   Should output Argos-formatted menu.

### Restart Argos

```bash
gnome-extensions disable argos@pew.worldwidemann.com
gnome-extensions enable argos@pew.worldwidemann.com
```

## Differences from macOS GitBar

| Aspect | macOS GitBar | Linux Argos-GitBar |
|--------|--------------|-------------------|
| Extension | xbar | Argos |
| Terminal | Terminal.app | gnome-terminal |
| Config Location | `~/.gitbar/` | `~/.config/argos-gitbar/` |
| Panel Position | Menu bar (right) | Configurable (center default) |
| Refresh Modifier | `.1m.` | `.1m+.` (with menu-open refresh) |

**Feature Parity**: All features from macOS GitBar are supported.

## Development

### Project Structure

```
argos-gitbar/
├── gitbar.1c.1m+.rb           # Main Argos plugin entry point
├── lib/
│   ├── models/                 # Data models (Repository, PullRequest, etc.)
│   ├── controllers/            # Business logic
│   ├── services/               # GitHub CLI service
│   ├── views/                  # Argos output generation
│   └── helpers/                # Formatting utilities
├── config/
│   └── settings.json.example   # Example configuration
├── scripts/
│   └── install.sh              # Installation automation
└── docs/                       # Documentation
```

### Running Tests

```bash
bundle exec rspec
```

### Manual Testing

```bash
# Run plugin directly
./gitbar.1c.1m+.rb

# With menu-open simulation
ARGOS_MENU_OPEN=true ./gitbar.1c.1m+.rb
```

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

Same license as original [gitbar](https://github.com/paultursuru/gitbar).

## Credits

- **Original GitBar**: [paultursuru/gitbar](https://github.com/paultursuru/gitbar) by Paul Tursuru
- **Argos Extension**: [p-e-w/argos](https://github.com/p-e-w/argos) by Philipp Emanuel Weidmann
- **Linux Port**: Vincent Rehm

## Links

- **GitHub**: [vrehm/argos-gitbar](https://github.com/vrehm/argos-gitbar)
- **Original GitBar**: [paultursuru/gitbar](https://github.com/paultursuru/gitbar)
- **Argos**: [p-e-w/argos](https://github.com/p-e-w/argos)
- **Argos on extensions.gnome.org**: [Extension 1176](https://extensions.gnome.org/extension/1176/argos/)

---

Made with ❤️ for the Linux community
