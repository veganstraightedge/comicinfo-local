RSpec.describe ComicInfo::Local::Store do
  subject(:store) { described_class.new root: }

  let(:root) { File.join __dir__, '..', '..', 'fixtures', 'root' }

  describe '#read' do
    it 'reads a saved response' do
      response = store.read provider: 'metron', resource: 'issue', id: 31_660

      expect(response.url).to eq 'https://metron.cloud/api/issue/31660/'
      expect(response.fetched_at).to eq Time.utc(2026, 12, 1, 17)
      expect(response.body.dig(:series, :name)).to eq 'Saga'
    end

    it 'is nil when nothing was saved' do
      response = store.read provider: 'metron', resource: 'issue', id: 1

      expect(response).to be_nil
    end
  end
end
