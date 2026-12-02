RSpec.describe ComicInfo::Local do
  it 'has a version number' do
    expect(ComicInfo::Local::VERSION).not_to be_nil
  end

  it 'is credited as comicinfo-local' do
    local = described_class.new root: '/tmp/comics'

    expect(local.name).to eq 'comicinfo-local'
    expect(local.home_url).to eq 'https://github.com/veganstraightedge/comicinfo-local'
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

  describe '#missing_details' do
    subject(:local) { described_class.new root: fixture_path('root') }

    it 'is nothing when the issue has a series and a number' do
      issue = ComicInfo.load fixture_path('saga_1.xml')

      expect(local.missing_details(issue)).to be_nil
    end

    it 'asks for a series and a number when either is blank' do
      no_series = ComicInfo.load fixture_path('number_only.xml')
      no_number = ComicInfo.load fixture_path('series_only.xml')

      expect(local.missing_details(no_series)).to eq 'comicinfo-local needs a Series and a Number to search for.'
      expect(local.missing_details(no_number)).to eq 'comicinfo-local needs a Series and a Number to search for.'
    end
  end

  describe '#matches' do
    subject(:local) { described_class.new root: fixture_path('root') }

    it 'is each saved issue with the number in a series named like the issue’s' do
      issue   = ComicInfo.load fixture_path('saga_1.xml')
      matches = local.matches issue

      expect(matches.map(&:id)).to eq %w[metron-31660]
      match = matches.first
      expect(match).to be_a ComicInfo::Match
      expect(match.heading).to eq 'Saga (2012) #1'
      expect(match.series).to eq 'Saga'
      expect(match.number).to eq '1'
      expect(match.title).to eq 'Chapter One'
      expect(match.cover_date).to eq '2012-03-01'
      expect(match.site_url).to eq 'https://metron.cloud/issue/saga-2012-1/'
    end

    it 'is one match for an issue Metron links to other providers’ saved issues, crediting each' do
      issue = ComicInfo.load fixture_path('saga_1.xml')
      match = local.matches(issue).first

      expect(match.details).to eq 'Metron, Grand Comics Database · Cover date 2012-03-01'
    end

    it 'is a saved Comic Vine issue, with its volume' do
      issue = ComicInfo.load fixture_path('futuristic_tales_1.xml')
      match = local.matches(issue).first

      expect(match.id).to eq 'comic_vine-140529'
      expect(match.heading).to eq "Cory Doctorow's Futuristic Tales of the Here and Now (2007) #1"
      expect(match.cover_date).to eq '2007-10-01'
      expect(match.details).to eq 'Comic Vine · Cover date 2007-10-01'
    end

    it 'is a saved Grand Comics Database issue no Metron issue links to' do
      root = Dir.mktmpdir
      raw  = File.join root, 'raw'
      FileUtils.mkdir_p raw
      FileUtils.cp_r fixture_path('root/raw/grand_comics_database'), raw

      issue = ComicInfo.load fixture_path('saga_1.xml')
      match = described_class.new(root:).matches(issue).first

      expect(match.id).to eq 'grand_comics_database-911609'
      expect(match.heading).to eq 'Saga (2012) #1'
      expect(match.cover_date).to eq '2012-03'
      expect(match.details).to eq 'Grand Comics Database · Cover date 2012-03'
      expect(match.site_url).to eq 'https://www.comics.org/issue/911609/'
    ensure
      FileUtils.remove_entry root
    end

    it 'ignores case in the series and leading zeros in the number' do
      issue = ComicInfo.load fixture_path('saga_001_lowercase.xml')

      expect(local.matches(issue).map(&:id)).to eq %w[metron-31660]
    end

    it 'is nothing when no saved issue has the number' do
      issue = ComicInfo.load fixture_path('saga_2.xml')

      expect(local.matches(issue)).to be_empty
    end

    it 'is nothing when nothing is saved' do
      issue = ComicInfo.load fixture_path('saga_1.xml')
      empty = described_class.new root: File.join(Dir.tmpdir, 'comicinfo-local-nothing-saved')

      expect(empty.matches(issue)).to be_empty
    end
  end

  describe '#write_records' do
    let(:root)  { Dir.mktmpdir }
    let(:local) { described_class.new(root:) }

    before { FileUtils.cp_r fixture_path('root/raw'), root }

    after { FileUtils.remove_entry root }

    it 'writes each issue’s merged record as YAML, JSON and Markdown under series/' do
      written = local.write_records

      expect(written).to eq %w[
        series/saga-2012/001.yml
        series/saga-2012/001.json
        series/saga-2012/001.md
        series/cory-doctorows-futuristic-tales-of-the-here-and-now-2007/001.yml
        series/cory-doctorows-futuristic-tales-of-the-here-and-now-2007/001.json
        series/cory-doctorows-futuristic-tales-of-the-here-and-now-2007/001.md
      ]
      expect(written).to all(satisfy { File.exist? File.join(root, it) })
      expect(YAML.safe_load_file(File.join(root, 'series/saga-2012/001.yml'))['id']).to eq 'metron-31660'
    end

    it 'removes records written before, so series/ is only what raw/ makes now' do
      stale = File.join root, 'series', 'gone-1999', '001.yml'
      FileUtils.mkdir_p File.dirname(stale)
      File.write stale, "id: metron-1\n"

      local.write_records

      expect(File).not_to exist stale
    end

    it 'leaves raw/ alone' do
      local.write_records

      expect(File).to exist File.join(root, 'raw', 'metron', 'issue', '31660.json')
    end
  end

  describe '#issue_at' do
    subject(:local) { described_class.new root: fixture_path('root') }

    it 'is the saved issue whose page is the URL' do
      expect(local.issue_at('https://metron.cloud/issue/saga-2012-1/').title).to eq 'Chapter One'
      expect(local.issue_at('https://www.comics.org/issue/911609/').series).to eq 'Saga'

      comic_vine_page = 'https://comicvine.gamespot.com/cory-doctorows-futuristic-tales-of-the-here-and-no/4000-140529/'
      expect(local.issue_at(comic_vine_page).title).to eq "Anda's Game"
    end

    it 'ignores a missing trailing slash' do
      expect(local.issue_at('https://www.comics.org/issue/911609').series).to eq 'Saga'
    end

    it 'is nil for a page whose issue was never saved, or any other URL' do
      expect(local.issue_at('https://www.comics.org/issue/1/')).to be_nil
      expect(local.issue_at('not a URL')).to be_nil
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

    it 'is a saved Comic Vine issue, read with its saved volume as comicinfo-comic_vine reads it' do
      match = ComicInfo::Match.new id: 'comic_vine-140529', heading: 'Futuristic Tales #1', series: 'Futuristic Tales'
      found = local.issue match

      expect(found.series).to eq "Cory Doctorow's Futuristic Tales of the Here and Now"
      expect(found.title).to eq "Anda's Game"
      expect(found.publisher).to eq 'IDW Publishing'
      expect(found.count).to eq 1
    end

    it 'fills what Metron leaves blank from the issues it links to' do
      match = ComicInfo::Match.new id: 'metron-31660', heading: 'Saga (2012) #1', series: 'Saga'
      found = local.issue match

      expect(found.title).to eq 'Chapter One'
      expect(found.colorist).to eq 'Fiona Staples'
    end

    it 'is the same merged issue for any linked issue’s ID' do
      metron = ComicInfo::Match.new id: 'metron-31660', heading: 'Saga (2012) #1', series: 'Saga'
      linked = ComicInfo::Match.new id: 'grand_comics_database-911609', heading: 'Saga #1', series: 'Saga'

      expect(local.issue(linked).to_h).to eq local.issue(metron).to_h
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
