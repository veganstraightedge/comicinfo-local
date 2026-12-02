RSpec.describe ComicInfo::Local::Store do
  subject(:store) { described_class.new root: }

  let(:root) { File.join __dir__, '..', '..', 'fixtures', 'root' }

  describe '#read' do
    it 'reads a saved response' do
      key      = ComicInfo::Local::Key.new provider: 'metron', resource: 'issue', id: 31_660
      response = store.read(key:)

      expect(response.url).to eq 'https://metron.cloud/api/issue/31660/'
      expect(response.fetched_at).to eq Time.utc(2026, 12, 1, 17)
      expect(response.body.dig(:series, :name)).to eq 'Saga'
    end

    it 'is nil when nothing was saved' do
      key      = ComicInfo::Local::Key.new provider: 'metron', resource: 'issue', id: 1
      response = store.read(key:)

      expect(response).to be_nil
    end
  end

  describe '#ids' do
    it 'is the ID of each response saved for a provider’s resource, searches left out' do
      expect(store.ids(provider: 'metron', resource: 'issue')).to eq %w[31660]
    end

    it 'is nothing when none is saved' do
      expect(store.ids(provider: 'grand_comics_database', resource: 'issue')).to be_empty
    end
  end

  describe '#write' do
    let(:root) { Dir.mktmpdir }
    let(:key)  { ComicInfo::Local::Key.new provider: 'comic_vine', resource: 'volume', id: 4050 }

    after { FileUtils.remove_entry root }

    it 'saves a response to be read later' do
      response = ComicInfo::Local::Response.new body:       { id: 4050, name: 'X-23' },
                                                fetched_at: Time.utc(2026, 12, 1, 18),
                                                url:        'https://comicvine.gamespot.com/api/volume/4050-4050/'

      store.write(key:, response:)

      expect(store.read(key:)).to eq response
    end

    it 'saves it as JSON in raw/<provider>/<resource>/<id>.json' do
      response = ComicInfo::Local::Response.new body:       { id: 4050 },
                                                fetched_at: Time.utc(2026, 12, 1, 18),
                                                url:        'https://comicvine.gamespot.com/api/volume/4050-4050/'

      store.write(key:, response:)

      saved = JSON.parse File.read(File.join(root, 'raw', 'comic_vine', 'volume', '4050.json'))

      expect(saved).to eq 'body'       => { 'id' => 4050 },
                          'fetched_at' => '2026-12-01T18:00:00Z',
                          'url'        => 'https://comicvine.gamespot.com/api/volume/4050-4050/'
    end
  end
end
