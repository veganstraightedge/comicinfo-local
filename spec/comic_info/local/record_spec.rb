RSpec.describe ComicInfo::Local::Record do
  subject(:record) { described_class.new linked_issues: }

  let(:store)         { ComicInfo::Local::Store.new root: fixture_path('root') }
  let(:metron)        { ComicInfo::Local::SavedIssue.new(provider: 'metron', id: '31660', store:) }
  let(:gcd)           { ComicInfo::Local::SavedIssue.new(provider: 'grand_comics_database', id: '911609', store:) }
  let(:linked_issues) { ComicInfo::Local::LinkedIssues.new saved_issues: [metron, gcd] }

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
