#!/usr/bin/env ruby
# frozen_string_literal: true

# <xbar.title>Argos GitBar - GitHub Pull Requests</xbar.title>
# <xbar.version>v1.0</xbar.version>
# <xbar.author>Vincent Rehm (based on gitbar by Paul Tursuru)</xbar.author>
# <xbar.author.github>vrehm</xbar.author.github>
# <xbar.desc>GitHub PR and branch monitor for Linux GNOME Shell via Argos</xbar.desc>
# <xbar.dependencies>ruby,gh,argos</xbar.dependencies>

# Argos GitBar - Linux port of gitbar for GNOME Shell
# This file is executed every 1 minute (.1m.) and when menu is opened (+)
# Filename format: NAME.POSITION.INTERVAL[+].EXTENSION
#   - gitbar: Plugin name
#   - 1c: Position center panel (alternatives: 0l=left, 2r=right)
#   - 1m: Refresh every 1 minute
#   - +: Re-run when menu is opened (for expensive GitHub API calls)
#   - .rb: Ruby extension

require 'json'

# Get the script's directory to properly load dependencies
SCRIPT_DIR = File.dirname(File.expand_path(__FILE__))

require_relative 'lib/setup.rb'
require_relative 'lib/views/argos_view.rb'
require_relative 'lib/controllers/repositories_controller.rb'

# Setup
IS_CONNECTED = Setup.check_connection
GH_PATH = Setup.gh_path
# gh is then used to get Username, Current Status of each repo and Pull Requests
USERNAME = Setup.fetch_username
SETTINGS = Setup.load_settings
# Loading a backup view in case connection is down
FULL_VIEW_ARRAY = Setup.load_full_view_array

# Argos environment variables
# ARGOS_MENU_OPEN is set to "true" when the menu is opened
menu_opened = ENV['ARGOS_MENU_OPEN'] == 'true'

if IS_CONNECTED && menu_opened
  # Only fetch fresh data when menu is opened (expensive GitHub API calls)
  # Loading repositories data
  repositories_controller = RepositoriesController.new(
    repositories_data: SETTINGS['repositories'],
    gh_path: GH_PATH,
    username: USERNAME
  )
  repositories = repositories_controller.fetch_repositories # will fetch repos using `gh`

  # Displaying the menu and repositories, full_view_array is preloaded from the json file.
  # If we have some data, the array will be refreshed
  view = ArgosView.new(repositories: repositories, full_view_array: [])
  view.prepare_full_view # Will update full_view_array
  repositories_controller.persists_view(view: view) # Will update view.json with what's in full_view_array
elsif IS_CONNECTED
  # When menu is closed, just display the cached view
  # This avoids making GitHub API calls every minute
  view = ArgosView.new(repositories: [], full_view_array: FULL_VIEW_ARRAY)
else
  # In case connection is lost, we need to display something instead of a timeout error (breaking the plugin).
  view = ArgosView.new(repositories: [], full_view_array: FULL_VIEW_ARRAY, offline: true)
end

view.display # Will display whatever is in full_view_array
