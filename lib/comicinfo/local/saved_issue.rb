module ComicInfo
  class Local
    # One issue a provider answered with, as saved: read into a ComicInfo::Issue as the provider's gem
    # reads it, and listed as a ComicInfo::Match
    class SavedIssue
      # Each provider's name, for the credit
      PROVIDER_NAMES = {
        'metron' => 'Metron'
      }.freeze

      attr_reader :id, :provider

      # - provider: whose answer it is, such as metron
      # - id: the provider's own ID for the issue
      # - body: the provider's response, parsed
      def initialize provider:, id:, body:
        @body     = body
        @id       = id
        @provider = provider
      end

      # The ID comicinfo-local's matches have, such as metron-31660
      def local_id = "#{provider}-#{id}"

      # Everything the provider said about the issue, as a ComicInfo::Issue
      def issue
        @issue ||= case provider
                   when 'metron' then Metron::FoundIssue.new(issue: body).to_issue
                   end
      end

      # The issue as a match, for a person to pick
      def match
        year       = issue.year.positive? ? " (#{issue.year})" : ''
        details    = [PROVIDER_NAMES[provider], "Cover date #{cover_date || 'unknown'}"].join ' · '
        title      = present issue.title
        site_url   = issue.web_links.first

        Match.new(cover_date:,
                  details:,
                  heading:    "#{issue.series}#{year} ##{issue.number}",
                  id:         local_id,
                  number:     issue.number,
                  series:     issue.series,
                  site_url:,
                  title:)
      end

      private

      attr_reader :body

      # The cover date as the provider writes it, usually "2012-03-01"
      def cover_date
        case provider
        when 'metron' then present body[:cover_date]
        end
      end

      # The text, trimmed, or nil when it's blank
      def present text
        trimmed = text.to_s.strip

        trimmed unless trimmed.empty?
      end
    end
  end
end
