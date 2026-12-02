require 'uri'
require_relative 'key'
require_relative 'search_key'

module ComicInfo
  class Local
    # A Metron API URL that comicinfo-metron asks for, and where its response is saved
    #
    # Only the end of its path is read, so it's the same with any base URL.
    class MetronURL
      PROVIDER = 'metron'.freeze

      def initialize url
        @uri = URI.parse url
      end

      # Where the response is saved, or nil when it isn't one comicinfo-local keeps
      #
      # - issue/31660/ is one issue
      # - issue/?number=1&series_name=Saga is a search for issues
      def key
        resource, id = segments.last(2)

        return Key.new(provider: PROVIDER, resource:, id:) if resource == 'issue' && id&.match?(/\A\d+\z/)
        return unless segments.last == 'issue'

        SearchKey.new(provider: PROVIDER, resource: 'issue', parameters:)
      end

      private

      attr_reader :uri

      def segments = uri.path.split('/').reject(&:empty?)

      def parameters = URI.decode_www_form(uri.query.to_s).to_h { |name, value| [name.to_sym, value] }
    end
  end
end
