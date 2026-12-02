require 'fileutils'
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

      # Saves response as the provider's resource with id, replacing what was saved before
      def write provider:, resource:, id:, response:
        path       = path_for(provider:, resource:, id:)
        fetched_at = response.fetched_at.utc.iso8601
        saved      = { body: response.body, fetched_at:, url: response.url }

        FileUtils.mkdir_p File.dirname(path)
        File.write path, "#{JSON.pretty_generate saved}\n"
      end

      private

      attr_reader :root

      def path_for provider:, resource:, id:
        File.join root, 'raw', provider, resource, "#{id}.json"
      end
    end
  end
end
