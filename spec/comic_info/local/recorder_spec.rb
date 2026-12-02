RSpec.describe ComicInfo::Local::Recorder do
  subject(:recorder) { described_class.new provider: 'metron', store: }

  let(:root)  { Dir.mktmpdir }
  let(:store) { ComicInfo::Local::Store.new root: }

  after { FileUtils.remove_entry root }

  describe '#record' do
    it 'saves a response with its URL and when it was fetched' do
      url = 'https://metron.cloud/api/issue/31660/'

      recorder.record url:, body: { id: 31_660 }

      key   = ComicInfo::Local::Key.new provider: 'metron', resource: 'issue', id: '31660'
      saved = store.read(key:)

      expect(saved.body).to eq id: 31_660
      expect(saved.url).to eq url
      expect(saved.fetched_at).to be_within(60).of Time.now
    end

    it 'saves a search' do
      recorder.record url: 'https://metron.cloud/api/issue/?number=1&series_name=Saga', body: { results: [] }

      key = ComicInfo::Local::SearchKey.new provider: 'metron', resource: 'issue', parameters: { number: '1', series_name: 'Saga' }

      expect(store.read(key:).body).to eq results: []
    end

    it 'saves nothing for a URL it does not keep' do
      recorder.record url: 'https://metron.cloud/api/series/2290/', body: { id: 2290 }

      expect(Dir.glob(File.join(root, '**', '*.json'))).to be_empty
    end
  end

  it 'saves what Comic Vine answers' do
    recorder = described_class.new(provider: 'comic_vine', store:)

    recorder.record url: 'https://comicvine.gamespot.com/api/issue/4000-140529/?format=json', body: { status_code: 1 }

    key = ComicInfo::Local::Key.new provider: 'comic_vine', resource: 'issue', id: '140529'

    expect(store.read(key:).body).to eq status_code: 1
  end

  it 'saves what the Grand Comics Database answers' do
    recorder = described_class.new(provider: 'grand_comics_database', store:)

    recorder.record url: 'https://www.comics.org/api/issue/911609/?format=json', body: { number: '1' }

    key = ComicInfo::Local::Key.new provider: 'grand_comics_database', resource: 'issue', id: '911609'

    expect(store.read(key:).body).to eq number: '1'
  end

  it 'refuses a provider it does not know' do
    expect { described_class.new provider: 'marvel', store: }.to raise_error ArgumentError, 'Unknown provider: marvel'
  end
end
