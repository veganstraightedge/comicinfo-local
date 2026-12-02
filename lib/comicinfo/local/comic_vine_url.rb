require 'uri'
require_relative 'key'
require_relative 'search_key'

module ComicInfo
  class Local
    # A Comic Vine API URL that comicinfo-comic_vine asks for, and where its response is saved
    #
    # Only the end of its path is read, so it's the same with any base URL.
    class ComicVineURL
      PROVIDER = 'comic_vine'.freeze

      # The parameters left out of a search's name: they don't change what's found, and an API key is a secret
      UNNAMED_PARAMETERS = %i[api_key field_list format].freeze

      def initialize url
        @uri = URI.parse url
      end

      # Where the response is saved, or nil when it isn't one comicinfo-local keeps
      #
      # - issue/4000-140529/ is one issue
      # - volume/4050-23437/ is one volume
      # - search/ and volumes/ find volumes
      # - issues/ finds issues
      def key
        resource, path_id = segments.last(2)

        issue_id  = id_after(prefix: '4000-', path_id:) if resource == 'issue'
        volume_id = id_after(prefix: '4050-', path_id:) if resource == 'volume'

        return Key.new(provider: PROVIDER, resource: 'issue', id: issue_id) if issue_id
        return Key.new(provider: PROVIDER, resource: 'volume', id: volume_id) if volume_id

        search_key
      end

      private

      attr_reader :uri

      # Where a search or list is saved, or nil for any other URL
      def search_key
        case segments.last
        when 'search', 'volumes' then SearchKey.new(provider: PROVIDER, resource: 'volume', parameters:)
        when 'issues'            then SearchKey.new(provider: PROVIDER, resource: 'issue', parameters:)
        end
      end

      # Comic Vine's ID in a path part, such as 140529 in 4000-140529, or nil
      def id_after prefix:, path_id:
        id = path_id.to_s.delete_prefix prefix

        id if path_id.to_s.start_with?(prefix) && id.match?(/\A\d+\z/)
      end

      def segments = uri.path.split('/').reject(&:empty?)

      def parameters
        all = URI.decode_www_form(uri.query.to_s).to_h { |name, value| [name.to_sym, value] }

        all.except(*UNNAMED_PARAMETERS)
      end
    end
  end
end
