RSpec.describe ComicInfo::Local::ComicVineURL do
  describe '#key' do
    it 'is an issue key for one issue' do
      key = described_class.new('https://comicvine.gamespot.com/api/issue/4000-140529/?format=json').key

      expect(key).to eq ComicInfo::Local::Key.new(provider: 'comic_vine', resource: 'issue', id: '140529')
    end

    it 'is a volume key for one volume' do
      url = 'https://comicvine.gamespot.com/api/volume/4050-23437/?field_list=id%2Cname&format=json'
      key = described_class.new(url).key

      expect(key).to eq ComicInfo::Local::Key.new(provider: 'comic_vine', resource: 'volume', id: '23437')
    end

    it 'is a volume search key for a search for volumes' do
      url = 'https://comicvine.gamespot.com/api/search/?field_list=id%2Cname&format=json&query=Saga&resources=volume'
      key = described_class.new(url).key

      expect(key).to eq ComicInfo::Local::SearchKey.new(provider:   'comic_vine',
                                                        resource:   'volume',
                                                        parameters: { query: 'Saga', resources: 'volume' })
    end

    it 'is a volume search key for a list of volumes' do
      url = 'https://comicvine.gamespot.com/api/volumes/?field_list=id&filter=name%3ASaga&format=json&limit=100&sort=start_year%3Adesc'
      key = described_class.new(url).key

      parameters = { filter: 'name:Saga', limit: '100', sort: 'start_year:desc' }

      expect(key).to eq ComicInfo::Local::SearchKey.new(provider: 'comic_vine', resource: 'volume', parameters:)
    end

    it 'is an issue search key for a list of issues' do
      url = 'https://comicvine.gamespot.com/api/issues/?field_list=id&filter=volume%3A1%7C2%2Cissue_number%3A1&format=json'
      key = described_class.new(url).key

      expect(key).to eq ComicInfo::Local::SearchKey.new(provider:   'comic_vine',
                                                        resource:   'issue',
                                                        parameters: { filter: 'volume:1|2,issue_number:1' })
    end

    it 'leaves an API key out of a search’s name' do
      url = 'https://comicvine.gamespot.com/api/search/?api_key=secret&format=json&query=Saga&resources=volume'
      key = described_class.new(url).key

      expect(key.parameters).to eq query: 'Saga', resources: 'volume'
    end

    it 'reads the path after any base URL, such as a local server' do
      key = described_class.new('http://127.0.0.1:9292/api/issue/4000-140529/?format=json').key

      expect(key).to eq ComicInfo::Local::Key.new(provider: 'comic_vine', resource: 'issue', id: '140529')
    end

    it 'is nil for any other URL' do
      key = described_class.new('https://comicvine.gamespot.com/api/character/4005-1/?format=json').key

      expect(key).to be_nil
    end
  end
end
