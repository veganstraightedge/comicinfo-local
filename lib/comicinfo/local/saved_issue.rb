module ComicInfo
  class Local
    # One issue a provider answered with, as saved: read into a ComicInfo::Issue as the provider's gem
    # reads it, and listed as a ComicInfo::Match
    class SavedIssue
      # Each provider's name, for the credit
      PROVIDER_NAMES = {
        'comic_vine'            => 'Comic Vine',
        'grand_comics_database' => 'Grand Comics Database',
        'metron'                => 'Metron'
      }.freeze

      attr_reader :id, :provider

      # - provider: whose answer it is, such as metron
      # - id: the provider's own ID for the issue
      # - store: where the provider's responses are saved
      def initialize provider:, id:, store:
        @id       = id
        @provider = provider
        @store    = store
      end

      # The ID comicinfo-local's matches have, such as metron-31660
      def local_id = "#{provider}-#{id}"

      # Everything the provider said about the issue, as a ComicInfo::Issue
      def issue
        @issue ||= case provider
                   when 'comic_vine'            then comic_vine_issue
                   when 'grand_comics_database' then GrandComicsDatabase::FoundIssue.new(id:, issue: body).to_issue
                   when 'metron'                then Metron::FoundIssue.new(issue: body).to_issue
                   end
      end

      # The issue as a match, for a person to pick. ComicInfo::Local::LinkedIssues gives its details.
      #
      # It's headed with the year the series began, as the providers head theirs, such as Saga (2012) #1.
      def match
        year     = series_start_year ? " (#{series_start_year})" : ''
        title    = present issue.title
        site_url = issue.web_links.first

        Match.new(cover_date:,
                  heading:    "#{issue.series}#{year} ##{issue.number}",
                  id:         local_id,
                  number:     issue.number,
                  series:     issue.series,
                  site_url:,
                  title:)
      end

      # The provider's name, for the credit
      def provider_name = PROVIDER_NAMES[provider]

      # The comicinfo-local IDs of other providers' issues the provider says are this one.
      #
      # Only Metron says: its issues have Comic Vine's and the GCD's IDs.
      def linked_ids
        return [] unless provider == 'metron'

        comic_vine            = "comic_vine-#{body[:cv_id]}" if body[:cv_id]
        grand_comics_database = "grand_comics_database-#{body[:gcd_id]}" if body[:gcd_id]

        [comic_vine, grand_comics_database].compact
      end

      # The year the issue's series began, or nil when the provider doesn't say
      def series_start_year
        year = case provider
               when 'comic_vine'            then comic_vine_volume[:start_year]
               when 'grand_comics_database' then body[:series_name].to_s[/\((\d{4}) series\)/, 1]
               when 'metron'                then body.dig(:series, :year_began)
               end

        Integer year.to_s, 10, exception: false
      end

      # The cover date as the provider writes it, usually "2012-03-01"
      def cover_date
        case provider
        when 'comic_vine'            then present body.dig(:results, :cover_date)
        when 'grand_comics_database' then key_date
        when 'metron'                then present body[:cover_date]
        end
      end

      private

      attr_reader :store

      # The provider's saved response about the issue, or nil
      def response
        return @response if defined? @response

        key       = Key.new(provider:, resource: 'issue', id:)
        @response = store.read(key:)
      end

      # The provider's saved response, parsed
      def body = response.body

      # The GCD's key date without its unknown parts, so 2012-03-00 is 2012-03
      def key_date
        present(body[:key_date])&.sub(/(-00)+\z/, '')
      end

      # A Comic Vine issue, as comicinfo-comic_vine reads it with its volume
      def comic_vine_issue
        ComicVine::FoundIssue.new(issue: body[:results], volume: comic_vine_volume).to_issue
      end

      # Comic Vine's saved detail for the issue's volume, or nothing when it wasn't saved.
      #
      # Comic Vine's issue detail names its volume, but its publisher, start year and issue count are
      # in the volume's own detail.
      def comic_vine_volume
        volume_id = body.dig(:results, :volume, :id)
        key       = Key.new(provider:, resource: 'volume', id: volume_id)
        saved     = store.read(key:) if volume_id

        saved&.body&.dig(:results) || {}
      end

      # The text, trimmed, or nil when it's blank
      def present text
        trimmed = text.to_s.strip

        trimmed unless trimmed.empty?
      end
    end
  end
end
