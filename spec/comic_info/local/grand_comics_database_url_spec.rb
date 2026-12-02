RSpec.describe ComicInfo::Local::GrandComicsDatabaseURL do
  describe '#key' do
    it 'is an issue key for one issue' do
      key = described_class.new('https://www.comics.org/api/issue/911609/?format=json').key

      expect(key).to eq ComicInfo::Local::Key.new(provider: 'grand_comics_database', resource: 'issue', id: '911609')
    end

    it 'is an issue search key for a search for issues' do
      key = described_class.new('https://www.comics.org/api/series/name/Saga/issue/1/year/2012/?format=json').key

      expect(key).to eq ComicInfo::Local::SearchKey.new(provider:   'grand_comics_database',
                                                        resource:   'issue',
                                                        parameters: { name: 'Saga', number: '1', year: '2012' })
    end

    it 'reads an escaped series name' do
      url = 'https://www.comics.org/api/series/name/Spider-Man%2FDeadpool/issue/1/year/2016/?format=json'

      expect(described_class.new(url).key.parameters[:name]).to eq 'Spider-Man/Deadpool'
    end

    it 'reads the path after any base URL, such as a local server' do
      key = described_class.new('http://127.0.0.1:9292/api/issue/911609/?format=json').key

      expect(key).to eq ComicInfo::Local::Key.new(provider: 'grand_comics_database', resource: 'issue', id: '911609')
    end

    it 'is nil for any other URL' do
      key = described_class.new('https://www.comics.org/api/series/2290/?format=json').key

      expect(key).to be_nil
    end
  end
end
