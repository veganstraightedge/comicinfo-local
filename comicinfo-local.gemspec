require_relative 'lib/comicinfo/local/version'

Gem::Specification.new do |spec|
  spec.name    = 'comicinfo-local'
  spec.version = ComicInfo::Local::VERSION
  spec.authors = ['Shane Becker']
  spec.email   = ['veganstraightedge@gmail.com']

  spec.summary     = 'Looks up comic details saved on disk from other sources, for the comicinfo gem'
  spec.description = <<~DESCRIPTION
    A metadata source for the comicinfo gem that needs no network: it keeps what Metron,
    Comic Vine and the Grand Comics Database answered, and looks issues up in it later
  DESCRIPTION

  spec.homepage = 'https://github.com/veganstraightedge/comicinfo-local'
  spec.license  = 'MIT'

  spec.required_ruby_version = '>= 4.0.10'

  spec.metadata['allowed_push_host'] = 'https://rubygems.org'
  spec.metadata['homepage_uri']      = spec.homepage
  spec.metadata['source_code_uri']   = 'https://github.com/veganstraightedge/comicinfo-local'
  spec.metadata['changelog_uri']     = 'https://github.com/veganstraightedge/comicinfo-local/blob/main/CHANGELOG.md'

  spec.metadata['rubygems_mfa_required'] = 'true'

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename __FILE__

  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |file|
      ignored_files = %w[
        bin/
        Gemfile
        .gitignore
        .rspec
        script/
        spec/
        .github/
        .rubocop.yml
        .rubocop_todo.yml
      ]

      (file == gemspec) || file.start_with?(*ignored_files)
    end
  end

  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']
  spec.bindir        = 'exe'

  # Runtime dependencies
  spec.add_dependency 'comicinfo', '>= 2.3'
  spec.add_dependency 'comicinfo-comic_vine', '>= 0.3'
  spec.add_dependency 'comicinfo-grand_comics_database', '>= 0.3'
  spec.add_dependency 'comicinfo-metron', '>= 0.3'
  spec.add_dependency 'ostruct', '~> 0.6' # stringex requires it; no longer a default gem since Ruby 4.0
  spec.add_dependency 'stringex', '~> 2.8'
end
