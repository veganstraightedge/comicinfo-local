module ComicInfo
  class Local
    # Why a lookup on disk failed
    class Error < ComicInfo::Error; end

    # A match's ID isn't a provider and its ID, such as metron-31660, so it can't have come from comicinfo-local
    class InvalidIssueIDError < Error
      attr_reader :id

      def initialize id
        @id = id
        super("“#{id}” isn’t a comicinfo-local ID, such as metron-31660.")
      end
    end

    # No response is saved for the issue
    class NotSavedError < Error
      attr_reader :id

      def initialize id
        @id = id
        super("Nothing is saved for #{id}.")
      end
    end
  end
end
