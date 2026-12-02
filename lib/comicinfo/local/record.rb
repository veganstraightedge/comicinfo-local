require 'json'
require 'stringex'
require 'yaml'

module ComicInfo
  class Local
    # One issue's merged details, to be written beside the raw responses in YAML, JSON and Markdown.
    #
    # It's made from the issue's linked saved issues, so it can always be made again from raw/.
    class Record
      # ComicInfo::Issue#to_h keys left out: the raw text of fields it also has as lists, the comma
      # separated fields it also has as lists, and the pages, which no provider knows
      LEFT_OUT_FIELDS = %i[
        characters_raw_data
        genre
        genres_raw_data
        locations_raw_data
        pages
        story_arc
        story_arc_number
        story_arc_numbers_raw_data
        story_arcs_raw_data
        teams_raw_data
        web
      ].freeze

      # The values ComicInfo::Issue gives a field nobody filled. A page count nobody knows is 0.
      BLANK_VALUES = [nil, '', -1, 0, [], 'Unknown'].freeze

      def initialize linked_issues:
        @linked_issues = linked_issues
      end

      # The record, with symbol keys:
      #
      # - id: the preferred provider's comicinfo-local ID, such as metron-31660
      # - linked_ids: every linked issue's
      # - sources: each provider's ID, name and page, for the credit
      # - fields: each filled field's merged value, and what each provider said
      #
      # Its keys are in that order, so the written files read top down.
      def to_h
        {
          id:         linked_issues.saved_issues.first.local_id,
          linked_ids: linked_issues.saved_issues.map(&:local_id),
          sources:,
          fields:
        }
      end

      # The record as YAML, with string keys
      def to_yaml = YAML.dump(string_keyed)

      # The record as pretty JSON
      def to_json(*) = "#{JSON.pretty_generate to_h}\n"

      # The record as YAML front matter, then the issue's heading, title and summary, and the credit
      def to_markdown
        <<~MARKDOWN
          #{to_yaml.chomp}
          ---

          #{markdown_body}
        MARKDOWN
      end

      # Where the record is written under the root, without an extension, such as series/saga-2012/001:
      # the series named with the year it began, when a provider says, then the number
      def path = "series/#{series_folder}/#{number_file}"

      private

      attr_reader :linked_issues

      def issue = linked_issues.issue

      # The record with string keys, as JSON has them
      def string_keyed = JSON.parse(JSON.generate(to_h))

      def markdown_body
        heading  = linked_issues.match.heading
        title    = issue.title.strip
        summary  = issue.summary.strip
        headline = title.empty? ? heading : "#{heading}: #{title}"

        [
          "# #{headline}",
          (summary unless summary.empty?),
          "Details from #{credit_links}."
        ].compact.join "\n\n"
      end

      # Each provider's name, linked to the issue's page on its site, joined as a sentence
      def credit_links
        links = sources.map { |source| source[:url] ? "[#{source[:name]}](#{source[:url]})" : source[:name] }
        return links.first if links.one?

        "#{links[..-2].join ', '} and #{links.last}"
      end

      # Each provider's ID, name and the issue's page on its site
      def sources
        linked_issues.saved_issues.map do |saved|
          { id: saved.local_id, name: saved.provider_name, url: saved.issue.web_links.first }
        end
      end

      # Each field the merged issue has filled: its value, and the value from each provider that filled it
      def fields
        filled(issue.to_h).to_h do |field, value|
          [field, { value:, sources: sources_of(field) }]
        end
      end

      # What each provider said a field is, by provider, leaving out those that left it blank
      def sources_of field
        linked_issues.saved_issues.each_with_object({}) do |saved, said|
          value = saved.issue.to_h[field]
          said[saved.provider.to_sym] = value unless blank? value
        end
      end

      # The fields of an issue's hash that are filled and not left out
      def filled(fields) = fields.except(*LEFT_OUT_FIELDS).reject { |_, value| blank? value }

      def blank?(value) = BLANK_VALUES.include?(value.is_a?(String) ? value.strip : value)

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
