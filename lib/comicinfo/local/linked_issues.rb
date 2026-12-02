module ComicInfo
  class Local
    # One issue as several providers saved it, linked by the IDs Metron gives for Comic Vine and the GCD.
    #
    # The saved issues are in the order providers are preferred: Metron, then Comic Vine, then the GCD.
    # An issue no other links to is linked to nothing, alone.
    class LinkedIssues
      attr_reader :saved_issues

      def initialize saved_issues:
        @saved_issues = saved_issues
      end

      # Whether one of the saved issues has the comicinfo-local ID, such as metron-31660
      def include?(local_id) = saved_issues.any? { it.local_id == local_id }

      # Everything the providers said, merged: the preferred provider's issue, with its blanks filled
      # from the next, and so on
      def issue
        @issue ||= saved_issues.map(&:issue).reduce { |merged, next_issue| merged.with_blanks_filled_from next_issue }
      end

      # The preferred provider's match, crediting every provider
      def match
        providers  = saved_issues.map(&:provider_name).join ', '
        cover_date = preferred.cover_date || 'unknown'

        preferred.match.with details: "#{providers} · Cover date #{cover_date}"
      end

      # Every saved issue's pages on its provider's site
      def web_links = saved_issues.flat_map { it.issue.web_links }

      private

      def preferred = saved_issues.first
    end
  end
end
