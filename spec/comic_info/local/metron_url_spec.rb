RSpec.describe ComicInfo::Local::MetronURL do
  describe '#key' do
    it 'is an issue key for one issue' do
      key = described_class.new('https://metron.cloud/api/issue/31660/').key

      expect(key).to eq ComicInfo::Local::Key.new(provider: 'metron', resource: 'issue', id: '31660')
    end

    it 'is a search key for a search for issues' do
      key = described_class.new('https://metron.cloud/api/issue/?cover_year=2012&number=1&series_name=Saga').key

      expect(key).to eq ComicInfo::Local::SearchKey.new(provider:   'metron',
                                                        resource:   'issue',
                                                        parameters: { cover_year: '2012', number: '1', series_name: 'Saga' })
    end

    it 'reads the path after any base URL, such as a local server' do
      key = described_class.new('http://127.0.0.1:9292/issue/31660/').key

      expect(key).to eq ComicInfo::Local::Key.new(provider: 'metron', resource: 'issue', id: '31660')
    end

    it 'is nil for any other URL' do
      key = described_class.new('https://metron.cloud/api/series/2290/').key

      expect(key).to be_nil
    end
  end
end
