require 'digest'
require 'uri'

module ComicInfo
  class Local
    # The longest name a search's file gets before it's named by a digest instead.
    # Most file systems allow 255 bytes, and ".json" needs 5 of them.
    LONGEST_SEARCH_NAME = 200

    # Where one provider's answer to one search or list, such as Metron's issues numbered 1 in Saga, is saved
    SearchKey = Data.define :provider, :resource, :parameters do
      # The saved file's path under raw/, without its extension, such as
      # "metron/issue/search/number=1&series_name=Saga"
      def path = "#{provider}/#{resource}/search/#{name}"

      private

      # The parameters sorted and escaped, or their digest when that's too long for a file name
      def name
        readable = URI.encode_www_form parameters.sort
        return readable if readable.bytesize <= LONGEST_SEARCH_NAME

        Digest::SHA256.hexdigest readable
      end
    end
  end
end
