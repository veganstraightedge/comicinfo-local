require 'comicinfo'
require 'comicinfo/metron'
require_relative 'local/errors'
require_relative 'local/key'
require_relative 'local/metron_url'
require_relative 'local/recorder'
require_relative 'local/search_key'
require_relative 'local/store'
require_relative 'local/version'

module ComicInfo
  # Looks up comic details saved on disk from Metron, Comic Vine and the Grand Comics Database
  class Local
    # The folder in the data directory that's the root when none is given
    FOLDER = 'comicinfo-local'.freeze

    # The providers whose responses are saved, by the names of their folders
    PROVIDERS = %w[metron].freeze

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

    # Everything saved about the match's issue, as a ComicInfo::Issue, read as its provider's gem reads it
    def issue match
      provider, id = provider_and_id match.id

      key   = Key.new(provider:, resource: 'issue', id:)
      saved = store.read(key:)
      raise NotSavedError, match.id unless saved

      found_issue provider:, body: saved.body
    end

    private

    attr_reader :store

    # The provider and its own ID in a comicinfo-local ID, such as metron-31660
    def provider_and_id local_id
      provider, id = local_id.to_s.split '-', 2
      raise InvalidIssueIDError, local_id unless PROVIDERS.include?(provider) && id&.match?(/\A\d+\z/)

      [provider, id]
    end

    # The issue in a provider's saved response
    def found_issue provider:, body:
      case provider
      when 'metron' then Metron::FoundIssue.new(issue: body).to_issue
      end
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
