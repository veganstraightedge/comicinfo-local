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

    attr_reader :root

    # - root: the folder responses are saved in. Without one, it's COMICINFO_LOCAL_ROOT, or else
    #   comicinfo-local in XDG_DATA_HOME, or else in ~/.local/share
    # - environment: where those variables are read from
    def initialize root: nil, environment: ENV
      @root = root || present(environment['COMICINFO_LOCAL_ROOT']) || File.join(data_home(environment), FOLDER)
    end

    private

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
