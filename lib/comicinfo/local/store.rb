require 'json'
require 'time'
require_relative 'response'

module ComicInfo
  class Local
    # The API responses saved under root, one JSON file each, in raw/<provider>/<resource>/<id>.json
    class Store
      def initialize root:
        @root = root
      end

      # The response saved for the provider's resource with id, or nil when there isn't one
      def read provider:, resource:, id:
        path = path_for(provider:, resource:, id:)
        return unless File.exist? path

        saved      = JSON.parse File.read(path), symbolize_names: true
        fetched_at = Time.iso8601 saved[:fetched_at]

        Response.new body: saved[:body], fetched_at:, url: saved[:url]
      end

      private

      attr_reader :root

      def path_for provider:, resource:, id:
        File.join root, 'raw', provider, resource, "#{id}.json"
      end
    end
  end
end
