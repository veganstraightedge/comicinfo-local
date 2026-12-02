RSpec.describe ComicInfo::Local do
  it 'has a version number' do
    expect(ComicInfo::Local::VERSION).not_to be_nil
  end
end
