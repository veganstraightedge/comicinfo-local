RSpec.describe ComicInfo::Local::SavedIssue do
  let(:store) { ComicInfo::Local::Store.new root: fixture_path('root') }

  describe '#match' do
    it 'is headed with the year the series began, as the providers head their matches' do
      saved = described_class.new(provider: 'metron', id: '31660', store:)

      expect(saved.match.heading).to eq 'Saga (2012) #1'
    end

    it 'is headed with no year when the provider doesn’t say when the series began, whatever its cover year' do
      store = ComicInfo::Local::Store.new root: fixture_path('root_without_years')
      saved = described_class.new(provider: 'grand_comics_database', id: '1', store:)

      expect(saved.issue.year).to eq 2012
      expect(saved.match.heading).to eq 'Saga #1'
    end
  end

  describe '#series_start_year' do
    it 'is the year Metron says the series began' do
      saved = described_class.new(provider: 'metron', id: '31660', store:)

      expect(saved.series_start_year).to eq 2012
    end

    it 'is the start year of the Comic Vine volume saved for the issue' do
      saved = described_class.new(provider: 'comic_vine', id: '140529', store:)

      expect(saved.series_start_year).to eq 2007
    end

    it 'is the year in the GCD’s series name, such as Saga (2012 series)' do
      saved = described_class.new(provider: 'grand_comics_database', id: '911609', store:)

      expect(saved.series_start_year).to eq 2012
    end
  end
end
