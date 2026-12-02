RSpec.describe ComicInfo::Local do
  it 'has a version number' do
    expect(ComicInfo::Local::VERSION).not_to be_nil
  end

  describe '#root' do
    it 'is the root it was given' do
      local = described_class.new root: '/tmp/comics', environment: { 'COMICINFO_LOCAL_ROOT' => '/tmp/elsewhere' }

      expect(local.root).to eq '/tmp/comics'
    end

    it 'is COMICINFO_LOCAL_ROOT without one' do
      local = described_class.new environment: { 'COMICINFO_LOCAL_ROOT' => '/tmp/elsewhere', 'XDG_DATA_HOME' => '/tmp/data' }

      expect(local.root).to eq '/tmp/elsewhere'
    end

    it 'is comicinfo-local in XDG_DATA_HOME without either' do
      local = described_class.new environment: { 'XDG_DATA_HOME' => '/tmp/data' }

      expect(local.root).to eq '/tmp/data/comicinfo-local'
    end

    it 'is comicinfo-local in ~/.local/share without any' do
      local = described_class.new environment: {}

      expect(local.root).to eq File.join(Dir.home, '.local', 'share', 'comicinfo-local')
    end

    it 'skips blank environment variables' do
      local = described_class.new environment: { 'COMICINFO_LOCAL_ROOT' => '', 'XDG_DATA_HOME' => ' ' }

      expect(local.root).to eq File.join(Dir.home, '.local', 'share', 'comicinfo-local')
    end
  end

  describe '#recorder' do
    let(:root) { Dir.mktmpdir }

    after { FileUtils.remove_entry root }

    it 'saves what a provider answers under the root' do
      local = described_class.new(root:)

      local.recorder('metron').record url: 'https://metron.cloud/api/issue/31660/', body: { id: 31_660 }

      expect(File).to exist File.join(root, 'raw', 'metron', 'issue', '31660.json')
    end
  end

  describe '#issue' do
    subject(:local) { described_class.new root: fixture_path('root') }

    it 'is a saved Metron issue, read as comicinfo-metron reads it' do
      match = ComicInfo::Match.new id: 'metron-31660', heading: 'Saga (2012) #1', series: 'Saga'
      found = local.issue match

      expect(found).to be_a ComicInfo::Issue
      expect(found.series).to eq 'Saga'
      expect(found.number).to eq '1'
      expect(found.title).to eq 'Chapter One'
      expect(found.year).to eq 2012
    end

    it 'raises when the issue was never saved' do
      match   = ComicInfo::Match.new id: 'metron-1', heading: 'Saga (2012) #99', series: 'Saga'
      message = 'Nothing is saved for metron-1.'

      expect { local.issue match }.to raise_error(ComicInfo::Local::NotSavedError, message) { expect(it.id).to eq 'metron-1' }
    end

    it 'raises when the match ID is not one of its own' do
      match   = ComicInfo::Match.new id: '31660', heading: 'Saga (2012) #1', series: 'Saga'
      message = '“31660” isn’t a comicinfo-local ID, such as metron-31660.'

      expect { local.issue match }.to raise_error(ComicInfo::Local::InvalidIssueIDError, message) { expect(it.id).to eq '31660' }
    end
  end
end
