require_relative 'comic_vine_url'
require_relative 'grand_comics_database_url'
require_relative 'metron_url'
require_relative 'response'

module ComicInfo
  class Local
    # Saves what one provider's API answers, for an adapter gem to hand each response to as it's fetched:
    #
    #   recorder = ComicInfo::Local::Recorder.new provider: 'metron', store: store
    #   metron   = ComicInfo::Metron.new token:, user_agent:, recorder:
    #
    # ComicInfo::Local#recorder makes one saving under its root.
    class Recorder
      def initialize provider:, store:
        raise ArgumentError, "Unknown provider: #{provider}" unless PROVIDERS.include? provider

        @provider = provider
        @store    = store
      end

      # Saves body, the parsed response from url, unless url isn't one comicinfo-local keeps
      def record url:, body:
        key = key_for url
        return unless key

        response = Response.new(body:, fetched_at: Time.now.utc, url:)

        store.write(key:, response:)
      end

      private

      attr_reader :provider, :store

      def key_for url
        case provider
        when 'comic_vine'            then ComicVineURL.new(url).key
        when 'grand_comics_database' then GrandComicsDatabaseURL.new(url).key
        when 'metron'                then MetronURL.new(url).key
        end
      end
    end
  end
end
