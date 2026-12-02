require 'stringex'

module ComicInfo
  class Local
    # One issue's merged details, to be written beside the raw responses in YAML, JSON and Markdown.
    #
    # It's made from the issue's linked saved issues, so it can always be made again from raw/.
    class Record
      def initialize linked_issues:
        @linked_issues = linked_issues
      end

      # Where the record is written under the root, without an extension, such as series/saga-2012/001:
      # the series named with the year it began, when a provider says, then the number
      def path = "series/#{series_folder}/#{number_file}"

      private

      attr_reader :linked_issues

      def issue = linked_issues.issue

      # The series name made safe for a folder, with the year it began, such as saga-2012
      def series_folder
        year = linked_issues.saved_issues.filter_map(&:series_start_year).first

        [issue.series.to_url, year].compact.join '-'
      end

      # The number zero-padded to three digits, such as 001, or else made safe for a file name
      def number_file
        number = issue.number.strip
        return number.rjust(3, '0') if number.match?(/\A\d+\z/)

        number.to_url
      end
    end
  end
end
