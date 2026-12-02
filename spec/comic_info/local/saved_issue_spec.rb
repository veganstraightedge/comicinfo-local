RSpec.describe ComicInfo::Local::SavedIssue do
  let(:store) { ComicInfo::Local::Store.new root: fixture_path('root') }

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
