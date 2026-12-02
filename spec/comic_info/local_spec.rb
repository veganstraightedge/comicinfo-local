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
end
