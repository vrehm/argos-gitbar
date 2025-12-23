require_relative '../models/repository.rb'
require 'fileutils'

# RepositoriesController
# Service controller to construct `Repository` objects from provided data.
class RepositoriesController
  # XDG Base Directory for Linux
  CONFIG_DIR = File.expand_path('~/.config/argos-gitbar')

  def initialize(repositories_data:, gh_path: nil, username: nil)
    @repositories_data = repositories_data || []
    @gh_path = gh_path
    @username = username
  end

  def fetch_repositories
    @repositories_data.map do |repository_data|
      Repository.new(repository_data: repository_data, gh_path: @gh_path, username: @username)
    end
  end

  # Storing the whole created view inside view.json, in case connection is lost
  def persists_view(view:)
    # Ensure config directory exists
    FileUtils.mkdir_p(CONFIG_DIR) unless Dir.exist?(CONFIG_DIR)

    # Write to Linux config directory
    path = File.join(CONFIG_DIR, 'view.json')
    File.write(path, view.full_view_array.to_json)
  end
end
