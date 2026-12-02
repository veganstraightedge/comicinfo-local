module ComicInfo
  class Local
    # Where one provider's response about one thing, such as Metron's issue 31660, is saved
    Key = Data.define :provider, :resource, :id do
      # The saved file's path under raw/, without its extension, such as "metron/issue/31660"
      def path = "#{provider}/#{resource}/#{id}"
    end
  end
end
