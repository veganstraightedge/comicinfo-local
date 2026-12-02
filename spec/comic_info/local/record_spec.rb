RSpec.describe ComicInfo::Local::Record do
  subject(:record) { described_class.new linked_issues: }

  let(:store)         { ComicInfo::Local::Store.new root: fixture_path('root') }
  let(:metron)        { ComicInfo::Local::SavedIssue.new(provider: 'metron', id: '31660', store:) }
  let(:gcd)           { ComicInfo::Local::SavedIssue.new(provider: 'grand_comics_database', id: '911609', store:) }
  let(:linked_issues) { ComicInfo::Local::LinkedIssues.new saved_issues: [metron, gcd] }

  describe '#to_h' do
    it 'is the preferred provider’s ID, and every linked issue’s' do
      expect(record.to_h[:id]).to eq 'metron-31660'
      expect(record.to_h[:linked_ids]).to eq %w[metron-31660 grand_comics_database-911609]
    end

    it 'credits each provider, with its page' do
      expect(record.to_h[:sources]).to eq [
        { id: 'metron-31660', name: 'Metron', url: 'https://metron.cloud/issue/saga-2012-1/' },
        { id: 'grand_comics_database-911609', name: 'Grand Comics Database', url: 'https://www.comics.org/issue/911609/' }
      ]
    end

    it 'has each field’s merged value, and what each provider said' do
      fields = record.to_h[:fields]

      expect(fields[:series]).to eq value: 'Saga', sources: { metron: 'Saga', grand_comics_database: 'Saga' }
      expect(fields[:colorist]).to eq value: 'Fiona Staples', sources: { grand_comics_database: 'Fiona Staples' }
    end

    it 'leaves out fields no provider filled, and raw and repeated ones' do
      fields = record.to_h[:fields]

      expect(fields.keys).not_to include :translator, :page_count, :pages, :genres_raw_data, :genre, :web, :story_arc
      expect(fields[:web_urls][:value]).to eq ['https://metron.cloud/issue/saga-2012-1/']
    end
  end

  describe '#to_yaml' do
    it 'is the record as YAML, with string keys' do
      yaml = YAML.safe_load record.to_yaml

      expect(yaml['id']).to eq 'metron-31660'
      colorist = { 'value' => 'Fiona Staples', 'sources' => { 'grand_comics_database' => 'Fiona Staples' } }

      expect(yaml.dig('fields', 'colorist')).to eq colorist
    end
  end

  describe '#to_json' do
    it 'is the record as pretty JSON' do
      json = JSON.parse record.to_json

      expect(json['id']).to eq 'metron-31660'
      expect(record.to_json).to start_with "{\n  \"id\": \"metron-31660\""
      expect(record.to_json).to end_with "}\n"
    end
  end

  describe '#to_markdown' do
    let(:markdown) { record.to_markdown }

    it 'has the record as YAML front matter' do
      front_matter = YAML.safe_load markdown[/\A---\n(.*?)\n---\n/m, 1]

      expect(front_matter['id']).to eq 'metron-31660'
    end

    it 'has the issue’s heading, title and summary, and credits each provider' do
      body = markdown.split("\n---\n", 2).last

      expect(body).to start_with "\n# Saga (2012) #1: Chapter One\n\nTwo soldiers"
      expect(body).to end_with <<~MARKDOWN
        Details from [Metron](https://metron.cloud/issue/saga-2012-1/) and [Grand Comics Database](https://www.comics.org/issue/911609/).
      MARKDOWN
    end
  end

  describe '#path' do
    it 'is the series, named with the year it began, then the number, zero-padded' do
      expect(record.path).to eq 'series/saga-2012/001'
    end

    it 'leaves out the year when no provider says it' do
      store  = ComicInfo::Local::Store.new root: fixture_path('root_without_years')
      gcd    = ComicInfo::Local::SavedIssue.new(provider: 'grand_comics_database', id: '1', store:)
      record = described_class.new linked_issues: ComicInfo::Local::LinkedIssues.new(saved_issues: [gcd])

      expect(record.path).to eq 'series/saga/001'
    end
  end
end
