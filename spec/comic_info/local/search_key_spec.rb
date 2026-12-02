RSpec.describe ComicInfo::Local::SearchKey do
  describe '#path' do
    it 'names the search by its parameters, sorted' do
      key = described_class.new provider:   'metron',
                                resource:   'issue',
                                parameters: { series_name: 'Saga', number: '1', cover_year: 2012 }

      expect(key.path).to eq 'metron/issue/search/cover_year=2012&number=1&series_name=Saga'
    end

    it 'escapes what a file name cannot hold' do
      key = described_class.new provider:   'comic_vine',
                                resource:   'volume',
                                parameters: { filter: 'name:Batman/Superman' }

      expect(key.path).to eq 'comic_vine/volume/search/filter=name%3ABatman%2FSuperman'
    end

    it 'names a search too long for a file name by its SHA-256 digest' do
      parameters = { series_name: 'X' * 300 }
      key        = described_class.new provider: 'metron', resource: 'issue', parameters: parameters
      digest     = Digest::SHA256.hexdigest "series_name=#{'X' * 300}"

      expect(key.path).to eq "metron/issue/search/#{digest}"
    end
  end
end
