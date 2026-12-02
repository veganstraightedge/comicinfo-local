require 'fileutils'
require 'comicinfo'
require 'comicinfo/comic_vine'
require 'comicinfo/grand_comics_database'
require 'comicinfo/metron'
require_relative 'local/comic_vine_url'
require_relative 'local/errors'
require_relative 'local/grand_comics_database_url'
require_relative 'local/linked_issues'
require_relative 'local/key'
require_relative 'local/metron_url'
require_relative 'local/record'
require_relative 'local/recorder'
require_relative 'local/saved_issue'
require_relative 'local/search_key'
require_relative 'local/store'
require_relative 'local/version'

module ComicInfo
  # Looks up comic details saved on disk from Metron, Comic Vine and the Grand Comics Database
  class Local
    # The folder in the data directory that's the root when none is given
    FOLDER = 'comicinfo-local'.freeze

    # The providers whose responses are saved, by the names of their folders
    PROVIDERS = %w[metron comic_vine grand_comics_database].freeze

    attr_reader :root

    # - root: the folder responses are saved in. Without one, it's COMICINFO_LOCAL_ROOT, or else
    #   comicinfo-local in XDG_DATA_HOME, or else in ~/.local/share
    # - environment: where those variables are read from
    def initialize root: nil, environment: ENV
      @root  = root || present(environment['COMICINFO_LOCAL_ROOT']) || File.join(data_home(environment), FOLDER)
      @store = Store.new(root: @root)
    end

    # Saves what provider answers under the root, for its adapter gem's recorder: argument
    #
    #   metron = ComicInfo::Metron.new token:, user_agent:, recorder: local.recorder('metron')
    def recorder(provider) = Recorder.new(provider:, store:)

    def name     = 'comicinfo-local'
    def home_url = 'https://github.com/veganstraightedge/comicinfo-local'

    # What the issue still needs before it can be searched for, or nil
    def missing_details issue
      return if present(issue.series) && present(issue.number)

      'comicinfo-local needs a Series and a Number to search for.'
    end

    # Each saved issue with the issue's number in a series whose name contains its series, best first.
    #
    # Case is ignored in series names, and leading zeros in numbers, so "saga" #001 finds Saga #1.
    # Issues Metron links to other providers' saved issues are one match, with Metron's ID.
    def matches issue
      series = issue.series.strip.downcase
      number = normalized_number issue.number

      found = linked_issues.select do |linked|
        linked.saved_issues.any? do |saved|
          saved.issue.series.downcase.include?(series) && normalized_number(saved.issue.number) == number
        end
      end

      issue.rank found.map(&:match)
    end

    # Everything saved about the match's issue, as a ComicInfo::Issue: what its preferred provider
    # said, with blanks filled from the issues it's linked to, each read as its provider's gem reads it.
    # Metron is preferred, then Comic Vine, then the GCD.
    def issue match
      provider_and_id match.id # raises InvalidIssueIDError for an ID that isn't comicinfo-local's

      linked = linked_issues.find { it.include? match.id }
      raise NotSavedError, match.id unless linked

      linked.issue
    end

    # The saved issue whose page on its provider's site is url, merged as #issue merges it, or nil when
    # no saved issue has that page. A trailing slash is ignored.
    def issue_at url
      page   = url.to_s.strip.delete_suffix '/'
      linked = linked_issues.find do |candidate|
        candidate.web_links.any? { it.delete_suffix('/') == page }
      end

      linked&.issue
    end

    # Writes each saved issue's merged record under series/, as YAML, JSON and Markdown, such as
    # series/saga-2012/001.yml, and returns their paths under the root.
    #
    # series/ is made again from raw/ each time: what was in it before is removed first.
    def write_records
      series = File.join root, 'series'
      FileUtils.rm_rf series

      linked_issues.flat_map do |linked|
        record = Record.new(linked_issues: linked)

        [
          write_file(path: "#{record.path}.yml", text: record.to_yaml),
          write_file(path: "#{record.path}.json", text: record.to_json),
          write_file(path: "#{record.path}.md", text: record.to_markdown)
        ]
      end
    end

    private

    attr_reader :store

    # Writes text to path under the root, making its folder, and returns path
    def write_file path:, text:
      full_path = File.join root, path

      FileUtils.mkdir_p File.dirname(full_path)
      File.write full_path, text

      path
    end

    # Every saved issue, linked to the other providers' saved issues Metron says are the same one
    def linked_issues
      all       = saved_issues
      unclaimed = all.to_h { [it.local_id, it] }

      all.filter_map do |saved_issue|
        next unless unclaimed.key? saved_issue.local_id

        local_ids    = [saved_issue.local_id, *saved_issue.linked_ids]
        saved_issues = local_ids.filter_map { unclaimed.delete it }

        LinkedIssues.new(saved_issues:)
      end
    end

    # Every issue saved from every provider
    def saved_issues
      PROVIDERS.flat_map do |provider|
        store.ids(provider:, resource: 'issue').map do |id|
          SavedIssue.new(provider:, id:, store:)
        end
      end
    end

    # The number without leading zeros, so 001 and 1 are the same issue
    def normalized_number number
      number.to_s.strip.sub(/\A0+(?=\d)/, '')
    end

    # The provider and its own ID in a comicinfo-local ID, such as metron-31660
    def provider_and_id local_id
      provider, id = local_id.to_s.split '-', 2
      raise InvalidIssueIDError, local_id unless PROVIDERS.include?(provider) && id&.match?(/\A\d+\z/)

      [provider, id]
    end

    # The XDG data directory
    def data_home environment
      present(environment['XDG_DATA_HOME']) || File.join(Dir.home, '.local', 'share')
    end

    # The text, or nil when it's blank
    def present text
      text unless text.to_s.strip.empty?
    end
  end
end
