require 'fileutils'
require 'json'
require 'time'
require_relative 'response'

module ComicInfo
  class Local
    # The API responses saved under root, one JSON file each, in raw/<key path>.json
    class Store
      def initialize root:
        @root = root
      end

      # The response saved at key, or nil when there isn't one
      def read key:
        path = path_for key
        return unless File.exist? path

        saved      = JSON.parse File.read(path), symbolize_names: true
        fetched_at = Time.iso8601 saved[:fetched_at]

        Response.new body: saved[:body], fetched_at:, url: saved[:url]
      end

      # The ID of each response saved for the provider's resource, sorted. Searches aren't included.
      def ids provider:, resource:
        pattern = File.join root, 'raw', provider, resource, '*.json'

        Dir.glob(pattern).map { File.basename it, '.json' }.sort
      end

      # Saves response at key, replacing what was saved before
      def write key:, response:
        path       = path_for key
        fetched_at = response.fetched_at.utc.iso8601
        saved      = { body: response.body, fetched_at:, url: response.url }

        FileUtils.mkdir_p File.dirname(path)
        File.write path, "#{JSON.pretty_generate saved}\n"
      end

      private

      attr_reader :root

      def path_for(key) = File.join root, 'raw', "#{key.path}.json"
    end
  end
end
