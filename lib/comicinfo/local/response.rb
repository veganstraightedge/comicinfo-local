module ComicInfo
  class Local
    # One API response as it was saved: where it came from, when, and what it said
    Response = Data.define :body, :fetched_at, :url
  end
end
