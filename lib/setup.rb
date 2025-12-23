# frozen_string_literal: true

require 'fileutils'

# This class is responsible for managing the initial setup and configuration
# of the Argos-GitBar application. It handles loading settings, ensuring necessary
# configurations are present, and preparing the application environment.
class Setup
  # XDG Base Directory for Linux
  CONFIG_DIR = File.expand_path('~/.config/argos-gitbar')

  # check whether GH is installed (Linux-compatible)
  def self.gh_path
    # which returns "whatever not found" if whatever is not installed.
    gh_cli_path = `which gh`.strip

    # In case "which" does not work, we test common paths for gh on both macOS and Linux
    if gh_cli_path.empty? || gh_cli_path.match?(/not found/)
      # macOS paths (Homebrew)
      if File.exist?('/opt/homebrew/bin/gh')
        gh_cli_path = '/opt/homebrew/bin/gh'
      elsif File.exist?('/usr/local/bin/gh')
        gh_cli_path = '/usr/local/bin/gh'
      # Linux paths
      elsif File.exist?('/usr/bin/gh')
        gh_cli_path = '/usr/bin/gh'
      end
    end

    # If gh_cli_path is still empty, provide helpful installation instructions
    if gh_cli_path.empty? || gh_cli_path.match?(/not found/)
      raise_gh_not_found_error
    end

    gh_cli_path
  end

  def self.raise_gh_not_found_error
    error_msg = "GitHub CLI (gh) not found. Please install it:\n" \
                "  Ubuntu/Debian: sudo apt install gh\n" \
                "  Fedora: sudo dnf install gh\n" \
                "  Arch: sudo pacman -S github-cli\n" \
                "  macOS: brew install gh"
    raise error_msg
  end

  def self.fetch_username
    whoami = `#{GH_PATH} config get user -h github.com`
    whoami.strip
  end

  def self.load_settings
    # Ensure config directory exists
    FileUtils.mkdir_p(CONFIG_DIR) unless Dir.exist?(CONFIG_DIR)

    # Loading repositories list from Linux config directory
    settings_path = File.join(CONFIG_DIR, 'settings.json')

    # If settings don't exist, copy example from project
    unless File.exist?(settings_path)
      example_path = File.join(File.dirname(__dir__), 'config', 'settings.json.example')
      if File.exist?(example_path)
        FileUtils.cp(example_path, settings_path)
        puts "⚙️  Created default settings at #{settings_path}"
        puts "⚙️  Please edit this file to add your repositories"
      else
        # Create minimal default settings
        File.write(settings_path, JSON.pretty_generate({ 'repositories' => [] }))
        puts "⚙️  Created empty settings at #{settings_path}"
      end
    end

    JSON.parse(File.read(settings_path))
  end

  def self.load_full_view_array
    # Ensure config directory exists
    FileUtils.mkdir_p(CONFIG_DIR) unless Dir.exist?(CONFIG_DIR)

    # Loading the last persisted view in case the connection is lost.
    full_view_path = File.join(CONFIG_DIR, 'view.json')
    File.write(full_view_path, [].to_json) unless File.exist?(full_view_path)
    JSON.parse(File.read(full_view_path))
  end

  def self.check_connection
    # Checking connection - sending only one packet
    ping_to_gh = `ping -c 1 github.com`
    if ping_to_gh.empty? # No connection
      puts '⚠️ No connection to GitHub' # Will be displayed as plugin header
      false
    else # If it is not empty, then the connection is successfull
      true
    end
  end
end
