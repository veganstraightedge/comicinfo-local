require 'uri'
require_relative 'key'
require_relative 'search_key'

module ComicInfo
  class Local
    # A Grand Comics Database API URL that comicinfo-grand_comics_database asks for, and where its response is saved
    #
    # Only the end of its path is read, so it's the same with any base URL.
    class GrandComicsDatabaseURL
      PROVIDER = 'grand_comics_database'.freeze

      def initialize url
        @uri = URI.parse url
      end

      # Where the response is saved, or nil when it isn't one comicinfo-local keeps
      #
      # - issue/911609/ is one issue
      # - series/name/Saga/issue/1/year/2012/ is a search for issues
      def key
        return search_key if search?

        resource, id = segments.last(2)
        return unless resource == 'issue' && id&.match?(/\A\d+\z/)

        Key.new(provider: PROVIDER, resource: 'issue', id:)
      end

      private

      attr_reader :uri

      # Whether the path ends series/name/<name>/issue/<number>/year/<year>
      def search?
        last_seven = segments.last(7)

        last_seven.length == 7 && last_seven.values_at(0, 1, 3, 5) == %w[series name issue year]
      end

      def search_key
        _, _, name, _, number, _, year = segments.last(7)
        parameters = { name: URI.decode_uri_component(name), number: URI.decode_uri_component(number), year: }

        SearchKey.new(provider: PROVIDER, resource: 'issue', parameters:)
      end

      def segments = uri.path.split('/').reject(&:empty?)
    end
  end
end
